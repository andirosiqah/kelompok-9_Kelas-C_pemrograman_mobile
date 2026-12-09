import 'package:flutter/material.dart';

import '../../models/cat_breed.dart';
import 'cat_palette.dart';

class BreedCard extends StatelessWidget {
  final CatBreed breed;
  final int index;

  const BreedCard({super.key, required this.breed, this.index = 0});

  static const List<String> _faces = ['🐱', '😺', '😸', '😻', '😼', '🐈'];

  @override
  Widget build(BuildContext context) {
    final face = _faces[index % _faces.length];
    final color =
        CatPalette.avatarColors[index % CatPalette.avatarColors.length];

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index % 5) * 120),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CatPalette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0x33FFFFFF)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: Text(face, style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          breed.breed,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '#${index + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: CatPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Tag(icon: Icons.public, text: breed.country),
                      _Tag(icon: Icons.place_outlined, text: breed.origin),
                      _Tag(icon: Icons.brush_outlined, text: breed.coat),
                      _Tag(icon: Icons.pets, text: breed.pattern),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text == '-') return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: CatPalette.amber),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: CatPalette.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}