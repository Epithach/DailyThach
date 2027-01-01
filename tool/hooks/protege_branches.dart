// Hook Claude Code « PreToolUse » : refuse un commit ou un push direct sur
// main ou develop. Le code 2 bloque la commande et renvoie le message à Claude.
import 'dart:convert';
import 'dart:io';

const _protected = {'main', 'develop'};

/// Explique pourquoi [command] est refusée, ou renvoie `null` si elle passe.
String? refusal(String command, String currentBranch) {
  final onProtected = _protected.contains(currentBranch);
  for (final part in command.split(RegExp(r'&&|\|\||[;\n|]'))) {
    final words = part.trim().split(RegExp(r'\s+'));
    if (words.length < 2 || words.first != 'git') continue;
    if (words[1] == 'commit' && onProtected) {
      return 'Commit refusé sur $currentBranch. '
          'Crée une branche : git switch -c feature/us-XXX-nom develop';
    }
    if (words[1] == 'push') {
      final targets = words.skip(2).where((w) => !w.startsWith('-')).toList();
      final refs = targets.skip(1).map((ref) => ref.split(':').last);
      final pushesProtected = refs.isEmpty
          ? onProtected
          : refs.any((ref) {
              final name = ref.replaceFirst(RegExp(r'^\+?(refs/heads/)?'), '');
              return _protected.contains(name) ||
                  (name == 'HEAD' && onProtected);
            });
      if (pushesProtected) {
        return 'Push refusé sur une branche protégée. '
            'Passe par une pull request vers develop.';
      }
    }
  }
  return null;
}

Future<void> main() async {
  final input = jsonDecode(await utf8.decodeStream(stdin));
  final command = switch (input) {
    {'tool_input': {'command': final String command}} => command,
    _ => '',
  };
  if (!command.contains('git ')) return;
  final branch = await Process.run('git', ['branch', '--show-current']);
  final message = refusal(command, (branch.stdout as String).trim());
  if (message != null) {
    stderr.writeln(message);
    exitCode = 2;
  }
}
