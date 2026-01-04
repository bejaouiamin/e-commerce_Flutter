class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final bool isFavorite;
  final List<String> imageUrls; // Multiple images
  final List<String> features; // Product features
  final String dimensions; // Product dimensions
  final String material; // Material information
  final int reviewCount; // Number of reviews

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.rating = 0.0,
    this.isFavorite = false,
    this.imageUrls = const [],
    this.features = const [],
    this.dimensions = '',
    this.material = '',
    this.reviewCount = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    print('=== Parsing Product ===');
    print('Raw JSON: $json');
    print('Product _id: ${json['_id']}');
    print('Product id: ${json['id']}');
    print('Product name: ${json['name']}');

    // Clean the image URL properly
    String imageUrl = (json['imageUrl'] ?? '').toString();
    imageUrl = imageUrl.replaceAll('\n', '').replaceAll(' ', '');

    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: imageUrl,
      category: json['category'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
                .map(
                  (url) =>
                      url.toString().replaceAll('\n', '').replaceAll(' ', ''),
                )
                .toList()
          : [],
      features: json['features'] != null
          ? List<String>.from(json['features'])
          : [],
      dimensions: json['dimensions'] ?? '',
      material: json['material'] ?? '',
      reviewCount: json['reviewCount'] ?? 0,
    );
  }
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    double? rating,
    bool? isFavorite,
    List<String>? imageUrls,
    List<String>? features,
    String? dimensions,
    String? material,
    int? reviewCount,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
      imageUrls: imageUrls ?? this.imageUrls,
      features: features ?? this.features,
      dimensions: dimensions ?? this.dimensions,
      material: material ?? this.material,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  // Add toJson method for API calls
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'imageUrls': imageUrls,
      'features': features,
      'dimensions': dimensions,
      'material': material,
      'reviewCount': reviewCount,
    };
  }
}
