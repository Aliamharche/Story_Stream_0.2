import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/story.dart';

const int maxCommentWords = 300;

int countCommentWords(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return 0;
  return trimmed.split(RegExp(r'\s+')).length;
}

class StoryComment {
  const StoryComment({
    required this.id,
    required this.text,
    required this.createdAt,
    this.author = 'You · preview',
  });

  final String text;
  final String id;
  final String author;
  final DateTime createdAt;

  Map<String, Object> toJson() => {
    'id': id,
    'text': text,
    'author': author,
    'createdAt': createdAt.toIso8601String(),
  };

  static StoryComment fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(json['createdAt'] as String);
    final text = json['text'] as String;
    return StoryComment(
      id:
          json['id'] as String? ??
          '${createdAt.microsecondsSinceEpoch}-${text.hashCode}',
      text: text,
      author: json['author'] as String? ?? 'You · preview',
      createdAt: createdAt,
    );
  }
}

class StoryInteractionStore {
  StoryInteractionStore(this._preferences) {
    _likedStoryIds = _preferences.getStringList(_likesKey)?.toSet() ?? {};
    final storedRatings = _readJsonMap(_ratingsKey);
    _ratings = storedRatings.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
    final storedComments = _readJsonMap(_commentsKey);
    _comments = storedComments.map((key, value) {
      final entries = value as List<dynamic>;
      return MapEntry(
        key,
        entries
            .map(
              (entry) => StoryComment.fromJson(
                Map<String, dynamic>.from(entry as Map),
              ),
            )
            .toList(),
      );
    });
  }

  static const _likesKey = 'story_interactions_likes_v1';
  static const _ratingsKey = 'story_interactions_ratings_v1';
  static const _commentsKey = 'story_interactions_comments_v1';
  static const _readingBackgroundsKey = 'story_reading_backgrounds_v1';

  final SharedPreferences _preferences;
  late Set<String> _likedStoryIds;
  late Map<String, double> _ratings;
  late Map<String, List<StoryComment>> _comments;
  late Map<String, String> _readingBackgrounds = _readJsonMap(
    _readingBackgroundsKey,
  ).map((key, value) => MapEntry(key, value as String));

  bool isLiked(String storyId) => _likedStoryIds.contains(storyId);
  int likeCount(String storyId) => isLiked(storyId) ? 1 : 0;
  double? ratingFor(String storyId) => _ratings[storyId];
  List<StoryComment> commentsFor(String storyId) =>
      List.unmodifiable(_comments[storyId] ?? const []);
  String? readingBackgroundFor(String storyId) => _readingBackgrounds[storyId];

  Set<String> likedCategories(Iterable<Story> stories) {
    return stories
        .where((story) => isLiked(story.id))
        .map((story) => story.category)
        .toSet();
  }

  Future<void> toggleLike(Story story) async {
    final next = Set<String>.of(_likedStoryIds);
    if (!next.add(story.id)) next.remove(story.id);
    if (!await _preferences.setStringList(_likesKey, next.toList())) {
      throw StateError('Could not save this preview like on this device.');
    }
    _likedStoryIds = next;
  }

  Future<void> setRating(String storyId, double rating) async {
    if (rating < 1 || rating > 5 || rating % 1 != 0) {
      throw ArgumentError.value(
        rating,
        'rating',
        'Must be a whole number 1–5.',
      );
    }
    final next = Map<String, double>.of(_ratings)..[storyId] = rating;
    if (!await _preferences.setString(_ratingsKey, jsonEncode(next))) {
      throw StateError('Could not save this preview rating on this device.');
    }
    _ratings = next;
  }

  Future<void> addComment(String storyId, String text) async {
    final normalized = text.trim();
    final words = countCommentWords(normalized);
    if (words == 0) {
      throw ArgumentError.value(text, 'text', 'A comment cannot be empty.');
    }
    if (words > maxCommentWords) {
      throw ArgumentError.value(
        words,
        'text',
        'Comments are limited to $maxCommentWords words.',
      );
    }
    final next = {
      for (final entry in _comments.entries)
        entry.key: List<StoryComment>.of(entry.value),
    };
    final storyComments = next.putIfAbsent(storyId, () => []);
    storyComments.insert(
      0,
      StoryComment(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: normalized,
        createdAt: DateTime.now(),
      ),
    );
    await _saveComments(next);
  }

  Future<void> updateComment(
    String storyId,
    String commentId,
    String text,
  ) async {
    final normalized = text.trim();
    final words = countCommentWords(normalized);
    if (words == 0) {
      throw ArgumentError.value(text, 'text', 'A comment cannot be empty.');
    }
    if (words > maxCommentWords) {
      throw ArgumentError.value(
        words,
        'text',
        'Comments are limited to $maxCommentWords words.',
      );
    }
    final next = _copyComments();
    final storyComments = next[storyId];
    if (storyComments == null) {
      throw StateError('This preview comment could not be found.');
    }
    final index = storyComments.indexWhere(
      (comment) => comment.id == commentId,
    );
    if (index < 0) throw StateError('This preview comment could not be found.');
    final previous = storyComments[index];
    storyComments[index] = StoryComment(
      id: previous.id,
      text: normalized,
      author: previous.author,
      createdAt: previous.createdAt,
    );
    await _saveComments(next);
  }

  Future<void> deleteComment(String storyId, String commentId) async {
    final next = _copyComments();
    final storyComments = next[storyId];
    if (storyComments == null) {
      throw StateError('This preview comment could not be found.');
    }
    final oldLength = storyComments.length;
    storyComments.removeWhere((comment) => comment.id == commentId);
    if (storyComments.length == oldLength) {
      throw StateError('This preview comment could not be found.');
    }
    await _saveComments(next);
  }

  Future<void> setReadingBackground(String storyId, String? url) async {
    final next = Map<String, String>.of(_readingBackgrounds);
    if (url == null || url.trim().isEmpty) {
      next.remove(storyId);
    } else {
      final parsed = Uri.tryParse(url.trim());
      if (parsed == null ||
          parsed.scheme != 'https' ||
          parsed.host.isEmpty ||
          parsed.userInfo.isNotEmpty) {
        throw ArgumentError.value(url, 'url', 'Use a valid HTTPS image URL.');
      }
      next[storyId] = parsed.toString();
    }
    if (!await _preferences.setString(
      _readingBackgroundsKey,
      jsonEncode(next),
    )) {
      throw StateError(
        'Could not save your reading background on this device.',
      );
    }
    _readingBackgrounds = next;
  }

  Map<String, List<StoryComment>> _copyComments() => {
    for (final entry in _comments.entries)
      entry.key: List<StoryComment>.of(entry.value),
  };

  Future<void> _saveComments(Map<String, List<StoryComment>> next) async {
    final json = next.map(
      (key, value) =>
          MapEntry(key, value.map((comment) => comment.toJson()).toList()),
    );
    if (!await _preferences.setString(_commentsKey, jsonEncode(json))) {
      throw StateError('Could not save this preview comment on this device.');
    }
    _comments = next;
  }

  Map<String, dynamic> _readJsonMap(String key) {
    final value = _preferences.getString(key);
    if (value == null) return {};
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Stored story interactions are invalid.');
    }
    return decoded;
  }
}
