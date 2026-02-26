import '../../domain/entities/category_entity.dart';

/// Category Model - Data Layer implementation of Category with JSON mapping.
class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.isSynced,
    super.isDeleted,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
      isSynced: json['is_synced'] == 1,
      isDeleted: json['is_deleted'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'is_synced': isSynced ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      isSynced: entity.isSynced,
      isDeleted: entity.isDeleted,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      id: id,
      name: name,
      isSynced: isSynced,
      isDeleted: isDeleted,
    );
  }
}
