---
name: refresh-backend-mock
description: Crée ou met à jour le mock du serveur du domaine, le module service-mock de <domaine>-backend, sans argument — le domaine est l'unique package <<Domain>> du PIM front ; tout le reste vient de generation.conf (répertoire du serveur, PIM front, pluriels, adresse de l'API) : un <X>ServiceMock par ressource, qui réalise le contrat I<X>Service en mémoire pour tester le front sans la base (liste paginée, fiche, création, modification, suppression, options de combobox, données calculées par le serveur, recherche filtrée et filtres enregistrés), avec un jeu de données initial en JSON, et les modules partagés avec le serveur de production (service : contrat, DTO, exceptions, contrôles de convention ; api : contrôleurs, erreurs, configuration Spring du profil mock), en Generation Gap (fichiers générés réécrits, fichiers écrits à la main créés complets une fois puis préservés). À utiliser quand l'utilisateur demande de générer, régénérer, rafraîchir ou mettre à jour le mock, le backend mock, le faux serveur ou l'API simulée du front, ou après un nouvel export XMI de Modelio.
---

# Rafraîchir le mock du serveur depuis le PIM

Ce skill produit, dans le projet Maven **`<domaine>-backend`** (`09-architecture-api-bff.md`), le
module **`service-mock`** : un `<X>ServiceMock` par ressource, qui réalise le contrat
`I<X>Service` **en mémoire**, uniquement pour tester le front (`09-architecture-api-bff.md`,
section 10). Le front ne sait pas qui lui répond : l'API exposée (module `api`) est la même pour
le mock et pour la production, et la configuration Spring IoC choisit l'implémentation par profil
(`mock`, par défaut, ou `production`).

Le skill applique aussi, **tels quels**, les gabarits partagés `template/backend/` (modules
`service` et `api`) : `refresh-bll` les applique de même, et les deux skills produisent les mêmes
fichiers. Le service de production (module `service-dal`) et le projet parent appartiennent à
`refresh-bll`.

| Règle | Rôle ici |
|---|---|
| `.claude/rules/09-architecture-api-bff.md` | Ressources (section 3), contrat et DTO (5), contrôleur (6), contrôles de convention (8), **le mock** (10), Spring IoC (11), erreurs (12), dépendances (13), Generation Gap (14), **variables** des gabarits (17) |
| `.claude/rules/01-profil.md`, `02-pim-vers-code.md` (sections 2, 3.1, 8), `05` à `08` | Lecture et **validation** du PIM front (V1 à V17) ; écrans présents ; besoins d'API ; opérateurs et critères de la recherche |
| `.claude/rules/13-exceptions.md` | Le corps d'erreur unique (le mock ne rend jamais `501`) |
| `.claude/rules/template/backend/` | Modules `service` et `api`, **partagés** avec `refresh-bll` |
| `.claude/rules/template/mock/` | Le module `service-mock` |
| `../refresh-front/SKILL.md` | Lecture de `generation.conf`, du PIM et sa validation (section 2), pluriels (section 3.1) : appliqués **tels quels** ici |

Le front et le mock sont deux traductions du **même** PIM : une requête que le front envoie et que
le mock ne sert pas (ou l'inverse) est un défaut de l'un des skills, à signaler. Deux exécutions
sur les mêmes entrées produisent les mêmes fichiers, octet pour octet (le jeu de données mis à
part) : une décision qui n'est pas dans les règles ou les gabarits est un défaut à signaler, jamais
une invention.

Toute la prose adressée à l'utilisateur est en français.

## 1. La configuration : `generation.conf`

Ce skill ne prend **aucun argument**. Il lit `<racine>/generation.conf`, `<racine>` étant le dossier
du module (parent du `.claude/` qui contient ce skill). Un chemin relatif se lit depuis `<racine>`.

| Entrée | Ce que ce skill en lit | Absente |
|---|---|---|
| `generation.conf` lui-même | Tout ce qui suit | Le signaler, proposer de le créer (forme de `refresh-front`, section 1) et attendre |
| `generation.backend` | **`<backend>`** : le répertoire où est `<domaine>-backend` | Demander le répertoire (proposer celui de `generation.dal`) et le ranger dans le fichier |
| `sources.xmi` (défaut `XMI`) | **`<XMI>`** : le modèle Modelio (l'unique `.xmi` du dossier hors `*.profile.xmi`) et ses profils : le PIM front (le domaine, ses écrans, leurs attributs et relations ; `01-profil.md`, section 6.2) | Aucun modèle, ou plusieurs : demander de l'exporter de Modelio dans `<XMI>` et s'arrêter ; profil absent : signaler et s'arrêter |
| `code.paquetBackend`, `code.groupIdBackend` | La racine des paquets Java du serveur ; son `groupId` | Comme `refresh-bll`, section 1 |
| `code.pluriels` | `<xs>`, le chemin `/api/<xs>` de chaque ressource, et le nom de ses fichiers de données | Demandés comme dans `refresh-front`, section 3.1, et rangés dans `generation.conf` |
| `code.api` | Le port d'écoute (`application.properties`) | `http://localhost:8080`, rangé dans le fichier et annoncé dans le plan |

- Écrire dans `generation.conf` en modifiant son texte à l'endroit voulu, sans le réécrire entier :
  commentaires et ordre des clés gardés.
- **Projet** : `<backend>/<domaine>-backend`, `<domaine>` étant le nom du `<<Domain>>` en
  minuscules, mots séparés par `-`. Les autres clés servent aux autres skills (`generation.front`,
  `sources.module`, `code.portDemo`, `code.libelles` : `refresh-front` ; `generation.dal`,
  `code.paquetsDal`, `code.groupIdDal` : `refresh-dal` et `refresh-bll` ;
  `sources.correspondances` : `refresh-bll`).
- **Ancienne clé `generation.backendMock`** (le mock autonome d'avant l'étape 4 bis) : la signaler
  dans le plan ; son jeu de données est repris (section 4.3) ; proposer de retirer la clé et, sur
  accord de l'utilisateur seulement, le dossier de l'ancien mock.
- **Port** : celui de `code.api` (`http://localhost:8080` → `8080`) : c'est la cible du relais
  `/api` de la démonstration. Une `api` qui n'est pas sur `localhost` : le signaler.

## 2. Lire et valider le PIM

Appliquer `refresh-front`, section 2, **sans changement** : lecture du XMI, refus de l'ancienne
forme (sans `<<Domain>>`), inventaire, validation V1 à V17. **Rien n'est généré tant qu'un écart
reste ouvert.** Les pluriels manquants se demandent comme dans `refresh-front`, section 3.1.

Le mock ne lit ni le PIM de la DAL, ni les fichiers de correspondance : il ne sert que le contrat.

## 3. Les ressources et ce que le mock en fait

### 3.1 Ressources et champs gardés

Les ressources sont celles de `09-architecture-api-bff.md`, section 3 (une par `<<Feature>>` qui a
un écran, une par classe agrégée ; deux classes de même pluriel sont une seule ressource) ; leurs
opérations, celles de `I<X>Service` (section 5), selon les écrans présents.

Une occurrence gardée par le mock est un **`<X>Record`** : l'identité `id` (une chaîne), puis
l'**union** des champs, dans cet ordre, chacun à sa première apparition :

| Source | Champs |
|---|---|
| Classe `<<List>>` | ses attributs |
| Classe `<<Detail>>` | ses attributs |
| Classe `<<Form>>` | ses attributs ; `<rôle>Id` par agrégation ; `<rôle>` par composition (`<Partie>Dto`, ou `List<<Partie>Dto>`) |
| Classe agrégée (référence) | ses attributs |

Types Java : ceux des DTO (`09-architecture-api-bff.md`, section 5 : `String`, `Long`, `Double`,
`Boolean`, une date en `String` `AAAA-MM-JJ`). Un même nom de champ avec deux types différents :
écart à signaler, rien n'est généré.

**Donnée calculée par le serveur** (`02-pim-vers-code.md`, sections 2.2 et 8) : un attribut d'un
`<<List>>` ou d'un `<<Detail>>` qui porte le **nom d'un rôle d'agrégation** du `<<Form>>` de la
même entité (`ProductList.category` ↔ `ProductForm.category : Category`) n'est **pas** gardé : il
est calculé à chaque réponse, comme le libellé de l'occurrence référencée par `<rôle>Id` (premier
attribut de la référence qui n'est pas l'identité, `07-vue-form.md`, section 8, question 2), `null`
si elle n'existe pas. Un autre attribut de la liste ou de la fiche, absent du formulaire, est gardé
tel quel : il vient du jeu de données, et le mock ne le modifie pas (le signaler).

Une entité qui a un `<<Search>>` garde aussi ses **filtres enregistrés**, des `<X>SavedFilterDto`
(`id`, `name`, `criteria`), leurs critères tels que reçus.

### 3.2 Les opérations

Chaque `<X>ServiceMock` réalise `I<X>Service` ; l'API exposée (`<X>Controller`, `ApiErrors`) en
fait les routes et les statuts de `09-architecture-api-bff.md`, sections 6 et 12, **comme pour la
production**.

| Opération | Ce que fait le mock |
|---|---|
| `get<X>Page` | Contrôles de convention (`<X>ConventionValidator`) ; toutes les occurrences, dans l'ordre du jeu de données, en `<X>ItemDto` (données calculées comprises) ; la page (une page au-delà de la dernière rend `items: []`, `totalPages` ≥ 1) |
| `search<X>Page` | Contrôles de convention (page, critères) ; `filterId` non nul : les critères du filtre enregistré (`404` s'il est inconnu) ; les lignes de la liste qui satisfont **tous** les critères (`<X>MockSearchFilter`, mêmes comparaisons que la production, `08-vue-search.md`, section 2), puis la page |
| `get<X>` | L'occurrence en `<X>Dto` ; `404` |
| `create<X>` | Contrôles de convention, puis chaque `<rôle>Id` non nul désigne une occurrence **existante** de la référence (`errors[<rôle>Id]` = « `<Référence>` `<id>` introuvable. », le texte de la règle de production) ; une seule `InvalidServiceException` ; puis une occurrence neuve, d'identifiant donné par le mock (le plus grand identifiant numérique + 1, sinon un UUID) |
| `update<X>` | L'occurrence `id` (`404` d'abord), les mêmes contrôles, puis l'occurrence remplacée ; un champ gardé que le formulaire ne porte pas garde sa valeur |
| `delete<X>` | `404` si l'occurrence n'existe pas ; sans contrôle d'intégrité (une catégorie utilisée peut être supprimée ; le libellé calculé devient `null`) : le rappeler dans le compte rendu |
| `get<X>Options` | Toutes les occurrences en `<X>OptionDto`, triées par libellé (comme la production) |
| `get<X>SavedFilters`, `get<X>Filter`, `save<X>Filter` | Triés par nom ; `404` ; nom et critères contrôlés, puis un filtre neuf (le nom après `trim()`) |

- Le mock **ne lève jamais** `NotImplementedServiceException` : il réalise tout le contrat.
- Une composition est gardée telle que reçue (`null` d'une liste : une liste vide) ; l'identité d'une
  partie n'est pas attribuée par le mock.
- Chaque opération journalise `[mock] <opération> : <arguments>`, puis attend `mock.delay-ms`.
- Les écritures restent en mémoire : un redémarrage revient au jeu de données initial.

## 4. Les fichiers

### 4.1 L'arborescence et les régimes

```text
<domaine>-backend/
  service/          template/backend/ : le contrat (partagé avec refresh-bll)
  service-mock/
    pom.xml                                     écrit à la main
    data/<ressources>.json                      écrit à la main : le jeu de données de la ressource
    data/<ressources>-filtres.json              écrit à la main : les filtres enregistrés (entité qui a un <<Search>>)
    src/main/java/<racine>/mock/
      MockDataReader.java                       généré : la lecture du jeu de données, réalisée par l'api
      MockCollection.java                       généré : une collection en mémoire, identifiants
      MockStore.java                            généré : les collections, chargées depuis le jeu de données
      <X>Record.java                            généré : une occurrence gardée (3.1)
      <X>ServiceMock.java                       généré : I<X>Service en mémoire (3.2)
      <X>MockSearchFilter.java                  généré : les critères (entité qui a un <<Search>>)
  api/              template/backend/ : contrôleurs, ApiErrors, ApiRequestLog, BackendApplication,
                    config/MockConfiguration, application.properties (partagé avec refresh-bll)
```

`<racine>` : `<paquetBackend>.<paquetDomaine>`, en dossiers ; le paquet du mock est
`<racine>.mock`. Les régimes et la forme de chaque fichier sont ceux des manifestes
(`template/mock/manifeste.yaml`, `template/backend/manifeste.yaml`). En-têtes
(`09-architecture-api-bff.md`, section 14) :

| Régime | En-tête |
|---|---|
| Généré, module `service-mock` | `// GÉNÉRÉ depuis le PIM (XMI/<modèle>.xmi) par le skill refresh-backend-mock :` puis `// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.` |
| Généré, modules `service` et `api` | Celui des gabarits partagés (« par les skills refresh-bll et refresh-backend-mock ») |
| Écrit à la main | `ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-backend-mock[ ou refresh-bll]), jamais réécrit :` |

`data/*.json` (pas de commentaire en JSON) sont écrits à la main par leur emplacement.

**Le module `api` dépend aussi du service de production** (`service-dal`, la DAL) : c'est la seule
à connaître les implémentations (`09-architecture-api-bff.md`, section 13). Le projet ne se
construit donc qu'avec ses quatre modules : `refresh-bll` produit le parent, `service-dal` et
`ProductionConfiguration` ; s'ils manquent, le signaler et proposer de lancer `refresh-bll` (puis
`refresh-dal` si la DAL manque). Ce skill ne produit ni le parent, ni `service-dal`.

### 4.2 Le jeu de données

Produit **complet** à sa première création, sans gabarit (comme le jeu de vérification de
`refresh-bll`) :

- `data/<ressources>.json` : un tableau d'occurrences plausibles, en français, cohérentes avec le
  domaine (noms tirés du nom des classes et des attributs), un objet JSON par ligne, les champs
  dans l'ordre du `<X>Record`. **12** occurrences pour une entité qui a un `<<List>>` (trois pages
  de 5), dont une sans référence ; **4** pour une référence seule. Identifiants numériques en
  chaîne (`"1"`, `"2"`…). Chaque `<rôle>Id` désigne une occurrence existante de la référence ; une
  composition `*` a 0 à 3 parties. Les données calculées n'y figurent pas.
- `data/<ressources>-filtres.json` : **1** filtre plausible par entité qui a un `<<Search>>`, sur
  l'un de ses critères (un critère texte `contains`, à défaut le premier).

### 4.3 La reprise de l'ancien mock autonome

Le mock d'avant l'étape 4 bis était une application Spring Boot à part (`generation.backendMock`,
ex. `mock-api/`, paquet `<domaine>.mock`). Quand il existe :

- son jeu de données (`data/*.json`, écrit à la main) est **copié tel quel** dans
  `service-mock/data/`, si ce dossier n'a pas encore le fichier : il remplace la production d'un
  jeu neuf (section 4.2) ;
- le dossier de l'ancien mock n'est **jamais** supprimé sans accord : le plan propose de le
  retirer, et de retirer la clé `generation.backendMock` ;
- la configuration `backend-mock` de `.claude/launch.json` est réécrite (section 4.5).

### 4.4 Les fichiers écrits à la main partagés avec `refresh-bll`

`api/pom.xml`, `api/src/main/resources/application.properties`, `config/MockConfiguration`,
`BackendApplication`, `service/pom.xml` : créés complets par le premier des deux skills, puis jamais
réécrits. Un serveur produit **avant** l'étape 4 bis a la partie mock en commentaire
(`MockConfiguration`, la dépendance `service-mock` d'`api/pom.xml`, le module du `pom.xml` parent,
`spring.profiles.default=production`) : le signaler dans le plan, et proposer de la reprendre une
fois, à la main, d'après les gabarits (`MockConfiguration` réécrit à neuf s'il est encore tel que le
gabarit l'avait créé). Une ressource sans son bean dans `MockConfiguration` est signalée.

### 4.5 Lancement

Dans `<racine>/.claude/launch.json` (créé s'il manque), ajouter ou mettre à jour, par son nom, la
configuration `backend-mock` :

```json
{
  "name": "backend-mock",
  "runtimeExecutable": "mvn",
  "runtimeArgs": ["-f", "<backend>/<domaine>-backend/pom.xml", "-pl", "api", "spring-boot:run"],
  "port": <port>
}
```

Le profil `mock` est celui par défaut. `-pl api` lit les autres modules dans le dépôt Maven local :
`mvn install` dans `<domaine>-backend` après chaque génération. Elle partage son port avec
`backend-production-h2` : une seule des deux tourne à la fois.

## 5. Préparer les variables, puis le plan

Calculer **toutes** les variables de `09-architecture-api-bff.md`, section 17 (domaine, ressource,
et celles du mock), sans en inventer : imports triés (`java.*` d'abord, puis le reste, par nom
qualifié, caractère par caractère, sans classe du même paquet, seulement ce que le fichier
emploie), composants des `record` dans l'ordre, expressions (`lecture`, `creation`,
`modification`, `valeurMock`).

Montrer, avant d'écrire :

1. `<backend>/<domaine>-backend` et le port retenus, et d'où ils viennent ;
2. les écarts acceptés et les avertissements de la validation ;
3. par ressource : ses champs (gardés, calculés), ses opérations, et celles omises faute d'écran ;
4. l'arborescence prévue, chaque fichier avec son régime et son sort : **créé**, **réécrit**,
   **supprimé**, **laissé tel quel** ;
5. les points à décider (pluriels, conflit de types d'un champ, fichier sans en-tête, partie mock en
   commentaire à reprendre, ancien mock autonome à retirer, modules de `refresh-bll` absents).

**Attendre** la réponse s'il y a un point à décider ou un fichier à supprimer ; sinon, écrire
directement.

## 6. Générer

Appliquer `template/mock/manifeste.yaml` puis `template/backend/manifeste.yaml`, comme
`refresh-bll`, section 5 : répétition et condition par élément, syntaxe de `02-pim-vers-code.md`,
section 11.2, UTF-8 sans BOM, fins de ligne **LF**, une ligne finale ; régime `genere` réécrit,
régime `main` créé complet s'il n'existe pas, sinon jamais touché ; un fichier présent sans l'un des
deux en-têtes n'est jamais écrasé. Aucune balise `{{…}}` ne doit rester. Puis le jeu de données
(section 4.2), s'il manque.

**Orphelins** : dans `service-mock/`, `service/` et `api/` (jamais `service-dal/`, qui appartient à
`refresh-bll`), un fichier qui porte l'en-tête `GÉNÉRÉ` de ce skill (ou l'en-tête partagé) et que
la génération n'a pas produit est **supprimé**, après annonce dans le plan. Un fichier écrit à la
main n'est jamais supprimé : orphelin signalé.

## 7. Régénération : revue des fichiers écrits à la main

Relire, et signaler sans corriger :

- chaque `data/<ressources>.json` : les champs du `<X>Record` qui y manquent (ils vaudront `null`),
  les champs en trop (attribut retiré du PIM), les `<rôle>Id` qui ne désignent aucune occurrence,
  les valeurs dont le type ne suit plus le PIM ; un fichier de données d'une ressource retirée ;
- `MockConfiguration` : une ressource sans son bean, un bean d'une ressource retirée ;
- `application.properties`, `api/pom.xml`, le `pom.xml` parent : la partie mock en commentaire ;
- `service-mock/pom.xml` : une dépendance autre que le contrat (`09-architecture-api-bff.md`,
  section 13).

Corriger seulement si l'utilisateur le demande.

## 8. Vérifier

1. Aucune balise `{{` dans `<domaine>-backend`.
2. `mvn -q install` dans `<domaine>-backend` (la DAL installée au préalable : `refresh-dal`). Une
   erreur dans un fichier **généré** se corrige dans la règle, le gabarit ou le calcul des
   variables, puis le fichier est régénéré ; jamais à la main dans le fichier.
3. Démarrer le profil mock **en arrière-plan**, sur un port libre :
   `mvn -f <backend>/<domaine>-backend/pom.xml -pl api spring-boot:run -Dspring-boot.run.arguments=--server.port=<port libre>`,
   attendre la ligne `Started BackendApplication` et les lignes `[mock] <ressources>.json`, puis
   appeler chaque route (`curl` ; un corps accentué s'envoie en UTF-8, par un fichier) :
   - liste : page 1, une page au-delà de la dernière (`items` vide), `taille=0` → `400`
     (`errors.taille`), `page=abc` → `400` ; les données calculées justes ;
   - options : `200`, triées par libellé ;
   - fiche : `200`, identifiant inconnu → `404` ;
   - enregistrement : corps vide → `400` (`errors` des champs obligatoires), référence inconnue →
     `400` (`errors.<rôle>Id`), corps illisible → `400`, création → `201` (identifiant donné par le
     mock), modification → `200`, `id` inconnu → `404` ;
   - suppression : `204`, puis `404` en lecture et en suppression ;
   - recherche : chaque genre de critère et chaque opérateur, un critère refusé → `400`
     (`criteria[<rang>]`) ; `filterId` du filtre initial → ses lignes, inconnu → `404` ; les routes
     des filtres (`201`, la liste, un filtre, `404`) ;
   - route ou méthode inconnues → `404` ;
   - `MOCK_DELAY_MS` : une réponse retardée.
4. **Déterminisme** : générer une seconde fois dans un dossier vide et comparer les fichiers
   générés : aucun écart ; puis régénérer sur place : aucun fichier ne change.
5. Si le domaine a une démonstration (`refresh-front`), la lancer avec le mock sur le port de
   `code.api` (configuration `backend-mock`) : liste, fiche, création, modification, suppression,
   recherche.
6. Arrêter les serveurs et vérifier qu'aucun processus Java n'écoute encore (`mvn` lance une JVM
   enfant qui peut survivre). Ne pas laisser le mock tourner sans demande ; ne pas commiter sans
   demande.

## 9. Rendre compte

- **Traçabilité** : route → opération de `I<X>Service` → classe du PIM (`xmi:id`) qui la demande →
  `<X>ServiceMock`.
- Fichiers **créés**, **réécrits**, **supprimés**, **laissés tels quels**, orphelins, revue des
  fichiers écrits à la main (section 7).
- Les **données calculées** et leur règle ; les attributs affichés que le mock ne modifie pas (3.1).
- Écarts acceptés, avertissements, points « à confirmer » rencontrés (liste et options sur le même
  chemin, suppression sans contrôle d'intégrité).
- Le résultat du build, de la vérification route par route, du contrôle de déterminisme et, s'il a
  eu lieu, du parcours de la démonstration.
- Pour lancer : la configuration `backend-mock` de `.claude/launch.json` (`mvn -pl api
  spring-boot:run` dans `<domaine>-backend`), puis la démonstration du front, dont le relais `/api`
  vise `http://localhost:<port>`.
