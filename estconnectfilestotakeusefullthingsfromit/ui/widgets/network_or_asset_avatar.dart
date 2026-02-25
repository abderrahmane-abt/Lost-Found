import 'package:flutter/material.dart';

/// A robust avatar widget that displays a network image with a local asset fallback.
/// It handles loading and error states gracefully.
class NetworkOrAssetAvatar extends StatelessWidget {
  final String? imageUrl;
  final String fallbackAsset;
  final double radius;

  const NetworkOrAssetAvatar({
    super.key,
    required this.imageUrl,
    this.fallbackAsset = 'assets/images/profile.png', // Default fallback
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if the URL is a valid network URL
    final bool isNetworkUrl = imageUrl != null && (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://'));

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey.shade200, // A background color while loading or on error
      child: ClipOval(
        child: isNetworkUrl
            ? Image.network(
                imageUrl!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                // Show a loading indicator while the image is fetching
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                // Show the fallback asset if the network image fails to load
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(fallbackAsset, width: radius * 2, height: radius * 2, fit: BoxFit.cover);
                },
              )
            : Image.asset( // If not a network URL, just show the fallback asset
                fallbackAsset,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}