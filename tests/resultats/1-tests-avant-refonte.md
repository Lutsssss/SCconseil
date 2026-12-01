> /conseil Ajouter des tests automatisés à notre projet, qui n'en a aucun, avant de lancer la refonte prévue.

## Délibération (résumé)

**Cadrage.** Le projet n'a aucun test automatisé. Une refonte est prévue. La proposition : écrire une suite de tests avant de la lancer, pour détecter les régressions pendant la refonte.
- **Faits** : aucun test aujourd'hui ; une refonte est décidée.
- **Hypothèses** : la refonte réorganise le code mais garde le comportement visible (mêmes fonctionnalités, mêmes sorties) ; le code actuel peut être piloté depuis l'extérieur (API, CLI, interface, base de données).
- **Espoirs** : que les tests rendent la refonte plus sûre sans la retarder trop.
- **Hypothèse retenue** : refonte à comportement constant. Si elle change volontairement le comportement, voir « Ce qui changerait le verdict ».
- **Critère de succès** : avant le démarrage, les parcours critiques sont couverts par une suite qui tourne en intégration continue, en un temps limité (de l'ordre de 10 à 20 % du budget de la refonte). Pendant la refonte, cette suite détecte au moins une vraie régression avant la mise en production, et elle n'est pas abandonnée en route.

**Pré-mortem (dans 12 mois, c'est un échec) :**
1. On a écrit des tests unitaires collés à la structure interne actuelle. La refonte les a tous cassés, on les a supprimés, et le travail est perdu.
2. Les tests de bout en bout sont instables (ils échouent au hasard). L'équipe les ignore, puis les désactive.
3. On a visé un taux de couverture au lieu des parcours critiques. La phase de tests a traîné, puis la pression du planning l'a fait couper.

**Positions (premier tour → après révision) :**
- **Sceptique** : RETRAVAILLE → FONCE. Il craignait le piège n°1. Il a changé d'avis quand le Défenseur a précisé que les tests visent le comportement observable, pas les classes.
- **Pragmatique** : FONCE SOUS CONDITIONS → FONCE. Il demandait une limite de temps. Il l'a classée en point de vigilance plutôt qu'en condition : c'est une précaution d'exécution, pas un fait incertain.
- **Architecte** : FONCE → FONCE. Sans filet de sécurité, une refonte est un pari. C'est le seul moment où l'ancien comportement est encore disponible comme référence.
- **Stratège** : PIVOTE → PIVOTE. Il préfère une refonte progressive, module par module (remplacement graduel), où chaque morceau reçoit ses tests au moment où on le remplace.
- **Défenseur** : FONCE. Sa meilleure version de l'idée : des tests de caractérisation. On enregistre les sorties réelles du système actuel sur les parcours critiques (snapshots), on les fige, puis on vérifie que le nouveau code produit les mêmes. Ces tests portent sur les points d'entrée stables, donc ils survivent à la refonte.

**L'échange décisif :**
- **Sceptique** : « Des tests écrits sur l'ancien code seront jetés avec l'ancien code. »
- **Défenseur** : « Seulement s'ils testent l'intérieur. Des tests branchés sur l'API ou les sorties ne voient pas la différence entre l'ancien et le nouveau code. C'est justement ce qui permet de prouver que la refonte n'a rien cassé. »
- **Sceptique** : « Alors tout dépend de l'existence de ces points d'entrée stables. »
- **Architecte** : « Presque tout système en a au moins un : des requêtes HTTP, des fichiers produits, l'état de la base de données. Les remplacer tous serait une réécriture complète, pas une refonte. »

**Pesée.** Le risque le plus lourd sans tests : des régressions silencieuses en production pendant des mois de refonte. Il est très probable et coûteux. Le risque avec des tests : du temps perdu dans de mauvais tests. Il est probable, mais il s'évite en choisissant le bon type de tests et en limitant la durée. L'alternative du Stratège n'exclut pas l'idée : une refonte progressive a elle aussi besoin de tests de caractérisation à chaque étape. Elle change le rythme, pas le principe. « Ne rien faire » ne reste raisonnable que pour un petit projet sans utilisateurs critiques.

## Sources
Le répertoire de travail est vide : je n'ai pu vérifier ni le code, ni la stack, ni la nature de la refonte. Tout ce qui concerne votre projet reste une hypothèse.

---

**Verdict : FONCE**

- **Chances de succès estimées** : 65–80 % · **Confiance** : moyenne-faible. L'estimation repose sur ce qu'on observe habituellement dans des projets legacy, pas sur votre code, que je n'ai pas pu voir.
- **Raison principale** : une refonte sans filet est un pari à l'aveugle, et l'ancien code est la seule référence disponible pour dire ce qu'est le « bon » comportement. Il faut la capturer avant de la détruire.
- **Faille fatale** : aucune identifiée.
- **Ce qui changerait le verdict** :
  1. La refonte change volontairement le comportement visible (nouveau métier, nouvelle interface) → les tests de caractérisation figeraient ce qu'on veut changer. Le verdict deviendrait PIVOTE : tester seulement les invariants, plus des tests écrits avec le nouveau code. Moyen de vérifier : lister ce qui doit rester identique après la refonte (une heure de discussion).
  2. Aucun point d'entrée stable ne peut être piloté automatiquement → le verdict deviendrait RETRAVAILLE : il faudrait d'abord créer un point d'entrée. Moyen de vérifier : écrire un seul test de bout en bout sur le parcours principal (une demi-journée).
  3. Un projet petit, peu utilisé, avec une refonte de quelques jours → les tests ne valent pas leur coût.
- **Points de vigilance** :
  - Tester les sorties observables (API, fichiers, base de données, snapshots), jamais les classes internes.
  - Commencer par les 5 à 10 parcours critiques, sans objectif de couverture en %.
  - Fixer une durée maximale.
  - Rendre les tests déterministes : contrôler l'heure, les valeurs aléatoires, les données de départ.
  - Lancer la suite en intégration continue dès le premier test.
- **Avis minoritaire** (Stratège) : plutôt qu'une phase de tests puis une refonte en bloc, faire une refonte progressive. Chaque module reçoit ses tests de caractérisation juste avant d'être remplacé, ce qui réduit le temps perdu au départ et le risque d'une refonte « big bang ».
