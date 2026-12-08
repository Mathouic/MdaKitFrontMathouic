# Correspondance modèle PIM → code

> Statut : décisions du 2026-11-27 intégrées. Cette règle fixe, par **convention**, ce que
> chaque stéréotype du profil `PIMFront` (`01-profil.md`) produit dans l'architecture de
> `04-architecture-front.md`. Ce qui est propre à chaque type de vue est dans sa règle :
> `05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`, `08-vue-search.md`. La forme exacte de chaque
> fichier produit est donnée par les **gabarits** du module (`.claude/rules/template/`,
> section 11). Les règles et les gabarits du module suffisent à générer : **aucun autre
> projet n'est lu**.

## 1. Principe

- Le PIM dit **quoi** (un domaine, ses écrans, leurs données). Le profil n'a pas de
  valeur étiquetée : **tout comportement vient du stéréotype**, selon les conventions
  ci-dessous. Deux classes de même stéréotype produisent du code de même forme.
- Le code produit suit `04-architecture-front.md` **sans exception** : architecture,
  bus et bindings, accès aux API, dossiers, nommage. Cette règle-ci ne la recopie pas ;
  elle dit **quels éléments** (opérations, attributs, contrats, bindings) chaque élément
  du PIM fait naître. Les **gabarits** (section 11) disent la forme de chaque fichier.
- **Generation Gap** (`04-architecture-front.md`, section 4) : un fichier est soit
  **généré** (réécrit à chaque génération), soit **écrit à la main** (créé une fois,
  jamais réécrit). La répartition est en section 9 et dans le manifeste de chaque
  gabarit.
- Le PIM est d'abord **validé** (`01-profil.md`, section 7) : rien n'est généré tant
  qu'un écart reste ouvert.

## 2. Noms dérivés

| Nom | Source | Exemple |
|---|---|---|
| `<Domaine>` | Nom du package `<<Domain>>` | `Catalog` |
| `<domaine>` | `<Domaine>` en minuscules, mots séparés par `-` (nom du projet et du paquet npm) | `catalog`, `price-list` |
| `<Écran>` | Nom de la classe d'écran, **tel quel** | `ProductList`, `ProductDetail`, `ProductForm`, `ProductSearch` |
| `<Entité>` | Nom du package `<<Feature>>` qui contient l'écran | `Product` |
| `<Rôle>` | Nom de l'extrémité d'association côté niveau 2 (formulaire, recherche), première lettre en majuscule ; `<rôle>` : première lettre **toujours** en minuscule, même si le PIM l'écrit en majuscule (V17) | `Category`, `category` |
| `<entités>` | Pluriel de l'entité, pour les chemins d'API | `products` |

Notations : `<entité>`, `<rôle>`… = première lettre en minuscule (`product`).

**Le pluriel n'est jamais calculé** : le générateur **demande** `<entités>` pour chaque
entité (feature et classe agrégée) qui n'en a pas encore, et range la réponse dans
`generation.conf` (`code.pluriels`), avec les autres paramètres de génération.

| Élément du PIM | Code |
|---|---|
| `<<Domain>> <Domaine>` | Projet d'équipe `streams/<domaine>` (dans le répertoire du front, `generation.front` de `generation.conf`), paquet `@<domaine>/features` ; le chemin du projet n'est écrit dans aucun fichier de configuration |
| `<<Feature>> <Entité>` | Les fonctionnalités de ses écrans et les bindings qui les relient ; dans la démonstration, ses routes, ses pages et son entrée de menu |
| Classe d'écran `<Écran>` | Fonctionnalité `features/<Écran>` : `<Écran>View`, `<Écran>Model`, `<Écran>ModelReader`, `<Écran>BaseController`, `<Écran>Controller` ; canaux `'<Écran>.<opération>'` |
| Attribut `<<Identity>>` (`id`) | `id` dans les types ; `<entité>Id` dans le modèle d'une fiche ou d'un formulaire ; `selectedId` dans le modèle d'une liste ; `filterId` (le filtre enregistré) dans le modèle d'une recherche. **Jamais affiché** (section 2.2) |
| Attribut | Champ `readonly` du type de données ; attribut privé du modèle (formulaire) |

**Noms des paquets npm**, fixés par convention, sans paramètre : la plateforme est
`@platform/core` et `@platform/ui` ; un domaine est **un** paquet, `@<domaine>/features`
(`@catalog/features`, `@order/features`, `@billing/features`), qui contient toutes les
fonctionnalités de ses features. Le nom du paquet d'un domaine se déduit du PIM.

Le nom de la fonctionnalité est **toujours** celui de la classe d'écran : un `<<Form>>`
`ProductForm` donne `features/ProductForm`.

### 2.1 Types

| Type UML | TypeScript | Champ de formulaire |
|---|---|---|
| `String` | `string` | `<input type="text">` |
| `Integer` | `number` | `<input type="number">` |
| `Real` | `number` | `<input type="number" step="any">` |
| `Boolean` | `boolean` | `<input type="checkbox">` |
| `Date` (type nommé `Date`, `01-profil.md`, section 6.1) | `string`, au format ISO `AAAA-MM-JJ` | `<input type="date">` |
| Multiplicité `0..1` | `T \| null` | Champ facultatif |
| Multiplicité `1` | `T` | Champ obligatoire (validation, `07-vue-form.md`, section 2) |

**Multiplicité par défaut.** En UML, un attribut sans multiplicité vaut `1` : il est
donc **obligatoire**. L'analyste met `0..1` sur chaque champ facultatif ; c'est la seule
façon de le dire.

**Champ facultatif et saisie.** Une saisie HTML ne connaît que la chaîne : pour un
attribut `0..1`, le contrôleur range `null` quand le champ est vide (après `trim()` pour
un texte, champ numérique vide), et la vue affiche `null` comme un champ vide. Une case
à cocher n'est jamais vide : un `Boolean [0..1]` est lu comme `Boolean [1]` (`false`
par défaut), et le générateur le signale.

**Champ numérique obligatoire** (décision du 2026-11-27). Dans le **modèle d'un
formulaire**, un attribut `Integer [1]` ou `Real [1]` est `number | null`, `null` au
départ : `null` est le champ vide, que la validation générée refuse (`07-vue-form.md`, section 2). Le type
de l'occurrence (`model/<Entité>.ts`) et le corps envoyé au serveur gardent `number` : le
cadre de `save` passe la valeur au proxy après la validation, qui garantit qu'elle n'est
pas `null`. Ailleurs (liste, fiche), un nombre obligatoire reste `number`.

### 2.2 L'identité est masquée

L'attribut `<<Identity>>` sert à **désigner** une occurrence (sélection, adresse,
chemins d'API, message publié) ; il n'est **jamais affiché** : ni colonne de liste, ni
champ de fiche, ni champ de formulaire, ni colonne d'une liste éditable. Il reste un
champ des types (`<Entité>Item.id`, `<Entité>.id`) et du modèle.

**Seule l'identité est masquée** : tout autre attribut d'une liste ou d'une fiche est
affiché. L'identifiant d'une **autre** entité (`categoryId`) n'a donc pas sa place dans
une classe `<<List>>` ou `<<Detail>>` : la donnée affichée (`category`, son libellé) est
calculée par le serveur (section 8). Le générateur **signale** tout attribut nommé
`<x>Id` qui n'est pas l'identité de sa classe `<<List>>` ou `<<Detail>>` ; s'il est
gardé, il est affiché. (Dans un formulaire, l'identifiant d'une référence vient de
l'agrégation, `<rôle>Id`, jamais d'un attribut.)

## 3. Le domaine et ses features : `<<Domain>>`, `<<Feature>>`

Un package `<<Domain>>` produit :

- le projet `streams/<domaine>/` (`package.json`, `tsconfig*.json`, `vite.config.ts`,
  `.dependency-cruiser.cjs`, `src/env.d.ts`), créé par le skill `refresh-front` d'après
  ses gabarits (`assets/`) la première fois que le domaine est généré ;
- pour chaque `<<Feature>>`, une fonctionnalité par classe d'écran (`05-vue-list.md`, `06-vue-detail.md`,
  `07-vue-form.md`, `08-vue-search.md`), avec ses deux points d'entrée
  dans le champ `exports` du `package.json` (`./<Écran>` et `./<Écran>/composition`) ;
- les **bindings** qui branchent ses écrans entre eux et sur la navigation (section 7),
  dans l'application d'assemblage **et** dans la démonstration du domaine
  (`streams/<domaine>/demo`).

Dans l'**application d'assemblage**, il ne produit **ni** layout, **ni** pages, **ni**
routes, **ni** menu, **ni** la navigation elle-même : l'équipe de l'application les
écrit (`04-architecture-front.md`, section 1). La section 7.1 dit ce que la navigation doit
offrir pour que les bindings générés s'y branchent.

**La démonstration du domaine fait exception** (section 3.2) : sa navigation, ses
pages, ses routes et son menu sont générés.

### 3.1 Écrans présents : rien vers un écran absent

Les écrans d'une entité sont ceux de **sa** `<<Feature>>` (`01-profil.md`, section 3) :
au plus une liste, une fiche, un formulaire et une recherche. Une feature peut n'en avoir
qu'une partie (une liste sans formulaire, une fiche seule…) ; une recherche demande une
liste (V15). Une opération qui **demande un autre écran** n'est produite que si
cet écran existe pour la même entité ; ses contrats, ses boutons, ses bindings et les
contrats de navigation qu'ils utilisent suivent.

| Élément produit | Seulement si l'entité a |
|---|---|
| `open<Entité>` (liste : clic sur une ligne ouvre la fiche) | un `<<Detail>>` |
| `new<Entité>` (liste : bouton « Nouveau ») | un `<<Form>>` |
| `edit<Entité>` (fiche : bouton « Modifier ») | un `<<Form>>` |
| `select<Entité>` (liste : ligne mise en évidence) | un `<<Detail>>` ou un `<<Form>>` |
| `refresh` (liste) et les bindings `<ÉcranListe>/<ÉcranFiche>Binding`, `<ÉcranListe>/<ÉcranFormulaire>Binding` | respectivement un `<<Detail>>` (suppression) et un `<<Form>>` (enregistrement) ; `refresh` existe si l'un des deux existe |
| `Navigation/<ÉcranFormulaire>Binding` : retour à la fiche après `saveOut` ou `cancelOut` | un `<<Detail>>` ; sinon `close<Entité>Form()` dans tous les cas |
| `Navigation/<ÉcranFiche>Binding` : `close<Entité>` après suppression | toujours (la fiche se ferme elle-même) |
| Dans la liste : `criteria`, `filterId`, `setCriteria`, `setFilterId` et la requête `POST …/recherche` ; dans la navigation : le paramètre `filtre`, `Open<Entité>ListFilterIn`, `Add<Entité>SavedFilterIn`, les filtres enregistrés du menu ; les bindings `<ÉcranListe>/<ÉcranRecherche>Binding`, `Navigation/<ÉcranRecherche>Binding`, `<ÉcranRecherche>/NavigationBinding` | un `<<Search>>` (`08-vue-search.md`, sections 6 à 8) |

Le générateur liste, pour chaque entité, les écrans trouvés et les éléments omis.

### 3.2 La démonstration du domaine : navigation générée

Décision du 2026-11-27 : la démonstration d'un domaine (`streams/<domaine>/demo`) est
**entièrement produite depuis le PIM**, pour qu'un domaine se montre sans rien écrire.
Le générateur y produit, pour chaque `<<Feature>>` du domaine :

- la **navigation** : son modèle (la route de l'entité, la demande en attente et, avec une
  recherche, les filtres enregistrés), son
  contrôleur, ses contrats d'entrée et de sortie, la vue qui lit l'adresse
  (`<Entité>RouteObserver`), le menu (`menu.ts`, `AppMenu`) et, avec une recherche, le
  proxy qui lit les filtres enregistrés (`navigation/api/<entité>FilterApi.ts`). Ses contrats sont
  **exactement** ceux de la section 7.1 : une application d'assemblage qui les offre
  sous les mêmes noms reçoit les mêmes bindings ;
- les **pages** (`<Entité>Page` : la recherche au-dessus de la liste, et à côté la fiche ; `<Entité>FormPage` : le formulaire, seul, dans tout l'espace de travail ;
  `<Entité>DetailPage`) et les **routes** :

  | Adresse | Page |
  |---|---|
  | `/<entités>` (`?page=n` au-delà de la première ; `?filtre=<id>` : un filtre enregistré, avec une recherche) | La liste (et la recherche) |
  | `/<entités>/:<entité>Id` | La fiche, à côté de la liste |
  | `/<entités>/nouveau` | Le formulaire de création, seul : il prend tout l'espace de travail, à la place de la liste |
  | `/<entités>/:<entité>Id/modifier` | Le formulaire de modification, seul, dans tout l'espace de travail |

- `App.tsx`, qui crée les bindings de la section 7.2 et place les vues ;
- les éléments qui demandent un écran absent sont omis (section 3.1).

Restent **écrits à la main**, créés une fois à l'initialisation du domaine : le point
d'entrée (`main.tsx`, `index.html`), les styles, le layout, l'accueil, la page
introuvable, et le CSS de chaque page d'entité.

La forme des fichiers est donnée par les gabarits `template/demo/` (section 11), répétés
par entité ; l'architecture de la navigation est dans `04-architecture-front.md`,
section 9. Ce qui est hors convention (section 10) s'écrit à la
main, dans des fichiers à soi : un fichier généré de la démonstration ne se modifie pas.

## 4. `<<List>>` : la liste paginée

Règle propre : **`05-vue-list.md`** (lecture dans le PIM, données, préférence de taille de
page, opérations du contrôleur, « pas commencé », réponse périmée, vue). Gabarits :
`template/feature/list/`.

## 5. `<<Detail>>` : la fiche

Règle propre : **`06-vue-detail.md`** (lecture dans le PIM, données, opérations du
contrôleur, suppression, vue). Gabarits : `template/feature/detail/`.

## 6. `<<Form>>` : le formulaire

Règle propre : **`07-vue-form.md`** (graphe d'objets de niveau 2, classes non
stéréotypées, niveau 1 et validation générée, combobox, liste éditable, cartouche
repliable, questions ouvertes). Gabarits : `template/feature/form/`.

## 6 bis. `<<Search>>` : la recherche

Règle propre : **`08-vue-search.md`** (lecture dans le PIM, opérateurs, critères et leur
validation générée, filtre enregistré, ce que la recherche ajoute à la liste et à la
navigation, bindings, API). Gabarits : `template/feature/search/`, et les blocs `aSearch` de
`template/feature/list/` et `template/demo/`.

## 7. Bindings : la navigation par convention

Les liens entre les écrans d'une même feature ne sont pas modélisés (`01-profil.md`,
section 3) : le générateur produit les bindings suivants (gabarits : `template/demo/bindings/`).

### 7.1 Contrats attendus de la navigation

La navigation de l'application d'assemblage est écrite par son équipe ; celle de la
démonstration du domaine est générée (section 3.2). Pour chaque entité, l'une et
l'autre offrent, **sous ces noms** :

| Sens | Contrat | Rôle |
|---|---|---|
| Entrée | `Open<Entité>ListPageIn.open<Entité>ListPage(page, chain)` | Porter la page de la liste dans l'adresse |
| Entrée | `Open<Entité>In.open<Entité>(<entité>Id, chain)` | Ouvrir la fiche |
| Entrée | `Close<Entité>In.close<Entité>(<entité>Id, chain)` | Fermer la fiche si elle montre cette occurrence |
| Entrée | `Open<Entité>FormIn.open<Entité>Form(<entité>Id \| null, chain)` | Ouvrir le formulaire (création si `null`) |
| Entrée | `Close<Entité>FormIn.close<Entité>Form(chain)` | Fermer le formulaire |
| Sortie | `show<Entité>ListOut { page }` | L'adresse montre cette page de la liste (page validée : absente, non entière ou < 1 → 1) |
| Sortie | `show<Entité>Out { <entité>Id }` | L'adresse montre une fiche (ou aucune : `null`) |
| Sortie | `show<Entité>FormOut { <entité>Form }` | L'adresse montre un formulaire (`{ <entité>Id }`, ou `null`) |
| Entrée | `Open<Entité>ListFilterIn.open<Entité>ListFilter(filterId \| null, chain)` | Avec une recherche : porter un filtre enregistré (ou aucun) dans l'adresse, page 1 |
| Entrée | `Add<Entité>SavedFilterIn.add<Entité>SavedFilter(<entité>SavedFilter, chain)` | Avec une recherche : ajouter un filtre enregistré (`{ id, name }`) au menu |

Avec une recherche, `show<Entité>ListOut` porte aussi `filterId` (le paramètre `filtre` de
l'adresse, ou `null`) : `show<Entité>ListOut { page, filterId }`.

Un contrat manquant est signalé avant de générer le binding qui l'utilise.

### 7.2 Bindings produits

`<ÉcranListe>`, `<ÉcranFiche>`, `<ÉcranFormulaire>`, `<ÉcranRecherche>` : le nom, **tel que
dans le PIM**, de la classe `<<List>>`, `<<Detail>>`, `<<Form>>`, `<<Search>>` de la feature
(`ProductList`, ou `PrdL`).
Un binding est nommé d'après les fonctionnalités qu'il relie (le dossier : celle qu'il
alimente ; le nom : celle qu'il écoute), donc d'après leurs écrans, jamais d'après un nom
reconstruit sur l'entité. Seul le vocabulaire de la navigation (section 7.1 :
`open<Entité>Form`, `show<Entité>ListOut`…) est bâti sur l'entité.

| Fichier (`bindings/<Cible>/<Source>Binding.ts`) | Écoute | Appelle |
|---|---|---|
| `Navigation/<ÉcranListe>Binding` | `open<Entité>Out`, `new<Entité>Out`, `goToPageOut`, `changePageSizeOut` | `open<Entité>(id)`, `open<Entité>Form(null)`, `open<Entité>ListPage(page)`, `open<Entité>ListPage(1)` |
| `Navigation/<ÉcranFiche>Binding` | `edit<Entité>Out`, `delete<Entité>Out` | `open<Entité>Form(id)`, `close<Entité>(id)` |
| `Navigation/<ÉcranFormulaire>Binding` | `saveOut`, `cancelOut` | `open<Entité>(<entité>.id)` ; `cancel` : `close<Entité>Form()` si `null`, sinon `open<Entité>(id)` |
| `<ÉcranListe>/NavigationBinding` | `show<Entité>ListOut`, `show<Entité>Out`, `show<Entité>FormOut` | `setPage(page)` puis, avec une recherche, `setFilterId(filterId)` ; `select<Entité>(<entité>Id)`, `select<Entité>(<entité>Id)` (si un formulaire de modification est demandé) |
| `<ÉcranListe>/<ÉcranFormulaire>Binding` | `saveOut` | `refresh()` |
| `<ÉcranListe>/<ÉcranFiche>Binding` | `delete<Entité>Out` | `refresh()` |
| `<ÉcranFiche>/NavigationBinding` | `show<Entité>Out` | `set<Entité>Id(<entité>Id)` |
| `<ÉcranFormulaire>/NavigationBinding` | `show<Entité>FormOut` | `set<Entité>Id(<entité>Id)` (si un formulaire est demandé) |
| `<ÉcranListe>/<ÉcranRecherche>Binding` | `searchOut` | `setCriteria(criteria)` |
| `Navigation/<ÉcranRecherche>Binding` | `searchOut`, `saveFilterOut` | `open<Entité>ListFilter(null)` ; `add<Entité>SavedFilter({ id, name })` |
| `<ÉcranRecherche>/NavigationBinding` | `show<Entité>ListOut` | `setFilterId(filterId)` |

Les bindings propres à une application (rafraîchir le menu après un enregistrement ou une
suppression, ouvrir un autre domaine) ne sont pas générés ; seul l'ajout d'un filtre
enregistré au menu de la démonstration l'est (`Navigation/<ÉcranRecherche>Binding`). L'application écrit les autres, dans des
bindings à elle.

Avant d'écrire les bindings, le générateur vérifie l'**absence de cycle** dans leur
graphe (`04-architecture-front.md`, section 8).

## 8. Accès aux API

Côté serveur, chaque besoin est servi par le contrôleur de sa ressource et une opération
de son service (BLL de type BFF) : `09-architecture-api-bff.md`.

Le générateur suit la convention REST ci-dessous. **Chaque chemin produit est un
besoin d'API** listé en fin de génération (`04-architecture-front.md`, section 13) : il
n'en invente pas d'autres.

| Opération | Requête | Réponse attendue |
|---|---|---|
| `get<Entité>Page` (liste) | `GET /api/<entités>?page={n}&taille={t}` (page à partir de 1) | `{ items: [{ <attributs de la classe <<List>>> }], page, size, totalItems, totalPages }` ; `400` si page ou taille < 1 |
| `get<Entité>` (fiche, formulaire) | `GET /api/<entités>/{id}` | `{ <attributs de la classe> }` ; `404` |
| `save<Entité>`, création | `POST /api/<entités>`, corps : `id` à `null`, attributs du formulaire et niveau 2 | `201` et l'occurrence ; `400` |
| `save<Entité>`, modification | `POST /api/<entités>`, même corps, `id` de l'occurrence à modifier | `200` et l'occurrence ; `400` ; `404` |
| `delete<Entité>` | `DELETE /api/<entités>/{id}` | `204` ; `404` |
| `get<Référence>Options` | `GET /api/<références>` | `[{ id, <libellé>, … }]` (liste complète, non paginée) |
| `get<Entité>Page` (liste **avec recherche**) | `POST /api/<entités>/recherche?page={n}&taille={t}`, corps `{ filterId, criteria: [{ attribute, operator, values }] }` | La page, comme ci-dessus ; `filterId` non nul : critères du filtre enregistré ; `400` ; `404` (filtre inconnu) |
| `save<Entité>Filter` (recherche) | `POST /api/<entités>/filtres`, corps `{ name, criteria }` | `201` et `{ id, name, criteria }` ; `400` |
| `get<Entité>Filter` (recherche) | `GET /api/<entités>/filtres/{id}` | `{ id, name, criteria }` ; `404` |
| `get<Entité>SavedFilters` (navigation de la démonstration) | `GET /api/<entités>/filtres` | `[{ id, name, criteria }]` |

- Chaque fonctionnalité a son propre `api/<entité>Api.ts` (copie par fonctionnalité,
  `04-architecture-front.md`, section 13).
- Corps de `save<Entité>` : l'identité `id` (`null` pour une création) ; un champ par
  attribut du niveau 1 ; `<rôle>Id` par agrégation ; `<rôle>` (tableau ou objet) par
  composition. Création et modification sont **une seule requête** (`POST`) : c'est l'`id`
  du corps qui les distingue (décision du 2026-12-01).
- **Une donnée d'une autre entité** affichée par une liste ou une fiche (`category`,
  libellé de la catégorie d'un produit) est **calculée par le serveur** : elle arrive
  dans la réponse, comme tout attribut. Le front ne fait aucune jointure ; le besoin est
  noté sur la réponse.
- La liste paginée et les options non paginées d'une même ressource sont deux requêtes
  distinctes (`?page=&taille=` ou non) : à confirmer avec l'API.
- Opérateurs et valeurs des critères : `08-vue-search.md`, section 2 (comparaison de
  chaînes sans tenir compte de la casse, bornes de `between` incluses, dates `AAAA-MM-JJ`).
- **Réponses d'erreur** (`13-exceptions.md`) : un seul corps, `{ message, errors?, errorId? }`,
  pour toute route. Le front classe chaque réponse en échec **par famille de statut**
  (`400`/`422`, `401`/`403`, `404`, `409`, `501`, `502`/`503`/`504`, autre `5xx`), y compris
  les statuts que le serveur ne produit pas encore ; les `400` et `404` de la table
  ci-dessus en sont deux cas.

## 9. Fichiers et Generation Gap

Pour chaque fonctionnalité (le manifeste de chaque gabarit la détaille) :

| Généré (réécrit) | Écrit à la main (créé une fois) |
|---|---|
| Types du modèle (dont `model/FailureKind.ts`), DTO, `api/ApiError.ts` (l'erreur d'API et la classification des réponses en échec, `13-exceptions.md`), `<Écran>Model`, `<Écran>ModelReader`, contrats `in/` et `out/`, `<Écran>BaseController` (avec la validation des champs obligatoires, les erreurs du serveur rangées sous leurs champs, `markLoadNotStarted` et l'abandon d'une réponse périmée), `index.ts`, `composition.tsx`, bindings | `<Écran>Controller` (corps des opérations, gardes R4), `api/<entité>Api.ts`, `api/preferenceStorage.ts`, la vue `<Écran>View.tsx` et ses sous-composants |

Les conventions des règles de vue (`05-vue-list.md`, `06-vue-detail.md`,
`07-vue-form.md`, `08-vue-search.md`) sont assez précises pour que les corps, les proxys
et la vue soient **produits complets à leur première création** (et non vides) ; ils ne
sont ensuite jamais réécrits.

Pour la démonstration du domaine (section 3.2) :

| Généré (réécrit) | Écrit à la main (créé une fois) |
|---|---|
| `App.tsx`, `navigation/` (sauf le CSS du menu ; `navigation/api/` compris), `pages/<Entité>Page.tsx`, `pages/<Entité>DetailPage.tsx`, `pages/<Entité>FormPage.tsx`, `bindings/` | `main.tsx`, `index.html`, `index.css`, `.env`, `public/`, `layout/`, `pages/HomePage.tsx`, `pages/NotFoundPage.tsx`, `navigation/components/AppMenu.module.css`, `pages/<Entité>Page.module.css` |

## 10. Hors convention

Ces comportements ne se déduisent pas du PIM : ils s'écrivent **à la main**, dans des
fichiers à soi (un fichier généré ne se modifie pas), en suivant
`04-architecture-front.md`.

| Comportement | Comment l'écrire |
|---|---|
| Filtre de la liste par une autre entité (paramètre d'adresse, autre qu'une recherche) | Une opération `<<In>>` du contrôleur écrit à la main, appelée par un binding de l'application ; le filtre passe dans la requête du proxy. Un filtre construit par l'utilisateur est une `<<Search>>` (`08-vue-search.md`) |
| Modifier ou supprimer un filtre enregistré | Une opération écrite à la main dans la recherche, et ses routes (`PUT`, `DELETE /api/<entités>/filtres/{id}`) |
| Sélection publiée vers un autre écran (`<<InOut>>`, barre d'outils) | Une opération `<<InOut>>` écrite à la main et son contrat |
| Suppression depuis la liste | Une opération `<<Out>>` asynchrone écrite à la main, sur le modèle de `delete<Entité>` de la fiche |
| Lien vers un autre domaine | Un contrat `<<Out>>` et un binding de l'application (un domaine ne dépend jamais d'un autre) |
| Rafraîchissement du menu de l'application | Un binding de l'application, qui écoute `saveOut` et `delete<Entité>Out` |

## 11. Gabarits

Le code produit a la forme des **gabarits** du module, rangés dans
`.claude/rules/template/` (aucun autre projet n'est lu) :

```text
.claude/rules/template/
  feature/list/      une fonctionnalité <<List>>
  feature/detail/    une fonctionnalité <<Detail>>
  feature/form/      une fonctionnalité <<Form>> (niveau 1 et niveau 2 : combobox,
                     liste éditable, cartouche)
  feature/search/    une fonctionnalité <<Search>> (critères, combobox, filtre enregistré)
  demo/              la démonstration d'un domaine (navigation, pages, routes, App)
```

Chaque dossier contient l'arborescence des fichiers produits, chaque fichier suffixé par
`.tpl`, et un `manifeste.yaml`. Les fichiers ne sont pas en `.md` : ils ne sont pas lus
comme des règles, seulement quand on génère.

### 11.1 Le manifeste

`manifeste.yaml` liste **chaque** gabarit du dossier :

```yaml
fichiers:
  - gabarit: controller/{{Ecran}}BaseController.ts.tpl
    sortie: src/features/{{Ecran}}/controller/{{Ecran}}BaseController.ts
    regime: genere            # genere | main
    condition: toujours       # ou une variable booléenne : aDetail, aForm, aDetailOuForm, aSearch…
    repetition: aucune        # ou une liste : combobox, referencesDistinctes, listesEditables, cartouches, entitesDuDomaine, recherchesDuDomaine…
```

- `sortie` est relative au projet du domaine (`streams/<domaine>`).
- `regime: genere` : réécrit à chaque génération ; `regime: main` : créé une seule fois,
  jamais réécrit (Generation Gap, section 9).
- `condition` : le fichier n'est produit que si la variable est vraie.
- `repetition` : un fichier par élément de la liste ; dans le fichier, les variables de
  l'élément s'ajoutent à celles de l'écran (`{{Role}}`, `{{Reference}}`…).

### 11.2 La syntaxe des gabarits

Une syntaxe à la Mustache, appliquée par le générateur (Claude), sans outil :

| Forme | Effet |
|---|---|
| `{{nom}}` | La valeur de la variable |
| `{{#liste}}…{{/liste}}` | Le bloc, répété pour chaque élément de la liste (ses variables s'ajoutent) |
| `{{#booléen}}…{{/booléen}}` | Le bloc, seulement si la variable est vraie |
| `{{^x}}…{{/x}}` | Le bloc, seulement si `x` est faux, ou une liste vide |
| `{{! commentaire }}` | Note pour le générateur, retirée du fichier produit |

- Une ligne qui ne contient qu'une balise de bloc (`{{#…}}`, `{{/…}}`, `{{^…}}`,
  `{{! … }}`) disparaît entière du fichier produit (avec son retour à la ligne).
- **Accolade du code collée à une balise** : une balise commence aux **deux dernières**
  accolades d'une suite d'accolades ouvrantes et finit aux deux premières fermantes ;
  les autres appartiennent au code. `${{{entite}}Id}` donne `${productId}`,
  `{{{entite}}.{{nom}}}` donne `{product.name}`. Il n'y a pas de forme `{{{…}}}` à la
  Mustache. Une espace entre l'accolade et la balise (`${ {{entite}}Id }`) est aussi
  permise.
- Les noms de fichiers suivent la même syntaxe (`{{Ecran}}`, `{{Entite}}`…).
- Le fichier produit est le gabarit après substitution, **en-tête compris** : la première
  ligne dit le régime (`// GÉNÉRÉ …` ou `// ÉCRIT À LA MAIN …`).
- Après substitution, aucune balise `{{…}}` ne doit rester : le générateur le vérifie.

### 11.3 Les variables

**Domaine et écran**

| Variable | Valeur | Exemple |
|---|---|---|
| `Domaine`, `domaine` | Nom du `<<Domain>>` ; en minuscules, mots séparés par `-` | `Catalog`, `catalog` |
| `fichierModele` | Nom du fichier du modèle (`sources.xmi` de `generation.conf`), cité par les en-têtes | `ReverseFront.xmi` |
| `Ecran`, `ecran` | Nom de la classe d'écran ; première lettre en minuscule | `ProductList`, `productList` |
| `Stereotype` | `List`, `Detail`, `Form` ou `Search` | `List` |
| `Entite`, `entite` | Nom de la `<<Feature>>` (section 2) ; première lettre en minuscule | `Product`, `product` |
| `entites` | Pluriel (`code.pluriels` de `generation.conf`) | `products` |
| `Libelle` | Libellé de l'entité (`code.libelles` de `generation.conf`, sinon `Entite`) | `Produits` |
| `aList`, `aDetail`, `aForm`, `aDetailOuForm`, `aSearch` | La feature a cet écran (section 3.1) | vrai / faux |
| `EcranSearch`, `ecranSearch` | Avec `aSearch`, dans un gabarit de liste : le nom de la recherche de la feature (commentaires) | `ProductSearch` |
| `aObligatoires` | Le formulaire a au moins un champ **validé** : attribut obligatoire non booléen, combobox obligatoire, champ obligatoire non booléen d'une partie | vrai / faux |

**Attributs** (dans l'ordre du XMI)

| Liste | Contenu |
|---|---|
| `attributs` | Tous les attributs de la classe, identité comprise |
| `affiches` | Les attributs sauf l'identité (section 2.2) ; dans une recherche : les critères |
| `obligatoires` | Les attributs affichés de multiplicité `1` (formulaire, partie) ; un booléen y figure mais n'est jamais validé (une case à cocher n'est jamais vide) |

Variables d'un attribut :

| Variable | Valeur | Exemple |
|---|---|---|
| `nom`, `Nom` | Nom de l'attribut ; première lettre en majuscule | `name`, `Name` |
| `libelle` | Libellé (`libelles` `<Classe>.<attribut>`, sinon `Nom`) | `Nom` |
| `type` | Type TypeScript dans les types (`string`, `number`, `boolean`, `T \| null` pour `0..1`) | `string` |
| `typeUml` | `String`, `Integer`, `Real`, `Boolean` ou `Date` (commentaires) | `String` |
| `typeModele` | Type dans le modèle d'un formulaire ou la saisie d'une partie (`number \| null` pour un nombre obligatoire, section 2.1) | `string` |
| `initial` | Valeur initiale dans le modèle d'un formulaire (`''`, `null`, `false`) | `''` |
| `saisie` | `text`, `number`, `checkbox` ou `date` | `text` |
| `identite`, `obligatoire`, `facultatif` | Booléens | |
| `texte`, `entier`, `reel`, `nombre`, `booleen`, `date` | Booléens du type (`nombre` = `entier` ou `reel`) | |
| `operateurDefaut` | Recherche : l'opérateur par défaut du critère (`'contains'` pour un texte, `'equals'` sinon, `08-vue-search.md`, section 2) | `'contains'` |
| `intervalle` | Recherche : vrai pour un critère nombre ou date (opérateurs de comparaison et `between`) | |

Au niveau d'une recherche, `aOperateurs` est vrai si au moins un critère est un texte, un
nombre ou une date (il garde l'import du type `<Entité>Operator`, `noUnusedLocals`).
| `dernier` | Vrai pour le dernier élément de **toute** liste, attributs ou niveau 2 (séparateurs ; `{{#liste}}{{#dernier}}…{{/dernier}}{{/liste}}` écrit un texte une fois si la liste n'est pas vide) | |

**Niveau 2 d'un formulaire ou d'une recherche** (une recherche n'a que `combobox` et
`referencesDistinctes`, sans `facultatif` ni `obligatoire` : toute combobox de recherche
a l'option `(indifférent)`)

| Liste | Un élément par | Variables |
|---|---|---|
| `combobox` | Agrégation (rôle) | `role`, `Role`, `libelle`, `Reference`, `reference`, `references`, `libelleReference` (attribut libellé, `07-vue-form.md` §8), `facultatif`, `obligatoire` |
| `referencesDistinctes` | Classe agrégée **distincte** (`07-vue-form.md`, section 3, plusieurs rôles) | `Reference`, `reference`, `references`, `libelleReference` |
| `listesEditables` | Composition `1` → `*` | `role`, `Role`, `libelle`, `Partie`, `partie`, et ses listes `attributs`, `affiches`, `obligatoires` |
| `cartouches` | Composition `1` → `1` | `role`, `Role`, `libelle`, `Partie`, `partie`, et ses listes `attributs`, `affiches`, `obligatoires` |

**Démonstration** : la liste `entitesDuDomaine` (une par `<<Feature>>` du domaine), avec `Entite`, `entite`, `entites` (pluriel), `Libelle`, `aList`, `aDetail`,
`aForm`, `aDetailOuForm`, `aListEtDetail`, `aListEtForm`, `aSearch`, et le nom de chaque écran
présent, tel que dans le PIM : `EcranList` / `ecranList`, `EcranDetail` / `ecranDetail`,
`EcranForm` / `ecranForm`, `EcranSearch` / `ecranSearch` (`PrdL` / `prdL`) ; et au niveau du
domaine `port` (`code.portDemo` de `generation.conf`), `aEntites`, `aRecherches` (au moins
une entité a une recherche) et `recherchesDuDomaine` (les éléments de `entitesDuDomaine` qui
ont une recherche, avec les mêmes variables). Une fonctionnalité (son paquet, sa vue, ses instances) se
désigne toujours par ces noms, jamais par `{{Entite}}List`.

Une variable qui manque est un défaut du gabarit : le générateur le signale, il
n'invente pas de valeur.
