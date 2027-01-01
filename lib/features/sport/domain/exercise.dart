import 'exercise_type.dart';

/// Un exo que l'on peut ajouter à sa journée.
class Exercise {
  const Exercise({required this.id, required this.name, required this.type});

  factory Exercise.fromJson(Map<String, Object?> json) => Exercise(
    id: json['id']! as String,
    name: json['name']! as String,
    type: ExerciseType.values.byName(json['type']! as String),
  );

  final String id;
  final String name;
  final ExerciseType type;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'type': type.name};
}

/// Exos dont le nom contient [query], sans tenir compte des accents ni des
/// majuscules, par ordre alphabétique.
List<Exercise> searchExercises(Iterable<Exercise> exercises, String query) {
  final key = _searchKey(query);
  return [
    for (final exercise in exercises)
      if (_searchKey(exercise.name).contains(key)) exercise,
  ]..sort((a, b) => _searchKey(a.name).compareTo(_searchKey(b.name)));
}

const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'ô': 'o',
  'ö': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  '’': "'",
};

String _searchKey(String text) => text
    .trim()
    .toLowerCase()
    .split('')
    .map((letter) => _accents[letter] ?? letter)
    .join();
