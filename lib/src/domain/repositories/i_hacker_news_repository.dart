import '../entities/story.dart';
import '../entities/story_type.dart';

abstract class IHackerNewsRepository {
  Future<List<Story>> getStories(StoryType type, int page, int pageSize);
  Future<List<Story>> getComments(List<int> ids);
}
