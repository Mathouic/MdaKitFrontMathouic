# Exemple de bout en bout : le domaine Catalog, de zéro

> Étape 5 du simulateur (2026-12-02). La chaîne entière (`refresh-dal`, `refresh-bll`,
> `refresh-backend-mock`, `refresh-front`) est appliquée d'un coup à un répertoire vide,
> `CatalogFrontMda_Lab-2`, puis l'application produite tourne en **production sur
> PostgreSQL** et sur le **mock**, sans aucune retouche à la main. Le laboratoire
> `CatalogFrontMda_Lab-1`, qui a vécu les étapes 1 à 4 bis, sert de témoin.

## 1. Les entrées

| Entrée | Contenu |
|---|---|
| `XMI/front/PIM.xmi` | Le domaine `Catalog`, la feature `Product` (`ProductList`, `ProductDetail`, `ProductForm`) et la référence `Category`, agrégée par le formulaire (combobox facultative) |
| `XMI/dal/PimCatalog.xmi` | 9 classes persistantes en 3 packages (`gnl`, `variante`, `prix`) |
| `XMI/correspondances/` | `ProductMapper.map`, `CategoryMapper.map` |
| `generation.conf` | Les trois répertoires de `generation` sur `CatalogFrontMda_Lab-2` |

Depuis le 2026-12-02 (après cet exemple), les deux PIM ne sont plus deux fichiers : ils sont
dans le **modèle unique** `XMI/<modèle>.xmi`, exporté de Modelio avec le PSM du front
(`Frontend`), et désigné par `sources.xmi` (`14-reverse-xmi.md`). Leur contenu est le même.

Avertissements rappelés à chaque génération : V12 (`categoryId` dans `ProductList` et
`ProductDetail` : il est affiché, colonne `CategoryId` ; à retirer du PIM, `01-profil.md`,
section 8), D11 (`ValeurAttribut` composée par `Produit` et `Variante`), D14 (noms
accentués).

## 2. Prérequis

JDK 21 ou plus, Maven, Node 24, Docker. PostgreSQL :

```text
docker run -d --name catalog-postgres -e POSTGRES_DB=catalog -e POSTGRES_USER=catalog -e POSTGRES_PASSWORD=catalog -p 127.0.0.1:5433:5432 postgres:17
```

Le port 5432 du poste était pris par une autre base : le conteneur écoute sur **5433**, et la
connexion de la DAL est surchargée au lancement (section 4), sans toucher à
`hibernate.properties` (`09-architecture-api-bff.md`, section 11).

## 3. La chaîne, dans l'ordre

| # | Skill | Produit | Vérifié |
|---|---|---|---|
| 1 | `refresh-dal` | `catalog-dal` : 41 fichiers générés, 3 écrits à la main | `mvn install` : `MappingTest` 10/10 ; seconde génération : aucun changement |
| 2 | `refresh-bll` | `catalog-backend` : parent, `service`, `service-dal`, `api`, `import.sql` | Build ; routes sur H2 (section 5) ; seconde génération : aucun changement |
| 3 | `refresh-backend-mock` | Module `service-mock`, jeu de données (12 produits, 4 catégories) | Build des quatre modules ; routes sur le mock |
| 4 | `refresh-front` | Workspace npm, `platform/`, `streams/catalog` : 76 fichiers générés, 39 écrits à la main | `npm install`, `npm run build` (dependency-cruiser : aucune violation sur 113 modules, `tsc -b`, vite) |

Le serveur ne se construit qu'avec ses quatre modules (le parent déclare `service-mock`) :
`refresh-bll` et `refresh-backend-mock` sont appliqués avant le premier `mvn install`.

## 4. Lancer

```text
mvn install                                     (dans catalog-dal, puis dans catalog-backend)
mvn -pl api spring-boot:run -Dspring-boot.run.profiles=production "-Dbackend.jvmArguments=-Dhibernate.connection.url=jdbc:postgresql://localhost:5433/catalog"
docker exec -i catalog-postgres psql -U catalog -d catalog < api/src/test/resources/import.sql
npm run dev --workspace streams/catalog         (dans CatalogFrontMda_Lab-2, http://localhost:5176)
```

Au premier démarrage, `hbm2ddl.auto=update` crée les 10 tables ; le jeu de vérification
`import.sql`, écrit pour H2, se charge tel quel dans PostgreSQL (identifiants non quotés des
deux côtés). Configurations de `.claude/launch.json` : `backend-production` (nouvelle,
PostgreSQL de `hibernate.properties`), `backend-production-h2`, `backend-mock`,
`catalog-demo`.

## 5. Les scénarios

Démonstration dans le navigateur, sur le relais `/api` de Vite ; serveur `production` sur
PostgreSQL, sauf le scénario 12.

| # | Scénario | Résultat |
|---|---|---|
| 1 | Liste | 3 produits, libellé de catégorie calculé par la remontée (`Categorie.produits`), pager |
| 2 | Fiche | Ouverte à côté de la liste (`/products/prod-1`), identité masquée |
| 3 | Création, catégorie Jardin | `201`, UUID ; liste rafraîchie, fiche ouverte ; en base `produit.categorie_id = cat-3` (étape 2 déduite, après le `create`) |
| 4 | Modification, Jardin → Cuisine | `200` ; en base, le produit a quitté Jardin et rejoint Cuisine |
| 5 | Nom vide | « Ce champ est obligatoire. » sous « Name », aucune requête |
| 6 | `categoryId` inconnu (curl) | `400 { errors: { categoryId: "Category cat-99 introuvable." } }` |
| 7 | Suppression | `204`, liste rafraîchie, fiche fermée |
| 8 | Fiche supprimée, par l'adresse | `404` → « Cette occurrence n'existe plus. » |
| 9 | Base arrêtée (`docker stop`) | `500` → « Erreur interne (réf. a8211705). » ; même référence dans le journal, avec la `RepositoryException` |
| 10 | Serveur arrêté | `502` du relais → « Le serveur ne répond pas. Réessayez plus tard. » |
| 11 | Serveur redémarré | Le produit créé avant l'arrêt est toujours là |
| 12 | Même démonstration sur le mock | 12 produits, 3 pages ; création et suppression par l'écran ; le front ne voit pas la différence |

Vérifié aussi par curl, en production sur H2 et sur le mock : page au-delà de la dernière,
`taille=0` et `page=abc` (`400`), options triées, corps vide et corps illisible (`400`),
`id` inconnu (`404`), étape 2 (changer de catégorie, la retirer, la rétablir), suppression
puis `404`, route et méthode inconnues (`404`).

## 6. Déterminisme et comparaison avec Lab-1

| Projet | Comparaison avec Lab-1 |
|---|---|
| `catalog-dal` | Identique, octet pour octet |
| `catalog-backend` | Identique, sauf les fichiers écrits à la main sans gabarit (`import.sql`, `service-mock/data/*.json`), produits à neuf d'après les règles (même `import.sql`) |
| Front | Identique, sauf trois fichiers écrits à la main : le nom du workspace (le répertoire diffère), et `XMI/PIM.xmi` → `XMI/front/PIM.xmi` dans `HomePage.tsx` et la description du `package.json` (Lab-1 les a créés avant le rangement du PIM dans `XMI/front/`) |

Chaque skill relancé sur place ne change aucun fichier.

## 7. Ce que l'exemple a fait corriger ou préciser

| Point | Où |
|---|---|
| Une configuration de lancement en production sur PostgreSQL manquait (seul H2 l'était) ; une autre base se donne par `-Dhibernate.connection.url` | Skill `refresh-bll`, section 5 ; `.claude/launch.json` |
| Le nom du workspace npm (« mots séparés par `-` ») ne disait pas où commence un mot | Skill `refresh-front`, section 6.1 |

## 8. Limites constatées et non couvert

- **Pool de connexions** : après le redémarrage de la base, la première requête a encore
  échoué (`500`), le pool intégré d'Hibernate (« not intended for production use ») rendant
  une connexion morte ; la suivante a réussi. Un vrai pool (avec validation des connexions)
  est une évolution de la configuration de la DAL, à trancher.
- **Base indisponible** : elle donne un `500` (panne), pas un `503` ; c'est l'hypothèse de
  `13-exceptions.md`, section 9, question 3.
- **Non couvert par ce PIM** : la recherche (et le `501` des filtres enregistrés en
  production), la liste éditable, le cartouche, une combobox obligatoire, les types
  `Integer`, `Real`, `Boolean`, `Date` côté front. Ils ont été éprouvés sur des variantes
  d'essai aux étapes 3 à 4 bis ; un PIM enrichi les ferait entrer dans cet exemple.
