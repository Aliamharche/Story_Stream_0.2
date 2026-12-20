import '../models/story.dart';

class StoryRecommendationRanker {
  const StoryRecommendationRanker._();

  static List<Story> rank({
    required Iterable<Story> stories,
    required Set<String> likedCategories,
  }) {
    final indexed = stories.toList().asMap().entries.toList();
    indexed.sort((left, right) {
      final leftLiked = likedCategories.contains(left.value.category);
      final rightLiked = likedCategories.contains(right.value.category);
      if (leftLiked != rightLiked) return leftLiked ? -1 : 1;
      return left.key.compareTo(right.key);
    });
    return indexed.map((entry) => entry.value).toList(growable: false);
  }
}
