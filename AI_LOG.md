# AI_LOG

> Ce fichier est à compléter **par vous**, honnêtement, au fil du projet.
> Pour chaque utilisation significative de l'IA : ce que vous avez demandé,
> ce que l'IA a produit, et ce qui était faux / manquant / à adapter et ce que
> vous avez changé.

## Entrée 1 : première version générée

**Demande** : « Crée l'application décrite dans le brief Travel Explorer et
package-la dans un zip » (brief PDF fourni en entier).

**Production de l'IA (Claude)** : une première version complète du projet
(modèles, services, providers, écrans, widgets, tests, README).

**Points relevés pendant la génération** (déjà corrigés dans le code livré) :
- Les paramètres anonymes `(_, _, _)` ne compilaient pas avec la contrainte
  `sdk: ^3.5.0` (les « wildcards » n'existent qu'à partir de Dart 3.7) :
  remplacés par des noms explicites.
- `tester.pageBack()` ne trouvait pas le bouton retour dans le test de widget :
  remplacé par un tap sur `BackButton`.
- Les API n'étaient pas joignables depuis l'environnement de génération : la
  forme exacte de la réponse REST Countries v5 (`data.objects`, `data.meta.more`)
  a été codée d'après le brief et testée uniquement avec des réponses simulées.

**À vérifier / adapter par moi** :
- [ ] Tester chaque URL dans le navigateur avec ma clé et comparer le JSON réel
      au `Country.fromJson`.
- [ ] Vérifier le comportement réel des erreurs (clé invalide, quota, hors-ligne).
- [ ] Relire chaque fichier et être capable de l'expliquer.
- [ ] …

## Entrée 2

**Demande** :

**Production de l'IA** :

**Ce qui n'allait pas / ce que j'ai changé** :
