import 'package:flutter/material.dart';
import 'package:hackernews_wrapper/src/app/widgets/hackernews_webview.dart';

import '../../../domain/entities/story.dart';
import '../../widgets/comment_tile.dart';
import 'story_detail_controller.dart';

class StoryDetailView extends StatefulWidget {
  final Story story;
  final StoryDetailController controller;

  const StoryDetailView({
    super.key,
    required this.story,
    required this.controller,
  });

  @override
  State<StoryDetailView> createState() => _StoryDetailViewState();
}

class _StoryDetailViewState extends State<StoryDetailView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Load comments when entering detail view
    widget.controller.loadComments(widget.story);
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void didUpdateWidget(covariant StoryDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.story != widget.story) {
      widget.controller.loadComments(widget.story);
    }
  }

  @override
  void dispose() {
    widget.controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.story.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        toolbarHeight: 40,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.web, size: 16),
              height: 40,
              child: Text('Article', style: TextStyle(fontSize: 10)),
            ),
            Tab(
              icon: Icon(Icons.comment, size: 16),
              height: 40,
              child: Text('Comments', style: TextStyle(fontSize: 10)),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics:
            const NeverScrollableScrollPhysics(), // Prevent horizontal swipe overlap with webview
        children: [_buildArticleView(), _buildCommentsView()],
      ),
    );
  }

  Widget _buildArticleView() {
    if (widget.story.url == null || widget.story.url!.isEmpty) {
      if (widget.story.text != null && widget.story.text!.isNotEmpty) {
        // Native text content (Ask HN)
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(widget.story.text!), // basic text
        );
      }
      return const Center(child: Text('No external link.'));
    }
    return HackerNewsWebView(url: widget.story.url!);
  }

  Widget _buildCommentsView() {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.controller.isLoadingComments,
      builder: (context, isLoading, _) {
        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ValueListenableBuilder<String?>(
          valueListenable: widget.controller.error,
          builder: (context, error, _) {
            if (error != null) {
              return Center(child: Text('Error: $error'));
            }

            return ValueListenableBuilder<List<Story>>(
              valueListenable: widget.controller.comments,
              builder: (context, comments, _) {
                if (comments.isEmpty) {
                  return const Center(child: Text('No comments yet.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 24),
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    return CommentTile(comment: comments[index]);
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
