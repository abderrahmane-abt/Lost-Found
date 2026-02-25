class StoryModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final bool isAdd; // For the "My Story" button

  StoryModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isAdd = false,
  });
}
