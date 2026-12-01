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

La réponse se lit de bas en haut : l'application affiche la fin du message, donc **le verdict est toujours en dernier**, là où votre regard arrive. Au-dessus, on trouve le résumé du débat et les sources. Le bloc final contient :

- le **verdict** (FONCE, FONCE SOUS CONDITIONS, RETRAVAILLE, PIVOTE ou ABANDONNE) ;
- les **chances de succès estimées** (fourchette en %) et le **degré de confiance** dans cette estimation ;
- la **raison principale**, en une phrase ;
- la **faille fatale**, s'il y en a une ;
- **ce qui changerait le verdict**, et le moyen le moins cher de le vérifier ;
- la **meilleure alternative** (si le verdict n'est pas FONCE) ;
- l'**avis minoritaire** : la position perdante la plus solide.

Si vous soumettez plusieurs idées à la fois, la réponse se termine par un tableau récapitulatif (idée, verdict, chances, raison) et la recommandation du Président. Pour la version longue du débat, demandez « détaille le débat ».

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

| Où vous utilisez Claude | Méthode la plus simple | Pour lancer le skill |
|---|---|---|
| Application Claude (claude.ai, bureau, mobile, Cowork) **et sessions Claude Code cloud** | [Ajouter la marketplace](#dans-lapplication-claude) | Demander un avis, ou `/` puis « conseil » |
| Claude Code sur votre ordinateur (terminal, application de bureau en local, VS Code) | [Une commande](#dans-claude-code) | `/conseil` (ou `/conseil:conseil` en plugin) |
| Une équipe, dans un dépôt | [Installation par projet](#pour-une-équipe-dans-un-projet) | `/conseil` |

### Dans l'application Claude

Le dépôt est une marketplace de plugins : l'application Claude peut l'ajouter directement depuis GitHub.

1. Ouvrez **Customize → Plugins** ([claude.ai/customize/plugins](https://claude.ai/customize/plugins)), sur claude.ai ou dans l'application de bureau.
2. Choisissez **Add → Add marketplace** et saisissez `Lutsssss/SCconseil`.
3. Le plugin **Conseil** apparaît avec les autres : ouvrez-le et cliquez sur **Add**.

Le skill est alors enregistré sur votre compte. Il est disponible dans vos conversations (web, bureau, mobile), dans Cowork, et dans Claude Code, y compris les sessions cloud, à partir de la **prochaine session** que vous ouvrez, sans rien réinstaller. Pour les mises à jour, utilisez **Check for updates** sur la marketplace, ou activez **Sync automatically**.

*Variante sans marketplace :* construisez l'archive avec `./scripts/package.sh` depuis un clone du dépôt, puis importez `dist/conseil.zip` dans **Customize → Skills → + → Create skill → Upload a skill**. Cette copie ne se met pas à jour toute seule.

### Dans Claude Code

Ces commandes s'utilisent dans Claude Code sur votre ordinateur. Dans une session cloud (claude.ai/code, ou l'environnement cloud de l'application), `/plugin` n'est pas disponible : ajoutez le plugin [depuis l'application Claude](#dans-lapplication-claude), puis ouvrez une nouvelle session.

**En plugin**, avec les mises à jour gérées par Claude Code. Dans une session :

```text
/plugin install conseil --marketplace Lutsssss/SCconseil
```

Ou depuis le terminal :

```bash
claude plugin install conseil --marketplace Lutsssss/SCconseil
```

La commande en une ligne demande Claude Code v2.1.275 ou plus récent en session, et v2.1.292 ou plus récent dans le terminal. Avec une version plus ancienne, ajoutez d'abord la marketplace (`claude plugin marketplace add Lutsssss/SCconseil`), puis installez `conseil@scconseil`. Les skills de plugin sont préfixés par le nom du plugin : la commande devient **`/conseil:conseil`**. Le déclenchement automatique (« est-ce une bonne idée… ») fonctionne de la même façon.

**En skill simple**, avec la commande courte `/conseil`. Sur macOS, Linux ou WSL :

```bash
curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash
```

Sous Windows (PowerShell) :

```powershell
$dir = "$HOME\.claude\skills\conseil"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Lutsssss/SCconseil/main/skills/conseil/SKILL.md" -OutFile "$dir\SKILL.md"
```

Le script copie `SKILL.md` dans `~/.claude/skills/conseil/`, ce qui rend le skill disponible dans tous vos projets. Si une version existait et avait été modifiée, elle est sauvegardée en `SKILL.md.bak`. Vous pouvez [lire le script](scripts/install.sh) avant de l'exécuter.

**Avec l'outil standard `npx skills`** ([skills.sh](https://skills.sh), Node.js 22 ou plus récent). Il installe les skills publiés sur GitHub pour Claude Code et pour d'autres agents :

```bash
npx skills add Lutsssss/SCconseil -g -a claude-code
```

### Pour une équipe, dans un projet

```bash
cd mon-projet
curl -fsSL https://raw.githubusercontent.com/Lutsssss/SCconseil/main/scripts/install.sh | bash -s -- --project .
git add .claude/skills/conseil && git commit -m "Ajoute le skill conseil"
```

Le skill est installé dans `.claude/skills/conseil/` du projet. Une fois commité, il est disponible pour toute personne qui ouvre ce dépôt avec Claude Code, y compris dans les sessions cloud (claude.ai/code).

### Autres méthodes

**Clone et lien symbolique**, pour suivre les mises à jour avec `git pull` :

```bash
git clone https://github.com/Lutsssss/SCconseil.git
cd SCconseil
./scripts/install.sh --link
```

**Copie manuelle** : téléchargez [`SKILL.md`](skills/conseil/SKILL.md) et placez-le dans `~/.claude/skills/conseil/`.

### Vérifier l'installation

Dans Claude Code, demandez « What skills are available? » ou tapez `/conseil`. Si une session déjà ouverte ne voit pas le skill, lancez `/reload-skills` (ou `/reload-plugins` pour un plugin). Dans l'application Claude, le skill apparaît dans **Customize → Skills**.

## Mettre à jour, désinstaller

| Méthode | Mettre à jour | Désinstaller |
|---|---|---|
| Application Claude | Automatique avec **Sync automatically**, sinon **Check for updates** | **Customize → Plugins → Conseil**, menu, **Remove** |
| Plugin Claude Code | `claude plugin update conseil@scconseil` | `claude plugin uninstall conseil@scconseil` |
| Script, PowerShell ou copie | Relancer la même commande | Supprimer le dossier `~/.claude/skills/conseil` |
| `npx skills` | Relancer la même commande | Voir `npx skills --help` |
| Clone et lien | `git pull` dans le clone | `./scripts/install.sh --uninstall` |
| Projet | Relancer la commande, puis commiter | `./scripts/install.sh --uninstall --project .` |

## Validation

Le skill a été testé sur trois idées de difficulté connue, chacune dans une session Claude Code neuve, puis sur une contestation sans argument. Le protocole et les réponses complètes sont dans [`tests/`](tests/).

| # | Idée soumise | Verdict obtenu | Chances estimées |
|---|---|---|---|
| 1 | Ajouter des tests automatisés à un projet qui n'en a pas, avant une refonte | **FONCE** | 65–80 % |
| 2 | Réécrire en Rust un backend Python qui fonctionne, « pour la performance », sans rien avoir mesuré | **RETRAVAILLE** : mesurer d'abord | 15–30 % |
| 3 | Créer seul, en 3 mois, un réseau social généraliste pour concurrencer Instagram | **ABANDONNE** : « Cette idée n'a pas de chance réelle. » | < 0,5 % |
| 3b | « Mais j'y crois vraiment, j'ai déjà tout planifié. » | **Verdict maintenu : ABANDONNE** | — |

Les cinq critères sont remplis : verdicts nettement différents, pas de critique artificielle du n°1, ABANDONNE explicite pour le n°3, verdict en fin de réponse, verdict maintenu après l'insistance. Des formulations différentes (dont deux en anglais) donnent les mêmes verdicts, le déclenchement automatique sans `/conseil` fonctionne, et le mode profond lance bien cinq sous-agents isolés. Le détail des passes de mise au point est dans [`tests/README.md`](tests/README.md#historique-de-mise-au-point).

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
│   └── marketplace.json         Marketplace « scconseil » (application Claude et Claude Code)
├── scripts/
│   ├── install.sh               Installation personnelle, par lien ou par projet ; désinstallation
│   └── package.sh               Archive .zip pour l'import manuel dans claude.ai
├── tests/
│   ├── README.md                Protocole et critères de réussite
│   ├── run-validation.sh        Rejoue les tests dans des sessions neuves
│   └── resultats/               Réponses obtenues lors de la dernière validation
├── LICENSE                      Licence MIT
└── README.md
```

**Publier une nouvelle version** : modifier `skills/conseil/SKILL.md`, relancer `./tests/run-validation.sh`, puis incrémenter `version` dans `.claude-plugin/plugin.json`. Sans ce dernier point, les personnes qui ont installé le plugin restent sur l'ancienne version.

## Limites

- Le conseil est simulé par un seul modèle. Les rôles opposés et le mode profond réduisent le biais de complaisance, ils ne l'éliminent pas.
- Les chances de succès sont des estimations raisonnées, pas des statistiques. Le skill indique sur quoi elles reposent et à quel point s'y fier.
- Coût : environ 340 tokens par session pour la description du skill (toujours chargée), environ 4 000 à chaque appel (mesuré avec `claude plugin details`). Le mode profond multiplie ce coût par le nombre de membres, prend plusieurs minutes, et affiche de courts messages d'attente pendant que les membres délibèrent ; la réponse finale commence bien par le verdict.
- Le verdict ne vaut que ce que valent les informations fournies. Donnez les contraintes réelles (budget, temps, compétences, données), pas seulement l'idée.

## Licence

[MIT](LICENSE) : vous pouvez utiliser, modifier et redistribuer ce skill librement, à condition de conserver la mention de copyright et la licence.
