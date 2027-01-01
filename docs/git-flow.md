# Git-flow

## Les branches

| Branche | Rôle | Vient de | Va vers |
|---|---|---|---|
| `main` | Versions publiées | | |
| `develop` | Travail validé, prochaine version | `main` | |
| `feature/us-XXX-nom` | Une US | `develop` | `develop` |
| `release/X.Y.Z` | Préparation d'une version | `develop` | `main`, puis `develop` |
| `hotfix/nom` | Correction urgente | `main` | `main`, puis `develop` |

## Les branches empilées

Certaines US ont besoin d'une US précédente : on ne peut pas modifier une dépense avant de savoir en ajouter une. Leur branche part alors de la branche précédente, et leur pull request ne montre que leurs propres changements.

La première version forme un tronc commun et trois piles indépendantes :

```
develop
  socle → 045 → 080 → 084
                       ├─ Dépenses : 002 → 006 → 007 → 004 → 003 → 014 → 005 → 015 → 008 → 009 → 010 → 011 → 083
                       ├─ Ménage   : 072 → 073 → 074 → 075 → 076 → 077 → 078 → 081
                       └─ Sport    : 050 → 051 → 052 → 053 → 054 → 055 → 056 → 057 → 059 → 060 → 061 → 082
```

## Valider une pile

1. Relis et fusionne les pull requests **dans l'ordre**, en partant de `develop`.
2. Choisis **« Create a merge commit »**. Avec « Squash », GitHub réécrit les commits et les branches suivantes entrent en conflit.
3. Supprime la branche fusionnée avec le bouton proposé. GitHub redirige alors la pull request suivante vers `develop`.
4. Recommence avec la suivante.

Une fois le tronc fusionné, les trois piles avancent séparément, dans l'ordre que tu veux.

Une correction se fait sur la branche concernée, puis se propage aux branches suivantes avec `git merge`. Claude s'en charge.

## Protéger les branches

Dans les réglages GitHub du dépôt, rubrique « Rules », crée une règle pour `main` et `develop` : pull request obligatoire, et contrôles « Format, analyse et tests » et « Build web » réussis.

## Les commits

Format : `type(domaine): résumé (#issue)`. Types utilisés : `feat` (nouveauté), `fix` (correction), `docs`, `test`, `refactor`, `chore` (entretien).
