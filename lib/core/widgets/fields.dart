import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../time/day.dart';

/// Cadre commun aux champs : fond doux et libellé au-dessus de la valeur.
class FieldFrame extends StatelessWidget {
  const FieldFrame({
    required this.label,
    required this.child,
    this.trailingLabel,
    this.trailing,
    this.error,
    this.onTap,
    super.key,
  });

  final String label;
  final Widget child;

  /// Petit texte à droite du libellé, comme « 6/20 ».
  final String? trailingLabel;
  final Widget? trailing;
  final String? error;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = AppText.caption.copyWith(color: colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: colors.ink.withValues(alpha: .05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: error == null
                ? BorderSide.none
                : BorderSide(color: colors.danger, width: 1.4),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            focusColor: colors.ink.withValues(alpha: .04),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: labelStyle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (trailingLabel != null)
                              Text(trailingLabel!, style: labelStyle),
                          ],
                        ),
                        child,
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: AppText.caption.copyWith(color: colors.danger),
              ),
            ),
          ),
      ],
    );
  }
}

/// Champ de texte de la maquette.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    required this.controller,
    this.hint,
    this.suffix,
    this.error,
    this.maxLength,
    this.maxLines = 1,
    this.large = false,
    this.autofocus = false,
    this.keyboardType,
    this.inputFormatters = const [],
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  /// Unité affichée après la valeur, comme « € » ou « min ».
  final String? suffix;
  final String? error;

  /// Affiche un compteur et bloque la saisie au-delà.
  final int? maxLength;
  final int maxLines;

  /// Grande valeur, pour le champ principal d'une fenêtre.
  final bool large;
  final bool autofocus;
  final TextInputType? keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.large
        ? AppText.title.copyWith(fontSize: 30)
        : AppText.body.copyWith(fontSize: 17);
    final muted = style.copyWith(color: context.colors.muted);
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, value, _) => FieldFrame(
        label: widget.label,
        error: widget.error,
        onTap: _focus.requestFocus,
        trailingLabel: widget.maxLength == null
            ? null
            : '${value.text.characters.length}/${widget.maxLength}',
        trailing: widget.suffix == null
            ? null
            : Text(widget.suffix!, style: muted),
        child: Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            keyboardType: widget.keyboardType,
            textInputAction: widget.maxLines > 1
                ? TextInputAction.newline
                : widget.textInputAction,
            maxLines: widget.maxLines,
            minLines: 1,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            textCapitalization: TextCapitalization.sentences,
            style: style,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              counterText: '',
              hintText: widget.hint,
              hintStyle: muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Champ numérique entier.
class NumberField extends StatelessWidget {
  const NumberField({
    required this.label,
    required this.controller,
    this.suffix,
    this.error,
    this.large = false,
    this.autofocus = false,
    this.maxDigits = 4,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? suffix;
  final String? error;
  final bool large;
  final bool autofocus;
  final int maxDigits;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    controller: controller,
    suffix: suffix,
    error: error,
    large: large,
    autofocus: autofocus,
    onChanged: onChanged,
    hint: '0',
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(maxDigits),
    ],
  );
}

/// Champ qui ouvre un calendrier.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDay,
    required this.lastDay,
    this.text,
    super.key,
  });

  final String label;
  final Day value;
  final ValueChanged<Day> onChanged;
  final Day firstDay;
  final Day lastDay;

  /// Remplace la date courte affichée par défaut.
  final String? text;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: FieldFrame(
      label: label,
      trailing: const Icon(LucideIcons.calendar, size: 19),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value.toDateTime(),
          firstDate: firstDay.toDateTime(),
          lastDate: lastDay.toDateTime(),
        );
        if (picked != null) onChanged(Day.fromDateTime(picked));
      },
      child: Text(
        text ?? value.shortLabel,
        overflow: TextOverflow.ellipsis,
        style: AppText.body.copyWith(fontSize: 17),
      ),
    ),
  );
}

/// Champ qui ouvre une liste de choix.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => FieldFrame(
    label: label,
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isDense: true,
        isExpanded: true,
        borderRadius: BorderRadius.circular(16),
        dropdownColor: context.colors.background,
        icon: const Icon(LucideIcons.chevronDown, size: 18),
        style: AppText.body.copyWith(
          fontSize: 17,
          fontFamily: 'Geist',
          color: context.colors.ink,
        ),
        items: [
          for (final MapEntry(key: option, value: text) in options.entries)
            DropdownMenuItem(
              value: option,
              child: Text(text, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (next) {
          if (next is T) onChanged(next);
        },
      ),
    ),
  );
}

/// Case à cocher avec son texte.
class CheckField extends StatelessWidget {
  const CheckField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    onChanged: (next) => onChanged(next ?? false),
    title: Text(label, style: AppText.strong),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
    horizontalTitleGap: 4,
    dense: true,
    activeColor: context.colors.ink,
    checkColor: context.colors.onInk,
    side: BorderSide(color: context.colors.muted, width: 1.5),
  );
}
