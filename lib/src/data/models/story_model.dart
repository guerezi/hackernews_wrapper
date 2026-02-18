import '../../domain/entities/story.dart';

class StoryModel extends Story {
  const StoryModel({
    required super.id,
    required super.title,
    required super.by,
    required super.time,
    super.url,
    super.score = 0,
    super.descendants = 0,
    super.text,
    super.kids,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] as int,
      title:
          json['title'] as String? ??
          (json['type'] == 'comment' ? 'Comment' : 'No Title'),
      by: json['by'] as String? ?? 'Unknown',
      // Hacker News API returns time in seconds
      time: DateTime.fromMillisecondsSinceEpoch((json['time'] as int) * 1000),
      url: json['url'] as String?,
      text: json['text'] as String?,
      score: json['score'] as int? ?? 0,
      descendants: json['descendants'] as int? ?? 0,
      kids: (json['kids'] as List<dynamic>?)?.map((e) => e as int).toList(),
    );
  }
}
