import 'package:flutter/foundation.dart';

import '../../../domain/entities/story.dart';
import '../../../domain/usecases/get_comments_usecase.dart';

class StoryDetailController {
  final GetCommentsUseCase _getCommentsUseCase;

  StoryDetailController(this._getCommentsUseCase);

  final ValueNotifier<List<Story>> comments = ValueNotifier([]);
  final ValueNotifier<bool> isLoadingComments = ValueNotifier(false);
  final ValueNotifier<String?> error = ValueNotifier(null);

  Future<void> loadComments(Story story) async {
    comments.value = [];
    error.value = null;

    if (story.kids == null || story.kids!.isEmpty) {
      return;
    }

    isLoadingComments.value = true;
    try {
      final fetchedComments = await _getCommentsUseCase.call(story.kids!);
      comments.value = fetchedComments;
    } catch (e) {
      error.value = e.toString();
      debugPrint('Error loading comments for story ${story.id}: $e');
    } finally {
      isLoadingComments.value = false;
    }
  }

  void dispose() {
    comments.dispose();
    isLoadingComments.dispose();
    error.dispose();
  }
}
