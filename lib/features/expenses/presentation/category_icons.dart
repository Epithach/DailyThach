import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Icônes proposées pour une catégorie. La clé est enregistrée en base : ne la
/// renomme pas.
const categoryIcons = <String, IconData>{
  'cart': LucideIcons.shoppingCart,
  'house': LucideIcons.house,
  'bus': LucideIcons.bus,
  'utensils': LucideIcons.utensils,
  'gift': LucideIcons.gift,
  'pill': LucideIcons.pill,
  'croissant': LucideIcons.croissant,
  'clapperboard': LucideIcons.clapperboard,
  'bike': LucideIcons.bike,
  'heart': LucideIcons.heartPulse,
  'plug': LucideIcons.plug,
  'shirt': LucideIcons.shirt,
  'plane': LucideIcons.plane,
  'dog': LucideIcons.dog,
  'phone': LucideIcons.smartphone,
  'school': LucideIcons.graduationCap,
  'briefcase': LucideIcons.briefcase,
  'banknote': LucideIcons.banknote,
  'piggy': LucideIcons.piggyBank,
  'tag': LucideIcons.tag,
};

IconData categoryIcon(String? key) => categoryIcons[key] ?? LucideIcons.tag;
