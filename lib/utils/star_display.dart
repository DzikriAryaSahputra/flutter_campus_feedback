// lib/utils/star_display.dart
import 'package:flutter/material.dart';

class StarDisplay extends StatelessWidget {
  final double rating;
  final int maxRating;
  final Color color;
  final double size;

  const StarDisplay({
    Key? key,
    this.rating = 0,
    this.maxRating = 5,
    this.color = Colors.amber,
    this.size = 20.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: color,
          size: size,
        );
      }),
    );
  }
}