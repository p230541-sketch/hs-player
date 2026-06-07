import 'dart:io';
import 'package:flutter/material.dart';
import 'cover_art.dart';

/// Shows a track's real album art ([thumbnailUrl]) when available, falling back
/// to the generated [CoverArt] gradient while loading, on error, or when there
/// is no usable image URL. Use this anywhere a track's artwork is displayed so
/// behaviour stays consistent across the app.
class TrackArtwork extends StatelessWidget {
  final String? thumbnailUrl;
  final List<Color> colors;
  final double size;
  final double radius;
  final IconData? icon;
  final int seed;

  const TrackArtwork({
    super.key,
    required this.thumbnailUrl,
    required this.colors,
    this.size = 160,
    this.radius = 12,
    this.icon,
    this.seed = 0,
  });

  @override
  Widget build(BuildContext context) {
    final url = thumbnailUrl;
    final fallback = CoverArt(
      colors: colors,
      size: size,
      radius: radius,
      icon: icon,
      seed: seed,
    );

    if (url == null || url.isEmpty) return fallback;

    final Widget image;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      image = Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      );
    } else {
      // Locally cached album art (offline downloads).
      image = Image.file(
        File(url),
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: image,
    );
  }
}
