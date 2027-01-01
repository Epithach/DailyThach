// Hook Claude Code « PostToolUse » : formate le fichier Dart que Claude vient
// de modifier, pour que la CI ne refuse jamais une question de mise en forme.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final input = jsonDecode(await utf8.decodeStream(stdin));
  final path = switch (input) {
    {'tool_input': {'file_path': final String path}} => path,
    _ => '',
  };
  if (!path.endsWith('.dart') || !File(path).existsSync()) return;
  await Process.run(Platform.resolvedExecutable, ['format', path]);
}
