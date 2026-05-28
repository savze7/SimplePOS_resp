class Product {
  final String id;
  final String released;
  final String name;
  final double rating;
  final int ratings_count;
  final int reviews_count;
  final String updated_at;
  final List<String> background_images;
  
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

  int get price {
    final parsed = int.tryParse(id) ?? id.hashCode;
    return 100000 + (parsed.abs() % 10) * 50000;
  }

  String get formattedPrice {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]}.")}';
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      released: json['released'] ?? '',
      name: json['name'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      ratings_count: json['ratings_count'] ?? 0,
      reviews_count: json['reviews_count'] ?? 0,
      updated_at: json['updated_at'] ?? '',
      background_images: json['background_images'] != null
          ? List<String>.from(json['background_images'])
          : [],
    );
  }
}
