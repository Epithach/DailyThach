import 'exercise_type.dart';
import 'muscle.dart';

/// Un exo que l'on peut ajouter à sa journée.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.type,
    this.primary = const {},
    this.secondary = const {},
  });

  factory Exercise.fromJson(Map<String, Object?> json) => Exercise(
    id: json['id']! as String,
    name: json['name']! as String,
    type: ExerciseType.values.byName(json['type']! as String),
    primary: _readMuscles(json['primary']),
    secondary: _readMuscles(json['secondary']),
  );

  final String id;
  final String name;
  final ExerciseType type;

  /// Muscles surtout sollicités, ou étirés pour la mobilité.
  final Set<Muscle> primary;
  final Set<Muscle> secondary;

  static Set<Muscle> _readMuscles(Object? names) => {
    for (final name in names as List? ?? const [])
      Muscle.values.byName(name as String),
  };

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'primary': [for (final muscle in primary) muscle.name],
    'secondary': [for (final muscle in secondary) muscle.name],
  };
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
