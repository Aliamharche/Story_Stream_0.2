import 'package:flutter/material.dart';

import '../models/story.dart';
import '../widgets/app_components.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _synopsisController = TextEditingController();
  final TextEditingController _storyController = TextEditingController();
  String _category = 'Fantasy';
  StoryFormat _format = StoryFormat.text;

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  void _prepareDraft() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Preview only: nothing was saved or sent to a creator service.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              Row(
                children: const [
                  _StudioStat(label: 'Published', value: '—'),
                  SizedBox(width: 10),
                  _StudioStat(label: 'Readers', value: '—'),
                  SizedBox(width: 10),
                  _StudioStat(label: 'Earnings', value: '—'),
                ],
              ),
              const SizedBox(height: 21),
              const SectionHeading(
                title: 'Start a story',
                subtitle: 'Drafting is local to this screen only',
              ),
              const SizedBox(height: 13),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Story title',
                        hintText: 'Give your story a name',
                        prefixIcon: Icon(Icons.title_rounded),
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
                        labelText: 'Short description',
                        hintText: 'What makes this world worth visiting?',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Genre',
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
                            onSelected: (_) => setState(() => _format = format),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _storyController,
                      minLines: 7,
                      maxLines: 12,
                      maxLength: 6000,
                      decoration: const InputDecoration(
                        labelText: 'Opening chapter',
                        hintText: 'Begin anywhere. The reader will follow.',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().length < 20
                          ? 'Write at least 20 characters for the preview.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _prepareDraft,
                        icon: const Icon(Icons.edit_note_rounded),
                        label: const Text('Preview draft'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const PreviewNotice(
                message: 'Creator publishing, audio uploads, purchases, and payouts have no documented backend contract. The draft stays in this screen and is never uploaded.',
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
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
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
}
