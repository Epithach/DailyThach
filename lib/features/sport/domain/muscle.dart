/// Muscles du schéma du corps, par ordre alphabétique de leur nom français.
enum Muscle {
  abs('Abdominaux'),
  adductors('Adducteurs'),
  forearms('Avant-bras'),
  biceps('Biceps'),
  lats('Dorsaux'),
  shoulders('Épaules'),
  glutes('Fessiers'),
  hamstrings('Ischio-jambiers'),
  lowerBack('Lombaires'),
  calves('Mollets'),
  obliques('Obliques'),
  chest('Pectoraux'),
  quadriceps('Quadriceps'),
  traps('Trapèzes'),
  triceps('Triceps');

  const Muscle(this.label);

  final String label;
}

/// « Pectoraux, triceps, épaules ».
String musclesLabel(Iterable<Muscle> muscles) {
  final text = muscles.map((muscle) => muscle.label.toLowerCase()).join(', ');
  return text.isEmpty ? '' : '${text[0].toUpperCase()}${text.substring(1)}';
}
