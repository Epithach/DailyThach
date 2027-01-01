import '../domain/movement.dart';

/// Textes qui changent entre une dépense et une rentrée.
class MovementTexts {
  const MovementTexts._({
    required this.listTitle,
    required this.singular,
    required this.emptyList,
    required this.newTitle,
    required this.editTitle,
    required this.deleteTitle,
    required this.addLabel,
    required this.counterparty,
  });

  factory MovementTexts.of(MovementType type) => switch (type) {
    MovementType.expense => _expense,
    MovementType.income => _income,
  };

  static const _expense = MovementTexts._(
    listTitle: 'Dépenses',
    singular: 'dépense',
    emptyList: 'Aucune dépense ce mois-ci.',
    newTitle: 'Nouvelle dépense',
    editTitle: 'Modifier la dépense',
    deleteTitle: 'Supprimer la dépense ?',
    addLabel: 'Ajouter la dépense',
    counterparty: 'Bénéficiaire',
  );

  static const _income = MovementTexts._(
    listTitle: 'Rentrées',
    singular: 'rentrée',
    emptyList: 'Aucune rentrée ce mois-ci.',
    newTitle: 'Nouvelle rentrée',
    editTitle: 'Modifier la rentrée',
    deleteTitle: 'Supprimer la rentrée ?',
    addLabel: 'Ajouter la rentrée',
    counterparty: 'Provenance',
  );

  final String listTitle;
  final String singular;
  final String emptyList;
  final String newTitle;
  final String editTitle;
  final String deleteTitle;
  final String addLabel;
  final String counterparty;
}
