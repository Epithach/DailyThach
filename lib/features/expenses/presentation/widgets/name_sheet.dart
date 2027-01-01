import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';

/// Demande un nom. Renvoie `null` si la fenêtre est fermée sans valider.
Future<String?> showNameSheet(
  BuildContext context, {
  required String title,
  String? initial,
}) => showAppSheet<String>(
  context,
  (context) => _NameSheet(title: title, initial: initial),
);

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSheet(
    title: widget.title,
    actions: [
      ValueListenableBuilder(
        valueListenable: _name,
        builder: (context, value, _) {
          final name = value.text.trim();
          return PillButton(
            label: 'Valider',
            onPressed: name.isEmpty
                ? null
                : () => Navigator.of(context).pop(name),
          );
        },
      ),
    ],
    children: [AppTextField(label: 'Nom', controller: _name, autofocus: true)],
  );
}
