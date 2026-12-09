import 'package:flutter/material.dart';

import 'cat_palette.dart';

class LoadMoreButton extends StatelessWidget {
  final bool isLoading;
  final bool hasMore;
  final int total;
  final VoidCallback onPressed;

  const LoadMoreButton({
    super.key,
    required this.isLoading,
    required this.hasMore,
    required this.total,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            '🐾 Semua $total ras sudah tampil',
            style: const TextStyle(color: CatPalette.textMuted),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: CatPalette.amber,
            side: const BorderSide(color: CatPalette.amber),
            shape: const StadiumBorder(),
          ),
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.pets),
          label: Text(
            isLoading ? 'Memanggil meong...' : 'Muat Lebih Banyak Ras',
          ),
        ),
      ),
    );
  }
}