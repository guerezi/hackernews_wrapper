import '../../domain/entities/story.dart';
import '../../domain/entities/story_type.dart';
import '../../domain/repositories/i_hacker_news_repository.dart';
import '../datasources/hacker_news_api.dart';
import '../exceptions/data_source_exception.dart';

class HackerNewsRepositoryImpl implements IHackerNewsRepository {
  final HackerNewsApi api;

  HackerNewsRepositoryImpl({required this.api});

  @override
  Future<List<Story>> getStories(StoryType type, int page, int pageSize) async {
    try {
      return api.getStories(type, page, pageSize);
    } on DataSourceException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<List<Story>> getComments(List<int> ids) async {
    try {
      return api.getComments(ids);
    } on DataSourceException catch (e) {
      throw Exception(e.message);
    }
  }
}
