import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum ButtonTone { primary, soft, danger, dangerFilled }

({Color background, Color foreground}) _toneColors(
  AppColors colors,
  ButtonTone tone,
) => switch (tone) {
  ButtonTone.primary => (background: colors.ink, foreground: colors.onInk),
  ButtonTone.soft => (background: colors.fill, foreground: colors.ink),
  ButtonTone.danger => (background: colors.fill, foreground: colors.danger),
  ButtonTone.dangerFilled => (
    background: colors.danger,
    foreground: colors.background,
  ),
};

/// Bouton arrondi de la maquette.
class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = ButtonTone.primary,
    this.expand = false,
    super.key,
  });

  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonTone tone;

  /// Prend toute la largeur disponible.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = _toneColors(context.colors, tone);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.background,
        foregroundColor: colors.foreground,
        disabledBackgroundColor: context.colors.fill,
        disabledForegroundColor: context.colors.muted,
        minimumSize: Size(expand ? double.infinity : 0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        textStyle: AppText.strong.copyWith(fontFamily: 'Geist'),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton rond avec une icône. [label] est lu par VoiceOver.
class CircleButton extends StatelessWidget {
  const CircleButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tone = ButtonTone.soft,
    this.size = 46,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = _toneColors(context.colors, tone);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      constraints: BoxConstraints.tightFor(width: size, height: size),
      style: IconButton.styleFrom(
        backgroundColor: colors.background,
        foregroundColor: colors.foreground,
        disabledForegroundColor: context.colors.muted,
      ),
      icon: Icon(icon, size: 21),
    );
  }
}

/// Puce que l'on peut sélectionner, avec une pastille de couleur facultative.
class SelectChip extends StatelessWidget {
  const SelectChip({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.dotColor,
    this.icon,
    this.outlined = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final Color? dotColor;
  final IconData? icon;

  /// Contour sans fond plein : « + Créer », ou un choix secondaire.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.onInk : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        animationDuration: const Duration(milliseconds: 200),
        color: selected
            ? colors.ink
            : (outlined ? Colors.transparent : colors.fill),
        shape: StadiumBorder(
          side: outlined
              ? BorderSide(color: colors.ink, width: 1.2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dotColor != null) ...[
                    ColorDot(dotColor!),
                    const SizedBox(width: 7),
                  ],
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {this.size = 9, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Rangée de couleurs à choisir.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    required this.colors,
    required this.names,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<Color> colors;
  final List<String> names;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final (index, color) in colors.indexed)
        Semantics(
          button: true,
          selected: index == selected,
          label: names[index],
          child: GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: index == selected
                      ? context.colors.ink
                      : Colors.transparent,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
    ],
  );
}
