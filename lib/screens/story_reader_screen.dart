import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/story_interaction_store.dart';
import '../data/voice_api_client.dart';
import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_cover.dart';

enum ReaderPalette { night, paper, sepia }

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    required this.story,
    required this.interactions,
    super.key,
  });

  final Story story;
  final StoryInteractionStore interactions;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  double _fontSize = 18;
  double _lineHeight = 1.65;
  ReaderPalette _palette = ReaderPalette.night;
  bool _isSaved = false;
  bool _isAudioPreviewPlaying = false;
  bool _isGeneratingAudio = false;
  bool _isGeneratedAudioPlaying = false;
  bool _isSavingReadingBackground = false;
  Uint8List? _generatedAudio;
  String? _voiceError;
  String? _readingBackgroundError;
  late final VoiceApiClient _voiceClient;
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<PlayerState>? _audioStateSubscription;

  @override
  void initState() {
    super.initState();
    _voiceClient = VoiceApiClient(
      configuration: VoiceApiConfiguration.fromEnvironment(),
    );
    _audioStateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isGeneratedAudioPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioStateSubscription?.cancel();
    _audioPlayer.dispose();
    _voiceClient.close();
    super.dispose();
  }

  Color get _background => switch (_palette) {
    ReaderPalette.night => const Color(0xFF0D1422),
    ReaderPalette.paper => const Color(0xFFF9FAFC),
    ReaderPalette.sepia => const Color(0xFFF2E8D8),
  };

  Color get _foreground => switch (_palette) {
    ReaderPalette.night => const Color(0xFFE7ECF5),
    ReaderPalette.paper => const Color(0xFF202633),
    ReaderPalette.sepia => const Color(0xFF453A2F),
  };

  Color get _muted => switch (_palette) {
    ReaderPalette.night => const Color(0xFF9AA9C1),
    ReaderPalette.paper => const Color(0xFF6D7685),
    ReaderPalette.sepia => const Color(0xFF7F705F),
  };

  void _openReadingSettings() {
    final backgroundController = TextEditingController(
      text: widget.interactions.readingBackgroundFor(widget.story.id) ?? '',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, updateSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            4,
            22,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reading appearance',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 15),
              Text('Text size · ${_fontSize.round()} pt'),
              Slider(
                value: _fontSize,
                min: 14,
                max: 28,
                divisions: 7,
                onChanged: (value) {
                  updateSheet(() => _fontSize = value);
                  setState(() => _fontSize = value);
                },
              ),
              Text('Line spacing · ${_lineHeight.toStringAsFixed(2)}'),
              Slider(
                value: _lineHeight,
                min: 1.3,
                max: 2.1,
                divisions: 8,
                onChanged: (value) {
                  updateSheet(() => _lineHeight = value);
                  setState(() => _lineHeight = value);
                },
              ),
              const SizedBox(height: 9),
              SegmentedButton<ReaderPalette>(
                segments: const [
                  ButtonSegment(
                    value: ReaderPalette.night,
                    label: Text('Night'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ReaderPalette.paper,
                    label: Text('Paper'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ReaderPalette.sepia,
                    label: Text('Sepia'),
                    icon: Icon(Icons.palette_outlined),
                  ),
                ],
                selected: {_palette},
                onSelectionChanged: (selection) {
                  setState(() => _palette = selection.first);
                  updateSheet(() {});
                },
              ),
              const SizedBox(height: 18),
              Text(
                'Reading background image',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Text(
                'HTTPS image URL. Saved only for this story on this device; text contrast stays protected by an overlay.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('reader-background-url'),
                controller: backgroundController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Background image URL',
                  hintText: 'https://example.com/image.jpg',
                  prefixIcon: Icon(Icons.wallpaper_outlined),
                ),
                onChanged: (_) =>
                    updateSheet(() => _readingBackgroundError = null),
              ),
              if (_readingBackgroundError != null) ...[
                const SizedBox(height: 5),
                Text(
                  _readingBackgroundError!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    key: const Key('reader-background-save'),
                    onPressed: _isSavingReadingBackground
                        ? null
                        : () async {
                            final uri = safeHttpsImageUri(
                              backgroundController.text,
                            );
                            if (uri == null) {
                              updateSheet(() {
                                _readingBackgroundError =
                                    'Enter a valid HTTPS image URL.';
                              });
                              return;
                            }
                            updateSheet(() {
                              _isSavingReadingBackground = true;
                              _readingBackgroundError = null;
                            });
                            try {
                              await widget.interactions.setReadingBackground(
                                widget.story.id,
                                uri.toString(),
                              );
                              if (!mounted || !context.mounted) return;
                              setState(() {});
                            } on Object catch (error) {
                              updateSheet(() {
                                _readingBackgroundError =
                                    'Could not save this image: $error';
                              });
                            } finally {
                              updateSheet(
                                () => _isSavingReadingBackground = false,
                              );
                            }
                          },
                    icon: _isSavingReadingBackground
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: const Text('Save background'),
                  ),
                  if (widget.interactions.readingBackgroundFor(
                        widget.story.id,
                      ) !=
                      null)
                    TextButton.icon(
                      key: const Key('reader-background-reset'),
                      onPressed: _isSavingReadingBackground
                          ? null
                          : () async {
                              try {
                                await widget.interactions.setReadingBackground(
                                  widget.story.id,
                                  null,
                                );
                                backgroundController.clear();
                                if (mounted) setState(() {});
                                updateSheet(
                                  () => _readingBackgroundError = null,
                                );
                              } on Object catch (error) {
                                updateSheet(
                                  () => _readingBackgroundError =
                                      'Could not remove this image: $error',
                                );
                              }
                            },
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ).whenComplete(backgroundController.dispose);
  }

  Future<void> _editComment(StoryComment comment) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CommentComposerDialog(
        initialText: comment.text,
        title: 'Edit your comment',
        submitLabel: 'Save changes',
        onSubmit: (text) => widget.interactions.updateComment(
          widget.story.id,
          comment.id,
          text,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _deleteComment(StoryComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete comment?'),
        content: const Text(
          'This removes your comment from this device’s StoryStream preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-delete-comment'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.interactions.deleteComment(widget.story.id, comment.id);
      if (mounted) setState(() {});
    } on Object catch (error) {
      if (mounted) _showMessage('Could not delete comment: $error');
    }
  }

  Future<void> _toggleLike() async {
    try {
      await widget.interactions.toggleLike(widget.story);
      if (mounted) setState(() {});
    } on StateError catch (error) {
      _showMessage(error.message);
    }
  }

  Future<void> _setRating(int rating) async {
    try {
      await widget.interactions.setRating(widget.story.id, rating.toDouble());
      if (mounted) setState(() {});
    } on Object catch (error) {
      _showMessage('Could not save your rating: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showCommentComposer() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CommentComposerDialog(
        onSubmit: (text) async {
          await widget.interactions.addComment(widget.story.id, text);
          if (mounted) setState(() {});
        },
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _generateAudio(String text) async {
    if (_isGeneratingAudio) return;
    setState(() {
      _isGeneratingAudio = true;
      _voiceError = null;
      _generatedAudio = null;
    });
    try {
      final audio = await _voiceClient.synthesize(text: text);
      if (!mounted) return;
      setState(() => _generatedAudio = audio);
    } on VoiceApiException catch (error) {
      if (mounted) setState(() => _voiceError = error.message);
    } finally {
      if (mounted) setState(() => _isGeneratingAudio = false);
    }
  }

  Future<void> _playGeneratedAudio() async {
    final audio = _generatedAudio;
    if (audio == null) return;
    try {
      if (_isGeneratedAudioPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(BytesSource(audio, mimeType: 'audio/mpeg'));
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _voiceError = 'Could not play generated audio: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAudio = widget.story.format != StoryFormat.text;
    final passage = widget.story.content.trim().isEmpty
        ? _samplePassage
        : widget.story.content.trim().split(RegExp(r'\n\s*\n'));
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _foreground,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.story.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: widget.story.titleStyle.applyTo(
                theme.textTheme.titleSmall?.copyWith(
                  color: _foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'Reading preview · not synced',
              style: theme.textTheme.labelSmall?.copyWith(color: _muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isSaved ? 'Remove bookmark' : 'Bookmark',
            onPressed: () => setState(() => _isSaved = !_isSaved),
            icon: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Reading appearance',
            onPressed: _openReadingSettings,
            icon: const Icon(Icons.text_fields_rounded),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (safeHttpsImageUri(
                widget.interactions.readingBackgroundFor(widget.story.id),
              )
              case final backgroundUri?)
            Image.network(
              backgroundUri.toString(),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ColoredBox(color: _background.withValues(alpha: 0.86)),
          ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 36),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DemoModeBanner(),
                      const SizedBox(height: 18),
                      Center(
                        child: SizedBox(
                          width: 215,
                          child: StoryCover(story: widget.story, height: 190),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        widget.story.category.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _muted,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        widget.story.title,
                        style: widget.story.titleStyle.applyTo(
                          theme.textTheme.headlineSmall?.copyWith(
                            color: _foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'A preview by ${widget.story.author}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _muted,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _StoryFeedback(
                        story: widget.story,
                        interactions: widget.interactions,
                        onLike: _toggleLike,
                        onRate: _setRating,
                        onComment: _showCommentComposer,
                      ),
                      const SizedBox(height: 20),
                      if (isAudio) ...[
                        _AudioPreviewBar(
                          isPlaying: _isAudioPreviewPlaying,
                          onToggle: () => setState(() {
                            _isAudioPreviewPlaying = !_isAudioPreviewPlaying;
                          }),
                          foreground: _foreground,
                          muted: _muted,
                        ),
                        const SizedBox(height: 21),
                      ],
                      const Divider(),
                      const SizedBox(height: 20),
                      Text(
                        widget.story.content.trim().isEmpty
                            ? 'Chapter 01 · The signal'
                            : 'Chapter 01',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: _foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final paragraph in passage)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 19),
                          child: Text(
                            paragraph,
                            style: TextStyle(
                              fontSize: _fontSize,
                              height: _lineHeight,
                              color: _foreground,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      const PreviewNotice(
                        message: 'This passage is preview copy. Full story content, playback, bookmarks, and reading progress are not connected to the backend.',
                      ),
                      const SizedBox(height: 16),
                      _NarrationPanel(
                        text: passage.join('\n\n'),
                        isConfigured:
                            _voiceClient.configuration.baseUri != null,
                        isGenerating: _isGeneratingAudio,
                        generatedAudio: _generatedAudio,
                        isPlaying: _isGeneratedAudioPlaying,
                        error: _voiceError,
                        onGenerate: _generateAudio,
                        onTogglePlayback: _playGeneratedAudio,
                      ),
                      const SizedBox(height: 20),
                      _CommentsSection(
                        comments: widget.interactions.commentsFor(
                          widget.story.id,
                        ),
                        onAddComment: _showCommentComposer,
                        onEditComment: _editComment,
                        onDeleteComment: _deleteComment,
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _openReadingSettings,
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('Customize reading'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CommentComposerDialog extends StatefulWidget {
  const _CommentComposerDialog({
    required this.onSubmit,
    this.initialText = '',
    this.title = 'Add a comment',
    this.submitLabel = 'Post comment',
  });

  final Future<void> Function(String text) onSubmit;
  final String initialText;
  final String title;
  final String submitLabel;

  @override
  State<_CommentComposerDialog> createState() => _CommentComposerDialogState();
}

class _CommentComposerDialogState extends State<_CommentComposerDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_controller.text);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not save comment: $error');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wordCount = countCommentWords(_controller.text);
    final isValid =
        wordCount > 0 && wordCount <= maxCommentWords && !_isSubmitting;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                minLines: 3,
                maxLines: 7,
                maxLength: 3000,
                decoration: const InputDecoration(
                  hintText: 'Share a thoughtful response…',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$wordCount / $maxCommentWords words',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: wordCount > maxCommentWords
                        ? theme.colorScheme.error
                        : null,
                  ),
                ),
              ),
              if (_error case final message?) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: isValid ? _submit : null,
          child: Text(_isSubmitting ? 'Saving…' : widget.submitLabel),
        ),
      ],
    );
  }
}

class _StoryFeedback extends StatelessWidget {
  const _StoryFeedback({
    required this.story,
    required this.interactions,
    required this.onLike,
    required this.onRate,
    required this.onComment,
  });

  final Story story;
  final StoryInteractionStore interactions;
  final VoidCallback onLike;
  final ValueChanged<int> onRate;
  final VoidCallback onComment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final liked = interactions.isLiked(story.id);
    final rating = interactions.ratingFor(story.id);
    final commentCount = interactions.commentsFor(story.id).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('story-like-button'),
                  tooltip: liked ? 'Unlike story' : 'Like story',
                  onPressed: onLike,
                  icon: Icon(
                    liked ? Icons.favorite_rounded : Icons.favorite_border,
                    color: liked ? theme.colorScheme.error : null,
                  ),
                ),
                Text(liked ? 'Liked' : 'Like this story'),
                const Spacer(),
                TextButton.icon(
                  key: const Key('story-comment-button'),
                  onPressed: onComment,
                  icon: const Icon(Icons.mode_comment_outlined, size: 18),
                  label: Text('$commentCount comments'),
                ),
              ],
            ),
            const Divider(height: 8),
            Row(
              children: [
                const Expanded(child: Text('Your rating')),
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    key: Key('story-rating-$star'),
                    tooltip: 'Rate $star out of 5',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onRate(star),
                    icon: Icon(
                      rating != null && star <= rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: const Color(0xFFFFC96B),
                    ),
                  ),
              ],
            ),
            Text(
              'Likes and ratings are saved only in this preview on this device.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.025, duration: 220.ms);
  }
}

class _NarrationPanel extends StatelessWidget {
  const _NarrationPanel({
    required this.text,
    required this.isConfigured,
    required this.isGenerating,
    required this.generatedAudio,
    required this.isPlaying,
    required this.error,
    required this.onGenerate,
    required this.onTogglePlayback,
  });

  final String text;
  final bool isConfigured;
  final bool isGenerating;
  final Uint8List? generatedAudio;
  final bool isPlaying;
  final String? error;
  final ValueChanged<String> onGenerate;
  final VoidCallback onTogglePlayback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTooLong = text.length > 4096;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate narration',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              isConfigured
                  ? 'Creates real MP3 audio through your configured Python voice service.'
                  : 'Connect a Python voice service to generate audio. No audio is simulated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (generatedAudio != null)
              FilledButton.icon(
                onPressed: onTogglePlayback,
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(
                  isPlaying ? 'Pause narration' : 'Play generated narration',
                ),
              )
            else
              FilledButton.icon(
                onPressed:
                    isConfigured &&
                        !isGenerating &&
                        !isTooLong &&
                        text.trim().isNotEmpty
                    ? () => onGenerate(text)
                    : null,
                icon: isGenerating
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.graphic_eq_rounded),
                label: Text(
                  isGenerating ? 'Generating audio…' : 'Generate MP3 narration',
                ),
              ),
            if (isTooLong) ...[
              const SizedBox(height: 7),
              Text(
                'The voice API accepts at most 4096 characters; shorten the source text before generating.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (error case final message?) ...[
              const SizedBox(height: 8),
              Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (!isConfigured) ...[
              const SizedBox(height: 7),
              Text(
                'Run with --dart-define=VOICE_API_BASE_URL=https://your-voice-service',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (generatedAudio case final audio?) ...[
              const SizedBox(height: 5),
              Text(
                '${audio.length} bytes received from the voice service.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({
    required this.comments,
    required this.onAddComment,
    required this.onEditComment,
    required this.onDeleteComment,
  });

  final List<StoryComment> comments;
  final VoidCallback onAddComment;
  final ValueChanged<StoryComment> onEditComment;
  final ValueChanged<StoryComment> onDeleteComment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Reader comments',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onAddComment,
              icon: const Icon(Icons.add_comment_outlined, size: 18),
              label: const Text('Comment'),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (comments.isEmpty)
          const PreviewNotice(
            message: 'No local comments yet. Comments are private to this preview and limited to 300 words each.',
          )
        else
          for (final comment in comments)
            Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(comment.text)),
                        PopupMenuButton<String>(
                          key: const Key('comment-options'),
                          tooltip: 'Comment options',
                          onSelected: (action) {
                            if (action == 'edit') onEditComment(comment);
                            if (action == 'delete') onDeleteComment(comment);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit comment'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete comment'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${countCommentWords(comment.text)} / $maxCommentWords words',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

const List<String> _samplePassage = [
  'The first thing the moon forgot was its own reflection. Mara noticed because the telescope kept returning an empty circle where the silver rim should have been.',
  'She checked the instruments twice, then once more for luck. Beyond the glass, the dark unfolded without a sound. The little station hummed beneath her feet, keeping time with a heart she could not hear.',
  'At 02:17, the receiver woke. A thin blue line crossed the console, paused, and began to draw a map. Every curve matched the atlas she had been building since childhood — even the coastlines of places no one had ever named.',
  'Then came a voice, soft as a page turning. “Mara,” it said, “you left the lights on.”',
];

class _AudioPreviewBar extends StatelessWidget {
  const _AudioPreviewBar({
    required this.isPlaying,
    required this.onToggle,
    required this.foreground,
    required this.muted,
  });

  final bool isPlaying;
  final VoidCallback onToggle;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: isPlaying ? 'Pause preview' : 'Play preview',
            onPressed: onToggle,
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio player preview',
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Controls only · no audio stream is connected',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                const LinearProgressIndicator(value: 0.22, minHeight: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
