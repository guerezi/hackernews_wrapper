import 'package:dio/dio.dart';

import '../../../domain/entities/story_type.dart';
import '../../exceptions/data_source_exception.dart';
import '../../models/story_model.dart';
import '../hacker_news_api.dart';
import 'story_ids_cache.dart';

class HackerNewsApiImpl implements HackerNewsApi {
  final Dio dio;
  final StoryIdsCache cache;
  static const String _baseUrl = 'https://hacker-news.firebaseio.com/v0';

  HackerNewsApiImpl({required this.dio, required this.cache});

  @override
  Future<List<StoryModel>> getStories(
    StoryType type,
    int page,
    int pageSize,
  ) async {
    try {
      if (cache.get(type) == null) {
        final response = await dio.get('$_baseUrl/${type.endpoint}.json');
        cache.set(type, (response.data as List).cast<int>());
      }

      final allIds = cache.get(type)!;
      final start = (page - 1) * pageSize;
      if (start >= allIds.length) {
        return [];
      }

      final end = start + pageSize;
      final idsToFetch = allIds.sublist(
        start,
        end > allIds.length ? allIds.length : end,
      );

      return _fetchItems(idsToFetch);
    } catch (e) {
      throw DataSourceException(
        'Failed to load ${type.name} stories',
        cause: e,
      );
    }
  }

  @override
  Future<List<StoryModel>> getComments(List<int> ids) async {
    return _fetchItems(ids);
  }

  Future<List<StoryModel>> _fetchItems(List<int> ids) async {
    final futures = ids.map((id) async {
      try {
        final response = await dio.get('$_baseUrl/item/$id.json');
        if (response.data != null) {
          return StoryModel.fromJson(response.data);
        }
        return null;
      } catch (e) {
        return null; // Fail gracefully for individual items
      }
    });

    final results = await Future.wait(futures);
    return results.whereType<StoryModel>().toList();
  }
}
