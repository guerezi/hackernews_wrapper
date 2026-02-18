import 'package:equatable/equatable.dart';

class Story extends Equatable {
  final int id;
  final String title;
  final String? url;
  final String by;
  final int score;
  final DateTime time;
  final int descendants;
  final String? text; // Added for Ask HN / Comment content
  final List<int>? kids; // Added for recursive comments

  const Story({
    required this.id,
    required this.title,
    this.url,
    required this.by,
    required this.score,
    required this.time,
    required this.descendants,
    this.text,
    this.kids,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    url,
    by,
    score,
    time,
    descendants,
    text,
    kids,
  ];
}
