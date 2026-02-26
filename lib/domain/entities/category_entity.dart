import 'package:equatable/equatable.dart';

/// Category Entity - Represents a transaction category in the domain layer.
/// This file is part of the Domain Layer.
class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final bool isSynced;
  final bool isDeleted;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.isSynced = false,
    this.isDeleted = false,
  });

  @override
  List<Object?> get props => [id, name, isSynced, isDeleted];
}
