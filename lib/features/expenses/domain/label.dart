/// Étiquette libre posée sur un mouvement, comme « Vacances ».
class Label {
  const Label({required this.id, required this.name, required this.colorIndex});

  factory Label.fromJson(Map<String, Object?> json) => Label(
    id: json['id']! as String,
    name: json['name']! as String,
    colorIndex: json['colorIndex']! as int,
  );

  final String id;
  final String name;

  /// Position dans `TagColors`.
  final int colorIndex;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'colorIndex': colorIndex,
  };
}
