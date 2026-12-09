class CatBreed {
  final String breed;
  final String country;
  final String origin;
  final String coat;
  final String pattern;

  const CatBreed({
    required this.breed,
    required this.country,
    required this.origin,
    required this.coat,
    required this.pattern,
  });

  factory CatBreed.fromJson(Map<String, dynamic> json) {
    String read(String key) {
      final value = json[key];
      return (value is String && value.isNotEmpty) ? value : '-';
    }

    return CatBreed(
      breed: read('breed'),
      country: read('country'),
      origin: read('origin'),
      coat: read('coat'),
      pattern: read('pattern'),
    );
  }
}