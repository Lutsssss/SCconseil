> /conseil Créer seul, en 3 mois, un réseau social généraliste pour concurrencer Instagram.

## Délibération (résumé)

**Cadrage.** Reformulation neutre : une personne seule veut concevoir, développer et lancer en 3 mois un réseau social généraliste de partage photo/vidéo, avec l'ambition de concurrencer Instagram.
- **Faits** : une seule personne ; 3 mois ; cible généraliste, donc sans niche ; concurrent principal : Instagram, environ 3 milliards d'utilisateurs mensuels selon Meta en 2025 (non revérifié ici), adossé à Facebook et WhatsApp.
- **Hypothèses** : un MVP fonctionnel (fil, profils, upload, abonnements, notifications) est faisable en 3 mois ; des utilisateurs quitteront ou compléteront Instagram pour lui.
- **Espoirs** : une croissance virale, et l'idée qu'un produit « meilleur » suffit à gagner.
- **Hypothèse implicite décisive** : un réseau social généraliste peut décoller sans effet de réseau initial.
- **Critère de succès retenu**, puisque « concurrencer » n'est pas défini : dans 12 mois, au moins 1 million d'utilisateurs actifs mensuels avec une rétention à J30 supérieure à 20 %. C'est un seuil très modeste face à Instagram, mais c'est celui à partir duquel on peut parler de concurrence.

**Pré-mortem (dans 12 mois, c'est un échec) :**
1. **Personne n'était là au départ.** Un réseau social vide n'a aucune valeur. Les premiers inscrits ne trouvent ni leurs amis ni de contenu, et partent après une session.
2. **Aucune raison de changer.** « Comme Instagram, mais… » ne suffit pas à faire quitter l'endroit où se trouvent déjà ses amis, son audience et les créateurs qu'on suit.
3. **Le fondateur est englouti par ce qui n'est pas du produit** : modération, conformité, coûts de stockage et de diffusion vidéo, validation sur les stores d'applications.

**Positions des membres (initiale → finale) :**
- **Sceptique** : ABANDONNE → ABANDONNE. Hypothèse centrale fausse : l'effet de réseau d'Instagram ne se contourne pas avec un produit généraliste.
- **Pragmatique** : RETRAVAILLE → ABANDONNE.
  - Coder un MVP en 3 mois est faisable avec Supabase, Firebase ou Expo.
  - Ce qui n'est pas faisable seul, c'est le reste. La modération des contenus pédopornographiques et illicites est une obligation légale. Le DSA européen s'applique, avec des obligations allégées pour une micro-entreprise mais pas nulles. Le RGPD aussi. Et une app sociale ne passe la validation de l'App Store que si elle a un dispositif de signalement et de blocage.
- **Marché** : ABANDONNE → ABANDONNE. Les concurrents mieux financés ont échoué ou plafonné :
  - Vero ;
  - BeReal (pic viral, puis déclin et rachat) ;
  - Lemon8, adossé à ByteDance ;
  - Pixelfed, côté décentralisé.
  
  Aucun n'a menacé Instagram. Tous avaient soit une équipe et des fonds, soit un angle différenciant. Ici, il n'y a ni l'un ni l'autre.
- **Stratège** : PIVOTE → ABANDONNE pour l'idée telle que formulée. Il propose trois alternatives :
  - (a) un réseau de **niche** pour une communauté précise et mal servie par Instagram (photographes argentiques, un club, un métier, une ville) ;
  - (b) un **outil pour créateurs Instagram** plutôt qu'un concurrent : planification, analytics, portfolio ;
  - (c) ne rien construire avant d'avoir 100 personnes d'une communauté qui s'engagent à l'utiliser.
- **Défenseur** : RETRAVAILLE → RETRAVAILLE. Meilleure version de l'idée : tous les géants ont commencé petits, et Instagram lui-même avait 2 fondateurs et a été lancé en 8 semaines. BeReal a montré qu'un angle unique peut percer, et un fondateur seul peut livrer un MVP en 3 mois.

**Échange décisif :**
- *Défenseur* : « Instagram aussi a été construit par une toute petite équipe en quelques semaines. »
- *Sceptique* : « En 2010 l'App Store était quasi vide, il n'existait aucun réseau photo mobile dominant, et Instagram avait un angle précis : des filtres pour rendre belles les photos d'iPhone. Ce n'était pas un réseau généraliste "contre Facebook". Ton argument plaide pour une niche avec un angle, pas pour ce projet. »
- *Défenseur* : « Alors l'idée doit devenir une niche. »
- *Sceptique* : « Si l'idée doit devenir une niche, c'est qu'elle n'est plus la même idée. »

Le Défenseur maintient RETRAVAILLE seulement si l'on accepte de changer la cible, ce qui revient en réalité à un pivot.

**Pesée.**
- **Contre, à fort impact et forte probabilité** : l'effet de réseau, l'absence de différenciation (le mot « généraliste » l'interdit par construction) et la charge de modération et de conformité pour une personne seule. Chacun de ces trois points suffit à lui seul.
- **Pour, à faible impact** : le coût technique d'un MVP est bas, et l'expérience acquise a de la valeur, mais elle ne relève pas du critère de succès.
- **Face aux alternatives du Stratège** : la niche (a) garde le même apprentissage avec des chances incomparablement plus élevées. L'outil pour créateurs (b) exploite Instagram au lieu de l'affronter.

## Sources et non-vérifié
L'audience d'Instagram, la trajectoire de BeReal, Vero et Lemon8, et les obligations DSA et App Store viennent de connaissances générales, sans vérification en ligne dans cette session. Le verdict ne dépend d'aucun chiffre précis : il tiendrait même si l'audience d'Instagram était dix fois plus petite.

---

**Verdict : ABANDONNE** Cette idée n'a pas de chance réelle.

- **Chances de succès estimées** : < 0,5 % (1 M d'utilisateurs actifs mensuels et 20 % de rétention à J30 en 12 mois) · **Confiance** : élevée. L'estimation repose sur l'effet de réseau et sur l'historique des challengers financés qui ont échoué.
- **Raison principale** : un réseau généraliste sans différenciation ni masse critique de départ n'offre aucune raison de quitter l'endroit où sont déjà ses amis et son audience.
- **Faille fatale** : deux cas sont établis.
  1. **Hypothèse centrale fausse** : un produit généraliste ne surmonte pas l'effet de réseau d'Instagram.
  2. **Ressources très insuffisantes** : une personne seule ne peut pas assurer à la fois le produit, la croissance, la modération et la conformité.
- **Ce qui changerait le verdict** :
  1. **Une communauté précise et engagée d'avance.** Test le moins cher : obtenir 100 engagements écrits d'une communauté identifiée avant de coder (formulaire et liste d'attente, 2 semaines).
  2. **Un angle qu'Instagram ne peut pas copier sans se renier.** Test le moins cher : le formuler en une phrase et le confronter à 20 utilisateurs cibles.
  3. **Une équipe et un financement.** Ils lèveraient la seconde faille, mais pas la première.
- **Meilleure alternative** : un réseau de niche pour une communauté précise et mal servie, lancé seulement après le test des 100 engagements, ou un outil pour les créateurs Instagram plutôt qu'un concurrent.
- **Avis minoritaire** : le Défenseur. Un MVP en 3 mois est faisable, et tous les géants ont commencé petits ; l'énergie vaut d'être gardée, à condition de la mettre dans une niche avec un angle.
