import 'plan_status.dart';

class PlanEntry {
  const PlanEntry({
    required this.id,
    required this.recipeId,
    required this.recipeName,
    required this.day,
    required this.mealType,
    required this.servings,
    required this.done,
    this.thumbUrl,
    this.notes,
  });

  final String id;
  final String recipeId;
  final String recipeName;
  final String? thumbUrl;
  final DateTime day;
  final String mealType;
  final int servings;
  final bool done;
  final String? notes;

  factory PlanEntry.fromJson(Map<String, dynamic> json) {
    return PlanEntry(
      id: (json['id'] as String?) ?? '',
      recipeId: json['recipeId'] as String,
      recipeName: json['recipeName'] as String,
      thumbUrl: json['thumbUrl'] as String?,
      day: DateTime.parse(json['day'] as String),
      mealType: json['mealType'] as String,
      servings: (json['servings'] as num).toInt(),
      done: json['done'] as bool,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'recipeId': recipeId,
      'recipeName': recipeName,
      'thumbUrl': thumbUrl,
      'day': day.toIso8601String(),
      'mealType': mealType,
      'servings': servings,
      'done': done,
      'notes': notes,
    };
  }

  PlanEntry copyWith({
    String? id,
    String? recipeId,
    String? recipeName,
    String? thumbUrl,
    DateTime? day,
    String? mealType,
    int? servings,
    bool? done,
    String? notes,
  }) {
    return PlanEntry(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      day: day ?? this.day,
      mealType: mealType ?? this.mealType,
      servings: servings ?? this.servings,
      done: done ?? this.done,
      notes: notes ?? this.notes,
    );
  }

  PlanStatus statusOn(DateTime now) {
    if (done) return PlanStatus.done;
    final today = DateTime(now.year, now.month, now.day);
    final local = day.toLocal();
    final planned = DateTime(local.year, local.month, local.day);
    if (planned == today) return PlanStatus.today;
    if (planned.isBefore(today)) return PlanStatus.overdue;
    return PlanStatus.upcoming;
  }

  PlanStatus get status => statusOn(DateTime.now());

  @override
  bool operator ==(Object other) {
    return other is PlanEntry &&
        other.id == id &&
        other.recipeId == recipeId &&
        other.recipeName == recipeName &&
        other.thumbUrl == thumbUrl &&
        other.day == day &&
        other.mealType == mealType &&
        other.servings == servings &&
        other.done == done &&
        other.notes == notes;
  }

  @override
  int get hashCode => Object.hash(
    id,
    recipeId,
    recipeName,
    thumbUrl,
    day,
    mealType,
    servings,
    done,
    notes,
  );
}
