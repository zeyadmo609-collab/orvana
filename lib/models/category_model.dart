class CategoryModel {
  final String id;
  final String name;
  final int productsCount;
  final List<String> subCategories;
  final int iconCodePoint;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.productsCount,
    required this.subCategories,
    required this.iconCodePoint,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'] as String,
    name: json['name'] as String,
    productsCount: json['productsCount'] as int,
    subCategories: List<String>.from(json['subCategories'] as List),
    iconCodePoint: json['iconCodePoint'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'productsCount': productsCount,
    'subCategories': subCategories,
    'iconCodePoint': iconCodePoint,
  };
}