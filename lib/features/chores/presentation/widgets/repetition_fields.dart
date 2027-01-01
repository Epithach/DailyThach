import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/segmented_control.dart';
import '../../domain/repetition.dart';

/// Choix du rythme : tous les jours, ou tous les X jours, semaines ou mois.
class RepetitionFields extends StatefulWidget {
  const RepetitionFields({
    required this.initial,
    required this.onChanged,
    this.error,
    super.key,
  });

  final Repetition initial;

  /// Reçoit `null` tant que le nombre saisi n'est pas valide.
  final ValueChanged<Repetition?> onChanged;
  final String? error;

  @override
  State<RepetitionFields> createState() => _RepetitionFieldsState();
}

class _RepetitionFieldsState extends State<RepetitionFields> {
  late bool _isDaily = widget.initial == const Repetition.daily();
  late final _interval = TextEditingController(
    text: widget.initial == const Repetition.daily()
        ? '2'
        : '${widget.initial.interval}',
  );
  late RepetitionUnit _unit = widget.initial.unit;

  @override
  void dispose() {
    _interval.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    final interval = int.tryParse(_interval.text) ?? 0;
    widget.onChanged(
      _isDaily
          ? const Repetition.daily()
          : (interval < 1 ? null : Repetition(interval, _unit)),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedControl(
        options: const {true: 'Tous les jours', false: 'Tous les X'},
        selected: _isDaily,
        onChanged: (isDaily) => _update(() => _isDaily = isDaily),
      ),
      if (!_isDaily) ...[
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: NumberField(
                label: 'Tous les',
                controller: _interval,
                maxDigits: 3,
                error: widget.error,
                onChanged: (_) => _update(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: ChoiceField(
                label: 'Période',
                value: _unit,
                options: {
                  for (final unit in RepetitionUnit.values) unit: unit.label,
                },
                onChanged: (unit) => _update(() => _unit = unit),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
