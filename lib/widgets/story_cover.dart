import 'package:material_ui/material_ui.dart';

import '../models/story.dart';

class StoryCover extends StatelessWidget {
  const StoryCover({
    required this.story,
    this.height = 190,
    this.width,
    this.showTitle = true,
    super.key,
  });

  final Story story;
  final double height;
  final double? width;
  final bool showTitle;

  static const List<List<Color>> _palettes = [
    [Color(0xFF183A69), Color(0xFF48A8AE)],
    [Color(0xFF26384E), Color(0xFF8275A9)],
    [Color(0xFF24493E), Color(0xFFB5A76E)],
    [Color(0xFF594265), Color(0xFFD58D89)],
    [Color(0xFF345677), Color(0xFF90B8C6)],
    [Color(0xFF735349), Color(0xFFD1A36C)],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = _palettes[story.coverStyle % _palettes.length];
    final coverUri = _safeCoverUri;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (coverUri != null)
              Image.network(
                coverUri.toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _gradientCover(palette),
              )
            else
              _gradientCover(palette),
            Positioned(
              right: -25,
              top: -40,
              child: Container(
                height: height * 0.8,
                width: height * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
            Positioned(
              right: 24,
              top: 26,
              child: Icon(
                _iconFor(story.format),
                size: height * 0.27,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
            if (showTitle)
              Positioned(
                left: 18,
                right: 18,
                bottom: 17,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.category.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.8,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Uri? get _safeCoverUri {
    final value = story.coverUrl?.trim();
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  Widget _gradientCover(List<Color> palette) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
    );
  }

  IconData _iconFor(StoryFormat format) => switch (format) {
    StoryFormat.text => Icons.auto_stories_rounded,
    StoryFormat.audio => Icons.graphic_eq_rounded,
    StoryFormat.hybrid => Icons.headphones_rounded,
  };
}
