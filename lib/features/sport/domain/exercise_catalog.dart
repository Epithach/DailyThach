import 'exercise.dart';
import 'exercise_type.dart';

/// Exos proposés dès l'installation.
///
/// Les identifiants ne doivent jamais changer.
const exerciseCatalog = [
  Exercise(
    id: 'developpe-couche',
    name: 'Développé couché',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'developpe-incline',
    name: 'Développé incliné',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'ecarte-couche',
    name: 'Écarté couché',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'pompes', name: 'Pompes', type: ExerciseType.strength),
  Exercise(id: 'dips', name: 'Dips', type: ExerciseType.strength),
  Exercise(id: 'tractions', name: 'Tractions', type: ExerciseType.strength),
  Exercise(
    id: 'tirage-vertical',
    name: 'Tirage vertical',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'rowing', name: 'Rowing', type: ExerciseType.strength),
  Exercise(
    id: 'souleve-de-terre',
    name: 'Soulevé de terre',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'souleve-jambes-tendues',
    name: 'Soulevé jambes tendues',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'developpe-militaire',
    name: 'Développé militaire',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'elevations-laterales',
    name: 'Élévations latérales',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'oiseau', name: 'Oiseau', type: ExerciseType.strength),
  Exercise(id: 'shrugs', name: 'Shrugs', type: ExerciseType.strength),
  Exercise(id: 'curl-biceps', name: 'Curl biceps', type: ExerciseType.strength),
  Exercise(
    id: 'curl-marteau',
    name: 'Curl marteau',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'extension-triceps',
    name: 'Extension triceps',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'squat', name: 'Squat', type: ExerciseType.strength),
  Exercise(
    id: 'presse-a-cuisses',
    name: 'Presse à cuisses',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'fentes', name: 'Fentes', type: ExerciseType.strength),
  Exercise(
    id: 'leg-extension',
    name: 'Leg extension',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'leg-curl', name: 'Leg curl', type: ExerciseType.strength),
  Exercise(id: 'hip-thrust', name: 'Hip thrust', type: ExerciseType.strength),
  Exercise(
    id: 'adducteurs-machine',
    name: 'Adducteurs à la machine',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'mollets-debout',
    name: 'Mollets debout',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'extension-lombaire',
    name: 'Extension lombaire',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'gainage', name: 'Gainage', type: ExerciseType.strength),
  Exercise(
    id: 'gainage-lateral',
    name: 'Gainage latéral',
    type: ExerciseType.strength,
  ),
  Exercise(id: 'crunch', name: 'Crunch', type: ExerciseType.strength),
  Exercise(
    id: 'releve-de-jambes',
    name: 'Relevé de jambes',
    type: ExerciseType.strength,
  ),
  Exercise(
    id: 'etirement-pectoraux',
    name: 'Étirement des pectoraux',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-epaules',
    name: 'Étirement des épaules',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-triceps',
    name: 'Étirement des triceps',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-trapezes',
    name: 'Étirement des trapèzes',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-avant-bras',
    name: 'Étirement des avant-bras',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-quadriceps',
    name: 'Étirement des quadriceps',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-ischios',
    name: 'Étirement des ischio-jambiers',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-mollets',
    name: 'Étirement des mollets',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'etirement-fessiers',
    name: 'Étirement des fessiers',
    type: ExerciseType.mobility,
  ),
  Exercise(id: 'papillon', name: 'Papillon', type: ExerciseType.mobility),
  Exercise(
    id: 'posture-enfant',
    name: 'Posture de l’enfant',
    type: ExerciseType.mobility,
  ),
  Exercise(id: 'chat-vache', name: 'Chat-vache', type: ExerciseType.mobility),
  Exercise(id: 'cobra', name: 'Cobra', type: ExerciseType.mobility),
  Exercise(
    id: 'chien-tete-en-bas',
    name: 'Chien tête en bas',
    type: ExerciseType.mobility,
  ),
  Exercise(
    id: 'torsion-du-dos',
    name: 'Torsion du dos',
    type: ExerciseType.mobility,
  ),
  Exercise(id: 'course', name: 'Course à pied', type: ExerciseType.cardio),
  Exercise(
    id: 'marche-rapide',
    name: 'Marche rapide',
    type: ExerciseType.cardio,
  ),
  Exercise(id: 'velo', name: 'Vélo', type: ExerciseType.cardio),
  Exercise(
    id: 'elliptique',
    name: 'Vélo elliptique',
    type: ExerciseType.cardio,
  ),
  Exercise(id: 'rameur', name: 'Rameur', type: ExerciseType.cardio),
  Exercise(id: 'natation', name: 'Natation', type: ExerciseType.cardio),
  Exercise(
    id: 'corde-a-sauter',
    name: 'Corde à sauter',
    type: ExerciseType.cardio,
  ),
  Exercise(
    id: 'escaliers',
    name: 'Montée d’escaliers',
    type: ExerciseType.cardio,
  ),
  Exercise(id: 'burpees', name: 'Burpees', type: ExerciseType.cardio),
  Exercise(id: 'danse', name: 'Danse', type: ExerciseType.cardio),
];
