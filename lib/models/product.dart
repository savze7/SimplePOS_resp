class Product {
  final String id;
  final String released;
  final String name;
  final double rating;
  final int ratings_count;
  final int reviews_count;
  final String updated_at;
  final String background_images;
  
  Product({
    required this.id,
    required this.released,
    required this.name,
    required this.rating,
    required this.ratings_count,
    required this.reviews_count,
    required this.updated_at,
    required this.background_images,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      released: json['released'] ?? '',
      name: json['name'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      ratings_count: json['ratings_count'] ?? 0,
      reviews_count: json['reviews_count'] ?? 0,
      updated_at: json['updated_at'] ?? '',
      background_images: json['background_images']
    );
  }
}
