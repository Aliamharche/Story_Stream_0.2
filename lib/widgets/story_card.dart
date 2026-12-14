import 'package:flutter/material.dart';

import '../models/story.dart';
import 'story_cover.dart';

class StoryCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final width = compact ? 174.0 : 240.0;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: 'Open ${story.title}',
        child: InkWell(
          onTap: onTap,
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
                  if (story.progress > 0)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        value: story.progress,
                        minHeight: 3,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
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
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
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
                    story.rating.toStringAsFixed(1),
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
