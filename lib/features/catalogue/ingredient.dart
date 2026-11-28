import '../../core/api/json_reader.dart';

/// Вложенный объект блюда: ингредиент и его количество.
class Ingredient {
  const Ingredient({required this.name, this.measure});

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    name: requiredString(json, 'name', 'Ingredient'),
    measure: optionalString(json, 'measure', 'Ingredient'),
  );

  final String name;
  final String? measure;

  Ingredient copyWith({String? name, String? measure}) =>
      Ingredient(name: name ?? this.name, measure: measure ?? this.measure);

  Map<String, dynamic> toJson() => {'name': name, 'measure': measure};

  @override
  bool operator ==(Object other) =>
      other is Ingredient && other.name == name && other.measure == measure;

  @override
  int get hashCode => Object.hash(name, measure);
}
