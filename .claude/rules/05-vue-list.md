# Vue `<<List>>` : la liste paginée

> Statut : décisions du 2026-11-27 intégrées. Cette règle dit tout ce qui est **propre à
> l'écran liste** : sa lecture dans le PIM, ce qu'elle fait naître (données, opérations,
> contrats) et sa vue. Le commun aux trois écrans reste dans `01-profil.md` (profil,
> lecture et validation du PIM) et `02-pim-vers-code.md` (noms dérivés, types, identité
> masquée, écrans présents, bindings, API, Generation Gap, gabarits) ; l'architecture dans
> `04-architecture-front.md`. Règles sœurs : `06-vue-detail.md`, `07-vue-form.md`,
> `08-vue-search.md` (la recherche, qui filtre la liste).

## 1. Dans le PIM

- Une classe (`base_Class`) stéréotypée `<<List>>` (nom exporté `pimfrontList`), rangée
  directement dans une `<<Feature>>` ; **au plus une** par feature. Nom usuel
  `<Entité>List` (V14).
- Son modèle est **une et une seule classe** : la classe d'écran, avec ses attributs de
  type primitif. Elle n'a **aucune association** (V8).
- Chaque attribut est une **colonne**.
- L'attribut `<<Identity>>` désigne la ligne (sélection, ouverture de la fiche) ; il
  n'est jamais affiché (`02-pim-vers-code.md`, section 2.2).
- Une donnée tirée d'une autre entité y figure comme un attribut simple, **calculé par le
  serveur** (ex. `ProductList.category`, libellé de la catégorie). L'identifiant de cette
  autre entité (`categoryId`) n'y figure pas : il serait affiché (V12).

Règles de validation qui la concernent (`01-profil.md`, section 7) : V3, V4, V5, V6, V7,
V8, V12, V14.

## 2. Données

**Toute liste est paginée.**

| Élément | Code |
|---|---|
| Type d'une ligne | `model/<Entité>Item.ts` : `type <Entité>Item = { readonly <attribut>: <type>; … }`, un champ par attribut de la classe |
| Page reçue | `api/<Entité>PageDto.ts` : `{ items: readonly <Entité>Item[], page, size, totalItems, totalPages }` (DTO : le modèle n'en garde que des morceaux) |
| Modèle | `<Écran>Model` : `items : readonly <Entité>Item[]`, `selectedId : string \| null`, `page : number` (1), `pageSize : number`, `totalItems : number`, `totalPages : number` (≥ 1), `loaded`, R1 de `load` ; avec une recherche, `criteria : readonly <Entité>Criterion[]` et `filterId : string \| null` (`08-vue-search.md`, section 6) |
| Préférence | `api/preferenceStorage.ts` (`<<StorageProxy>>`) : `getPageSize()`, `savePageSize(pageSize)`, clé `'<Écran>.pageSize.v1'` ; tailles permises **5, 10, 20** (celles du pager), taille par défaut **5** ; une autre valeur lue dans le stockage est ignorée (décision du 2026-11-27) |

## 3. Opérations du contrôleur

| Opération | Stéréotype | Effet | Contrat |
|---|---|---|---|
| `load()` | (aucun), asynchrone | Charge la page courante (`<entité>Api.get<Entité>Page(page, pageSize)`, R2) ; garde « déjà chargée » (R4) ; une réponse périmée est ignorée (ci-dessous) | `loadFailedOut { reason, kind }` |
| `open<Entité>(<entité>Id)` | `<<Out>>` | Clic sur une ligne : la met en évidence (`selectedId`) et demande la fiche | `open<Entité>Out { <entité>Id }` |
| `new<Entité>()` | `<<Out>>` | Bouton « Nouveau » : demande le formulaire de création | `new<Entité>Out {}` |
| `goToPage(page)` | `<<Out>>` | « Précédente » / « Suivante » : change la page (la vue recharge), puis publie | `goToPageOut { page }` |
| `changePageSize(pageSize)` | `<<Out>>` | Choix de la taille : la garde (`preferenceStorage`), revient à la page 1, puis publie ; sans effet si la taille est la même | `changePageSizeOut { pageSize }` |
| `select<Entité>(<entité>Id \| null, chain)` | `<<In>>` | Un binding signale l'occurrence ouverte (fiche ou formulaire) ; ne publie pas | `Select<Entité>In` |
| `setPage(page, chain)` | `<<In>>` | L'adresse donne la page ; sans effet si elle est la même ; sinon le chargement repasse à « pas commencé » (ci-dessous) | `SetPageIn` |
| `refresh(chain)` | `<<In>>` | Un binding signale que la liste est périmée : le chargement repasse à « pas commencé », la vue recharge | `RefreshIn` |
| `setCriteria(criteria, chain)` | `<<In>>` | Seulement avec une recherche : les critères d'une recherche ; rangés, `filterId` à `null`, page 1, « pas commencé » | `SetCriteriaIn` |
| `setFilterId(filterId \| null, chain)` | `<<In>>` | Seulement avec une recherche : le filtre enregistré de l'adresse ; sans effet pour la même valeur (garde du cadre), sinon rangé, critères vidés, « pas commencé » | `SetFilterIdIn` |

`goToPage` et `changePageSize` changent le modèle **sans attendre** de binding : sans
navigation, la liste se pagine seule (vue embarquable). La page revient ensuite par
`setPage`, identique, sans effet.

**« Pas commencé »** (décisions du 2026-11-27) : `loaded` à faux et `loadError` à
`null` ; l'attente (`loadPending`) n'est **pas** touchée. Lever l'attente laisserait
partir un second `load` pendant le premier, et le `finally` du premier lèverait celle du
second. Le `useEffect` de la vue qui appelle `load()` dépend de `loaded` **et** de
`loadPending` : un chargement demandé pendant une attente part quand l'attente se lève.

« Pas commencé » est **généré** : `<Écran>BaseController` porte une méthode protégée
`markLoadNotStarted()` qui fait ce qui précède et incrémente un compteur de demandes
(`loadRequest`, attribut privé du contrôleur de base, non dessiné). Les corps
(`setPage`, `goToPage`, `changePageSize`, `refresh` ; `set<Entité>Id` de la fiche et du
formulaire) l'appellent au lieu de modifier le modèle eux-mêmes. Le cadre de `load` lit
le compteur avant l'appel et ignore la réponse s'il a changé au retour : un `refresh`
arrivé pendant un chargement, sans changement de page ni de taille, fait bien relire la
liste.

**Réponse périmée, générée.** Le cadre de `load` (`<Écran>BaseController`) lit `page`
et `pageSize` dans le modèle **avant** l'appel (R2), puis les compare au modèle **au
retour** (avec le compteur de demandes, ci-dessus) : si l'un a changé pendant
l'attente, la réponse est ignorée (ni corps, ni erreur rangée, ni publication) et
l'attente est levée ; la vue, qui observe `loaded` et `loadPending`, redemande alors le
chargement. Règle générale du cadre (`04-architecture-front.md`, section 6) : toute
opération asynchrone **de lecture** (`load`, `load<Référence>Options`) dont un argument
du proxy vient d'un attribut du modèle (R2) ignore sa réponse si cet attribut a changé
pendant l'attente. La réponse d'une **écriture** (`save`, `delete<Entité>`) n'est
**jamais** ignorée : le serveur a agi, l'événement doit être publié (décision du
2026-11-27).

## 4. Vue

Un tableau : une colonne par attribut **sauf l'identité**, dans l'ordre du modèle ; la
ligne `selectedId` est mise en évidence (`aria-current`) ; un bouton « Nouveau » ; un
sous-composant `<Écran>Pager` (Précédente, Suivante, « page n / total », choix de la
taille parmi 5, 10, 20) ; un `ErrorAlert` pour `loadError`.

## 5. Écrans liés, bindings et API

- **Écrans présents** (`02-pim-vers-code.md`, section 3.1) : `open<Entité>` n'existe que
  si la feature a un `<<Detail>>`, `new<Entité>` que si elle a un `<<Form>>`,
  `select<Entité>` et `refresh` que si elle a l'un des deux.
- **Bindings** (`02-pim-vers-code.md`, section 7.2) : `Navigation/<ÉcranListe>Binding`,
  `<ÉcranListe>/NavigationBinding`, `<ÉcranListe>/<ÉcranFormulaire>Binding` (`refresh`
  après `saveOut`), `<ÉcranListe>/<ÉcranFiche>Binding` (`refresh` après
  `delete<Entité>Out`).
- **API** (`02-pim-vers-code.md`, section 8) : une seule requête,
  `get<Entité>Page` → `GET /api/<entités>?page={n}&taille={t}` ; avec une recherche,
  `POST /api/<entités>/recherche?page={n}&taille={t}`, corps `{ filterId, criteria }`.
- **Recherche** (`08-vue-search.md`, section 6) : avec un `<<Search>>` dans la feature, le
  modèle porte `criteria` et `filterId`, lus par `load` (R2) et comparés au retour (réponse
  périmée) ; bindings `<ÉcranListe>/<ÉcranRecherche>Binding` (`setCriteria` après
  `searchOut`) et `<ÉcranListe>/NavigationBinding` (`setFilterId` après `show<Entité>ListOut`).
- **Hors convention** (`02-pim-vers-code.md`, section 10) : filtre par une autre entité
  (paramètre d'adresse), sélection publiée, suppression depuis la liste.

## 6. Gabarits

`.claude/rules/template/feature/list/` et son `manifeste.yaml` (`02-pim-vers-code.md`,
section 11). Fichiers générés et écrits à la main : `02-pim-vers-code.md`, section 9.
