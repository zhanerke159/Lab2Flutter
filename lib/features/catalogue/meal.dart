import 'package:flutter/foundation.dart';

import '../../core/api/json_reader.dart';
import 'ingredient.dart';

/// Блюдо из TheMealDB.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    this.category,
    this.area,
    this.instructions,
    this.thumbnail,
    this.youtubeUrl,
    this.sourceUrl,
    this.tags,
    this.ingredients = const [],
  });

  /// Читает ответ TheMealDB: ингредиенты лежат плоско
  /// (strIngredient1..20 / strMeasure1..20), мы собираем их в список.
  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = optionalString(json, 'strIngredient$i', 'Meal');
      if (name == null) continue;
      ingredients.add(
        Ingredient.fromJson({
          'name': name,
          'measure': optionalString(json, 'strMeasure$i', 'Meal'),
        }),
      );
    }
    return Meal(
      id: requiredString(json, 'idMeal', 'Meal'),
      name: requiredString(json, 'strMeal', 'Meal'),
      category: optionalString(json, 'strCategory', 'Meal'),
      area: optionalString(json, 'strArea', 'Meal'),
      instructions: optionalString(json, 'strInstructions', 'Meal'),
      thumbnail: optionalString(json, 'strMealThumb', 'Meal'),
      youtubeUrl: optionalString(json, 'strYoutube', 'Meal'),
      sourceUrl: optionalString(json, 'strSource', 'Meal'),
      tags: optionalString(json, 'strTags', 'Meal'),
      ingredients: ingredients,
    );
  }

  final String id;
  final String name;
  final String? category;
  final String? area;
  final String? instructions;
  final String? thumbnail;
  final String? youtubeUrl;
  final String? sourceUrl;
  final String? tags;
  final List<Ingredient> ingredients;

  /// Производное значение: теги списком ("Curry,Spicy" -> [Curry, Spicy]).
  List<String> get tagList => (tags ?? '')
      .split(',')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  Meal copyWith({
    String? id,
    String? name,
    String? category,
    String? area,
    String? instructions,
    String? thumbnail,
    String? youtubeUrl,
    String? sourceUrl,
    String? tags,
    List<Ingredient>? ingredients,
  }) => Meal(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    area: area ?? this.area,
    instructions: instructions ?? this.instructions,
    thumbnail: thumbnail ?? this.thumbnail,
    youtubeUrl: youtubeUrl ?? this.youtubeUrl,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    tags: tags ?? this.tags,
    ingredients: ingredients ?? this.ingredients,
  );

  /// Пишет в том же формате, что читает fromJson (нужно для кэша).
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumbnail,
      'strYoutube': youtubeUrl,
      'strSource': sourceUrl,
      'strTags': tags,
    };
    for (var i = 0; i < ingredients.length; i++) {
      json['strIngredient${i + 1}'] = ingredients[i].name;
      json['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return json;
  }

  @override
  bool operator ==(Object other) =>
      other is Meal &&
      other.id == id &&
      other.name == name &&
      other.category == category &&
      other.area == area &&
      other.instructions == instructions &&
      other.thumbnail == thumbnail &&
      other.youtubeUrl == youtubeUrl &&
      other.sourceUrl == sourceUrl &&
      other.tags == tags &&
      listEquals(other.ingredients, ingredients);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    area,
    instructions,
    thumbnail,
    youtubeUrl,
    sourceUrl,
    tags,
    Object.hashAll(ingredients),
  );
}
