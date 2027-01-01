import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/progress.dart';
import '../../../core/widgets/segmented_control.dart';
import '../data/settings_repository.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final brightness = Theme.of(context).brightness;
    return ColoredBox(
      color: context.colors.background,
      child: AppPage(
        title: 'Paramètres',
        children: [
          const SizedBox(height: 18),
          const SectionTitle('Thème'),
          const SizedBox(height: 10),
          SegmentedControl(
            options: const {
              ThemeMode.light: 'Clair',
              ThemeMode.dark: 'Sombre',
              ThemeMode.system: 'Automatique',
            },
            selected: settings.themeMode,
            onChanged: (mode) =>
                notifier.change(settings.copyWith(themeMode: mode)),
          ),
          const SizedBox(height: 8),
          Text(
            'Automatique suit le réglage de ton téléphone.',
            style: AppText.small.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Contraste'),
          const SizedBox(height: 10),
          SegmentedControl(
            options: const {
              AppContrast.standard: 'Standard',
              AppContrast.medium: 'Moyen',
              AppContrast.high: 'Élevé',
            },
            selected: settings.contrast,
            onChanged: (level) =>
                notifier.change(settings.copyWith(contrast: level)),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Couleur principale'),
          const SizedBox(height: 10),
          ColorPickerRow(
            colors: [
              for (final accent in AccentColor.values)
                accent.resolve(brightness, settings.contrast),
            ],
            names: [for (final accent in AccentColor.values) accent.label],
            selected: settings.accent.index,
            onSelected: (index) => notifier.change(
              settings.copyWith(accent: AccentColor.values[index]),
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Aperçu'),
          const SizedBox(height: 10),
          const _Preview(),
          const SizedBox(height: 18),
          PillButton(
            label: 'Rétablir les réglages d’origine',
            tone: ButtonTone.soft,
            expand: true,
            onPressed: notifier.reset,
          ),
        ],
      ),
    );
  }
}

/// Exemple fixe, pour juger les couleurs sans quitter la page.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: context.colors.muted);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.line),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatEuros(83850), style: AppText.number),
          Text(
            'encore disponibles ce mois-ci',
            style: AppText.body.merge(muted),
          ),
          const SizedBox(height: 14),
          const ThinProgressBar(value: .58),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(LucideIcons.shoppingCart, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Courses', style: AppText.strong),
                    Text(
                      'Marché des Halles',
                      style: AppText.small.merge(muted),
                    ),
                  ],
                ),
              ),
              Text(
                formatEuros(-3850),
                style: AppText.body.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
