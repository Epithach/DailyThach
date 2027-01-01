import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Identifiant unique. La version 7 commence par l'heure de création : trier
/// par identifiant revient donc à trier du plus ancien au plus récent.
String newId() => _uuid.v7();
