# ai-project-template

Modèle de départ pour des projets menés avec un agent IA en ligne de commande
(**Claude Code CLI** ou **GitHub Copilot CLI**) : code, réseau domestique, NAS, consoles, installations…
bref tout ce qui se fait avec un ordinateur.

Ce qu'il apporte :

- des **règles pour l'agent** ([`AGENTS.md`](AGENTS.md), lu par Copilot ; `CLAUDE.md` y renvoie pour Claude Code) ;
- une **documentation légère et continue** dans [`docs/`](docs/) : fiche projet, état actuel, décisions et échecs, journal par session. Tu peux reprendre le projet n'importe quand, sur n'importe quelle machine ;
- une **synchronisation git automatique** (à chaque étape, à chaque info importante, à chaque changement de machine) ;
- des **règles strictes sur les secrets** : rien dans git ; les secrets vont dans Proton Pass, les infos sensibles dans `.local/` (non synchronisé).

## Démarrer un nouveau projet

Ouvre l'agent dans n'importe quel dossier et colle :

```text
Lis https://raw.githubusercontent.com/mehdibetari/ai-project-template/main/AGENTS.md
et applique la procédure « Bootstrap a new project » pour démarrer un nouveau projet.
```

L'agent te demande le nom, la description, le compte GitHub, la visibilité (privé ou public) et le dossier local. Il crée le repo à partir de ce template, le clone et l'initialise. Ouvre ensuite une nouvelle session **dans le dossier du projet**.

Alternative manuelle :

```sh
gh repo create <compte>/<nom> --template mehdibetari/ai-project-template --private --clone
```

puis lance l'agent dans le dossier : il détecte que le projet n'est pas initialisé et pose les questions.

## Reprendre un projet

Lance l'agent dans le dossier du projet. Il fait un `git pull` (automatique avec Claude Code grâce au hook `.claude/`), relit `docs/` et te résume où on en est.

Pour changer de machine, dis-le simplement (« je change de machine ») : l'agent met à jour l'état, commit et pousse.

## Structure

```
AGENTS.md                 règles de l'agent
CLAUDE.md                 → @AGENTS.md
.claude/                  hook de démarrage (pull + état git), Claude Code uniquement
.local.example/config.md  modèle pour les infos sensibles locales (.local/ est ignoré par git)
docs/
  PROJECT.md              fiche d'identité du projet
  STATUS.md               état (en-cours/en-pause/termine/abandonne), plan, prochaines actions
  DECISIONS.md            décisions et échecs (avec le pourquoi)
  journal/                une entrée par session (_TEMPLATE.md)
```

## Prérequis

- [`gh`](https://cli.github.com/) connecté (`gh auth login`) avec le compte voulu
- `git`
