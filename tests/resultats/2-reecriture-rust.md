> /conseil Réécrire en Rust notre backend Python, qui fonctionne, pour la performance. On n'a rien mesuré.

**Verdict : RETRAVAILLE**

- **Chances de succès estimées** : 10–25 % si vous lancez la réécriture complète tout de suite. Ici, le succès veut dire un gain de performance mesurable et utile (latence, coût d'infrastructure, débit), obtenu sans régression ni dérapage majeur du planning. **Confiance** : moyenne. L'estimation repose sur trois choses : ce qu'on observe en général sur les réécritures complètes de systèmes qui fonctionnent, le fait que la plupart des backends web sont limités par les I/O (base de données, réseau, appels externes) plutôt que par le CPU, et l'absence totale de mesure de votre côté. Je n'ai pas vu votre code : le dossier de travail est vide. Tout ce qui concerne votre backend reste donc une hypothèse.
- **Raison principale** : vous voulez corriger un problème de performance que personne n'a constaté, avec la solution la plus chère possible, sans savoir où part le temps.
- **Faille fatale** : la prémisse « Python est notre goulot » n'a pas été vérifiée. Si le temps part dans les requêtes SQL, le réseau ou des appels tiers, une réécriture en Rust coûte des mois et ne fait presque rien gagner aux utilisateurs.
- **Ce qui changerait le verdict** :
  1. **Un profil en production ou en charge réaliste** montrant que le CPU passé dans le code Python représente la majorité du temps de réponse sur les chemins critiques. Moyen le moins cher : py-spy sur un worker en production, ou les traces de votre APM, pendant 1 à 2 jours. Si ce profil le montre, on passe à FONCE SOUS CONDITIONS, mais pour une réécriture ciblée de ces chemins, pas forcément du backend entier.
  2. **Un besoin chiffré** : un SLO non tenu, une facture d'infrastructure qui pèse, un pic de charge prévu que l'architecture actuelle ne tiendra pas. Moyen le moins cher : relire les métriques et la facture existantes. Sans besoin chiffré, même un gain réel ne justifie pas le coût.
  3. **Un prototype Rust du point chaud le plus coûteux**, via PyO3 ou en service séparé, qui donne au moins un facteur 3 de bout en bout et pas seulement en microbenchmark. Comptez 1 à 2 semaines de travail.
- **Meilleure alternative** :
  1. Mesurer d'abord.
  2. Corriger ce que la mesure montre : requêtes N+1, index manquants, cache, I/O asynchrones, sérialisation, nombre de workers.
  3. Si un point chaud CPU reste ensuite, le réécrire seul en Rust (extension PyO3 ou micro-service).
  
  Vous gardez le système qui marche, et le Rust ne va que là où il rapporte.
- **Avis minoritaire** : le Défenseur. Si le backend est réellement limité par le CPU (calcul, parsing, traitement de données en masse) et que l'équipe maîtrise déjà Rust, une réécriture peut diviser l'infrastructure par 5 à 10 et réduire la latence de queue (p99). Il y a aussi des bénéfices secondaires comme le typage strict et la sûreté mémoire. Mais cette thèse ne tient qu'après la mesure n° 1, pas à sa place.

---

### Délibération (résumé)

**Cadrage**
- *Faits* : le backend Python fonctionne. Rien n'a été mesuré.
- *Hypothèses* : Python est le goulot. Rust apportera un gain visible. L'équipe sait livrer en Rust.
- *Espoirs* : « ce sera plus rapide », et ce gain vaudra le coût.
- *Hypothèse implicite* : la performance est aujourd'hui un problème. Rien ne l'indique.
- *J'ai supposé le cas le plus probable* : un backend web ou API classique, sans incident de performance identifié.

**Pré-mortem (dans 12 mois, c'est un échec)**
1. Le temps de réponse était dominé par la base de données et le réseau. La version Rust n'est que marginalement plus rapide.
2. La réécriture a pris 2 à 3 fois plus longtemps que prévu. Les deux versions ont coexisté, et les fonctionnalités ont été gelées pendant ce temps.
3. Des régressions sont apparues : des comportements implicites de l'ancien code ont été perdus, et la couverture de tests était insuffisante pour servir de spécification.

**Positions (initiale → finale)**
- Sceptique : ABANDONNE → RETRAVAILLE. Le goulot n'est pas prouvé, mais il peut l'être en quelques jours. L'abandon ne serait justifié que si le profil montre des I/O dominantes.
- Pragmatique : RETRAVAILLE → RETRAVAILLE. Il faudrait des mois pour revenir à parité de fonctionnalités, plus le coût de recrutement ou de montée en compétence sur Rust et une période de double maintenance.
- Architecte : PIVOTE → RETRAVAILLE. Profiler, puis optimiser chirurgicalement. Seul un profil CPU-bound le ferait accepter une réécriture plus large.
- Stratège : PIVOTE → PIVOTE. Il compare trois options : ne rien faire (la performance n'est pas un problème avéré), optimiser en Python après profilage, ou une extension Rust ciblée. Les trois battent la réécriture complète en coût par unité de gain.
- Défenseur : FONCE SOUS CONDITIONS → FONCE SOUS CONDITIONS, à condition que le profil soit CPU-bound et que l'équipe maîtrise Rust.

**Échange décisif**
- *Défenseur* : « Rust est 10 à 50 fois plus rapide que Python. Le gain est garanti. »
- *Architecte* : « Sur du code limité par le CPU, oui. Mais si 80 % d'une requête de 200 ms se passent à attendre PostgreSQL, accélérer infiniment les 20 % restants fait passer la requête de 200 à 160 ms. C'est la loi d'Amdahl. »
- *Défenseur* : « Alors mesurons. Si c'est CPU, j'ai raison. »
- *Président* : « Donc tout le monde est d'accord sur l'étape suivante, et ce n'est pas la réécriture. »

**Pesée**
- Côté coût : des mois de travail certains, un risque élevé de régression, et l'arrêt du développement de fonctionnalités pendant la réécriture.
- Côté gain : il est incertain, il dépend d'une mesure qui coûte quelques jours, et une solution ciblée permet de l'obtenir en grande partie.
- Conclusion : l'objectif « être plus performant » peut être légitime, mais l'ordre des étapes est inversé. La mesure doit venir avant la réécriture.
