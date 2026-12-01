> /conseil Réécrire en Rust notre backend Python, qui fonctionne, pour la performance. On n'a rien mesuré.

## Délibération (résumé)

**Cadrage.** Proposition reformulée : remplacer un backend Python qui fonctionne par une réécriture complète en Rust, pour gagner en performance, sans aucune mesure préalable.
- **Faits** : le backend fonctionne. Aucune mesure n'existe (ni latence, ni débit, ni coût d'infrastructure, ni profil d'exécution).
- **Hypothèses** : la performance pose un problème ; ce problème vient du langage Python (CPU, GIL) et non de la base de données, du réseau, des requêtes N+1, de la sérialisation ou de l'architecture ; l'équipe sait écrire et maintenir du Rust en production.
- **Espoirs** : « Rust est plus rapide, donc le produit le sera aussi ».
- **Critère de succès observable** : dans 12 mois, un gain mesuré sur une métrique qui compte (latence p95/p99, coût d'infrastructure, débit au pic), obtenu sans régression fonctionnelle et pour un coût inférieur au gain.
- Le répertoire de travail est vide, donc je n'ai vu aucun code. Je délibère avec l'hypothèse la plus probable : un backend web/API classique, dont le temps passe surtout en entrées/sorties (base de données, appels réseau).

**Pré-mortem : on est dans 12 mois, c'est un échec. Pourquoi ?**
1. Le goulot était la base de données ou le réseau. La version Rust répond aussi lentement, car elle attend les mêmes requêtes SQL.
2. La réécriture a pris 3 à 5 fois le temps prévu. Pendant ce temps, il a fallu maintenir deux bases de code et le produit n'a reçu aucune nouvelle fonctionnalité.
3. Des comportements implicites du code Python (cas limites, bugs dont des clients dépendent) ont été perdus. Les régressions ont coûté plus cher que le gain.

**Les membres (position initiale → position finale)**
- **Sceptique** : ABANDONNE → RETRAVAILLE. La faille est qu'on ne sait pas s'il existe un problème de performance, ni où il se trouve. Il a bougé parce que cette hypothèse se vérifie en quelques jours, elle n'est pas impossible à vérifier.
- **Pragmatique** : ABANDONNE → RETRAVAILLE. Une réécriture complète, c'est des mois, deux systèmes à faire tourner en parallèle, et une montée en compétence Rust (borrow checker, écosystème async) si l'équipe ne la maîtrise pas déjà.
- **Architecte / Exploitation** : RETRAVAILLE → RETRAVAILLE. Dans un backend dominé par les entrées/sorties, le temps passe à attendre, pas à calculer. Les leviers habituels (index, cache, requêtes groupées, pool de connexions, async, nombre de workers) rapportent souvent plus que le changement de langage, pour une fraction du coût.
- **Stratège** : PIVOTE → RETRAVAILLE. Il propose trois alternatives : (a) ne rien faire tant qu'aucune plainte ni aucun coût ne le justifie ; (b) mesurer, puis optimiser en Python ; (c) si le profil montre un point chaud CPU, le réécrire seul en Rust via PyO3/maturin et garder le reste en Python.
- **Défenseur** : FONCE SOUS CONDITIONS → RETRAVAILLE. Il a construit la meilleure version de l'idée : un service CPU-bound (parsing, calcul, sérialisation lourde) avec un coût serveur important, où Rust divise la facture et stabilise la latence p99 (pas de garbage collector, faible empreinte mémoire). Ce cas existe vraiment. Il a reconnu qu'on ne peut pas savoir si on s'y trouve sans mesurer.

**Échange décisif**
- *Défenseur* : « Rust est souvent 10 à 50 fois plus rapide que Python sur du code CPU. Même sans mesure, le gain est presque garanti. »
- *Architecte* : « Plus rapide sur la part CPU. Si une requête de 120 ms passe 100 ms à attendre PostgreSQL, diviser les 20 ms restantes par 20 fait gagner environ 19 ms. Avec des mois de travail, on gagne 15 %, peut-être. »
- *Défenseur* : « Et si le profil montre l'inverse, 80 % de CPU ? »
- *Architecte* : « Alors on réécrit ces 80 % en Rust via PyO3, en quelques semaines, sans toucher au reste. La réécriture complète ne bat ce scénario dans aucun cas. »

Le Défenseur maintient un seul point : si le profil montrait un service entièrement CPU-bound, petit et stable, la réécriture complète redeviendrait défendable.

**Pesée.**
- Le contre le plus lourd, à la fois probable et à fort impact : l'origine du problème n'est pas identifiée, et pour un backend typique la probabilité que le langage soit le goulot est faible.
- Le second contre : le coût et le risque élevés d'une réécriture complète d'un système qui fonctionne.
- Le pour existe mais reste conditionnel : un gain réel si la charge est CPU-bound.
- Face aux alternatives, « profiler, puis optimiser ou réécrire seulement le point chaud » obtient la quasi-totalité du gain possible pour 5 à 20 % du coût, dans tous les scénarios. Le problème de fond n'est donc pas Rust. C'est l'ordre des étapes : on choisit la solution avant de connaître le problème.

**Sources et limites.** Aucun code n'était disponible (répertoire vide). Les ordres de grandeur (part des entrées/sorties dans un backend web, écarts de vitesse entre Python et Rust) viennent de connaissances générales, pas d'une mesure sur votre système.

---

**Verdict : RETRAVAILLE**

- **Chances de succès estimées** : de 15 à 30 % pour la réécriture complète telle que proposée · **Confiance** : moyenne. L'estimation repose sur le profil typique d'un backend web dominé par les entrées/sorties. Votre code n'a pas été vu.
- **Raison principale** : on ne sait ni s'il existe un problème de performance, ni où il se trouve. Une réécriture complète est la solution la plus chère à un problème non mesuré.
- **Faille fatale** : aucune n'est établie. La faille centrale est soupçonnée : il est probable que le langage ne soit pas le goulot. Elle se tranche par la mesure.
- **Ce qui changerait le verdict** :
  1. Un profil en production (py-spy, quelques heures) qui montre une majorité du temps en CPU dans du code Python, et pas en attente de la base de données ou du réseau. Dans ce cas, le verdict passe à FONCE SOUS CONDITIONS pour une réécriture ciblée.
  2. Un coût mesuré : une facture d'infrastructure, une latence p95/p99 hors objectif ou un SLA manqué, chiffrés en euros ou en clients perdus. Il suffit d'un export de facture et d'un tableau de bord APM.
  3. Un prototype Rust du point chaud (PyO3, environ une semaine) qui démontre le gain réel de bout en bout.
- **Meilleure alternative** : fixer une cible chiffrée (par exemple p95 < X ms), puis instrumenter (APM/OpenTelemetry), profiler et corriger d'abord les causes bon marché (requêtes, index, cache, async). Si un point chaud CPU persiste, le réécrire seul en Rust via PyO3/maturin et garder le reste en Python.
- **Avis minoritaire** : le Défenseur. Si la mesure révèle un service petit, stable et majoritairement CPU-bound, avec un coût serveur significatif, la réécriture complète en Rust peut être rentable et plus simple à maintenir qu'un hybride Python/Rust.
