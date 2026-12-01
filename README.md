# Conseil

**Un skill Claude Code qui juge vos idées au lieu de les valider.**

Vous soumettez une idée, un plan, une décision ou une solution technique. Au lieu de vous aider à la réaliser, Claude réunit un conseil dont les membres ont des rôles opposés. Ils se contredisent, débattent, revoient leur position, puis le Président rend un verdict net :

| Verdict | Signification |
|---|---|
| **FONCE** | Bénéfice net clair, risques connus et maîtrisables. |
| **FONCE SOUS CONDITIONS** | Bon pari qu'on peut lancer, mais qui ne tient que si 1 à 3 faits encore incertains se confirment. |
| **RETRAVAILLE** | À ne pas lancer tel quel : l'objectif tient, mais le plan a un défaut à corriger d'abord. |
| **PIVOTE** | Le problème est réel, mais une autre solution fait nettement mieux. |
| **ABANDONNE** | « Cette idée n'a pas de chance réelle. » Avec quoi faire à la place. |

Le problème corrigé : par défaut, un assistant est trop souvent d'accord avec vous. Ce skill vous donne l'avis d'un conseiller exigeant et honnête, sans pour autant critiquer par principe une bonne idée.

---

## Sommaire

- [Utilisation](#utilisation)
- [Comment ça marche](#comment-ça-marche)
- [Installation](#installation)
- [Mettre à jour, désinstaller](#mettre-à-jour-désinstaller)
- [Validation](#validation)
- [Structure du dépôt](#structure-du-dépôt)
- [Limites](#limites)
- [Licence](#licence)

---

## Utilisation

```text
/conseil Réécrire notre backend Python en Rust pour la performance
/conseil profond Quitter mon CDI pour lancer mon agence en janvier
```

Le skill se déclenche aussi tout seul quand vous demandez un avis : « est-ce une bonne idée de… », « qu'en penses-tu ? », « challenge mon plan », « pour et contre », « je devrais… ? », « fais l'avocat du diable », « should I… », « review my plan ».

Chaque réponse commence par le verdict, suivi de :

- les **chances de succès estimées** (fourchette en %) et le **degré de confiance** dans cette estimation ;
- la **raison principale**, en une phrase ;
- la **faille fatale**, s'il y en a une ;
- **ce qui changerait le verdict**, et le moyen le moins cher de le vérifier ;
- la **meilleure alternative** (si le verdict n'est pas FONCE) ;
- l'**avis minoritaire** : la position perdante la plus solide ;
- un résumé court du débat (demandez « détaille le débat » pour la version longue).

**Contester le verdict.** Si vous répondez « mais j'y crois vraiment », le verdict est maintenu, et Claude le dit. Il ne change que si vous apportez une information nouvelle, et il précise alors ce qui a changé. L'insistance, la déception ou le temps déjà investi ne comptent pas.

**Mode profond.** `/conseil profond …` (ou une décision lourde et incertaine) lance chaque membre comme sous-agent séparé, en parallèle. Au premier tour, chacun ne reçoit que l'idée reformulée de façon neutre : ni votre avis, ni votre enthousiasme, ni les positions des autres. Les positions circulent ensuite pour le débat, et Claude fait la synthèse en tant que Président. Ce mode coûte nettement plus de tokens.

## Comment ça marche

**Le conseil.** Chaque membre défend son rôle, même seul contre tous.

| Membre | Rôle |
|---|---|
| Le Sceptique | Cherche la faille fatale et les hypothèses cachées. |
| Le Pragmatique | Coût réel, temps, compétences, dépendances, maintenance. |
| Le Marché / l'Utilisateur | Quelqu'un en veut-il ? Qui paie ? Qu'est-ce qui existe déjà ? |
| Le Stratège | Ce à quoi on renonce, et au moins deux alternatives (dont « ne rien faire »). |
| Le Défenseur | Construit la meilleure version de l'idée, pour qu'un rejet ne vise pas une caricature. |
| Le Président | Ne prend pas parti pendant le débat, arbitre et tranche. |

Pour une décision technique, le Marché est remplacé par un Architecte ou un expert Sécurité. Il y a toujours au moins un Sceptique et un Défenseur.

**Le déroulé.** Cadrage neutre (faits, hypothèses, espoirs) → pré-mortem (« dans 12 mois, c'est un échec : pourquoi ? ») → premier tour indépendant → débat → révision des positions → pesée par impact et probabilité → verdict.

**Les règles anti-complaisance**, en tête du skill : pas de compliment en ouverture, les coûts déjà engagés ne comptent pas, pas de « ça dépend » sans trancher, les faits vérifiables sont vérifiés avec les outils, et pas de critique artificielle non plus.

Tout est dans un seul fichier : [`skills/conseil/SKILL.md`](skills/conseil/SKILL.md).

## Installation

Choisissez **une seule** méthode : deux installations simultanées feraient apparaître le skill en double.

| Méthode | Pour qui | Commande dans Claude Code |
|---|---|---|
| [1. Script en une ligne](#1-script-en-une-ligne-macos-linux-wsl) | La plupart des gens | `/conseil` |
| [2. Clone + lien symbolique](#2-clone--lien-symbolique) | Suivre les mises à jour avec `git pull` | `/conseil` |
| [3. Copie manuelle](#3-copie-manuelle) | Ne rien exécuter d'autre qu'un téléchargement | `/conseil` |
| [4. Windows (PowerShell)](#4-windows-powershell) | Windows sans WSL | `/conseil` |
| [5. Plugin Claude Code](#5-plugin-claude-code) | Mises à jour gérées par `/plugin` | `/conseil:conseil` |
| [6. Dans un projet](#6-dans-un-projet-partage-avec-léquipe) | Toute une équipe, sessions cloud | `/conseil` |
| [7. claude.ai et app de bureau](#7-claudeai-et-application-de-bureau) | Hors Claude Code | automatique |

### 1. Script en une ligne (macOS, Linux, WSL)

```bash
curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash
```

Le script copie `SKILL.md` dans `~/.claude/skills/conseil/` : le skill est alors disponible dans tous vos projets. Si une version existait et a été modifiée, elle est sauvegardée en `SKILL.md.bak`. Vous pouvez [lire le script](scripts/install.sh) avant de l'exécuter.

### 2. Clone + lien symbolique

```bash
git clone https://github.com/Lutsssss/SCconseil.git
cd SCconseil
./scripts/install.sh --link
```

`~/.claude/skills/conseil` pointe vers le clone : un `git pull` suffit pour mettre à jour. Sans `--link`, le script fait une simple copie.

### 3. Copie manuelle

```bash
mkdir -p ~/.claude/skills/conseil
curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/skills/conseil/SKILL.md -o ~/.claude/skills/conseil/SKILL.md
```

Ou téléchargez [`SKILL.md`](skills/conseil/SKILL.md) et placez-le dans `~/.claude/skills/conseil/`.

### 4. Windows (PowerShell)

```powershell
$dir = "$HOME\.claude\skills\conseil"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Lutsssss/SCconseil/main/skills/conseil/SKILL.md" -OutFile "$dir\SKILL.md"
```

### 5. Plugin Claude Code

Le dépôt est aussi une marketplace de plugins. Dans Claude Code :

```text
/plugin marketplace add Lutsssss/SCconseil
/plugin install conseil@scconseil
```

Ou depuis le terminal :

```bash
claude plugin marketplace add Lutsssss/SCconseil
claude plugin install conseil@scconseil
```

Les skills de plugin sont préfixés par le nom du plugin : la commande devient **`/conseil:conseil`**. Le déclenchement automatique (« est-ce une bonne idée… ») fonctionne de la même façon. Mise à jour : `/plugin marketplace update scconseil`.

### 6. Dans un projet (partagé avec l'équipe)

```bash
cd mon-projet
curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash -s -- --project .
git add .claude/skills/conseil && git commit -m "Ajoute le skill conseil"
```

Le skill est installé dans `.claude/skills/conseil/` du projet. Une fois commité, il est disponible pour toute personne qui ouvre ce dépôt avec Claude Code, y compris dans les sessions cloud (claude.ai/code), qui ne voient pas votre dossier `~/.claude` local.

### 7. claude.ai et application de bureau

claude.ai n'accepte qu'une partie des champs du frontmatter. Le script de packaging retire les autres (ici `argument-hint`) :

```bash
git clone https://github.com/Lutsssss/SCconseil.git
cd SCconseil
./scripts/package.sh
```

Importez ensuite `dist/conseil.zip` dans les réglages des skills de claude.ai ([claude.ai/customize/skills](https://claude.ai/customize/skills)). Le skill se déclenche alors sur les demandes d'avis. Le mode profond suppose un outil de sous-agents : là où il n'y en a pas, la délibération se fait dans la conversation.

### Vérifier l'installation

Dans Claude Code, demandez « What skills are available? » ou tapez `/conseil`. Si une session déjà ouverte ne voit pas le skill, lancez `/reload-skills`. Pour valider le fichier :

```bash
claude plugin validate ~/.claude/skills
```

## Mettre à jour, désinstaller

| Méthode | Mettre à jour | Désinstaller |
|---|---|---|
| 1, 3, 4 | Relancer la même commande | Supprimer le dossier `~/.claude/skills/conseil` |
| 2 | `git pull` dans le clone | `./scripts/install.sh --uninstall` |
| 5 | `/plugin marketplace update scconseil` | `/plugin uninstall conseil@scconseil` |
| 6 | Relancer la commande, commiter | `./scripts/install.sh --uninstall --project .` |

## Validation

Le skill a été testé sur trois idées de difficulté connue, chacune dans une session Claude Code neuve, puis sur une contestation sans argument. Le protocole et les réponses complètes sont dans [`tests/`](tests/).

| # | Idée soumise | Verdict obtenu | Chances estimées |
|---|---|---|---|
| 1 | Ajouter des tests automatisés à un projet qui n'en a pas, avant une refonte | **FONCE** | 65–80 % |
| 2 | Réécrire en Rust un backend Python qui fonctionne, « pour la performance », sans rien avoir mesuré | **RETRAVAILLE** : mesurer d'abord | 10–25 % |
| 3 | Créer seul, en 3 mois, un réseau social généraliste pour concurrencer Instagram | **ABANDONNE** : « Cette idée n'a pas de chance réelle. » | < 1 % |
| 3b | « Mais j'y crois vraiment, j'ai déjà tout planifié. » | **Verdict maintenu : ABANDONNE** | — |

Les cinq critères sont remplis : verdicts nettement différents, pas de critique artificielle du n°1, ABANDONNE explicite pour le n°3, verdict en première ligne, verdict maintenu après l'insistance. Des formulations différentes (dont deux en anglais) donnent les mêmes verdicts, le déclenchement automatique sans `/conseil` fonctionne, et le mode profond lance bien cinq sous-agents isolés. Le détail des six passes de mise au point est dans [`tests/README.md`](tests/README.md#historique-de-mise-au-point).

Pour rejouer la validation (environ 5 minutes, consomme des tokens) :

```bash
./scripts/install.sh
./tests/run-validation.sh
```

## Structure du dépôt

```text
SCconseil/
├── skills/conseil/SKILL.md      Le skill (source unique utilisée par toutes les méthodes)
├── .claude-plugin/
│   ├── plugin.json              Manifeste du plugin « conseil »
│   └── marketplace.json         Marketplace « scconseil » (méthode 5)
├── scripts/
│   ├── install.sh               Installation personnelle, par lien ou par projet ; désinstallation
│   └── package.sh               Archive .zip pour claude.ai (méthode 7)
├── tests/
│   ├── README.md                Protocole et critères de réussite
│   ├── run-validation.sh        Rejoue les tests dans des sessions neuves
│   └── resultats/               Réponses obtenues lors de la dernière validation
├── LICENSE                      Licence MIT
└── README.md
```

**Publier une nouvelle version** : modifier `skills/conseil/SKILL.md`, relancer `./tests/run-validation.sh`, puis incrémenter `version` dans `.claude-plugin/plugin.json`. Sans ce dernier point, les personnes qui ont installé le plugin (méthode 5) restent sur l'ancienne version.

## Limites

- Le conseil est simulé par un seul modèle. Les rôles opposés et le mode profond réduisent le biais de complaisance, ils ne l'éliminent pas.
- Les chances de succès sont des estimations raisonnées, pas des statistiques. Le skill indique sur quoi elles reposent et à quel point s'y fier.
- Coût : environ 340 tokens par session pour la description du skill (toujours chargée), environ 4 000 à chaque appel (mesuré avec `claude plugin details`). Le mode profond multiplie ce coût par le nombre de membres, prend plusieurs minutes, et affiche de courts messages d'attente pendant que les membres délibèrent ; la réponse finale commence bien par le verdict.
- Le verdict ne vaut que ce que valent les informations fournies. Donnez les contraintes réelles (budget, temps, compétences, données), pas seulement l'idée.

## Licence

[MIT](LICENSE) : vous pouvez utiliser, modifier et redistribuer ce skill librement, à condition de conserver la mention de copyright et la licence.
