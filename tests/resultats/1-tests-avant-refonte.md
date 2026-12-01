> /conseil Ajouter des tests automatisés à notre projet, qui n'en a aucun, avant de lancer la refonte prévue.

**Verdict : FONCE**

- **Chances de succès estimées** : 65–80 % · **Confiance** : moyenne. Je n'ai pas pu regarder votre code : le répertoire de travail est vide. L'estimation vient donc du cas le plus courant, une refonte qui doit garder le comportement fonctionnel, et des retours d'expérience habituels sur ce genre de chantier. Ici, le succès veut dire : au démarrage de la refonte, les 5 à 15 parcours critiques sont couverts par des tests qui tournent en CI, et ces tests détectent au moins une partie des régressions introduites pendant la refonte.
- **Raison principale** : une refonte sans filet ne laisse aucun moyen de prouver que le système fait toujours la même chose. Des tests écrits avant sont le seul moyen peu coûteux de transformer « on pense que ça marche » en « on sait que ça marche ».
- **Faille fatale** : aucune identifiée.
- **Ce qui changerait le verdict** :
  1. **La refonte change volontairement le comportement** (nouveau produit, nouvelle UX, nouvelles règles métier) au lieu de le garder. Les tests de l'ancien système deviennent alors en bonne partie jetables, et le verdict passerait à PIVOTE : on écrirait les tests du nouveau système au fil de la refonte. *Test le moins cher* : lister les 10 parcours principaux et noter pour chacun « identique après refonte : oui / non ». S'il y a surtout des « non », on pivote.
  2. **Le projet n'est pas testable de l'extérieur** : pas d'API, pas d'interface pilotable, effets de bord impossibles à isoler, comme une base partagée ou des systèmes tiers sans bac à sable. *Test le moins cher* : une demi-journée pour écrire un seul test de bout en bout sur le parcours le plus important. Si c'est impossible ou si le test reste instable, il faut d'abord retravailler le plan, en commençant par isoler les dépendances.
  3. **La refonte est déjà engagée à une date ferme, sans marge.** Le gain reste réel, mais il faut limiter les tests à une durée fixe, quelques jours, et non viser une couverture.
- **Points de vigilance** :
  - **Tester au bon niveau.** Les tests doivent passer par ce qui survit à la refonte : API, interface, entrées et sorties, sorties de référence (*golden master*). Des tests unitaires sur des classes qui vont disparaître seront supprimés avec elles. C'est l'erreur qui transforme un bon investissement en travail jeté.
  - **Limiter la durée, ne pas viser un pourcentage de couverture.** Le risque principal est que « d'abord les tests » devienne un projet sans fin qui retarde la refonte. Fixez une durée (ordre de grandeur : 1 à 3 semaines pour un projet moyen) et une liste fermée de parcours critiques.
  - **Figer le comportement actuel, bugs compris.** Ce sont des tests de caractérisation : on enregistre ce que le système fait, pas ce qu'il devrait faire. On corrige les bugs ensuite, séparément, pour ne pas mélanger « régression » et « correction ».
  - **Stabilité.** Des tests de bout en bout qui échouent au hasard sont vite ignorés. Un test instable doit être réparé ou supprimé, pas toléré.
  - **CI dès le premier jour.** Un test qui ne tourne pas automatiquement à chaque changement ne protège rien pendant la refonte.
- **Avis minoritaire** : le Stratège. Selon lui, le vrai risque n'est pas l'absence de tests mais une refonte en un seul bloc. Une refonte progressive, module par module derrière une façade, éventuellement en comparant l'ancien et le nouveau sur le même trafic, réduit davantage le risque que n'importe quel ensemble de tests. Les deux approches vont ensemble. Le Président retient l'idée comme recommandation, mais elle ne remet pas en cause le verdict.

---

**Délibération (résumé)**

*Cadrage*
- **Faits** : le projet n'a aucun test automatisé, et une refonte est prévue.
- **Hypothèses** :
  - la refonte garde l'essentiel du comportement fonctionnel ;
  - le système peut être piloté de l'extérieur ;
  - l'équipe a la compétence de base pour écrire des tests.
- **Espoirs** : que les tests attrapent les régressions de la refonte, et que leur rédaction ne la retarde pas trop.
- **Hypothèse retenue** : refonte technique ou d'architecture à comportement constant, le cas le plus fréquent.

*Pré-mortem : on est dans 12 mois, c'est un échec. Pourquoi ?*
1. Les tests étaient unitaires et collés à l'ancien code, donc supprimés pendant la refonte : le filet a disparu au moment où on en avait besoin.
2. Le chantier tests a duré trois mois en visant un taux de couverture, la refonte a été repoussée ou écourtée, et l'équipe a abandonné les tests.
3. Les tests de bout en bout étaient instables. L'équipe a pris l'habitude de les relancer ou de les ignorer, et ils n'ont rien détecté.

*Positions des membres (initiale → finale)*
- **Sceptique** : RETRAVAILLE → FONCE. Il craignait des tests au mauvais niveau, puis a admis que c'est un risque d'exécution et non un défaut de l'idée. Il voterait PIVOTE si la refonte change le comportement.
- **Pragmatique** : FONCE SOUS CONDITIONS (durée limitée) → FONCE. La durée limitée est une précaution d'exécution, pas une condition au sens strict.
- **Architecte** : FONCE → FONCE. Il insiste sur les tests de caractérisation, les sorties de référence et les tests aux frontières du système.
- **Stratège** : FONCE → FONCE. Alternatives examinées :
  - (a) ne rien faire et tester à la main : moins cher au début, mais aucune garantie contre les régressions ;
  - (b) la version 10 fois plus simple, quelques tests de fumée plus une sortie de référence sur les parcours critiques : c'est en fait la bonne version du plan ;
  - (c) une refonte progressive, qu'il recommande en plus des tests.
- **Défenseur** : FONCE → FONCE. Dans sa meilleure version, l'idée est un filet ciblé, en boîte noire, en CI, sur une durée fixe. Les tests servent aussi de spécification vivante du comportement actuel, souvent mal documenté.

*Échange décisif*
- **Sceptique** : « Des tests écrits sur du code qu'on va jeter, c'est payer deux fois. »
- **Architecte** : « Seulement s'ils testent l'intérieur. En boîte noire, ils survivent à la refonte : c'est même leur seule raison d'être. »
- **Sceptique** : « Alors le plan tient. Mais si la refonte change ce que voit l'utilisateur, ils ne survivent plus. » Ce point est devenu le premier critère de « Ce qui changerait le verdict ».

*Pesée*
- **Gain** : élevé et très probable. Les régressions pendant une refonte sans tests sont la norme, pas l'exception.
- **Coût** : modéré et maîtrisable grâce à la limite de durée.
- **Risques principaux** (mauvais niveau de test, dérive du périmètre) : réels, mais tous évitables par l'exécution.
- **Comparaison** : l'alternative (a) fait gagner du temps au début et coûte plus cher en régressions. La (b) n'est pas une alternative mais la bonne forme du plan. La (c) le complète.

Aucune alternative ne fait nettement mieux, d'où FONCE.
