import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import 'story_cover.dart';

class StoryCard extends StatefulWidget {
  const StoryCard({
    required this.story,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final Story story;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final compact = widget.compact;
    final width = widget.compact ? 174.0 : 240.0;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: 'Open ${story.title}',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedScale(
            scale: _isHovered ? 1.025 : 1,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      StoryCover(
                        story: story,
                        height: compact ? 164 : 190,
                        width: width,
                        showTitle: false,
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: _FormatPill(format: story.format),
                      ),
                      if (story.isDraft)
                        const Positioned(
                          top: 10,
                          right: 10,
                          child: _DraftPill(),
                        ),
                      if (story.progress > 0)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: LinearProgressIndicator(
                            value: story.progress,
                            minHeight: 3,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.25,
                            ),
                            color: const Color(0xFF86E4D1),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    story.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: story.titleStyle.applyTo(
                      Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: Color(0xFFFFC96B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        story.rating > 0
                            ? story.rating.toStringAsFixed(1)
                            : '—',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        story.durationLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.025, duration: 220.ms);
  }
}

class _DraftPill extends StatelessWidget {
  const _DraftPill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xE6334056),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          'DRAFT',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9,
            letterSpacing: 0.7,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _FormatPill extends StatelessWidget {
  const _FormatPill({required this.format});

  final StoryFormat format;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC0B1020),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Text(
          format.label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
