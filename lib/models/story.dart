import 'package:material_ui/material_ui.dart';

enum StoryFormat { text, audio, hybrid }

enum StoryTitleStyle { balanced, literary, bold, elegant }

String storyTitleStyleLabel(StoryTitleStyle style) => switch (style) {
  StoryTitleStyle.balanced => 'Balanced',
  StoryTitleStyle.literary => 'Literary serif',
  StoryTitleStyle.bold => 'Bold',
  StoryTitleStyle.elegant => 'Elegant italic',
};

Uri? safeHttpsImageUri(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) return null;
  final uri = Uri.tryParse(normalized);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri;
}

extension StoryTitleStylePresentation on StoryTitleStyle {
  TextStyle applyTo(TextStyle? base) {
    final style = base ?? const TextStyle();
    return switch (this) {
      StoryTitleStyle.balanced => style.copyWith(
        fontFamily: 'sans-serif',
        letterSpacing: -0.3,
      ),
      StoryTitleStyle.literary => style.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      StoryTitleStyle.bold => style.copyWith(
        fontFamily: 'sans-serif',
        fontWeight: FontWeight.w900,
        letterSpacing: -0.65,
      ),
      StoryTitleStyle.elegant => style.copyWith(
        fontFamily: 'serif',
        fontWeight: FontWeight.w500,
        fontStyle: FontStyle.italic,
        letterSpacing: 0.25,
      ),
    };
  }
}

extension StoryFormatLabel on StoryFormat {
  String get label => switch (this) {
    StoryFormat.text => 'Text',
    StoryFormat.audio => 'Audio',
    StoryFormat.hybrid => 'Text + audio',
  };
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.synopsis,
    required this.format,
    required this.minutes,
    required this.rating,
    required this.coverStyle,
    this.progress = 0,
    this.isFeatured = false,
    this.content = '',
    this.coverUrl,
    this.audioUrl,
    this.isDraft = false,
    this.titleStyle = StoryTitleStyle.balanced,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String synopsis;
  final StoryFormat format;
  final int minutes;
  final double rating;
  final int coverStyle;
  final double progress;
  final bool isFeatured;
  final String content;
  final String? coverUrl;
  final String? audioUrl;
  final bool isDraft;
  final StoryTitleStyle titleStyle;

  String get durationLabel => '$minutes min';

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'category': category,
    'synopsis': synopsis,
    'format': format.name,
    'minutes': minutes,
    'rating': rating,
    'coverStyle': coverStyle,
    'progress': progress,
    'isFeatured': isFeatured,
    'content': content,
    'coverUrl': coverUrl,
    'audioUrl': audioUrl,
    'isDraft': isDraft,
    'titleStyle': titleStyle.name,
  };

  factory Story.fromJson(Map<String, dynamic> json) => Story(
    id: json['id'] as String,
    title: json['title'] as String,
    author: json['author'] as String,
    category: json['category'] as String,
    synopsis: json['synopsis'] as String,
    format: StoryFormat.values.byName(json['format'] as String),
    minutes: json['minutes'] as int,
    rating: (json['rating'] as num).toDouble(),
    coverStyle: json['coverStyle'] as int,
    progress: (json['progress'] as num?)?.toDouble() ?? 0,
    isFeatured: json['isFeatured'] as bool? ?? false,
    content: json['content'] as String? ?? '',
    coverUrl: json['coverUrl'] as String?,
    audioUrl: json['audioUrl'] as String?,
    isDraft: json['isDraft'] as bool? ?? false,
    titleStyle: StoryTitleStyle.values.firstWhere(
      (style) => style.name == json['titleStyle'],
      orElse: () => StoryTitleStyle.balanced,
    ),
  );
}
