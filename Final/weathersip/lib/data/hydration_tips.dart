// lib/data/hydration_tips.dart

/// Kumpulan tips edukasi hidrasi yang ditampilkan di Home.
const List<String> hydrationTips = [
  'Minum segelas air setelah bangun tidur untuk mengganti cairan yang '
      'hilang selama tidur.',
  'Warna urine kuning pucat umumnya tanda cairan tubuh cukup. Jika makin '
      'pekat, tambah minum.',
  'Bawa botol minum ke mana pun agar mudah minum sedikit demi sedikit '
      'sepanjang hari.',
  'Saat cuaca panas atau berolahraga, minum secara rutin lebih baik '
      'daripada menunggu sangat haus.',
  'Buah dan sayur berair seperti semangka, mentimun, dan jeruk ikut '
      'menambah asupan cairan.',
  'Kaitkan minum dengan kebiasaan harian, misalnya setelah makan atau '
      'setelah sikat gigi, supaya tidak lupa.',
  'Saat berolahraga, minum sebelum, selama, dan sesudahnya untuk menjaga '
      'cairan tubuh.',
  'Air putih tetap pilihan utama. Batasi minuman manis agar asupan gula '
      'tidak berlebihan.',
  'Mulut kering, mudah lelah, dan sulit fokus bisa menjadi tanda tubuh '
      'kurang cairan.',
  'Sebar minum sepanjang hari. Jangan menumpuk banyak air sekaligus dalam '
      'satu waktu.',
];

/// Indeks tip untuk hari ini, berganti setiap hari.
int tipIndexForToday([DateTime? now]) {
  final d = now ?? DateTime.now();
  final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays;
  return dayOfYear % hydrationTips.length;
}