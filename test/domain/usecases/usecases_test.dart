import 'package:flutter_test/flutter_test.dart';
import 'package:hackernews_wrapper/src/domain/entities/story.dart';
import 'package:hackernews_wrapper/src/domain/entities/story_type.dart';
import 'package:hackernews_wrapper/src/domain/repositories/i_hacker_news_repository.dart';
import 'package:hackernews_wrapper/src/domain/usecases/get_comments_usecase.dart';
import 'package:hackernews_wrapper/src/domain/usecases/get_stories_usecase.dart';

void main() {
  group('UseCases', () {
    late _FakeHackerNewsRepository repository;
    late GetStoriesUseCase getStoriesUseCase;
    late GetCommentsUseCase getCommentsUseCase;

    setUp(() {
      repository = _FakeHackerNewsRepository();
      getStoriesUseCase = GetStoriesUseCase(repository);
      getCommentsUseCase = GetCommentsUseCase(repository);
    });

    test('GetStoriesUseCase forwards parameters and returns stories', () async {
      final result = await getStoriesUseCase(StoryType.top, 2, 20);

      expect(result, repository.storiesResult);
      expect(repository.lastStoryType, StoryType.top);
      expect(repository.lastPage, 2);
      expect(repository.lastPageSize, 20);
    });

    test('GetCommentsUseCase forwards ids and returns comments', () async {
      final ids = <int>[10, 20, 30];

      final result = await getCommentsUseCase(ids);

      expect(result, repository.commentsResult);
      expect(repository.lastCommentIds, ids);
    });
  });
}

class _FakeHackerNewsRepository implements IHackerNewsRepository {
  StoryType? lastStoryType;
  int? lastPage;
  int? lastPageSize;
  List<int>? lastCommentIds;

  final storiesResult = <Story>[
    Story(
      id: 1,
      title: 'Story',
      by: 'author',
      score: 10,
      time: DateTime(2026, 1, 1),
      descendants: 3,
    ),
  ];

  final commentsResult = <Story>[
    Story(
      id: 2,
      title: 'Comment',
      by: 'user',
      score: 0,
      time: DateTime(2026, 1, 1),
      descendants: 0,
      text: 'Nice!',
    ),
  ];

  @override
  Future<List<Story>> getComments(List<int> ids) async {
    lastCommentIds = ids;
    return commentsResult;
  }

  @override
  Future<List<Story>> getStories(StoryType type, int page, int pageSize) async {
    lastStoryType = type;
    lastPage = page;
    lastPageSize = pageSize;
    return storiesResult;
  }
}
