class Product {
  final String id;
  final String barcode;
  final String name;
  final String sectionId;
  final String description;
  final List<String> images;
  final String? coverImage;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.barcode,
    this.name = '',
    this.sectionId = '',
    this.description = '',
    this.images = const [],
    this.coverImage,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barcode': barcode,
      'name': name,
      'sectionId': sectionId,
      'description': description,
      'images': images.join('|'),
      'coverImage': coverImage ?? (images.isNotEmpty ? images.first : null),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    final imageList = map['images'] == null || map['images'] == ''
        ? <String>[]
        : map['images'].toString().split('|');

    return Product(
      id: map['id'] ?? '',
      barcode: map['barcode'] ?? '',
      name: map['name'] ?? '',
      sectionId: map['sectionId'] ?? '',
      description: map['description'] ?? '',
      images: imageList,
      coverImage: map['coverImage'] ??
          (imageList.isNotEmpty ? imageList.first : null),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(
              map['updatedAt'] ?? map['createdAt'] ?? '') ??
          DateTime.now(),
    );
  }

  Product copyWith({
    String? id,
    String? barcode,
    String? name,
    String? sectionId,
    String? description,
    List<String>? images,
    String? coverImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final newImages = images ?? this.images;

    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      sectionId: sectionId ?? this.sectionId,
      description: description ?? this.description,
      images: newImages,
      coverImage: coverImage ??
          (newImages.isNotEmpty ? newImages.first : this.coverImage),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}