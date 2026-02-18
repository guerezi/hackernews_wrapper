import '../../domain/entities/story_type.dart';
import '../models/story_model.dart';

abstract class HackerNewsApi {
  Future<List<StoryModel>> getStories(StoryType type, int page, int pageSize);
  Future<List<StoryModel>> getComments(List<int> ids);
}
