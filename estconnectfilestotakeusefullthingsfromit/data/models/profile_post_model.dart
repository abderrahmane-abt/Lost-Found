class ProfilePostModel {
  final String id;
  final String image;
  final int likes;
  final String caption;
  final DateTime date;
  final int comments;

  ProfilePostModel({
    required this.id,
    required this.image,
    required this.likes,
    required this.caption,
    required this.date,
    required this.comments,
  });
}
