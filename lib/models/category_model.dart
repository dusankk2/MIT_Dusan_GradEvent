import 'package:flutter/material.dart';
import 'package:prvaapk/consts/app_colors.dart';

/// Model kategorije dogadjaja (kompatibilan sa MongoDB Category kolekcijom).
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorHex,
    this.description = '',
  });

  final String id;
  final String name;
  final String iconName;
  final String colorHex;
  final String description;

  Color get color => AppColors.fromHex(colorHex);

  IconData get icon {
    switch (iconName) {
      case 'music_note':
        return Icons.music_note_rounded;
      case 'sports_soccer':
        return Icons.sports_soccer_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'palette':
        return Icons.palette_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'computer':
        return Icons.computer_rounded;
      case 'theater_comedy':
        return Icons.theater_comedy_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      iconName: (json['iconName'] ?? 'event').toString(),
      colorHex: (json['colorHex'] ?? '#3B82F6').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
      'colorHex': colorHex,
      'description': description,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? iconName,
    String? colorHex,
    String? description,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      description: description ?? this.description,
    );
  }
}
