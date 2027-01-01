import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/time/today.dart';
import '../../../../core/widgets/list_row.dart';
import '../../data/weight_repository.dart';
import '../../sport_routes.dart';
import '../sport_texts.dart';

/// Dernier poids sur la page Sport. Un appui ouvre les relevés.
class WeightSection extends ConsumerWidget {
  const WeightSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(weightsProvider).value?.firstOrNull;
    return ListRow(
      leading: const Icon(LucideIcons.scale, size: 22),
      title: 'Mon poids',
      subtitle:
          last?.day.relativeLabel(ref.watch(todayProvider)) ??
          'Ajouter un premier relevé',
      trailing: last == null
          ? const Icon(LucideIcons.chevronRight, size: 20)
          : Text(formatWeight(last.grams), style: AppText.sheetTitle),
      onTap: () => context.go(SportPaths.weight),
    );
  }
}
