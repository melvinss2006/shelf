class ShelfSection {
  final String id;
  final String name;
  final String description;
  final String createdAt;
  final String updatedAt;

  const ShelfSection({
    required this.id,
    required this.name,
    this.description = "",
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShelfSection.fromMap(
    Map<String, dynamic> map,
  ) {
    return ShelfSection(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      description: map["description"] ?? "",
      createdAt: map["createdAt"] ?? "",
      updatedAt: map["updatedAt"] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }

  ShelfSection copyWith({
    String? id,
    String? name,
    String? description,
    String? createdAt,
    String? updatedAt,
  }) {
    return ShelfSection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}