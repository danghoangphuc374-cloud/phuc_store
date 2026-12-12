
class Product {
  final int id;
  final String title;
  final double? price;
  final String? description;
  final String? category;
  final String? image;
  final double? ratingRate;
  final int? ratingCount;

  const Product({
    required this.id,
    required this.title,
    this.price,
    this.description,
    this.category,
    this.image,
    this.ratingRate,
    this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      price: (json['price'] as num?)?.toDouble(),
      description: json['description'] as String?,
      category: json['category'] as String?,
      image: json['image'] as String?,
      ratingRate: (json['rating_rate'] as num?)?.toDouble(),
      ratingCount: (json['rating_count'] as num?)?.toInt(),
    );
  }
}
