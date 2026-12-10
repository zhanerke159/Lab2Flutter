import 'photo_outcome.dart';

class PhotoResult {
  const PhotoResult(this.outcome, [this.path]);

  final PhotoOutcome outcome;

  /// Путь к сохранённому файлу, только если [outcome] == picked.
  final String? path;
}
