enum StoryFormat { text, audio, hybrid }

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

  String get durationLabel => '$minutes min';
}
