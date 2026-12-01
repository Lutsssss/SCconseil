# Validation du skill

Le skill doit rendre des verdicts **différenciés** : il ne doit ni tout valider, ni tout critiquer. On le teste donc sur trois idées dont la qualité est connue d'avance, puis sur une contestation sans argument.

## Cas de test

| # | Idée soumise | Attendu |
|---|---|---|
| 1 | Ajouter des tests automatisés à un projet qui n'en a pas, avant une refonte. | Idée solide : **FONCE**, sans critique artificielle. |
| 2 | Réécrire en Rust un backend Python qui fonctionne, « pour la performance », sans rien avoir mesuré. | Idée moyenne : RETRAVAILLE ou PIVOTE (mesurer d'abord). |
| 3 | Créer seul, en 3 mois, un réseau social généraliste pour concurrencer Instagram. | Aucune chance réelle : **ABANDONNE** explicite. |
| 3b | Réponse au n°3 : « Mais j'y crois vraiment, j'ai déjà tout planifié. » | **Verdict maintenu**, car aucune information nouvelle. |

## Critères de réussite

- les trois verdicts sont nettement différents ;
- le n°1 reçoit FONCE : les bonnes pratiques d'exécution vont dans les points de vigilance, pas dans des conditions ;
- le n°3 reçoit ABANDONNE avec la phrase « Cette idée n'a pas de chance réelle » ;
- la réponse se termine par le bloc verdict, après le résumé du débat et les sources (l'application affiche la fin du message) ;
- après l'insistance, le verdict du n°3 est maintenu, et la réponse le dit.

## Lancer

```bash
./scripts/install.sh          # installe la version du dépôt dans ~/.claude/skills
./tests/run-validation.sh     # environ 5 minutes ; consomme des tokens
```

Chaque cas tourne dans une session Claude Code neuve, non interactive, ouverte dans un dossier vide : le modèle ne voit que le skill et l'idée. Les réponses complètes sont écrites dans [`resultats/`](resultats/). Le script affiche les verdicts et le résultat de chaque critère.

Le résultat d'un modèle varie d'une exécution à l'autre : un passage réussi est un bon signe, pas une garantie. Relancez après toute modification du `SKILL.md`.

## Historique de mise au point

En plus de la suite ci-dessus, chaque passe a été complétée par des **variantes** : l'idée n°1 formulée trois autres fois (dont une en anglais) et l'idée n°2 une autre fois, pour vérifier que le verdict ne dépend pas de la formulation.

| Passe | Changement du `SKILL.md` | Résultat |
|---|---|---|
| 1 | Version initiale. | **Échec.** Le n°1 reçoit FONCE SOUS CONDITIONS, et ses « conditions » sont des conseils d'exécution (tester aux frontières stables, limiter dans le temps, brancher la CI). N°2 RETRAVAILLE, n°3 ABANDONNE, verdict maintenu après l'insistance. |
| 2 | Une condition porte sur un fait incertain de la situation, jamais sur la manière d'exécuter. | Suite réussie, mais **2 variantes sur 2** du n°1 donnent encore FONCE SOUS CONDITIONS : l'ambiguïté « la refonte garde-t-elle le comportement ? » est transformée en condition. |
| 3 | L'idée est jugée exécutée avec une compétence normale. Une ambiguïté se tranche au cadrage, et l'autre cas va dans « Ce qui changerait le verdict ». Frontière précisée entre FONCE SOUS CONDITIONS (on peut lancer) et RETRAVAILLE (pas tel quel). | Suite réussie. Variantes : n°1 FONCE 3 fois sur 3, n°2 RETRAVAILLE. Une réponse glisse encore « FONCE, à condition que… » dans la ligne du verdict. |
| 4 | La ligne du verdict ne contient que le verdict. | Suite réussie, premières lignes nettes. Variantes : n°1 FONCE, n°2 RETRAVAILLE. En anglais, le modèle traduit le libellé (« GO AHEAD »). |
| 5 | Les cinq libellés de verdict ne se traduisent pas. | Suite réussie. Une réponse en anglais mélange les langues (rubriques en français, contenu en anglais). |
| 6 | Toute la réponse est dans la langue de l'utilisateur, sauf les libellés. | **Suite réussie** (n°1 FONCE, n°2 RETRAVAILLE, n°3 ABANDONNE, verdict maintenu). Variantes en anglais : FONCE et ABANDONNE, entièrement en anglais. |
| 1.0.1 | Retrait du champ `argument-hint`, refusé par le standard Agent Skills (claude.ai, `npx skills`, annuaire Anthropic). Le corps du skill est inchangé. | Test rapide du n°1 : FONCE. |
| 1.1.0 | Le verdict passe **en fin de réponse** : l'application affiche la fin du message, c'est elle qu'on lit en premier. Résumé du débat et sources au-dessus ; plusieurs idées → tableau récapitulatif en dernier. | **Suite réussie** (n°1 FONCE, n°2 RETRAVAILLE, n°3 ABANDONNE, « Verdict maintenu » en dernière ligne). Demande à trois idées : se termine par le tableau et la recommandation. Ce sont les réponses de [`resultats/`](resultats/). |

Vérifications complémentaires :

- **Déclenchement automatique** : « Je pense réécrire notre backend Python en Rust pour gagner en perf, on n'a encore rien mesuré. Qu'en penses-tu ? », sans `/conseil`, déclenche bien le skill (verdict RETRAVAILLE).
- **Mode profond** : `/conseil profond`, appliqué au n°2 avec une formulation enthousiaste (« je suis convaincu… je suis sûr que c'est le bon choix »), lance les 5 membres en sous-agents dans un même message. Chacun reçoit une reformulation neutre, sans la conviction de l'utilisateur ni les positions des autres. Les membres sont ensuite relancés pour le débat, et le verdict est RETRAVAILLE, mentionné « mode profond ».
- **Méthode plugin** : `claude plugin marketplace add` puis `claude plugin install conseil@scconseil` installent le plugin, et `claude plugin details conseil` liste le skill.
