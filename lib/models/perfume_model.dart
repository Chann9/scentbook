class PerfumeModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String brand;
  final double price;
  final double rating;
  final String thumbnail;
  final List<String> images;

  PerfumeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.brand,
    required this.price,
    required this.rating,
    required this.thumbnail,
    required this.images,
  });

  factory PerfumeModel.fromJson(Map<String, dynamic> json) {
    return PerfumeModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Perfume',
      description: json['description'] ?? '',
      category: json['category'] ?? 'fragrances',
      brand: json['brand'] ?? 'Unknown Brand',
      price: (json['price'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      thumbnail: json['thumbnail'] ?? '',
      images: (json['images'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}