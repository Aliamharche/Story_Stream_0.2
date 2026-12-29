import '../models/story.dart';

abstract interface class StoryRepository {
  List<Story> get stories;

  Future<void> addStory(Story story);

  List<Story> search({String query = '', String category = 'All'});

  Story? get featuredStory;
}
