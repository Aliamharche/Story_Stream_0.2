import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../widgets/app_components.dart';
import '../widgets/story_cover.dart';

enum ReaderPalette { night, paper, sepia }

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({required this.story, super.key});

  final Story story;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  double _fontSize = 18;
  double _lineHeight = 1.65;
  ReaderPalette _palette = ReaderPalette.night;
  bool _isSaved = false;
  bool _isAudioPreviewPlaying = false;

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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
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
              style: theme.textTheme.titleSmall?.copyWith(
                color: _foreground,
                fontWeight: FontWeight.w700,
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
      body: ColoredBox(
        color: _background,
        child: ListView(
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
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: _foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'A preview by ${widget.story.author}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _muted,
                      ),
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
      ),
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
