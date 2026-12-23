class ProductModel {
  final String id;
  final String name;
  final String brand;
  final String categoryId;
  final String description;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviewsCount;
  final String imageUrl;
  final bool isFlashDeal;
  final bool isBestSeller;
  final bool isNewArrival;

  const ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryId,
    required this.description,
    required this.price,
    this.oldPrice,
    this.rating = 4.5,
    this.reviewsCount = 0,
    required this.imageUrl,
    this.isFlashDeal = false,
    this.isBestSeller = false,
    this.isNewArrival = false,
  });

  int get discountPercent {
    if (oldPrice == null || oldPrice! <= price) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String,
    categoryId: json['categoryId'] as String,
    description: json['description'] as String,
    price: (json['price'] as num).toDouble(),
    oldPrice: json['oldPrice'] != null ? (json['oldPrice'] as num).toDouble() : null,
    rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
    reviewsCount: (json['reviewsCount'] as int?) ?? 0,
    imageUrl: json['imageUrl'] as String,
    isFlashDeal: (json['isFlashDeal'] as bool?) ?? false,
    isBestSeller: (json['isBestSeller'] as bool?) ?? false,
    isNewArrival: (json['isNewArrival'] as bool?) ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'categoryId': categoryId,
    'description': description,
    'price': price,
    'oldPrice': oldPrice,
    'rating': rating,
    'reviewsCount': reviewsCount,
    'imageUrl': imageUrl,
    'isFlashDeal': isFlashDeal,
    'isBestSeller': isBestSeller,
    'isNewArrival': isNewArrival,
  };
}