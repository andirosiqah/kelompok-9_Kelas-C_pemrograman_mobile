import 'package:flutter/material.dart';

import 'cat_palette.dart';
import 'skeleton_box.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 22),
            child: SkeletonBox(height: 170, radius: 28),
          ),
          SizedBox(height: 16),
          Center(
            child: Text(
              '🐾 Memanggil para meong...',
              style: TextStyle(color: CatPalette.textMuted),
            ),
          ),
          SizedBox(height: 16),
          SkeletonBox(height: 20, width: 120, radius: 8),
          SizedBox(height: 12),
          SkeletonBox(height: 100, radius: 24),
          SizedBox(height: 14),
          SkeletonBox(height: 100, radius: 24),
          SizedBox(height: 14),
          SkeletonBox(height: 100, radius: 24),
        ],
      ),
    );
  }
}