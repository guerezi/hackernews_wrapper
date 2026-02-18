enum StoryType {
  top('topstories'),
  newStories(
    'newstories',
  ), // camelCase in dart, but the API endpoint is 'newstories'
  best('beststories');

  final String endpoint;
  const StoryType(this.endpoint);
}
