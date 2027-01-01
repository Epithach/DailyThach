/// Les trois familles d'exos d'une journée.
enum ExerciseType {
  strength('Renforcement'),
  mobility('Mobilité'),
  cardio('Cardio');

  const ExerciseType(this.label);

  final String label;
}
