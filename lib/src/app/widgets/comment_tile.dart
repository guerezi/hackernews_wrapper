import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';

import '../../domain/entities/story.dart';

class CommentTile extends StatelessWidget {
  final Story comment;
  final int depth;

  static final HtmlUnescape _unescape = HtmlUnescape();

  const CommentTile({super.key, required this.comment, this.depth = 0});

  @override
  Widget build(BuildContext context) {
    final text = _formatCommentText(comment.text ?? '');
    if (text.isEmpty) return const SizedBox.shrink();

    final indent = (depth * 12.0).clamp(0, 60).toDouble();
    final surface = Theme.of(context).colorScheme.surface;
    final border = Colors.grey.withValues(alpha: 0.15);
    final accent = Theme.of(
      context,
    ).colorScheme.primary.withValues(alpha: 0.25);

    final author = comment.by.trim().isEmpty ? 'deleted' : comment.by;
    final authorColor = author == 'deleted'
        ? Colors.grey[600]
        : Colors.blueGrey;

    return Padding(
      padding: EdgeInsets.fromLTRB(12 + indent, 10, 12, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 36,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          author,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: authorColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(comment.time),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(text, style: const TextStyle(height: 1.35)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCommentText(String html) {
    var s = html;

    // Preserve simple spacing before stripping tags
    s = s
        .replaceAll('<p>', '\n\n')
        .replaceAll('</p>', '')
        .replaceAll('<br>', '\n')
        .replaceAll('<br/>', '\n')
        .replaceAll('<br />', '\n');

    // Strip remaining HTML
    s = s.replaceAll(RegExp(r'<[^>]*>'), '');

    // Decode entities like &#x27; &quot; &amp;
    s = _unescape.convert(s);

    // Clean up
    s = s.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }

  String _formatTime(DateTime time) {
    final duration = DateTime.now().difference(time);
    if (duration.inHours < 24) {
      return '${duration.inHours}h ago';
    } else {
      return '${duration.inDays}d ago';
    }
  }
}
