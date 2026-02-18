import '../entities/story.dart';
import '../entities/story_type.dart';
import '../repositories/i_hacker_news_repository.dart';

class GetStoriesUseCase {
  final IHackerNewsRepository _repository;

  GetStoriesUseCase(this._repository);

  Future<List<Story>> call(StoryType type, int page, int pageSize) {
    return _repository.getStories(type, page, pageSize);
  }
}
