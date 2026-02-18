import '../../../domain/entities/story_type.dart';

abstract class StoryIdsCache {
  List<int>? get(StoryType type);
  void set(StoryType type, List<int> ids);
  void clear(StoryType type);
  void clearAll();
}

class InMemoryStoryIdsCache implements StoryIdsCache {
  final Map<StoryType, List<int>> _cache = <StoryType, List<int>>{};

  @override
  List<int>? get(StoryType type) => _cache[type];

  @override
  void set(StoryType type, List<int> ids) {
    _cache[type] = List<int>.unmodifiable(ids);
  }

  @override
  void clear(StoryType type) {
    _cache.remove(type);
  }

  @override
  void clearAll() {
    _cache.clear();
  }
}
