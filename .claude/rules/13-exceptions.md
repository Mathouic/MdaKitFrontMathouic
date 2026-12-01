# Gestion des exceptions, de la DAL au front

> Statut : 2026-12-01, **synthèse** (étape 2). Cette règle fixe le vocabulaire des erreurs
> et le rôle de chaque couche, de la DAL (`12-architecture-dal.md`) au front
> (`04-architecture-front.md`), en passant par le service et l'API
> (`09-architecture-api-bff.md`). Elle est reportée dans les règles (`02`, `04`, `05` à
> `09`) ; pas encore dans les gabarits ni dans le skill `refresh-backend-mock` : la
> section 8 dit ce qui reste. En cas d'écart, **cette règle fait foi** pour le vocabulaire
> des erreurs. Les points encore
> ouverts sont marqués « *(à confirmer)* » et repris en section 9.

**Notation.** Celle de `09-architecture-api-bff.md` : `<X>` désigne une ressource,
`<xs>` son pluriel.

## 1. Objet

Avant cette règle, chaque couche traitait ses erreurs **pour elle** :

| Couche | Ce qu'elle fait | Ce qui se perdait |
|---|---|---|
| DAL | Toute `HibernateException` devient une `RepositoryException(message, cause)` | — |
| Service | `InvalidServiceException(message, errors)`, `NotFoundServiceException` ; `RepositoryException` remonte | — |
| API, mock | `ApiErrors` : `400 { message, errors }`, `404 { message }`, `500 { message }` | Un `500` ne laisse aucune référence pour retrouver sa pile dans le journal |
| Front | `send` lève une `Error` (« Le serveur ne répond pas. », « … erreur (code). ») ; le corps n'est pas lu | Les erreurs **par champ** du serveur (règle métier : unicité, référence introuvable) ne s'affichent jamais sous leur champ ; un `404` et un `500` donnent le même message |

Cette règle donne **un seul vocabulaire d'erreurs**, porté de bout en bout, sans mécanisme
nouveau : des catégories (section 2), un corps de réponse unique (section 4), une erreur
typée dans le front (section 5).

## 2. Les catégories

**Le front lit tout statut**, par famille, jamais par une liste fermée : la taxonomie est
complète dès maintenant, même pour les codes que le serveur ne produit pas encore.
**Le serveur ne produit que ce qui a une cause réelle** aujourd'hui.

| Catégorie (`kind`) | Statuts lus par le front | Produit par le serveur | Message du front |
|---|---|---|---|
| `invalid` : demande refusée | `400`, `422` | **Oui** : `InvalidServiceException` (contrôle de convention ou règle métier) | Le message de chaque champ sous ce champ (section 5.3) ; « La demande a été refusée. » près du bouton pour le reste |
| `forbidden` : accès refusé | `401`, `403` | **Réservé** : avec l'authentification (hors du POC) | « Vous n'avez pas le droit de faire cette opération. » |
| `notFound` : introuvable | `404` | **Oui** : `NotFoundServiceException` | « Cette occurrence n'existe plus. » |
| `conflict` : conflit | `409` | **Réservé** : avec le verrouillage optimiste | « L'occurrence a été modifiée entre-temps. » |
| `notImplemented` : pas encore réalisé | `501` | **Oui** : `NotImplementedServiceException` (section 4) | « Cette fonction n'est pas encore disponible. » |
| `unavailable` : indisponible | `502`, `503`, `504` ; `fetch` sans réponse | **Réservé** pour le `503` (section 3) ; `502` et `504` viennent d'un relais | « Le serveur ne répond pas. Réessayez plus tard. » |
| `server` : panne | `500` et tout autre `5xx` | **Oui** : toute autre exception | « Erreur interne (réf. `<errorId>`). » ; sans `errorId` : « Erreur interne. » |
| `server` (défaut) | Tout autre statut hors de `200` à `299` | Non | « Le serveur a refusé la requête (`<code>`). » |

Pourquoi lire par famille :

- **Le relais `/api`** de la démonstration (Vite) ou un proxy de déploiement répondent par
  un `5xx` quand le serveur est arrêté : ce n'est pas une panne interne, c'est un serveur
  injoignable.
- **Ajouter une erreur plus tard ne retouche pas le front.** `send` est copié dans chaque
  fonctionnalité, dans un fichier écrit à la main (`api/<entité>Api.ts`) : un code ajouté
  après coup demanderait de reprendre chaque proxy à la main. L'arrivée de
  l'authentification ou du verrouillage optimiste n'aura qu'à produire le statut côté
  serveur.

Hors de ces catégories, rien de neuf : les défauts de développement du front (vue en panne
→ `ViewErrorBoundary` ; écouteur ou abonné en échec → isolé et journalisé ; boucle du bus →
refusée) restent tels que `04-architecture-front.md`, sections 7 et 11, les décrit. Une
validation locale (champ obligatoire, critère illisible) reste dans le modèle, sans appel
ni publication.

## 3. La DAL : inchangée

- `RepositoryException` reste la **seule** exception de la DAL ; aucune exception
  d'Hibernate n'en sort (`12-architecture-dal.md`, section 5.3).
- Elle traverse le service sans être traduite et devient un `500` (section 4).
- **Réservé, non produit** : une violation de contrainte traduite en `400`, un conflit de
  version en `409`, une base injoignable en `503`. Chacun demande que la DAL distingue la
  cause d'une `RepositoryException`, dont la forme est aujourd'hui celle du module
  MdaKitMathouic : c'est une évolution du générateur (`12-architecture-dal.md`, section 10).

## 4. Le service et l'API

### 4.1 Les exceptions du service

Module `service`, non contrôlées, filles de `ServiceException` :

| Exception | Levée par | Statut |
|---|---|---|
| `InvalidServiceException(message, errors)` | La règle (`valid<Opération>`), après le validateur de convention et le corps métier ; **une seule**, qui réunit toutes les erreurs (`09-architecture-api-bff.md`, section 8) | `400` |
| `NotFoundServiceException(message)` | Le service, quand l'objet persistant lu est `null` ; le mock, quand l'occurrence n'est pas dans ses données | `404` |
| `NotImplementedServiceException(message)` | Le service de **production**, pour une opération du contrat qu'il ne sait pas encore réaliser (ex. `save<X>Filter` tant que la DAL n'a pas d'entité pour les filtres enregistrés, `09-architecture-api-bff.md`, section 16, question 2). Le mock, qui réalise tout le contrat, ne la lève jamais | `501` |
| `ForbiddenServiceException`, conflit | **Réservées** : non créées tant que l'authentification et le verrouillage optimiste n'existent pas | `403`, `409` |

- Le service ne fait que **lever** ; il annule la transaction avant de relancer
  (`09-architecture-api-bff.md`, section 7.1, étape 8).
- Un refus pour une question de droits, écrit par une règle métier avant l'authentification,
  est un `400` *(à confirmer)*.

### 4.2 Un seul corps d'erreur

`ApiErrors` (production) et son équivalent du mock sont **les seuls** traducteurs
exception → statut. Ils rendent le **même** corps :

```json
{ "message": "…", "errors": { "<champ>": "<raison>" }, "errorId": "…" }
```

| Champ | Présent | Contenu |
|---|---|---|
| `message` | Toujours | Une phrase en français, pour le journal ; le front ne l'affiche pas |
| `errors` | `400` d'une `InvalidServiceException` | Champ → raison. Clés : le nom du champ du DTO (le même que dans les types du front), `<rôle>Id`, `criteria[<rang>]`, `name` (filtre), `page`, `taille` ; pour une partie, `<rôle>[<rang>].<attribut>` *(à confirmer)* |
| `errorId` | `500` seulement | Un identifiant court, tiré par `ApiErrors`, écrit dans la ligne de journal avec la pile et rendu au client ; la cause n'est jamais envoyée |

- **Mêmes textes de part et d'autre** pour les contrôles de convention : le validateur
  généré du front et `<X>ConventionValidator` viennent du même PIM (« Ce champ est
  obligatoire. »). Une erreur de convention qui échapperait au front s'affiche donc comme
  si le front l'avait trouvée.
- Les autres réponses de `09-architecture-api-bff.md`, section 12 (corps illisible → `400`,
  route inconnue → `404`) gardent ce corps, sans `errors`.

## 5. Le front

### 5.1 `ApiError` : une erreur typée

Deux fichiers **générés**, une copie par fonctionnalité (et par navigation qui a un
proxy) :

```ts
// model/FailureKind.ts : un type du modèle, car il est transporté par les canaux d'échec
// (un contrat n'importe pas api/, 04-architecture-front.md, section 12)
export type FailureKind =
  'invalid' | 'forbidden' | 'notFound' | 'conflict' | 'notImplemented' | 'unavailable' | 'server'

// api/ApiError.ts
export class ApiError extends Error {
  readonly kind: FailureKind
  readonly status: number | null                         // null : aucune réponse
  readonly fieldErrors: Readonly<Record<string, string>> // vide sauf pour invalid
  readonly errorId: string | null
}
export function unreachableError(): ApiError                            // aucune réponse
export async function errorOf(response: Response): Promise<ApiError>    // réponse en échec
export function failureOf(caught: unknown): ApiError                    // pour le cadre
```

Le `message` de l'erreur est **le message de la section 2**, déjà en français, prêt à
afficher.

**La classification est dans le fichier généré** : `send` vit dans l'ApiProxy, écrit à la
main ; s'il classait lui-même les statuts, une catégorie ajoutée plus tard demanderait de
reprendre chaque proxy. Il ne fait qu'appeler `unreachableError()` et `errorOf(response)` ;
une évolution de la classification arrive par régénération.

### 5.2 `send` lit le corps

- Aucune réponse : `throw unreachableError()` (`unavailable`, `status` `null`).
- Code hors de `200` à `299` : `throw await errorOf(response)`. `errorOf` lit le corps
  s'il est du JSON, sinon l'ignore (catégorie par le seul statut). La catégorie vient de la
  famille du statut (section 2) ; `fieldErrors` de `errors`, `errorId` de `errorId`. Le
  corps n'est pas vérifié plus avant.
- Le journal garde `[api] réponse : erreur <code>`, suivi de `message` et `errorId` s'ils
  existent.

### 5.3 Le cadre du contrôleur

- `failureOf(caught)` (`04-architecture-front.md`, section 6) rend un `ApiError` tel quel ;
  toute autre exception (défaut de développement, configuration absente, réponse illisible)
  devient une panne, `'server'` et « Erreur inattendue. », et est journalisée
  (`console.error`). Le cadre range son `message` et publie son `kind`.
- **Erreurs par champ, générées.** Dans le cadre d'une **écriture** (`save` du formulaire,
  `saveFilter` de la recherche), pour un `ApiError` `invalid`, chaque clé de `fieldErrors`
  qui désigne un champ du modèle est rangée dans son erreur :

  | Clé | Erreur du modèle |
  |---|---|
  | `<attribut>` | `<attribut>Error` (formulaire) ; `<nom>Error` (critère de recherche) |
  | `<rôle>Id` | `<rôle>IdError` (combobox obligatoire ; une combobox facultative n'en a pas : la raison va près du bouton) |
  | `name` | `filterNameError` (recherche) |
  | `<rôle>.<attribut>` (cartouche) | `<rôle><Attribut>Error` |

  Les clés sans champ (`criteria[<rang>]`, une partie d'une liste éditable, une clé
  inconnue) sont réunies dans `<opération>Error`, près du bouton : leurs raisons suivent
  « La demande a été refusée. », séparées par une espace (la clé, un nom technique, n'est
  pas affichée). La vue affiche ces erreurs comme celles de la validation locale : elle ne
  change pas.
- Le message d'échec publié porte aussi la catégorie :
  `<opération>FailedOut { <paramètres>, reason, kind }`. Une application peut en faire une
  politique (ex. revenir à la liste après un `notFound`) ; **aucun binding généré** ne les
  écoute (`04-architecture-front.md`, section 11).
- Lectures (`load`, `load<Référence>Options`) : seul le message change ; aucune erreur par
  champ.

## 6. Ce qui reste écrit à la main

- Les **règles métier** (`<X>ServiceBusinessRule`) choisissent la clé du champ en faute.
  C'est le seul contrat implicite entre une règle du serveur et la vue : **nommer la clé
  comme le champ du DTO**. Une clé mal nommée n'est pas perdue : elle s'affiche près du
  bouton.
- Le service de production choisit les opérations qui lèvent
  `NotImplementedServiceException`.
- Une politique d'application sur les canaux d'échec (journal central, fenêtre commune).

## 7. Exemple : un nom déjà pris

```text
ProductForm.save ──▶ POST /api/products ──▶ ProductService.updateProduct
  └ rules.validUpdateProduct : errors[name] = « Ce nom est déjà pris. »
     └ InvalidServiceException ──▶ rollback ──▶ ApiErrors : 400 { message, errors: { name } }
        └ send : ApiError(kind: invalid, fieldErrors: { name })
           └ cadre de save : model.setNameError(« Ce nom est déjà pris. »)
              └ la vue affiche l'erreur sous « Nom » ; saveFailedOut { reason, kind } publié
```

## 8. Report de l'étape 2

**Fait dans les règles** (2026-12-01) :

| Règle | Ce qui a changé |
|---|---|
| `04-architecture-front.md`, sections 4.2, 6, 11, 13, 15, 16 | `ApiError`, `FailureKind`, `send` par famille de statut, `failureOf`, erreurs du serveur sous les champs, `kind` des canaux d'échec |
| `05-vue-list.md` … `08-vue-search.md` | `kind` dans chaque message d'échec ; `07` et `08` : erreurs du serveur rangées par le cadre de `save` et de `saveFilter` |
| `09-architecture-api-bff.md`, sections 5, 12, 15, 16 | `NotImplementedServiceException` (`501`), `errorId` du `500`, corps unique, exceptions réservées |
| `02-pim-vers-code.md`, sections 8 et 9 | Réponses d'erreur ; `api/ApiError.ts` et `model/FailureKind.ts` générés |

**Fait dans les gabarits** (2026-12-01) :

| Gabarit | Ce qui a changé |
|---|---|
| `api/ApiError.ts.tpl`, `model/FailureKind.ts.tpl` (nouveaux, dans chaque `template/feature/*` et dans `template/demo/navigation`, avec la recherche) et les manifestes | Générés |
| `template/feature/*/api/{{entite}}Api.ts.tpl`, `template/demo/navigation/api/{{entite}}FilterApi.ts.tpl` | `send` lève `unreachableError()` ou `errorOf(response)` |
| `template/feature/*/controller/{{Ecran}}BaseController.ts.tpl`, `NavigationController.ts.tpl` | `failureOf` remplace `reasonOf` ; `kind` publié ; erreurs du serveur sous les champs (`save`, `saveFilter`) |
| `template/feature/*/contracts/out/*FailedOut.ts.tpl`, `load{{Entite}}SavedFiltersFailedOut.ts.tpl` | `kind` dans le message |
| `template/feature/*/index.ts.tpl`, `template/demo/navigation/index.ts.tpl` | `FailureKind` publié |

**Fait dans le skill `refresh-backend-mock`** : corps unique (`MockErrors`, `500` avec
`errorId`) ; aucun `501`. Depuis l'étape 4 bis, le mock est le module `service-mock` du serveur :
il lève les exceptions du service, et `ApiErrors` répond pour lui comme pour la production.

**Vérifié** (2026-12-01, front et mock du laboratoire régénérés) : build du domaine
réussi ; `404` d'une fiche → « Cette occurrence n'existe plus. » ; refus `400` (simulé dans
la page) → l'erreur `name` sous son champ, une clé sans champ près du bouton ; serveur
arrêté → le relais `/api` de Vite répond `502`, la liste affiche « Le serveur ne répond
pas. Réessayez plus tard. » (la lecture par famille de statut l'exige). Non vérifié par une
requête : le `500` du mock.

**Front déjà généré** : les ApiProxy étant écrits à la main, leur `send` se reprend une
fois à la main (ou le fichier est supprimé puis régénéré). Un proxy antérieur au `POST`
unique (modification par `PUT`) est à reprendre de même.

La DAL (`12-architecture-dal.md`, gabarits `template/dal/`) ne change pas.

## 9. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | Erreur sur une partie d'une liste éditable (`prices[2].amount`) | Clé `<rôle>[<rang>].<attribut>` ; affichée près du bouton tant que la liste éditable n'a pas d'erreur par ligne |
| 2 | `409` produit par le serveur | Lu par le front, produit seulement avec le verrouillage optimiste ; une suppression d'occurrence encore référencée reste un `400` (`09-architecture-api-bff.md`, section 16, question 7) |
| 3 | `503` produit par le serveur | Plus tard : la DAL doit distinguer la perte de connexion (évolution de MdaKitMathouic) |
| 4 | Refus de droits par une règle métier, avant l'authentification | `400` ; `403` quand l'authentification existera |
| 5 | Propager l'identifiant de la chaîne d'événements (`correlationId`) au serveur, par un en-tête | Non pour l'instant : `errorId` suffit, et le proxy ne reçoit pas la chaîne |
