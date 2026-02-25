String formatDate(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);
  if (difference.inSeconds < 60) {
    return 'à l\'instant';
  } else if (difference.inMinutes < 60) {
    return 'il y a ${difference.inMinutes} min';
  } else if (difference.inHours < 24) {
    return 'il y a ${difference.inHours} h';
  } else if (difference.inDays == 1) {
    return 'Hier';
  } else if (difference.inDays < 7) {
    return 'il y a ${difference.inDays} j';
  } else if (difference.inDays < 30) {
    return 'il y a ${(difference.inDays / 7).floor()} sem';
  } else {
    return 'le ${date.day}/${date.month}/${date.year}';
  }
}