import 'package:flutter_test/flutter_test.dart';
import 'package:story_stream/data/demo_story_repository.dart';
import 'package:story_stream/data/story_recommendation_ranker.dart';

void main() {
  test(
    'ranks liked genres first and preserves order for equally ranked items',
    () {
      final stories = DemoStoryRepository().search();
      final ranked = StoryRecommendationRanker.rank(
        stories: stories,
        likedCategories: {'Fantasy'},
      );

      expect(
        ranked
            .where((story) => story.category == 'Fantasy')
            .map((s) => s.title),
        ['A Little Wild', 'The Paper Sky'],
      );
      expect(ranked.first.category, 'Fantasy');
      expect(ranked.last.category, isNot('Fantasy'));
    },
  );

  test('keeps catalog order when there are no liked genres', () {
    final stories = DemoStoryRepository().search();
    expect(
      StoryRecommendationRanker.rank(stories: stories, likedCategories: {}),
      stories,
    );
  });
}
