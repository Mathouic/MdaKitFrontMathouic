# Mode opératoire : tester le résultat de la génération

> 2026-12-02. Comment vérifier, à la main, ce que la chaîne a produit dans
> `CatalogFrontMda_Lab-2` (répertoires de `generation.conf`) : la DAL, le serveur (mock et
> production), le front. Le compte rendu de l'exemple est dans `exemple-bout-en-bout.md`.
> Commandes écrites pour **PowerShell 7** (le terminal de Windows) ; `curl.exe`, et non
> l'alias `curl`.

`$LAB` désigne le laboratoire ; à poser dans chaque terminal :

```powershell
$LAB = "C:/TrainingOrchestra/00-Architecture/CatalogFrontMda_Lab-2"
```

Sous PowerShell, une propriété Maven `-Dx.y=z` se met **entre guillemets** : sinon PowerShell
la coupe au point.

## 1. Prérequis

| Outil | Vérifier | Attendu |
|---|---|---|
| JDK | `java -version` | 21 ou plus |
| Maven | `mvn -v` | 3.9 ou plus |
| Node | `node -v` | 24 |
| Docker | `docker ps` | Seulement pour la production sur PostgreSQL (section 5) |

Trois terminaux : **A** le serveur, **B** le front, **C** les commandes (curl, Docker).

## 2. Construire (une fois, puis après chaque génération)

Terminal C :

```powershell
mvn -f "$LAB/catalog-dal/pom.xml" install
```

Attendu : `BUILD SUCCESS`, `MappingTest` : `Tests run: 10, Failures: 0` (un aller-retour par
classe de la DAL sur H2, plus le n-n `Catalogue_Produit`).

```powershell
mvn -f "$LAB/catalog-backend/pom.xml" install
```

Attendu : `BUILD SUCCESS` sur les cinq projets (parent, `service`, `service-mock`,
`service-dal`, `api`). Un échec de compilation dans `service-dal` après une régénération
désigne un fichier écrit à la main (`<X>Service`, `<X>ServiceBusinessRule`) à reprendre.

```powershell
npm install --prefix $LAB
npm run build --prefix $LAB
```

Attendu : dependency-cruiser sans violation (`no dependency violations found`), `tsc -b`
sans erreur, `vite build` réussi. Une violation est un défaut du gabarit ou de la règle, pas
du fichier.

## 3. Le front sur le mock (sans base)

Terminal A, le serveur sur le profil par défaut (`mock`) :

```powershell
mvn -f "$LAB/catalog-backend/pom.xml" -pl api spring-boot:run
```

Attendu : `Started BackendApplication`, port 8080. Le jeu de données vient de
`service-mock/data/*.json` (12 produits, 4 catégories, identités `1`, `2`…) ; les écritures
sont perdues à l'arrêt.

Terminal B, la démonstration :

```powershell
npm run dev --prefix "$LAB/streams/catalog"
```

Ouvrir <http://localhost:5176/products> et dérouler les scénarios de la section 6 (sur le
mock : 12 produits, 3 pages de 5). Pour voir les attentes (boutons inactifs, film
d'attente), relancer le serveur avec un délai : `$env:MOCK_DELAY_MS = "800"` avant la
commande du terminal A.

## 4. La production sur H2 (sans Docker)

Terminal A (arrêter le mock par `Ctrl+C`) :

```powershell
mvn -f "$LAB/catalog-backend/pom.xml" -pl api spring-boot:run "-Dspring-boot.run.profiles=production" "-Dspring-boot.run.useTestClasspath=true" "-Dbackend.jvmArguments=-Dhibernate.connection.driver_class=org.h2.Driver -Dhibernate.connection.url=jdbc:h2:mem:catalog;DB_CLOSE_DELAY=-1 -Dhibernate.connection.username=sa -Dhibernate.connection.password= -Dhibernate.hbm2ddl.auto=create-drop -Djakarta.persistence.sql-load-script-source=src/test/resources/import.sql"
```

Attendu : la base en mémoire créée et chargée par `api/src/test/resources/import.sql`
(3 produits `prod-1` à `prod-3`, 4 catégories `cat-1` à `cat-4`). Tout est perdu à l'arrêt.
Le front (terminal B) ne change pas : il ne sait pas qui lui répond.

## 5. La production sur PostgreSQL

### 5.1 La base

Le conteneur `catalog-postgres` écoute sur **5433** (le 5432 du poste est pris). Première
fois :

```powershell
docker run -d --name catalog-postgres -e POSTGRES_DB=catalog -e POSTGRES_USER=catalog -e POSTGRES_PASSWORD=catalog -p 127.0.0.1:5433:5432 postgres:17
```

Les fois suivantes :

```powershell
docker start catalog-postgres
```

### 5.2 Le serveur

Terminal A :

```powershell
mvn -f "$LAB/catalog-backend/pom.xml" -pl api spring-boot:run "-Dspring-boot.run.profiles=production" "-Dbackend.jvmArguments=-Dhibernate.connection.url=jdbc:postgresql://localhost:5433/catalog"
```

Au premier démarrage, `hbm2ddl.auto=update` crée les 10 tables. La configuration
`backend-production` de `.claude/launch.json` lit `hibernate.properties` (port **5432**) :
elle ne convient pas à ce conteneur.

### 5.3 Le jeu de données (une seule fois, serveur démarré)

```powershell
Get-Content "$LAB/catalog-backend/api/src/test/resources/import.sql" | docker exec -i catalog-postgres psql -U catalog -d catalog
```

(`<` n'existe pas sous PowerShell.) Attendu : sept `INSERT 0 1`. Un second chargement échoue
sur les clés en double : c'est sans gravité. Pour repartir d'une base vide :

```powershell
docker rm -f catalog-postgres
```

puis la section 5.1 (`docker run`), le serveur, et ce chargement.

## 6. Les scénarios, à l'écran

Identités : `prod-1`, `cat-3`… en production ; `1`, `3`… sur le mock.

| # | Faire | Attendu |
|---|---|---|
| 1 | Ouvrir `/products` | Le tableau, une colonne par attribut sauf l'identité (dont `CategoryId` : avertissement V12), le libellé de la catégorie calculé par le serveur, le pager (Précédente, Suivante, « page n / total », taille 5, 10, 20) |
| 2 | Changer la taille de page, recharger le navigateur | La taille est gardée (`localStorage`, clé `ProductList.pageSize.v1`) ; retour à la page 1 |
| 3 | Cliquer une ligne | La fiche s'ouvre à côté (`/products/prod-1`), la ligne est mise en évidence ; aucune identité affichée |
| 4 | « Nouveau », nom vide, « Enregistrer » | « Ce champ est obligatoire. » sous le nom ; **aucune** requête (onglet Réseau) |
| 5 | Saisir un nom, choisir « Jardin », « Enregistrer » | `201` ; la liste est rafraîchie, la fiche du nouveau produit s'ouvre (UUID dans l'adresse) |
| 6 | « Modifier », passer de Jardin à Cuisine, « Enregistrer » | `200` ; la fiche relue montre Cuisine ; en production, contrôle en base (section 8) |
| 7 | « Modifier », puis « Annuler » | Retour à la fiche, sans enregistrement |
| 8 | « Supprimer » | `204` ; la fiche se ferme, la liste est rafraîchie |
| 9 | Recoller l'adresse de la fiche supprimée | `404` → « Cette occurrence n'existe plus. » |
| 10 | Précédent / Suivant du navigateur | La page et la fiche suivent l'adresse |
| 11 | Arrêter le serveur (`Ctrl+C`, terminal A), recharger | `502` du relais de Vite → « Le serveur ne répond pas. Réessayez plus tard. » |
| 12 | Production sur PostgreSQL : `docker stop catalog-postgres`, recharger | `500` → « Erreur interne (réf. `xxxxxxxx`). » ; la même référence dans le journal du terminal A, avec la `RepositoryException` |
| 13 | `docker start catalog-postgres`, recharger deux fois | La première requête peut encore échouer (pool d'Hibernate, limite connue) ; la suivante réussit, les données créées sont là |

Le journal de la console du navigateur (F12) montre `[controller]`, `[api]` et `[bus]` ; celui
du terminal A une ligne `[api] <méthode> <chemin> → <statut>` par requête.

## 7. Les contrôles de l'API, par curl

Terminal C, serveur démarré (exemples en production ; sur le mock, `1` à la place de
`prod-1`, `3` à la place de `cat-3`).

| # | Commande | Attendu |
|---|---|---|
| 1 | `curl.exe -s "http://localhost:8080/api/products?page=1&taille=5"` | `{ items, page, size, totalItems, totalPages }` |
| 2 | `curl.exe -s http://localhost:8080/api/categories` | Les options `[{ id, name }]`, triées par nom |
| 3 | `curl.exe -s "http://localhost:8080/api/products?page=99&taille=5"` | `items: []`, `totalPages` inchangé |
| 4 | `curl.exe -s -i "http://localhost:8080/api/products?page=0&taille=5"` | `400`, `errors.page` |
| 5 | `curl.exe -s -i "http://localhost:8080/api/products?page=abc"` | `400 { message }` |
| 6 | `curl.exe -s -i http://localhost:8080/api/products/inconnu` | `404 { message }` |
| 7 | `curl.exe -s -i -X POST http://localhost:8080/api/products -H "Content-Type: application/json" -d '{"id":null,"name":"","categoryId":null}'` | `400`, `errors.name` : « Ce champ est obligatoire. » |
| 8 | `curl.exe -s -i -X POST http://localhost:8080/api/products -H "Content-Type: application/json" -d '{"id":null,"name":"Essai","categoryId":"cat-99"}'` | `400`, `errors.categoryId` : « Category cat-99 introuvable. » |
| 9 | `curl.exe -s -i -X POST http://localhost:8080/api/products -H "Content-Type: application/json" -d '{"id":null,"name":"Essai","categoryId":"cat-3"}'` | `201`, l'occurrence avec son UUID et `category: "Jardin"` |
| 10 | Même corps, `"id":"<UUID>"` et `"categoryId":"cat-4"` | `200`, `category: "Cuisine"` |
| 11 | `curl.exe -s -i -X DELETE http://localhost:8080/api/products/<UUID>` | `204` ; relancé : `404` |
| 12 | `curl.exe -s -i -X POST http://localhost:8080/api/products -H "Content-Type: application/json" -d 'pas du json'` | `400 { message }` |
| 13 | `curl.exe -s -i -X PUT http://localhost:8080/api/products` | `404`, « Route inconnue : PUT /api/products » |

## 8. Contrôles en base (PostgreSQL)

L'étape 2 déduite (`09-architecture-api-bff.md`, section 7.6) : la DAL range les produits dans
la catégorie ; la clé est donc dans la table `Produit`.

```powershell
docker exec catalog-postgres psql -U catalog -d catalog -c "select p.id, p.nom, c.libelle from produit p left join categorie c on c.id = p.categorie_id order by p.nom"
```

Attendu, après les scénarios 5 et 6 : le produit créé rattaché à Cuisine, et à rien d'autre ;
après le scénario 8, il a disparu.

## 9. Déterminisme d'une régénération

Un skill relancé sans changement d'entrée ne doit modifier **aucun** fichier. Avant, prendre
une empreinte :

```powershell
Get-ChildItem $LAB -Recurse -File -Exclude *.class | Where-Object FullName -notmatch '\\(node_modules|target|dist)\\' | Get-FileHash | Select-Object Hash, Path | Export-Csv "$env:TEMP/avant.csv" -NoTypeInformation
```

Relancer `refresh-dal`, `refresh-bll`, `refresh-backend-mock`, `refresh-front` (dans cet
ordre), reprendre l'empreinte dans `apres.csv`, puis :

```powershell
Compare-Object (Import-Csv "$env:TEMP/avant.csv") (Import-Csv "$env:TEMP/apres.csv") -Property Hash, Path
```

Attendu : aucune ligne.

## 10. Arrêter

`Ctrl+C` dans les terminaux A et B, puis :

```powershell
docker stop catalog-postgres
```
