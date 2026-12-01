# Vue `<<Search>>` : la recherche (filtre d'une liste)

> Statut : décisions du 2026-11-27 intégrées. Cette règle dit tout ce qui est **propre à
> l'écran recherche** : sa lecture dans le PIM, ce qu'elle fait naître (données, opérateurs,
> opérations, contrats) et sa vue, ainsi que ce qu'elle ajoute à la liste et à la navigation
> de sa feature. Le commun aux écrans reste dans `01-profil.md` (profil, lecture et validation
> du PIM) et `02-pim-vers-code.md` (noms dérivés, types, identité masquée, écrans présents,
> bindings, API, Generation Gap, gabarits) ; l'architecture dans `04-architecture-front.md`.
> Règles sœurs : `05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`.

## 1. Dans le PIM

- Une classe (`base_Class`) stéréotypée `<<Search>>` (nom exporté `pimfrontSearch`), rangée
  directement dans une `<<Feature>>` ; **au plus une** par feature, et seulement si la feature
  a une `<<List>>` (V15) : la recherche filtre **la liste de sa feature**, par convention (le
  lien n'est pas modélisé). Nom usuel `<Entité>Search` (V14).
- Son attribut `<<Identity>>` (obligatoire, V7) identifie le **filtre enregistré**, pas une
  occurrence de l'entité : il devient `filterId` dans le code, n'est jamais affiché et n'est
  jamais un critère.
- Chacun de ses **autres attributs** (type primitif : `String`, `Integer`, `Real`, `Boolean`,
  `Date`) est un **critère**. Son nom est celui de l'attribut que le serveur filtre (en
  général une colonne de la liste ; sinon V16 avertit).
- Chaque **agrégation** vers une classe non stéréotypée est un **critère combobox** : on
  choisit une occurrence de la référence, l'attribut filtré est `<rôle>Id` (V16 le cherche
  dans la liste). La classe agrégée a une `<<Identity>>` (V10) ; son libellé est son premier
  attribut qui n'est pas l'identité (`07-vue-form.md`, section 8, question 2). Le nom de rôle
  est lu avec une minuscule (`Category` → `category`, V17).
- Aucune composition, aucune autre relation, pas de niveau 3 (V9).
- **Les multiplicités sont ignorées** : un critère n'est jamais obligatoire ; vide, il n'est
  pas appliqué. Une combobox de recherche a toujours l'option `(indifférent)`.

Exemple (export du 2026-11-27) :

```text
<<Feature>> Product
  <<List>>   ProductList     id <<Identity>>, name, category, categoryId
  <<Search>> ProductSearch   id <<Identity>>, name  ◇──▶ Category : CategorySearch
             CategorySearch  id <<Identity>>, name   (agrégée par ProductSearch : référence)
```

`ProductSearch` donne deux critères : `name` (texte) et `categoryId` (combobox des
`CategorySearch`, options lues par `GET /api/<références>`).

Règles de validation qui la concernent (`01-profil.md`, section 7) : V3, V4, V5, V6, V7, V9,
V10, V11, V14, V15, V16, V17.

## 2. Opérateurs

L'**utilisateur** choisit l'opérateur de chaque critère, à l'écran ; le profil n'a pas de
valeur étiquetée. Les codes sont ceux envoyés au serveur ; les libellés, ceux de la vue.

| Type du critère | Opérateurs (code : libellé) | Par défaut | Valeurs |
|---|---|---|---|
| `String` | `contains` : contient ; `startsWith` : commence par ; `endsWith` : finit par ; `equals` : est égal à | `contains` | Une chaîne, comparée **sans tenir compte de la casse** |
| `Integer`, `Real` | `equals` : = ; `notEquals` : ≠ ; `lessThan` : < ; `lessOrEqual` : ≤ ; `greaterThan` : > ; `greaterOrEqual` : ≥ ; `between` : entre | `equals` | Un nombre ; `between` : deux nombres, bornes **incluses** |
| `Date` | `equals` : le ; `notEquals` : sauf le ; `lessThan` : avant le ; `lessOrEqual` : jusqu'au ; `greaterThan` : après le ; `greaterOrEqual` : depuis le ; `between` : du … au | `equals` | Une date `AAAA-MM-JJ` ; `between` : deux dates, bornes incluses |
| `Boolean` | `equals` seul : la valeur se choisit dans « (indifférent) / Oui / Non » | `equals` | `true` ou `false` |
| Combobox (agrégation) | `equals` seul | `equals` | L'identité de l'occurrence choisie |

Le type `<Entité>Operator` réunit **tous** les codes (une union de chaînes, la même pour
toute feature) ; chaque type de critère n'en propose qu'une partie.

## 3. Données

| Élément | Code |
|---|---|
| Opérateur | `model/<Entité>Operator.ts` : `type <Entité>Operator = 'equals' \| 'notEquals' \| 'contains' \| 'startsWith' \| 'endsWith' \| 'lessThan' \| 'lessOrEqual' \| 'greaterThan' \| 'greaterOrEqual' \| 'between'` |
| Critère | `model/<Entité>Criterion.ts` : `{ readonly attribute: string; readonly operator: <Entité>Operator; readonly values: readonly <Entité>CriterionValue[] }`, `<Entité>CriterionValue = string \| number \| boolean` ; une valeur, deux pour `between` |
| Filtre enregistré | `model/<Entité>SavedFilter.ts` : `{ readonly id: string; readonly name: string; readonly criteria: readonly <Entité>Criterion[] }` ; transporté par `saveFilterOut` |
| Option de référence | `model/<Référence>Option.ts`, comme le formulaire (`07-vue-form.md`, section 3) |
| Modèle | `<Écran>Model`, ci-dessous |

Le modèle porte la **saisie** des critères (chaînes brutes, comme les champs HTML), pas les
critères construits : ceux-ci sont construits et validés par le cadre au moment de
rechercher ou d'enregistrer.

| Attribut du modèle | Pour | Valeur initiale |
|---|---|---|
| `<nom>Operator : <Entité>Operator` | Critère texte, nombre, date | Opérateur par défaut (section 2) |
| `<nom>Value : string` | Critère texte, nombre, date | `''` |
| `<nom>Value2 : string` (borne haute de `between`) | Critère nombre, date | `''` |
| `<nom>Error : string \| null` | Critère nombre, date (validation, section 4) | `null` |
| `<nom>Value : boolean \| null` (`null` : indifférent) | Critère booléen | `null` |
| `<rôle>Id : string \| null` (`null` : indifférent) | Critère combobox | `null` |
| `<référence>Options`, `<référence>OptionsLoaded`, R1 de `load<Référence>Options` | Une fois par référence distincte | `[]`, `false` |
| `filterId : string \| null` | Le filtre enregistré montré (venu de l'adresse) | `null` |
| `filterName : string`, `filterNameError : string \| null` | Le nom sous lequel enregistrer | `''`, `null` |
| `loaded`, R1 de `load` | Le filtre enregistré est chargé (vrai quand il n'y en a pas) | `true` |
| R1 de `saveFilter` | | |

## 4. Opérations du contrôleur

| Opération | Stéréotype | Effet | Contrat |
|---|---|---|---|
| `change<Nom>Operator(operator)`, `change<Nom>Value(value)`, `change<Nom>Value2(value)` | (aucun), synchrone | Range la saisie ; le cadre efface `<nom>Error` (nombre, date) | — |
| `change<Nom>Value(value: boolean \| null)` | (aucun), synchrone | Critère booléen | — |
| `change<Rôle>Id(<rôle>Id \| null)` | (aucun), synchrone | Critère combobox | — |
| `changeFilterName(filterName)` | (aucun), synchrone | Range le nom ; le cadre efface `filterNameError` | — |
| `search()` | `<<Out>>`, synchrone | Bouton « Rechercher » : construit et valide les critères (ci-dessous), puis publie ; refusé (rien de publié) si un critère est en erreur | `searchOut { criteria }` |
| `saveFilter()` | `<<Out>>`, asynchrone | Bouton « Enregistrer » : valide le nom (obligatoire) et les critères, puis `<entité>Api.save<Entité>Filter(filterName, criteria)` (`POST /api/<entités>/filtres`) ; écriture : sa réponse n'est jamais ignorée | `saveFilterOut { <entité>SavedFilter }` (R3), `saveFilterFailedOut { reason, kind }` |
| `setFilterId(filterId \| null, chain)` | `<<In>>` | Un binding donne le filtre enregistré de l'adresse ; un filtre : chargement « pas commencé » (`markLoadNotStarted`) ; `null` : la saisie en cours est **gardée** | `SetFilterIdIn` |
| `load()` | (aucun), asynchrone | Charge le filtre enregistré (`<entité>Api.get<Entité>Filter(filterId)`, `GET /api/<entités>/filtres/{id}`, R2) et en remplit la saisie ; sans effet sans filtre ; réponse périmée ignorée | `loadFailedOut { reason, kind }` |
| `load<Référence>Options()` | (aucun), asynchrone | Options de la combobox (`GET /api/<références>`), une fois par référence distincte | `load<Référence>OptionsFailedOut { reason, kind }` |

**Construction et validation des critères, générées** (cadre de `search` et de `saveFilter`,
`<Écran>BaseController`, méthode privée `readCriteria()`), dans l'ordre des attributs puis
des agrégations :

| Critère | Appliqué si | Critère construit | Erreur (`<nom>Error`) |
|---|---|---|---|
| Texte | `<nom>Value.trim()` non vide | `{ attribute: '<nom>', operator, values: [valeur.trim()] }` | — |
| Nombre | Une des deux saisies non vide | `values: [Number(v)]`, ou `[Number(v), Number(v2)]` pour `between` | « Ce nombre est illisible. » ; « Les deux bornes sont nécessaires. » (`between` incomplet) |
| Date | Idem | `values: [v]` ou `[v, v2]` | « Les deux bornes sont nécessaires. » |
| Booléen | `<nom>Value !== null` | `{ operator: 'equals', values: [valeur] }` | — |
| Combobox | `<rôle>Id !== null` | `{ attribute: '<rôle>Id', operator: 'equals', values: [<rôle>Id] }` | — |

Un critère en erreur arrête l'opération (sans appel ni publication) ; une règle plus fine
s'écrit à la main, en redéfinissant `search` ou `saveFilter` (R4). Aucun critère : `search`
publie une liste vide (la liste montre tout) ; `saveFilter` enregistre un filtre vide.

**Erreurs du serveur** (`13-exceptions.md`, section 5.3). Un refus de `saveFilter` (`400`)
range l'erreur de clé `name` dans `filterNameError` ; celles des critères
(`criteria[<rang>]`, le rang dans la liste construite, pas un nom de champ) et toute autre
clé sont réunies dans `saveFilterError`, près du bouton. Un refus de la recherche elle-même
(`POST …/recherche`) est un échec du `load` de la **liste** : il s'affiche dans la liste
(`loadError`).

## 5. Vue

Un formulaire (`noValidate`) : une ligne par critère, dans l'ordre du PIM — son libellé, un
`<select>` d'opérateur (texte, nombre, date), une saisie (`text`, `number` avec `step="any"`
pour un réel, `date`) et, pour `between`, une seconde saisie ; un `<select>` « (indifférent) /
Oui / Non » pour un booléen ; un `<select>` des options, précédé de `(indifférent)`, pour une
combobox. L'erreur d'un critère est sous lui (`aria-invalid`, `aria-describedby`). Puis le
bouton « Rechercher » (soumission du formulaire), un champ « Nom du filtre » et le bouton
« Enregistrer » (inactif pendant l'attente). `ErrorAlert` pour `loadError` (à la place des
critères), `saveFilterError` (près du bouton) et l'échec des options (sous la combobox).

## 6. Ce que la recherche ajoute à la liste (`05-vue-list.md`)

Seulement si la feature a une recherche (`aSearch`) :

| Élément | Code |
|---|---|
| Types | `model/<Entité>Criterion.ts`, `model/<Entité>Operator.ts` : **copie** propre à la liste (une fonctionnalité n'importe pas une autre) |
| Modèle | `criteria : readonly <Entité>Criterion[]` (`[]`), `filterId : string \| null` (`null`) |
| `setCriteria(criteria, chain)` | `<<In>>` : un binding donne les critères d'une recherche : rangés, `filterId` à `null`, page 1, « pas commencé » ; contrat `SetCriteriaIn` |
| `setFilterId(filterId \| null, chain)` | `<<In>>` : l'adresse donne un filtre enregistré ; sans effet pour la même valeur (garde du cadre) ; sinon rangé, critères vidés, « pas commencé » ; contrat `SetFilterIdIn` |
| `load` | `<entité>Api.get<Entité>Page(page, pageSize, filterId, criteria)` → `POST /api/<entités>/recherche?page={n}&taille={t}`, corps `{ filterId, criteria }` (R2 : les quatre valeurs lues dans le modèle) ; réponse périmée si l'une a changé |

Sans recherche, la liste garde son `GET` (`05-vue-list.md`, section 3).

## 7. Navigation de la démonstration

Seulement pour une entité qui a une recherche :

- **Adresse** : le filtre enregistré est le paramètre `filtre` de la liste
  (`/<entités>?filtre=<id>`, avec `page` au-delà de la première). La route de l'entité porte
  `filterId` ; changer de page le garde.
- **Contrats** (`02-pim-vers-code.md`, section 7.1) : `show<Entité>ListOut { page, filterId }` ;
  `Open<Entité>ListFilterIn.open<Entité>ListFilter(filterId | null, chain)` (page 1) ;
  `Add<Entité>SavedFilterIn.add<Entité>SavedFilter(<entité>SavedFilter, chain)`.
- **Menu** : sous l'entrée de l'entité, une entrée par filtre enregistré, vers
  `/<entités>?filtre=<id>`. La navigation les lit elle-même (`navigation/api/<entité>FilterApi.ts`,
  `GET /api/<entités>/filtres`, opération `load<Entité>SavedFilters()`, échec publié sur
  `load<Entité>SavedFiltersFailedOut`) et en ajoute un à chaque enregistrement (binding).
- **Page** : `<Entité>Page` place la recherche au-dessus de la liste.

## 8. Bindings et API

- **Bindings** (`02-pim-vers-code.md`, section 7.2) :

| Fichier | Écoute | Appelle |
|---|---|---|
| `<ÉcranListe>/<ÉcranRecherche>Binding` | `searchOut` | `setCriteria(criteria)` |
| `Navigation/<ÉcranRecherche>Binding` | `searchOut`, `saveFilterOut` | `open<Entité>ListFilter(null)` (l'adresse quitte le filtre enregistré, page 1) ; `add<Entité>SavedFilter(<entité>SavedFilter)` |
| `<ÉcranRecherche>/NavigationBinding` | `show<Entité>ListOut` | `setFilterId(filterId)` |
| `<ÉcranListe>/NavigationBinding` | `show<Entité>ListOut` | `setPage(page)`, puis `setFilterId(filterId)` |

  Graphe : `searchOut` → `open<Entité>ListFilter` (`<<InOut>>`) → `show<Entité>ListOut` →
  `setPage`, `setFilterId` (`<<In>>`, ne publient pas) : **aucun cycle**.
- **API** (`02-pim-vers-code.md`, section 8) :

| Opération | Requête | Réponse attendue |
|---|---|---|
| `get<Entité>Page` (liste avec recherche) | `POST /api/<entités>/recherche?page={n}&taille={t}`, corps `{ filterId, criteria: [{ attribute, operator, values }] }` | La page, comme `GET /api/<entités>` ; `filterId` non nul : le serveur applique les critères de ce filtre ; `400` (attribut ou opérateur inconnu, valeurs manquantes) ; `404` (filtre inconnu) |
| `save<Entité>Filter` | `POST /api/<entités>/filtres`, corps `{ name, criteria }` | `201` et `{ id, name, criteria }` ; `400` |
| `get<Entité>Filter` | `GET /api/<entités>/filtres/{id}` | `{ id, name, criteria }` ; `404` |
| `get<Entité>SavedFilters` (navigation) | `GET /api/<entités>/filtres` | `[{ id, name, criteria }]` (la navigation ne garde que `id` et `name`) |
| `get<Référence>Options` | `GET /api/<références>` | Comme le formulaire |

## 9. Limites

- Une recherche **non enregistrée** n'est pas dans l'adresse : elle est perdue au
  rechargement de la page, et l'entrée de menu de la liste (sans `filtre`) ne l'efface pas
  (la liste et la recherche gardent leurs critères).
- Un filtre enregistré ne se modifie ni ne se supprime depuis le front (hors convention : une
  opération écrite à la main et ses routes).
- Le libellé d'une entrée de menu est le nom donné par l'utilisateur ; deux filtres peuvent
  porter le même nom.

## 10. Gabarits

`.claude/rules/template/feature/search/` et son `manifeste.yaml` ; ce que la recherche
ajoute à la liste et à la démonstration est dans `template/feature/list/` et
`template/demo/`, sous la condition `aSearch` (`02-pim-vers-code.md`, section 11).
