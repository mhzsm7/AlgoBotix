/// Product model representing an inventory item
class Product {
  final String productId; // 5 alphanumeric characters, unique
  final String name;
  final String description;
  int currentStock;
  final String? imagePath;
  final DateTime createdAt;
  DateTime updatedAt;
  final String addedBy;

  Product({
    required this.productId,
    required this.name,
    required this.description,
    required this.currentStock,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    required this.addedBy,
  });

  /// Convert Product to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'description': description,
      'currentStock': currentStock,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'addedBy': addedBy,
    };
  }

  /// Create Product from database Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      productId: map['productId'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      currentStock: map['currentStock'] as int,
      imagePath: map['imagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      addedBy: map['addedBy'] as String,
    );
  }

  /// Create a copy of product with updated fields
  Product copyWith({
    String? productId,
    String? name,
    String? description,
    int? currentStock,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? addedBy,
  }) {
    return Product(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      currentStock: currentStock ?? this.currentStock,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      addedBy: addedBy ?? this.addedBy,
    );
  }
}
