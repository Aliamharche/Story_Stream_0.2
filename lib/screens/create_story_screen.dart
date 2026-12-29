import 'package:material_ui/material_ui.dart';

import '../data/story_repository.dart';
import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_cover.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({
    required this.repository,
    required this.onStorySaved,
    super.key,
  });

  final StoryRepository repository;
  final ValueChanged<Story> onStorySaved;

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _synopsisController = TextEditingController();
  final TextEditingController _storyController = TextEditingController();
  final TextEditingController _coverUrlController = TextEditingController();
  final TextEditingController _audioUrlController = TextEditingController();
  String _category = 'Fantasy';
  StoryFormat _format = StoryFormat.text;
  bool _useMockCover = true;
  bool _useMockAudio = false;
  bool _isSaving = false;
  StoryTitleStyle _titleStyle = StoryTitleStyle.balanced;

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _storyController.dispose();
    _coverUrlController.dispose();
    _audioUrlController.dispose();
    super.dispose();
  }

  bool _isValidHttpsUrl(String value, {bool requiredUrl = false}) {
    if (value.trim().isEmpty) return !requiredUrl;
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  Future<void> _saveStory({required bool asDraft}) async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final story = Story(
      id: 'preview-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      author: 'You · preview',
      category: _category,
      synopsis: _synopsisController.text.trim(),
      content: _storyController.text.trim(),
      format: _format,
      minutes: (_storyController.text.trim().split(RegExp(r'\s+')).length / 180)
          .ceil()
          .clamp(1, 999),
      rating: 0,
      coverStyle: DateTime.now().millisecond % 6,
      coverUrl: _useMockCover ? null : _coverUrlController.text.trim(),
      audioUrl: _format == StoryFormat.text
          ? null
          : _useMockAudio
          ? 'preview-attachment://sample-audio'
          : _audioUrlController.text.trim(),
      isDraft: asDraft,
      titleStyle: _titleStyle,
    );

    setState(() => _isSaving = true);
    try {
      await widget.repository.addStory(story);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save your story: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _isSaving = false);
      }
      return;
    }
    if (!mounted) return;
    widget.onStorySaved(story);
    _formKey.currentState!.reset();
    _titleController.clear();
    _synopsisController.clear();
    _storyController.clear();
    _coverUrlController.clear();
    _audioUrlController.clear();
    setState(() {
      _category = 'Fantasy';
      _format = StoryFormat.text;
      _useMockCover = true;
      _useMockAudio = false;
      _titleStyle = StoryTitleStyle.balanced;
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          asDraft
              ? 'Draft saved locally for this preview.'
              : 'Story published to this local preview.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final needsAudio = _format != StoryFormat.text;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Creator studio',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Shape a story for someone else to get lost in.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              const DemoModeBanner(),
              const SizedBox(height: 19),
              const Row(
                children: [
                  _StudioStat(label: 'Published', value: 'Local preview'),
                  SizedBox(width: 10),
                  _StudioStat(label: 'Readers', value: '—'),
                  SizedBox(width: 10),
                  _StudioStat(label: 'Earnings', value: '—'),
                ],
              ),
              const SizedBox(height: 21),
              const SectionHeading(
                title: 'Create a story',
                subtitle: 'Save a draft or publish to your local preview',
              ),
              const SizedBox(height: 13),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      onChanged: (_) => setState(() {}),
                      maxLength: 80,
                      style: _titleStyle.applyTo(theme.textTheme.bodyLarge),
                      decoration: InputDecoration(
                        labelText: 'Story title',
                        hintText: 'Give your story a name',
                        prefixIcon: const Icon(Icons.title_rounded),
                        suffixIcon: PopupMenuButton<StoryTitleStyle>(
                          key: const Key('story-title-style-menu'),
                          tooltip: 'Choose title style',
                          icon: const Icon(Icons.text_format_rounded),
                          onSelected: (style) =>
                              setState(() => _titleStyle = style),
                          itemBuilder: (context) => [
                            for (final style in StoryTitleStyle.values)
                              PopupMenuItem(
                                value: style,
                                child: Text(
                                  _titleStyleLabel(style),
                                  style: style.applyTo(
                                    theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Add a title to continue.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _synopsisController,
                      maxLength: 220,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Synopsis',
                        hintText: 'What makes this world worth visiting?',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().length < 10
                          ? 'Add a short synopsis (at least 10 characters).'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Fantasy',
                          child: Text('Fantasy'),
                        ),
                        DropdownMenuItem(
                          value: 'Sci-Fi',
                          child: Text('Sci-Fi'),
                        ),
                        DropdownMenuItem(
                          value: 'Mystery',
                          child: Text('Mystery'),
                        ),
                        DropdownMenuItem(
                          value: 'Romance',
                          child: Text('Romance'),
                        ),
                        DropdownMenuItem(value: 'Drama', child: Text('Drama')),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Story format',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final format in StoryFormat.values)
                          ChoiceChip(
                            label: Text(format.label),
                            selected: _format == format,
                            onSelected: (_) => setState(() {
                              _format = format;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _storyController,
                      minLines: 5,
                      maxLines: 10,
                      maxLength: 12000,
                      decoration: const InputDecoration(
                        labelText: 'Story content',
                        hintText: 'Begin anywhere. The reader will follow.',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().length < 20
                          ? 'Write at least 20 characters for the preview.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Cover art',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Mock cover'),
                          selected: _useMockCover,
                          onSelected: (_) => setState(() {
                            _useMockCover = true;
                          }),
                        ),
                        ChoiceChip(
                          label: const Text('Cover URL'),
                          selected: !_useMockCover,
                          onSelected: (_) => setState(() {
                            _useMockCover = false;
                          }),
                        ),
                      ],
                    ),
                    if (!_useMockCover) ...[
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _coverUrlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'HTTPS cover image URL',
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                        validator: (value) =>
                            !_isValidHttpsUrl(value ?? '', requiredUrl: true)
                            ? 'Use a valid HTTPS image URL.'
                            : null,
                      ),
                    ],
                    if (needsAudio) ...[
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Audio attachment',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Mock audio attachment'),
                            selected: _useMockAudio,
                            onSelected: (_) => setState(() {
                              _useMockAudio = true;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text('Audio URL'),
                            selected: !_useMockAudio,
                            onSelected: (_) => setState(() {
                              _useMockAudio = false;
                            }),
                          ),
                        ],
                      ),
                      if (!_useMockAudio) ...[
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _audioUrlController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'HTTPS audio URL',
                            prefixIcon: Icon(Icons.audiotrack_rounded),
                          ),
                          validator: (value) =>
                              !_isValidHttpsUrl(value ?? '', requiredUrl: true)
                              ? 'Use a valid HTTPS audio URL.'
                              : null,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Audio links and mock attachments are preview metadata only; no file is uploaded or played.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 17),
                    if (_titleController.text.trim().isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 170,
                          child: StoryCover(
                            story: Story(
                              id: 'live-preview',
                              title: _titleController.text.trim(),
                              author: 'You · preview',
                              category: _category,
                              synopsis: _synopsisController.text.trim(),
                              content: _storyController.text,
                              format: _format,
                              minutes: 1,
                              rating: 0,
                              coverStyle: 2,
                              coverUrl: _useMockCover
                                  ? null
                                  : _coverUrlController.text.trim(),
                              titleStyle: _titleStyle,
                            ),
                            height: 130,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _saveStory(asDraft: true),
                            icon: const Icon(Icons.save_outlined),
                            label: Text(_isSaving ? 'Saving…' : 'Save draft'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _saveStory(asDraft: false),
                            icon: const Icon(Icons.publish_rounded),
                            label: const Text('Publish preview'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const PreviewNotice(
                message: 'Drafts and published stories exist only in this app session and are never uploaded. The mock audio attachment is a label, not a playable file.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioStat extends StatelessWidget {
  const _StudioStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
          child: Column(
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _titleStyleLabel(StoryTitleStyle style) => switch (style) {
    StoryTitleStyle.balanced => 'Balanced',
    StoryTitleStyle.literary => 'Literary serif',
    StoryTitleStyle.bold => 'Bold',
    StoryTitleStyle.elegant => 'Elegant italic',
  };
}
