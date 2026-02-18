import 'package:flutter/material.dart';

import '../../../di/dependency_injector.dart';
import '../../../domain/entities/story.dart';
import '../../../domain/entities/story_type.dart';
import '../../widgets/story_tile.dart';
import '../story_detail/story_detail_controller.dart';
import '../story_detail/story_detail_view.dart';
import 'home_controller.dart';

class HomeView extends StatefulWidget {
  final HomeController controller;

  const HomeView({super.key, required this.controller});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.loadStories(
      widget.controller.currentType.value,
      refresh: true,
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      widget.controller.loadMore();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll - 200);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('Hacker News'),
            actions: [
              ValueListenableBuilder<StoryType>(
                valueListenable: widget.controller.currentType,
                builder: (context, type, _) {
                  return SegmentedButton<StoryType>(
                    segments: const [
                      ButtonSegment(value: StoryType.top, label: Text('Top')),
                      ButtonSegment(
                        value: StoryType.newStories,
                        label: Text('New'),
                      ),
                    ],
                    selected: {type},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) {
                      widget.controller.changeType(selection.first);
                    },
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: widget.controller.refresh,
                tooltip: 'Refresh',
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    SizedBox(width: 420, child: _buildStoryList(isWide: true)),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildDetailPanel()),
                  ],
                )
              : _buildStoryList(isWide: false),
        );
      },
    );
  }

  Widget _buildDetailPanel() {
    return ValueListenableBuilder<Story?>(
      valueListenable: widget.controller.selectedStory,
      builder: (context, selected, _) {
        if (selected == null) {
          return const Center(
            child: Text(
              'Select a story to read',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return StoryDetailView(
          key: ValueKey(selected.id),
          story: selected,
          controller: getIt<StoryDetailController>(),
        );
      },
    );
  }

  Widget _buildStoryList({required bool isWide}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ValueListenableBuilder<String?>(
          valueListenable: widget.controller.error,
          builder: (context, error, _) {
            if (error != null && widget.controller.stories.value.isEmpty) {
              return Center(child: Text('Error: $error'));
            }

            return ValueListenableBuilder<List<Story>>(
              valueListenable: widget.controller.stories,
              builder: (context, stories, _) {
                if (stories.isEmpty) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: widget.controller.isLoading,
                    builder: (context, isLoading, _) {
                      return isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : const Center(child: Text('No stories found'));
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: widget.controller.refresh,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    itemCount: stories.length + 1,
                    itemBuilder: (context, index) {
                      if (index < stories.length) {
                        final story = stories[index];
                        return StoryTile(
                          story: story,
                          onTap: () {
                            widget.controller.selectStory(story);
                            if (!isWide) {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                useSafeArea: true,
                                showDragHandle: true,
                                builder: (_) => StoryDetailView(
                                  story: story,
                                  controller: getIt<StoryDetailController>(),
                                ),
                              );
                            }
                          },
                        );
                      }

                      return ValueListenableBuilder<bool>(
                        valueListenable: widget.controller.isLoading,
                        builder: (context, isLoading, _) {
                          if (!isLoading) return const SizedBox.shrink();
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
