import 'package:flutter/foundation.dart';

import '../../../domain/entities/story.dart';
import '../../../domain/entities/story_type.dart';
import '../../../domain/usecases/get_stories_usecase.dart';

class HomeController {
  final GetStoriesUseCase _getStoriesUseCase;

  HomeController(this._getStoriesUseCase);

  // State Notifiers
  final ValueNotifier<StoryType> currentType = ValueNotifier(StoryType.top);
  final ValueNotifier<Story?> selectedStory = ValueNotifier(null);
  final ValueNotifier<List<Story>> stories = ValueNotifier([]);
  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<String?> error = ValueNotifier(null);

  // Pagination state
  int _currentPage = 1;
  static const int _pageSize = 20;
  bool _hasMore = true;

  Future<void> loadStories(StoryType type, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      stories.value = [];
      error.value = null;
    }

    if (currentType.value != type) {
      currentType.value = type;
      _currentPage = 1;
      _hasMore = true;
      stories.value = [];
    }

    if (!_hasMore || (isLoading.value && !refresh)) return;

    isLoading.value = true;
    error.value = null;

    try {
      final newStories = await _getStoriesUseCase.call(
        type,
        _currentPage,
        _pageSize,
      );

      if (newStories.isEmpty) {
        _hasMore = false;
      } else {
        stories.value = [...stories.value, ...newStories];
        _currentPage++;
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeType(StoryType newType) async {
    if (currentType.value == newType) return;
    await loadStories(newType, refresh: true);
  }

  Future<void> loadMore() => loadStories(currentType.value);

  Future<void> refresh() => loadStories(currentType.value, refresh: true);

  void selectStory(Story story) {
    selectedStory.value = story;
  }

  void dispose() {
    currentType.dispose();
    selectedStory.dispose();
    stories.dispose();
    isLoading.dispose();
    error.dispose();
  }
}
