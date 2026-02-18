import 'package:flutter_test/flutter_test.dart';
import 'package:hackernews_wrapper/src/domain/entities/story_type.dart';

void main() {
  test('story type endpoint mapping remains stable', () {
    expect(StoryType.top.endpoint, 'topstories');
    expect(StoryType.newStories.endpoint, 'newstories');
    expect(StoryType.best.endpoint, 'beststories');
  });
}
