---
name: refresh-backend-mock
description: Crée ou met à jour le backend mock du domaine décrit par le PIM, sans argument — le domaine est l'unique package <<Domain>> du PIM ; tout le reste vient de generation.conf (répertoire du mock, dossier du PIM, pluriels, adresse de l'API) : une application Spring Boot 4 (Maven, Java 21), point de départ du backend, qui sert les besoins d'API que le PIM fait naître (liste paginée, fiche, création, modification, suppression, options de combobox, données calculées par le serveur, recherche filtrée et filtres enregistrés), avec un jeu de données initial, en Generation Gap (fichiers générés réécrits, fichiers écrits à la main préservés). À utiliser quand l'utilisateur demande de générer, régénérer, rafraîchir ou mettre à jour le backend mock, le faux serveur ou l'API simulée du front, ou après un nouvel export XMI de Modelio.
---

# Rafraîchir le backend mock depuis le PIM

Ce skill produit, dans le répertoire `backendMock` de `generation.conf`, un **backend
mock** : une application **Spring Boot** (Maven, Java 21) qui répond aux requêtes que le
front généré par `refresh-front` envoie, tant que l'API réelle n'existe pas. Il sert
**exactement** les besoins d'API du PIM (`02-pim-vers-code.md`, section 8) : ni plus, ni
moins. C'est le **point de départ** du backend : le code généré et le code écrit à la main
sont séparés (section 4.1), pour que le projet puisse grandir sans perdre la génération.

| Règle | Rôle ici |
|---|---|
| `.claude/rules/01-profil.md` | Lecture et **validation** du PIM |
| `.claude/rules/02-pim-vers-code.md` | Noms dérivés (§2), types (§2.1), **besoins d'API** (§8) |
| `.claude/rules/05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`, `08-vue-search.md` | Données des écrans : liste, fiche, formulaire et son niveau 2, recherche (opérateurs, critères, filtres enregistrés) |
| `../refresh-front/SKILL.md` | Lecture de `generation.conf` (section 1), du PIM et sa validation (section 2), pluriels (section 3.1) : appliqués **tels quels** ici |

Le front et le mock sont deux traductions du **même** PIM : une requête que le front
envoie et que le mock ne sert pas (ou l'inverse) est un défaut de l'un des deux skills, à
signaler.

Toute la prose adressée à l'utilisateur est en français.

## 1. La configuration : `generation.conf`

Ce skill ne prend **aucun argument**. Comme `refresh-front` (sa section 1), il lit
`<racine>/generation.conf`, `<racine>` étant le dossier du module (parent du `.claude/`
qui contient ce skill), et le PIM qu'il désigne :

| Entrée | Ce que ce skill en lit | Absente |
|---|---|---|
| `generation.conf` lui-même | Tout ce qui suit | Le signaler, proposer de le créer (forme de `refresh-front`, section 1) et attendre |
| `generation.backendMock` | **`<mock>`** : où écrire le mock | Demander le répertoire (proposer `<front>/mock-api`, `<front>` étant `generation.front`) et le ranger dans le fichier |
| `sources.xmiFront` (défaut `<racine>/XMI/front`) | **`<XMI>`** : `PIM.xmi` (le domaine, ses écrans, attributs, relations) et son profil (désigné par `xsi:schemaLocation`) | `PIM.xmi` absent : demander de l'exporter dans `<XMI>` et s'arrêter ; profil absent : signaler et s'arrêter. Une ancienne clé `sources.xmi` se traite comme dans `refresh-front`, section 1 |
| `code.pluriels` | Les chemins d'API (`/api/<entités>`) | Demandés comme dans `refresh-front`, section 3.1, et rangés dans `generation.conf` |
| `code.api` | Le port d'écoute du mock | `http://localhost:8080`, rangé dans le fichier et annoncé dans le plan |

- Un chemin relatif se lit depuis `<racine>`. Les autres clés servent aux autres skills
  (`sources.module`, `code.portDemo`, `code.libelles` : `refresh-front` ;
  `generation.dal`, `sources.xmiDal` : `refresh-dal` ; `generation.backend`,
  `sources.correspondances` : `refresh-bll`, puis ce skill après la migration du mock
  dans `<domaine>-backend`). Aucune clé
  ne porte le nom d'un domaine ; un ancien `code.domaines` se traite comme dans
  `refresh-front`, section 1.
- Écrire dans `generation.conf` en modifiant son texte à l'endroit voulu, sans le
  réécrire entier : commentaires et ordre des clés gardés.
- **Domaine servi** : l'unique package `<<Domain>>` du PIM (`01-profil.md`, section 3,
  règle V1). Le mock sert ce domaine seul : un autre domaine a son propre export, sa
  propre génération et son propre répertoire `<mock>` (dans le même répertoire, ses
  ressources seraient vues comme retirées du PIM).
- **Port** : celui de `code.api` (`http://localhost:8080` → `8080`) : c'est la cible du
  relais `/api` de la démonstration, qui parle ainsi au mock sans rien changer. Une `api`
  qui n'est pas sur `localhost` : le signaler (la démonstration ne parlera pas au mock).

## 2. Lire et valider le PIM

Appliquer `refresh-front`, section 2, **sans changement** : lecture du XMI, refus de
l'ancienne forme (sans `<<Domain>>`), inventaire, validation V1 à V14. **Rien n'est
généré tant qu'un écart reste ouvert.** Les pluriels manquants se demandent comme dans
`refresh-front`, section 3.1 : les deux skills partagent `generation.conf`.

## 3. Les ressources et leurs besoins d'API

### 3.1 Ressources

Une **ressource** par entité qui a au moins un écran, et une par classe **agrégée** par
un `<<Form>>` ou un `<<Search>>` (référence). Une classe à la fois entité et référence est
**une seule** ressource ; deux classes de même pluriel (la référence `Category` d'un
formulaire et la référence `CategorySearch` d'une recherche, toutes deux `categories`)
aussi : leurs champs s'unissent. Chemin : `/api/<entités>` (pluriel de `generation.conf`).

Une entité qui a un `<<Search>>` a en plus une ressource de **filtres enregistrés**,
`/api/<entités>/filtres` : `<Entité>FilterRecord(id, name, criteria)`, chaque critère
`{ attribute, operator, values }` (`08-vue-search.md`, section 3), gardé tel que reçu.

Les champs d'une occurrence enregistrée (`<Ressource>Record`) sont l'**union** de :

| Source | Champs |
|---|---|
| Classe `<<List>>` | ses attributs |
| Classe `<<Detail>>` | ses attributs |
| Classe `<<Form>>` | ses attributs ; `<rôle>Id` par agrégation ; `<rôle>` (tableau ou objet de `<Partie>`) par composition |
| Classe agrégée (référence, par un formulaire ou une recherche) | ses attributs |

L'identité (`<<Identity>>`) est toujours `id`, une chaîne (`02-pim-vers-code.md`, §2).
Un même nom de champ avec deux types différents selon les classes : écart à signaler,
rien n'est généré.

**Donnée calculée par le serveur** (`02-pim-vers-code.md`, §2.2 et §8) : un attribut d'un
`<<List>>` ou d'un `<<Detail>>` qui porte le **nom d'un rôle d'agrégation** du `<<Form>>`
de la même entité (`ProductList.category` ↔ `ProductForm.category : Category`) n'est
**pas** enregistré : il est calculé à chaque réponse, comme le libellé de l'occurrence
référencée par `<rôle>Id` (premier attribut de la référence qui n'est pas l'identité,
`07-vue-form.md`, section 8, question 2), `null` si elle n'existe pas. Un autre attribut
présent dans la liste ou la fiche mais absent du formulaire est enregistré tel quel : il
vient du jeu de données, et le mock ne peut pas le modifier (le signaler).

### 3.2 Routes

Chaque route est un besoin d'API de `02-pim-vers-code.md`, section 8. Une route n'existe
que si l'écran qui l'utilise existe (`02-pim-vers-code.md`, §3.1) :

| Route | Seulement si | Réponse |
|---|---|---|
| `GET /api/<entités>?page={n}&taille={t}` | l'entité a un `<<List>>` | `200` `{ items, page, size, totalItems, totalPages }` ; `items` ne porte que les attributs du `<<List>>` (calculés compris) ; `totalPages` ≥ 1 ; `400` si `page` ou `taille` n'est pas un entier ≥ 1 ; une page au-delà de la dernière rend `items: []` |
| `GET /api/<entités>/{id}` | l'entité a un `<<Detail>>` ou un `<<Form>>` | `200` : union des champs du `<<Detail>>` et du `<<Form>>` (calculés compris) ; `404` |
| `POST /api/<entités>` | l'entité a un `<<Form>>` | Création **et** modification. Corps : `id`, attributs du `<<Form>>`, `<rôle>Id`, compositions. Validation (ci-dessous). `id` absent ou `null` : création, `201` et l'occurrence (champs du `<<Form>>` et `id` donné par le mock) ; sinon : modification de l'occurrence `id`, `200` et l'occurrence, `404` si elle est inconnue ; `400` |
| `DELETE /api/<entités>/{id}` | l'entité a un `<<Detail>>` | `204` ; `404` |
| `GET /api/<références>` (sans `page`) | la classe est agrégée par un `<<Form>>` ou un `<<Search>>` | `200` `[{ id, <attributs de la référence> }]`, liste complète, triée par libellé |
| `POST /api/<entités>/recherche?page={n}&taille={t}` | l'entité a un `<<Search>>` | Corps `{ filterId, criteria }`. `filterId` non nul : les critères du filtre enregistré (`404` s'il est inconnu) ; sinon `criteria`. Les lignes de la liste (champs **calculés compris**) qui satisfont **tous** les critères, puis la page, comme le `GET` paginé ; `400` : page ou taille invalides, attribut inconnu (ni champ du `<Ressource>Record`, ni champ calculé), opérateur inconnu ou interdit pour le type, nombre de valeurs faux (deux pour `between`, une sinon), valeur du mauvais type |
| `GET /api/<entités>/filtres` | l'entité a un `<<Search>>` | `200` `[{ id, name, criteria }]`, triés par nom |
| `GET /api/<entités>/filtres/{id}` | l'entité a un `<<Search>>` | `200` `{ id, name, criteria }` ; `404` |
| `POST /api/<entités>/filtres` | l'entité a un `<<Search>>` | Corps `{ name, criteria }` : `name` non vide, critères valides (mêmes contrôles que la recherche) ; `201` et `{ id, name, criteria }` ; `400` |

- **Liste et options sur le même chemin** (entité qui est aussi une référence) : un
  `GET` avec `page` ou `taille` rend la page, sans les deux rend les options
  (`02-pim-vers-code.md`, §8, point « à confirmer ») ; le rappeler dans le compte rendu.
  Une entité qui n'est **pas** une référence : `GET` sans paramètres = page 1, taille 5.
- **Validation** d'un `POST` d'enregistrement (`id` : absent, `null` ou une chaîne) : chaque attribut de multiplicité `1` du `<<Form>>`
  est présent, du bon type (`02-pim-vers-code.md`, §2.1), et non vide (chaîne vide après
  `trim()`) ; un attribut `0..1` est absent, `null` ou du bon type ; un `<rôle>Id`
  obligatoire (agrégation `1`) est présent ; un `<rôle>Id` non `null` désigne une
  occurrence **existante** de la référence ; chaque partie d'une composition respecte
  les multiplicités de sa classe. Un champ inconnu est ignoré. Réponse `400` :
  `{ "message": "<phrase en français>", "errors": { "<champ>": "<raison>" } }`.
- **Erreurs** : `404` `{ "message": "… introuvable." }` ; méthode ou chemin inconnus :
  `404` `{ "message": "Route inconnue : <méthode> <chemin>" }` ; corps illisible : `400` ;
  toute autre exception (défaut du mock) : `500 { "message": "Erreur interne.",
  "errorId": "<identifiant>" }`, journalisée avec sa pile. **Un seul corps d'erreur**,
  `{ message, errors?, errorId? }`, celui de la production (`13-exceptions.md`,
  section 4.2) ; le mock réalise tout le contrat et ne rend jamais de `501`. Le front lit le
  statut (sa catégorie), `errors` (sous les champs) et `errorId` ; `message` sert au
  journal.
- **Critères** (`08-vue-search.md`, section 2) : un texte est comparé **sans tenir compte
  de la casse** (`contains`, `startsWith`, `endsWith`, `equals`) ; un nombre par sa valeur
  (`Long` ou `Double`) ; une date (chaîne `AAAA-MM-JJ`) par ordre des chaînes ; un booléen
  et une identité de référence par égalité ; `between` : bornes incluses. Une valeur
  `null` dans la ligne ne satisfait aucun critère, sauf `notEquals`. Le type d'un attribut
  vient de la classe du PIM qui le déclare (`<<List>>`, puis `<<Search>>`) ; un champ
  calculé est un texte.
- **Suppression** : sans contrôle d'intégrité (une catégorie utilisée peut être
  supprimée ; le libellé calculé devient `null`) ; le rappeler dans le compte rendu.
- Pas de CORS : la démonstration passe par le relais `/api` de Vite.

## 4. Les fichiers

Le mock est une application **Spring Boot 4.1** (`spring-boot-starter-webmvc`, Jackson 3),
construite par **Maven**, en **Java 21**, sans autre dépendance (ni base de données, ni
bibliothèque de validation : la validation de la section 3.2 est écrite dans le code
généré). `<paquet>` est le paquet Java racine : `<domaine>` sans tiret, suivi de `.mock`
(`ctg.mock`, `pricelist.mock`).

```text
<mock>/
  pom.xml                                         écrit à la main : parent Spring Boot, Java 21, dépendances
  README.md                                       généré : les routes servies, comment lancer
  data/<entités>.json                             écrit à la main : le jeu de données initial de la ressource
  data/<entités>-filtres.json                     écrit à la main : les filtres enregistrés initiaux (entité qui a un <<Search>>)
  src/main/resources/application.properties       écrit à la main : port, délai, dossier des données
  src/main/java/<paquet>/
    MockApplication.java                          écrit à la main : le point d'entrée Spring Boot
    extension/ExtensionController.java            écrit à la main : routes ajoutées hors convention (vide au départ)
    generated/
      MockRequestLog.java                         généré : journal d'une ligne par requête, délai de réponse
      MockErrors.java                             généré : 400 (corps illisible), 404 (route inconnue)
      MockStartupLog.java                         généré : port et liste des routes au démarrage
      store/Collection.java                       généré : collection en mémoire, identifiants
      store/MockStore.java                        généré : les collections, chargées depuis data/
      model/<Ressource>Record.java                généré : une occurrence enregistrée (et <Partie> par composition)
      model/<Entité>FilterRecord.java             généré : un filtre enregistré (entité qui a un <<Search>>)
      search/CriteriaMatcher.java                 généré : contrôle et application des critères (3.2), si une recherche existe
      resource/<Ressource>Controller.java         généré : les routes de la ressource (3.2), validation, champs calculés, recherche
      resource/<Entité>FilterController.java      généré : les routes des filtres enregistrés (entité qui a un <<Search>>)
```

### 4.1 Régimes (Generation Gap)

La frontière est le **paquet** : tout ce qui est sous `<paquet>.generated` est généré, le
reste est écrit à la main. Le code écrit à la main n'hérite pas du code généré et ne le
modifie pas ; il ajoute ses propres classes (contrôleurs, services) à côté.

| Régime | En-tête | À la génération |
|---|---|---|
| **Généré** | `// GÉNÉRÉ depuis le PIM (XMI/front/PIM.xmi) par le skill refresh-backend-mock :`<br>`// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.` (`<!-- … -->` pour le README) | Toujours réécrit en entier |
| **Écrit à la main** | `// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-backend-mock), jamais réécrit : …` (`<!-- … -->` pour le `pom.xml`, `# …` pour `application.properties`) | Créé s'il n'existe pas ; sinon **jamais touché** |

`data/*.json` (pas de commentaire en JSON) sont écrits à la main par leur emplacement. Un
fichier sans en-tête à un emplacement que ce skill doit écrire : ne jamais l'écraser ; le
signaler et demander. Un fichier généré qui ne correspond plus à rien (ressource retirée)
est supprimé, après l'avoir annoncé ; un fichier écrit à la main ne l'est jamais (orphelin
signalé).

**Ancien mock Node** (version antérieure de ce skill : `src/server.ts`, `src/http.ts`,
`src/store.ts`, `src/model/*.ts`, `src/resources/*.ts`) : ses fichiers générés sont
supprimés, après l'avoir annoncé ; `package.json` et `src/extensions.ts`, écrits à la
main, sont signalés comme orphelins ; `data/*.json` est repris tel quel.

### 4.2 Contenu

- **`pom.xml`** : parent `org.springframework.boot:spring-boot-starter-parent` (4.1.x),
  `groupId` `<paquet>` sans `.mock`, `artifactId` le nom du dossier `<mock>`,
  `java.version` 21, dépendance `spring-boot-starter-webmvc`, plugin
  `spring-boot-maven-plugin` avec `<jvmArguments>-Djdk.net.unixdomain.tmpdir=${project.build.directory}</jvmArguments>`
  (commenté) : sous Windows, chaque sélecteur NIO de Tomcat ouvre un socket Unix local
  dans le dossier temporaire, et un dossier temporaire qui les refuse (logiciel de
  sécurité) empêche le serveur de démarrer (« Unable to establish loopback connection »).
- **`application.properties`** : `server.port=${PORT:<port>}` (le port de la section 1),
  `mock.delay-ms=${MOCK_DELAY_MS:0}`, `mock.data-dir=data` (relatif au dossier de
  lancement : `<mock>`).
- **`MockApplication`** : `@SpringBootApplication`, `main` ; le balayage des composants
  couvre `generated` et `extension`.
- **`MockRequestLog`** (`OncePerRequestFilter`) : attend `mock.delay-ms`, puis journalise
  une ligne par requête (`[mock] GET /api/products?page=1&taille=5 → 200`).
- **`MockErrors`** (`@RestControllerAdvice`) : corps illisible
  (`HttpMessageNotReadableException`) → `400` ; route ou méthode inconnues
  (`NoResourceFoundException`, `NoHandlerFoundException`,
  `HttpRequestMethodNotSupportedException`) → `404 { message: "Route inconnue : <méthode>
  <chemin>" }` ; toute autre exception → `500 { message: "Erreur interne.", errorId }`
  (`errorId` : 8 caractères d'un UUID aléatoire, écrit dans la ligne
  `[mock] erreur interne <errorId>` avec la pile).
- **`MockStartupLog`** (`ApplicationReadyEvent`) : `[mock] à l'écoute sur
  http://localhost:<port>` et la liste des routes.
- **`Collection<T>`** : une collection en mémoire, `synchronized` ; nouvel identifiant :
  le plus grand identifiant numérique + 1, en chaîne ; un `UUID` si les identifiants ne
  sont pas numériques.
- **`MockStore`** (`@Component`) : une `Collection` par ressource, chargée **au démarrage**
  depuis `data/<entités>.json` par le `ObjectMapper` de Spring (les écritures ne sont pas
  gardées : un redémarrage revient au jeu initial, le dire dans le README). Une
  occurrence du fichier à qui il manque un champ du `<Ressource>Record` le reçoit à `null`
  (ou une liste vide pour une composition `*`), avec un avertissement au démarrage ; un
  champ en trop est ignoré et signalé.
- **`<Ressource>Record`** : un `record` Java, un composant par champ (3.1), l'identité
  `id` en premier ; `String` pour un texte et pour toute identité, `Long` / `Double` /
  `Boolean` pour un nombre ou un booléen (types objet : `null` possible pour `0..1`).
- **`<Ressource>Controller`** (`@RestController`) : les routes de la section 3.2, la
  validation (corps reçu en `Map<String, Object>`, réponse `400 { message, errors }`), la
  projection des champs de chaque réponse (un `record` par forme de réponse : ligne de
  liste, page, occurrence lue, occurrence enregistrée, option) et le calcul des données
  calculées (3.1). Commentaires en français : la classe du PIM et la ligne de
  `02-pim-vers-code.md`, §8, à l'origine de chaque route.
- **`CriteriaMatcher`** : à partir des types des attributs filtrables d'une ressource
  (une table nom → type, générée), contrôle un critère (`400 { message, errors }` en cas
  de refus, la clé de `errors` étant `criteria[<rang>]`) et dit si une ligne (sa
  projection en `Map`) le satisfait (section 3.2, « Critères »).
- **`<Entité>FilterController`** : les routes des filtres enregistrés ; les filtres sont
  gardés dans une `Collection` du `MockStore`, chargée depuis `data/<entités>-filtres.json`
  (perdus au redémarrage, comme les autres écritures). La route `recherche` est dans le
  `<Ressource>Controller` de l'entité, qui lit les filtres dans le `MockStore`.
- **`ExtensionController`** : vide, avec en commentaire un exemple (filtre de la liste par
  une autre entité,
  `02-pim-vers-code.md`, §10, « Hors convention »). Une route écrite à la main ne peut
  pas reprendre la méthode et le chemin d'une route générée : Spring refuse de démarrer
  (« Ambiguous mapping ») ; le dire dans le commentaire.
- **`data/<entités>.json`**, produit **complet** à sa première création : un tableau
  d'occurrences plausibles, en français, cohérentes avec le domaine (noms tirés du nom
  des classes et des attributs). **12** occurrences pour une entité qui a un `<<List>>`
  (trois pages de 5), **4** pour une référence seule. **`data/<entités>-filtres.json`** :
  **1** filtre plausible par entité qui a un `<<Search>>`, sur l'un de ses critères (un
  critère texte `contains`, à défaut le premier critère). Chaque `<rôle>Id` désigne une
  occurrence existante de la référence ; une composition `*` a 0 à 3 parties. Les
  données calculées n'y figurent pas.
- **`README.md`** : les routes servies (méthode, chemin, réponse, classe du PIM qui la
  demande), le port, `MOCK_DELAY_MS`, la remise à zéro par redémarrage, le partage
  généré / écrit à la main, et comment lancer (`mvn spring-boot:run` dans `<mock>`).

### 4.3 Lancement

Dans `<racine>/.claude/launch.json` (créé s'il manque), ajouter ou mettre à jour, par
son nom, la configuration :

```json
{
  "name": "backend-mock",
  "runtimeExecutable": "mvn",
  "runtimeArgs": ["-f", "<mock>/pom.xml", "spring-boot:run"],
  "port": <port>
}
```

`<mock>` s'écrit relatif à `<racine>` s'il en est un sous-dossier, absolu sinon.

## 5. Le plan

Montrer, avant d'écrire :

1. `<mock>` et le port retenus, et d'où ils viennent (`generation.conf`) ;
2. les écarts acceptés et les avertissements de la validation ;
3. par ressource : ses champs (enregistrés, calculés), ses routes, et les routes omises
   faute d'écran ;
4. l'arborescence prévue, chaque fichier avec son régime et son sort : **créé**,
   **réécrit**, **supprimé**, **laissé tel quel** ;
5. les points à décider (ports différents, fichier sans en-tête, pluriels, conflit de
   types d'un champ).

**Attendre** la réponse s'il y a un point à décider ou un fichier à supprimer ; sinon,
écrire directement.

## 6. Régénération : revue des fichiers écrits à la main

Les jeux de données ne sont jamais réécrits. À chaque régénération, relire chaque
`data/<entités>.json` et lister (sans le corriger) : les champs du `<Ressource>Record`
qui y manquent (ils vaudront `null`), les champs en trop (attribut retiré du PIM), les
`<rôle>Id` qui ne désignent aucune occurrence, et les valeurs dont le type ne suit plus
le PIM. Relire les classes écrites à la main (`extension/`, et celles ajoutées à côté) :
une route qui reprend la méthode et le chemin d'une route générée est signalée (Spring
refuserait de démarrer), comme un import d'une classe générée disparue. Relire le
`pom.xml` : une version de Spring Boot ou de Java qui ne suit plus la section 4.2 est
signalée. Corriger seulement si l'utilisateur le demande.

## 7. Vérifier

1. `mvn -q -f <mock>/pom.xml package` (compilation et paquet ; aucun test n'est généré).
   Une erreur dans un fichier **généré** se corrige dans la génération (ce skill), puis
   le fichier est régénéré ; jamais à la main dans le fichier.
2. Démarrer le mock **en arrière-plan** sur un port libre (`java
   -Djdk.net.unixdomain.tmpdir=<mock>/target -jar target/<artifactId>-<version>.jar
   --server.port=<port libre>` dans `<mock>`), attendre la ligne `[mock] à l'écoute`, puis
   appeler chaque route générée (`curl`) :
   - `GET` de la page 1 et d'une page au-delà de la dernière, `taille=0` → `400` ;
   - `GET /{id}` d'une occurrence existante → `200`, d'un identifiant inconnu → `404` ;
   - `POST` d'un corps vide → `400` avec `errors`, d'un corps illisible → `400`, d'un
     corps valide sans `id` → `201`, puis `POST` du même corps avec l'`id` reçu → `200`,
     puis `POST` avec un `id` inconnu → `404`, puis `DELETE` → `204`, puis `GET /{id}`
     → `404` ;
   - les options d'une référence → `200`, triées ;
   - avec une recherche : `POST …/recherche` avec chaque opérateur d'un critère de chaque
     type → les lignes attendues ; un attribut ou un opérateur inconnus → `400` ;
     `filterId` du filtre initial → ses lignes, inconnu → `404` ; `POST …/filtres` → `201`,
     puis `GET …/filtres` le liste et `GET …/filtres/{id}` le rend ;
   - une donnée calculée (libellé de la référence) présente et juste ;
   - une route inconnue et une méthode inconnue → `404`.
3. Vérifier aussi le lancement réel : `mvn -f <mock>/pom.xml spring-boot:run` (avec
   `PORT=<port libre>`), jusqu'à la ligne `[mock] à l'écoute` et une route qui répond.
4. Arrêter le serveur, et vérifier qu'aucun processus Java n'écoute encore le port
   (`mvn` lance un JVM enfant qui peut survivre). Ne pas laisser le mock tourner sans
   demande ; ne pas commiter sans demande.

## 8. Rendre compte

- **Traçabilité** : besoin d'API (méthode, chemin) → classe du PIM (`xmi:id`) qui le
  demande → fichier qui le sert.
- Fichiers **créés**, **réécrits**, **supprimés**, **laissés tels quels**, orphelins.
- Les **données calculées** et leur règle de calcul ; les attributs affichés que le mock
  ne peut pas modifier (3.1).
- La **revue des fichiers écrits à la main** (section 6) pour une régénération.
- Écarts acceptés, avertissements, points « à confirmer » rencontrés (liste et options
  sur le même chemin, suppression sans contrôle d'intégrité).
- Le résultat du build et de la vérification (section 7), route par route.
- Pour lancer : `mvn spring-boot:run` dans `<mock>` (configuration `backend-mock` de
  `.claude/launch.json`), puis la démonstration du front, dont le relais `/api` vise
  `http://localhost:<port>`.
