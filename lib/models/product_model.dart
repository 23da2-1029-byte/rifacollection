class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String imageUrl;
  final List<String> sizes;
  final double rating;
  final int reviewCount;
  final bool isNew;
  final bool isSale;
  final double? salePrice;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.sizes,
    required this.rating,
    required this.reviewCount,
    required this.isNew,
    required this.isSale,
    this.salePrice,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      sizes: map['sizes'] != null
          ? List<String>.from(map['sizes'] as List)
          : [],
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (map['reviewCount'] as int?) ?? 0,
      isNew: (map['isNew'] as bool?) ?? false,
      isSale: (map['isSale'] as bool?) ?? false,
      salePrice: map['salePrice'] != null
          ? (map['salePrice'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'sizes': sizes,
      'rating': rating,
      'reviewCount': reviewCount,
      'isNew': isNew,
      'isSale': isSale,
      'salePrice': salePrice,
    };
  }
}
