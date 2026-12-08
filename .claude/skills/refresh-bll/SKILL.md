---
name: refresh-bll
description: Crée ou met à jour le serveur de production du domaine, <domaine>-backend, sans argument — le domaine est l'unique package <<Domain>> du PIM front ; tout le reste vient de generation.conf (répertoire du serveur, PIM front, PIM de la DAL, fichiers de correspondance, paquets Java, groupId, pluriels) : un projet Maven multi-module (Java 21, Spring Boot 4) avec le contrat I<X>Service, ses DTO, ses exceptions et ses contrôles de convention (module service), le service de production, ses règles métier et ses mappers DTO ↔ Entity sur la DAL du domaine (module service-dal), l'API exposée et la configuration Spring IoC par profil, mock ou production (module api), en Generation Gap (fichiers générés réécrits, fichiers écrits à la main créés complets une fois puis préservés). À utiliser quand l'utilisateur demande de générer, régénérer, rafraîchir ou mettre à jour la BLL, le BFF, le service de production, le backend, les mappers, les règles métier ou l'API exposée, ou après un nouvel export des PIM ou une modification des fichiers de correspondance.
---

# Rafraîchir le serveur de production depuis les PIM

Ce skill produit, dans le répertoire `generation.backend` de `generation.conf`, le projet Maven
**`<domaine>-backend`** (`09-architecture-api-bff.md`) : l'API exposée, la BLL de type BFF et sa
réalisation de production sur la DAL du domaine (`<domaine>-dal`, skill `refresh-dal`). Le mock
(module `service-mock`) est l'affaire du skill `refresh-backend-mock`, qui applique aussi les
gabarits partagés (`service`, `api`) : le projet se construit avec ses quatre modules, les deux
skills lancés (s'il manque `service-mock`, le signaler et proposer `refresh-backend-mock`).

| Règle | Rôle ici |
|---|---|
| `.claude/rules/09-architecture-api-bff.md` | L'architecture du serveur : ressources (section 3), contrat et DTO (5), contrôleur (6), séquence du service et **étape 2 déduite** (7, 7.6), règles (8), Spring IoC (11), erreurs (12), Generation Gap (14), **variables** des gabarits (17) |
| `.claude/rules/10-mapper.md` | Les fichiers de correspondance : grammaire, **validation M1 à M15**, code du mapper, variables (section 11) |
| `.claude/rules/01-profil.md`, `02-pim-vers-code.md` (sections 2, 3.1, 8), `05` à `08` | La lecture et la **validation** du PIM front (V1 à V17) ; les écrans présents ; les besoins d'API |
| `.claude/rules/11-profil-dal.md`, `12-architecture-dal.md` | La lecture et la **validation** du PIM de la DAL (D1 à D14) ; les noms Java de la DAL (section 4.1) |
| `.claude/rules/13-exceptions.md` | Le corps d'erreur unique, les catégories, les exceptions du service |
| `.claude/rules/template/backend/` | Modules `service` et `api`, **partagés** avec `refresh-backend-mock` : appliqués tels quels |
| `.claude/rules/template/bll/` | Projet parent, module `service-dal` (mappers, règles, service), configuration du profil production |
| `../refresh-front/SKILL.md`, `../refresh-dal/SKILL.md` | Lecture et validation des deux PIM (leurs sections 2), appliquées **telles quelles** ici |

Le simulateur sert à **spécifier** le générateur : deux exécutions sur les mêmes entrées doivent
produire les mêmes fichiers, octet pour octet. Toute décision qui n'est pas dans les règles ou
les gabarits est un défaut à signaler, jamais une invention.

Toute la prose adressée à l'utilisateur est en français.

## 1. La configuration : `generation.conf`

Ce skill ne prend **aucun argument**. Il lit `<racine>/generation.conf`, `<racine>` étant le
dossier du module (parent du `.claude/` qui contient ce skill). Un chemin relatif se lit depuis
`<racine>`.

| Entrée | Ce que ce skill en lit | Absente |
|---|---|---|
| `generation.conf` lui-même | Tout ce qui suit | Le signaler et s'arrêter |
| `generation.backend` | **`<backend>`** : le répertoire où créer `<domaine>-backend` | Demander le répertoire (proposer celui de `generation.dal`) et le ranger dans le fichier |
| `generation.dal` | Le projet `<domaine>-dal`, à installer avant la construction | Lancer d'abord `refresh-dal` |
| `sources.xmi` (défaut `XMI`) | **`<XMI>`** : le modèle Modelio (l'unique `.xmi` du dossier hors `*.profile.xmi`) et ses profils : le PIM front (le domaine, ses écrans, leurs attributs et relations) et le PIM de la DAL (les classes, attributs et extrémités désignés par les correspondances) | Aucun modèle, ou plusieurs : demander de l'exporter de Modelio dans `<XMI>` et s'arrêter ; pas de `PimModelType` : D1 |
| `sources.correspondances` (défaut `XMI/correspondances`) | Un fichier `.map` par ressource (`10-mapper.md`, section 2) | Un fichier manquant : M1, s'arrêter |
| `code.paquetBackend` | La racine des paquets Java du serveur | Proposer `org.mathouic.labs.serv`, le ranger après accord |
| `code.paquetsDal`, `code.groupIdDal` | Les noms qualifiés de la DAL, la dépendance `<domaine>-dal` | Comme `refresh-dal`, section 1 |
| `code.groupIdBackend` | Le `groupId` du serveur | Proposer `org.mathouic.labs`, le ranger après accord |
| `code.pluriels` | `<xs>`, le chemin `/api/<xs>` de chaque ressource | Demandés comme dans `refresh-front`, section 3.1 |
| `code.api` | Le port d'écoute (`application.properties`) | `http://localhost:8080` |

- Écrire dans `generation.conf` en modifiant son texte à l'endroit voulu, sans le réécrire
  entier : commentaires et ordre des clés gardés.
- **Projet** : `<backend>/<domaine>-backend`, `<domaine>` étant le nom du `<<Domain>>` en
  minuscules, mots séparés par `-` ; `<paquetDomaine>` : le même, sans tiret.

## 2. Lire et valider

Dans cet ordre, en listant chaque écart (règle, élément ou fichier et ligne, correction
attendue) :

1. Le **PIM front** : `refresh-front`, section 2, sans changement (V1 à V17).
2. Le **PIM de la DAL** : `refresh-dal`, section 2, sans changement (D1 à D14).
3. Les **ressources** (`09-architecture-api-bff.md`, section 3) : une par `<<Feature>>` qui a un
   écran, une par classe agrégée ; leurs écrans (`aList`, `aDetail`, `aForm`, `aSearch`) et
   leur rôle de référence (`estReference`).
4. Les **fichiers de correspondance** (`10-mapper.md`, sections 2 à 8) : M1 à M15.
5. L'**étape 2 déduite** (`09-architecture-api-bff.md`, section 7.6) : pour chaque ressource qui
   a un `<<Form>>`, chaque remontée `.id` du bloc `<X>Dto` vers un champ de `<X>InputDto` sans
   ligne DTO → Entity. Un `<rôle>Id` de `<X>InputDto` qui n'est relié ni par une ligne A2, ni
   par une telle remontée, est signalé : rien ne l'écrira, ni la règle ne le contrôlera.

**Rien n'est généré tant qu'un écart bloquant reste ouvert** (V…, D1 à D10, M1 à M12), sauf
accord explicite ; un élément de la DAL non stéréotypé (D10) ne s'accepte jamais. Les
avertissements n'arrêtent pas la génération.

## 3. Préparer les variables

Calculer **toutes** les variables de `09-architecture-api-bff.md`, section 17, et de
`10-mapper.md`, section 11, sans en inventer :

- les **imports** de chaque fichier, triés (`12-architecture-dal.md`, section 9 : `java.*`
  d'abord, puis le reste, par nom qualifié, caractère par caractère), sans classe du même
  paquet, et seulement ce que le fichier emploie (le build refuse un import manquant, et un
  import en trop est un défaut de la génération) ;
- l'**ordre des composants** des DTO (`09-architecture-api-bff.md`, section 5) ;
- les **expressions** du mapper (`10-mapper.md`, section 11) ;
- `etapes2`, `referencesRegle`, `repositoriesService`, `repositoriesRegle`,
  `repositoriesConfig`, triés par nom de classe.

Une valeur que les règles ne permettent pas de calculer est un défaut de la règle : la
signaler.

## 4. Le plan

Montrer, avant d'écrire :

1. le domaine, `<backend>/<domaine>-backend`, les paquets et les `groupId`, et d'où ils
   viennent ;
2. les écarts acceptés et les avertissements (V12 à V17, D11 à D14, M13 à M15) ;
3. par ressource : ses routes (`02-pim-vers-code.md`, section 8) et les opérations omises faute
   d'écran, sa classe de la DAL, l'étape 2 déduite (conteneur, rôle, champ), les références
   contrôlées par la règle ;
4. l'arborescence prévue, chaque fichier avec son régime et son sort : **créé**, **réécrit**,
   **supprimé**, **laissé tel quel** ;
5. les points à décider (valeur de configuration proposée, fichier sans en-tête, écart
   bloquant à accepter, ressource nouvelle absente de `ProductionConfiguration`).

**Attendre** la réponse s'il y a un point à décider ou un fichier à supprimer ; sinon, écrire
directement.

## 5. Générer

Appliquer `template/bll/manifeste.yaml` puis `template/backend/manifeste.yaml`. Pour chaque
entrée :

1. `repetition` : un fichier par élément de la liste (`ressources`, `ressourcesMappees`,
   `parties`), ses variables ajoutées à celles du domaine ; `aucune` : un fichier. La
   `condition` se lit dans l'élément.
2. Appliquer le gabarit (`02-pim-vers-code.md`, section 11.2) : balises, blocs, lignes de
   balise seule retirées, commentaires `{{! … }}` retirés, `dernier` vrai pour le dernier
   élément de toute liste.
3. Écrire la `sortie` (relative à `<backend>/<domaine>-backend`), en UTF-8 sans BOM, fins de
   ligne **LF**, avec une ligne finale.
4. Régime `genere` : réécrire. Régime `main` : créer **complet** s'il n'existe pas, sinon ne
   **jamais** toucher. Un fichier présent sans l'un des deux en-têtes n'est jamais écrasé : le
   signaler et demander.

Aucune balise `{{…}}` ne doit rester dans un fichier produit.

**Jeu de vérification** (écrit à la main, créé une fois, sans gabarit) :
`api/src/test/resources/import.sql`, en-tête `-- ÉCRIT À LA MAIN …`, une instruction `INSERT`
par ligne, sur les tables et colonnes du mapping de la DAL (`12-architecture-dal.md`,
section 6) : **4** occurrences plausibles, en français sans accent (le script est lu sans
jeu de caractères garanti), de chaque classe de la DAL qu'une ressource de référence lit, et
**3** de chaque classe d'une ressource qui a un `<<List>>`, dont une sans référence ; colonnes
obligatoires d'un type primitif (`int`, `float`, `boolean`) renseignées ; identifiants
lisibles (`cat-1`, `prod-1`).

**Lancement** : dans `<racine>/.claude/launch.json` (créé s'il manque), ajouter ou mettre à
jour, par leur nom, deux configurations, sur le port de `code.api` :

- `backend-production-h2` : `mvn -f <backend>/<domaine>-backend/pom.xml -pl api spring-boot:run`
  avec les arguments de la section 8, étape 3 (base H2 en mémoire, remplie par `import.sql`) ;
- `backend-production` : `mvn -f <backend>/<domaine>-backend/pom.xml -pl api spring-boot:run
  -Dspring-boot.run.profiles=production`, sur la base PostgreSQL de `hibernate.properties` (projet
  `<domaine>-dal`). Une autre base se donne par `"-Dbackend.jvmArguments=-Dhibernate.connection.url=…"`
  (`09-architecture-api-bff.md`, section 11), sans toucher à `hibernate.properties`.

Elles partagent ce port avec `backend-mock` : une seule des trois tourne à la fois.

## 6. Orphelins

Dans `service/`, `service-dal/` et `api/` (jamais `service-mock/`, qui appartient à
`refresh-backend-mock`), un fichier qui porte l'en-tête `GÉNÉRÉ` de ce skill (ou celui partagé
« par les skills refresh-bll et refresh-backend-mock ») et que la génération n'a pas produit
(ressource retirée, écran retiré) est **supprimé**, après annonce dans le plan ; un dossier qui
en devient vide aussi. Un fichier écrit à la main n'est jamais supprimé : orphelin signalé.

## 7. Régénération : revue des fichiers écrits à la main

Relire, et signaler sans corriger :

- `ProductionConfiguration` : une ressource sans ses trois beans (mapper, règle, service), un
  repository désormais lu par un mapper ou une règle et absent de la configuration ;
- `<X>Service` : une opération du contrat (`I<X>Service`) absente ou dont la signature a
  changé (le build le dira aussi), une étape 2 déduite nouvelle qu'il n'écrit pas ;
- `<X>ServiceBusinessRule` : un corps `valid<Opération>Body` manquant, une référence nouvelle
  non contrôlée ;
- `MockConfiguration`, `pom.xml` et `application.properties` : la partie mock encore en
  commentaire (serveur produit avant l'étape 4 bis, `refresh-backend-mock`, section 4.4) ; une
  version de Spring Boot, de Java ou d'Hibernate qui ne suit plus `09-architecture-api-bff.md`,
  sections 2 et 3 ;
- `import.sql` : une table ou une colonne qui n'existe plus dans le mapping de la DAL.

Corriger seulement si l'utilisateur le demande.

## 8. Vérifier

1. Aucune balise `{{` dans `<backend>/<domaine>-backend`.
2. `mvn -q install` dans `<dal>/<domaine>-dal`, puis `mvn -q install` dans
   `<backend>/<domaine>-backend`. Une erreur dans un fichier **généré** se corrige dans la
   règle, le gabarit ou le calcul des variables, puis le fichier est régénéré ; jamais à la main
   dans le fichier.
3. Démarrer le profil `production` sur une base **H2** en mémoire, **en arrière-plan**, sur un
   port libre :

   ```text
   mvn -f <backend>/<domaine>-backend/pom.xml -pl api spring-boot:run -Dspring-boot.run.profiles=production -Dspring-boot.run.useTestClasspath=true -Dspring-boot.run.arguments=--server.port=<port libre> "-Dbackend.jvmArguments=-Dhibernate.connection.driver_class=org.h2.Driver -Dhibernate.connection.url=jdbc:h2:mem:<paquetDomaine>;DB_CLOSE_DELAY=-1 -Dhibernate.connection.username=sa -Dhibernate.connection.password= -Dhibernate.hbm2ddl.auto=create-drop -Djakarta.persistence.sql-load-script-source=src/test/resources/import.sql"
   ```

   Attendre la ligne `Started BackendApplication`, puis appeler chaque route (`curl` ; un corps
   accentué s'envoie en UTF-8, par un fichier ou PowerShell) :
   - liste : page 1, une page au-delà de la dernière (`items` vide), `taille=0` → `400`
     (`errors.taille`), `page=abc` → `400` ; les données calculées (remontées) justes ;
   - options : `200`, triées par libellé ;
   - fiche : `200`, identifiant inconnu → `404` ;
   - enregistrement : corps vide → `400` (`errors` des champs obligatoires), référence inconnue
     → `400` (`errors.<rôle>Id`), corps illisible → `400`, création → `201`, modification →
     `200`, `id` inconnu → `404` ; avec une étape 2 déduite : changer de conteneur, le retirer
     (`null`), puis le rétablir, et relire la liste à chaque fois ;
   - suppression : `204`, puis `404` en lecture et en suppression ;
   - recherche : chaque genre de critère, un critère refusé → `400` (`criteria[<rang>]`), un
     `filterId` → `501`, les routes des filtres → `501` ;
   - route ou méthode inconnues → `404`.
4. **Déterminisme** : générer une seconde fois dans un dossier vide et comparer à
   `<domaine>-backend` (sans `target/` ni `import.sql`) : aucun écart ; puis régénérer sur place :
   aucun fichier ne change.
5. Si le domaine a une démonstration (`refresh-front`), la lancer avec le serveur sur le port de
   `code.api` (configuration `backend-production-h2`) : liste, fiche, création, modification,
   suppression.
6. Arrêter les serveurs et vérifier qu'aucun processus Java n'écoute encore (`mvn` lance une
   JVM enfant qui peut survivre). Ne pas commiter sans demande.

## 9. Rendre compte

- **Traçabilité** : route → opération de `I<X>Service` → classe du PIM front (`xmi:id`) qui la
  demande → classe de la DAL et fichier de correspondance → fichiers produits.
- Fichiers **créés**, **réécrits**, **supprimés**, **laissés tels quels**, orphelins signalés,
  revue des fichiers écrits à la main (section 7).
- Par ressource : l'étape 2 déduite et les références contrôlées ; les opérations qui lèvent
  `NotImplementedServiceException` (filtres enregistrés).
- Écarts acceptés, avertissements (dont M13 à M15), points « à confirmer » rencontrés (liste
  et options sur le même chemin).
- Le résultat du build, de la vérification route par route, du contrôle de déterminisme et,
  s'il a eu lieu, du parcours de la démonstration.
- Pour lancer : la configuration `backend-production-h2` de `.claude/launch.json` (H2), ou
  `mvn -pl api spring-boot:run -Dspring-boot.run.profiles=production` sur la base PostgreSQL
  de la DAL.
