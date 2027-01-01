# Le harnais Claude

Un harnais est tout ce qui entoure Claude pour que son travail soit régulier : des règles, des contrôles et des méthodes. Sans lui, la qualité dépend de la façon dont chaque demande est formulée.

## Les quatre pièces

| Pièce | Fichier | Nature |
|---|---|---|
| Règles du projet | `CLAUDE.md` | Lu par Claude au début de chaque conversation |
| Hooks | `.claude/settings.json` et `tool/hooks/` | Programmes lancés automatiquement |
| Skills | `.claude/skills/` | Méthodes suivies à la demande |
| Tests et CI | `test/` et `.github/` | Contrôle indépendant de Claude |

La différence à retenir : **une règle peut être oubliée, un hook non.** `CLAUDE.md` demande, un hook impose, et la CI vérifie à la fin.

## Règles : `CLAUDE.md`

Ce que Claude ne peut pas deviner en lisant le code : les conventions, les interdits, les commandes. Le fichier est court exprès, car plus il est long, moins chaque règle pèse. Ajoute une ligne quand Claude refait deux fois la même erreur.

## Hooks

| Hook | Moment | Effet |
|---|---|---|
| `protege_branches.dart` | Avant une commande | Refuse un commit ou un push direct sur `main` ou `develop` |
| `formate_dart.dart` | Après une modification | Met le fichier en forme |

Un hook reçoit la description de l'action en JSON. S'il se termine avec le code 2, l'action est bloquée et son message est transmis à Claude. Ce sont des garde-fous contre l'étourderie : la vraie protection reste la règle de branche sur GitHub, décrite dans [git-flow.md](git-flow.md).

`settings.json` liste aussi les commandes autorisées sans demander (tests, analyse) et celles interdites (`push --force`).

## Skills

| Skill | À demander ainsi | But |
|---|---|---|
| `developper-une-us` | « Développe l'US 20 » | Toujours le même chemin : règle, test, écran, fiche, pull request |
| `relire-une-us` | « Relis l'US 20 avec moi » | Relecture guidée, avec une notion de code expliquée à chaque fois |
| `publier-une-version` | « Publie une version » | Git-flow et fabrication de l'app iPhone |

Un skill est un fichier `SKILL.md` : un nom, une description et des étapes. Claude choisit le skill d'après sa **description**, c'est donc la phrase à soigner. Tu peux aussi l'appeler par son nom, avec `/developper-une-us`.

## Pour progresser

1. Lis `CLAUDE.md`, puis demande à Claude pourquoi une règle existe.
2. Modifie une règle, et observe ce qui change à la demande suivante.
3. Quand tu répètes la même consigne pour la troisième fois, demande à Claude d'en faire un skill.
