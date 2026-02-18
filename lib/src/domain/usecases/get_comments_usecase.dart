import '../entities/story.dart';
import '../repositories/i_hacker_news_repository.dart';

class GetCommentsUseCase {
  final IHackerNewsRepository _repository;

  GetCommentsUseCase(this._repository);

  Future<List<Story>> call(List<int> ids) {
    return _repository.getComments(ids);
  }
}
