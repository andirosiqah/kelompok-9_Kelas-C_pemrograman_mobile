import 'cat_breed.dart';

class BreedPage {
  final List<CatBreed> breeds;
  final int currentPage;
  final int lastPage;
  final int total;

  const BreedPage({
    required this.breeds,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory BreedPage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>;
    return BreedPage(
      breeds: List.unmodifiable(
        data.map((item) => CatBreed.fromJson(item as Map<String, dynamic>)),
      ),
      currentPage: (json['current_page'] as num).toInt(),
      lastPage: (json['last_page'] as num).toInt(),
      total: (json['total'] as num).toInt(),
    );
  }
}