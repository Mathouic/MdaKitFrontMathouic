# Vue `<<Form>>` : le formulaire

> Statut : décisions du 2026-11-27 intégrées. Cette règle dit tout ce qui est **propre au
> formulaire** : sa lecture dans le PIM (graphe d'objets de niveau 2, classes non
> stéréotypées), ce qu'il fait naître (données, opérations, validation, contrats) et sa
> vue. Le commun aux trois écrans reste dans `01-profil.md` (profil, lecture et validation
> du PIM) et `02-pim-vers-code.md` (noms dérivés, types, identité masquée, écrans
> présents, bindings, API, Generation Gap, gabarits) ; l'architecture dans
> `04-architecture-front.md`. Règles sœurs : `05-vue-list.md`, `06-vue-detail.md`. Les
> points encore ouverts sont marqués « *(à confirmer)* » et repris en section 8.

## 1. Dans le PIM

- Une classe (`base_Class`) stéréotypée `<<Form>>` (nom exporté `pimfrontForm`), rangée
  directement dans une `<<Feature>>` ; **au plus une** par feature. Nom usuel
  `<Entité>Form` (V14).
- Un **même** formulaire sert à la création (identité absente) et à la modification
  (identité connue).

### Un graphe d'objets de niveau 2

- **Niveau 1** : la classe `<<Form>>`, **une seule**. Ses attributs sont les champs
  saisis.
- **Niveau 2** : les classes **non stéréotypées** reliées au niveau 1. Le **type de
  relation** et ses **multiplicités** décident du composant d'interface :

| Relation niveau 1 → niveau 2 | Multiplicités (niv. 1 / niv. 2) | Composant | Lecture |
|---|---|---|---|
| Agrégation (`aggregation="shared"`) | `*` / `1` | **Combobox** | Choix d'**une** occurrence parmi celles de la classe de niveau 2 (donnée de référence) |
| Composition (`aggregation="composite"`) | `1` / `*` | **Liste éditable** | Une colonne par attribut de la classe de niveau 2 ; en fin de ligne, deux actions : **Suppression** et **Ajout** ; l'ajout ouvre une **fenêtre modale** de saisie d'une occurrence de niveau 2 |
| Composition (`aggregation="composite"`) | `1` / `1` | **Cartouche repliable** | Un bloc qui se replie, dont les champs sont les attributs de la classe de niveau 2 |

Règles du graphe :

- **Aucune autre relation** entre le niveau 1 et le niveau 2 : pas d'association simple,
  pas d'autre multiplicité, pas d'héritage, pas de dépendance.
- **Pas de niveau 3** : une classe de niveau 2 n'a aucune relation vers une autre
  classe (sinon le graphe dépasserait le niveau 2).
- L'agrégation et la composition sont portées par l'extrémité **niveau 2**, navigable
  depuis le niveau 1 (`ownedAttribute` de la classe `<<Form>>`, avec `aggregation` et
  `association`) ; l'extrémité opposée est en `ownedEnd` de l'association.
- Combobox facultative : une agrégation `*` / `0..1` (niv. 2 facultatif) donne une
  combobox avec une option vide *(à confirmer)*.

Exemple :

```text
<<Form>> ProductForm ──(agrégation)  * ──── 0..1 ──▶ Category          combobox
                     ──(composition) 1 ◆─── *    ──▶ ProductPrice      liste éditable
                     ──(composition) 1 ◆─── 1    ──▶ ProductPackaging  cartouche repliable
```

### Classes non stéréotypées

Une classe sans stéréotype n'a pas d'écran propre. **Son rôle se déduit de la relation
qui la relie à une classe `<<Form>>`** :

| Relation reçue d'un `<<Form>>` | Rôle | Code produit |
|---|---|---|
| Agrégation | **Donnée de référence** : source des options d'une combobox | `<Référence>Option { id, <libellé> }`, copie anti-corruption lue par l'ApiProxy propre au formulaire |
| Composition | **Partie du formulaire** : saisie avec lui, enregistrée avec lui | `<Partie>` : liste éditable (`*`) ou cartouche repliable (`1`), envoyée dans le corps de `save<Entité>` |

Où la ranger :

- une **partie** (composition) dans la feature de son formulaire ;
- une **donnée de référence** (agrégation) dans la feature de son formulaire, ou dans le
  `<<Domain>>` si plusieurs features du domaine l'agrègent. Elle peut porter le nom d'une
  autre feature (la référence `Category` d'un `ProductForm`, à côté de la feature
  `Category`) : c'est une classe distincte, qui ne décrit que ce que la combobox lit.

Identité : une classe **agrégée** doit avoir une `<<Identity>>` (c'est la valeur
choisie) ; une classe **composée** peut ne pas en avoir *(à confirmer)*.

Une classe non stéréotypée qui n'est reliée à **aucun** `<<Form>>` est une **erreur** :
Claude la signale (V10).

Exemple :

```text
<<Domain>> Catalog
  <<Feature>> Product
    <<List>>   ProductList     id <<Identity>>, name, category
    <<Detail>> ProductDetail   id <<Identity>>, name, category
    <<Form>>   ProductForm     id <<Identity>>, name  ◇──▶ category : Category [0..1]
               Category        id <<Identity>>, name   (agrégée par ProductForm : référence)
  <<Feature>> Category
    <<List>>   CategoryList    id <<Identity>>, name
    <<Detail>> CategoryDetail  id <<Identity>>, name
    <<Form>>   CategoryForm    id <<Identity>>, name
```

Règles de validation qui le concernent (`01-profil.md`, section 7) : V3, V4, V5, V6, V7,
V9, V10, V13, V14.

## 2. Niveau 1

| Élément | Code |
|---|---|
| Type | `model/<Entité>.ts` : l'occurrence telle que le serveur la renvoie (identité et attributs) ; transportée par `saveOut` |
| Modèle | `<Écran>Model` : `<entité>Id : string \| null` (`null` = création), un attribut par champ, `loaded`, R1 de `load` et de `save`, et `<attribut>Error : string \| null` par champ obligatoire |

| Opération | Stéréotype | Effet | Contrat |
|---|---|---|---|
| `set<Entité>Id(<entité>Id \| null, chain)` | `<<In>>` | Un binding ouvre le formulaire (création si `null`) ; vide la saisie sauf pour la même occurrence | `Set<Entité>IdIn` |
| `load()` | (aucun), asynchrone | Charge l'occurrence à modifier (`<entité>Api.get<Entité>`) ; sans effet pour une création (R2) | `loadFailedOut { reason, kind }` |
| `change<Attribut>(valeur)` | (aucun), synchrone | Une frappe : range la valeur, efface `<attribut>Error` | — |
| `save()` | `<<Out>>`, asynchrone | Valide, puis enregistre : `<entité>Api.save<Entité>(<entité>Id, <valeurs>…)` (R2 : valeurs lues dans le modèle) ; un seul `POST`, `<entité>Id` dans le corps (`id`, `null` pour une création) | `saveOut { <entité> }` (R3), `saveFailedOut { reason, kind }` |
| `cancel(<entité>Id)` | `<<Out>>` | Bouton « Annuler » : oublie la saisie | `cancelOut { <entité>Id }` |

**Validation générée.** Un champ de multiplicité `1` est **obligatoire**. Le cadre
généré (`<Écran>BaseController.save`) le vérifie **avant** l'attente et tout appel :
chaîne vide après `trim()`, ou valeur `null` ; chaque champ en défaut reçoit
`<attribut>Error` (« Ce champ est obligatoire. »), et `save` s'arrête sans appel ni
publication. Une règle plus fine (format, bornes) reste écrite à la main, en
redéfinissant `save` (R4).

**Champ numérique obligatoire** : dans le modèle du formulaire, il est `number | null`,
`null` au départ ; le type de l'occurrence et le corps envoyé gardent `number`
(`02-pim-vers-code.md`, section 2.1). Un `Boolean` n'est jamais validé (V13).

L'identité n'est pas un champ (`02-pim-vers-code.md`, section 2.2) : `<entité>Id` vient
de `set<Entité>Id`, et part dans le corps de `save<Entité>` (`id`). Dans un formulaire, l'identifiant d'une référence vient de
l'agrégation (`<rôle>Id`), jamais d'un attribut.

La réponse de `save`, une écriture, n'est **jamais** ignorée, même si le modèle a changé
pendant l'attente (`04-architecture-front.md`, section 6).

**Erreurs du serveur sous leurs champs** (`13-exceptions.md`, section 5.3). Un refus du
serveur (`400` : contrôle de convention qui aurait échappé au front, ou règle métier comme
l'unicité) porte une erreur par champ. Le cadre de `save` range chacune dans l'erreur du
champ qu'elle désigne, comme la validation locale :

| Clé de l'erreur | Erreur du modèle |
|---|---|
| `<attribut>` (niveau 1) | `<attribut>Error` |
| `<rôle>Id` (combobox obligatoire) | `<rôle>IdError` |
| `<rôle>.<attribut>` (cartouche) | `<rôle><Attribut>Error` (le cartouche se redéplie) |

Les autres (combobox facultative, ligne d'une liste éditable `<rôle>[<rang>].<attribut>`,
clé inconnue) sont réunies dans `saveError`, près du bouton. Une frappe efface l'erreur du
champ, qu'elle vienne du front ou du serveur. Un champ facultatif n'a pas d'`Error` : une
erreur du serveur sur lui va aussi près du bouton.

## 3. Niveau 2 : agrégation → combobox

Pour une agrégation `<Rôle> : <Référence>` (ex. `category : Category`) :

| Élément | Code |
|---|---|
| Type | `model/<Référence>Option.ts` : `{ readonly id: string; readonly <libellé>: string }`, copie anti-corruption ; `<libellé>` = premier attribut qui n'est pas `<<Identity>>` (section 8, question 2) |
| Modèle | `<rôle>Id : string \| null`, `<référence>Options : readonly <Référence>Option[]`, `<référence>OptionsLoaded`, R1 de `load<Référence>Options` |
| Opérations | `load<Référence>Options()` (aucun stéréotype, asynchrone, `<entité>Api.get<Référence>Options()` : `GET /api/<références>`) ; `change<Rôle>Id(<rôle>Id \| null)` (synchrone) |
| Contrat | `load<Référence>OptionsFailedOut { reason, kind }` |
| Vue | `<select>` contrôlé ; option vide `(aucune)` si la multiplicité est `0..1` ; `ErrorAlert` si les options n'ont pu être chargées |
| Enregistrement | `<rôle>Id` est un paramètre de `save<Entité>` (R2) ; obligatoire si la multiplicité est `1` |

Le proxy des options appartient au formulaire (`api/<entité>Api.ts`) : le domaine ne
dépend jamais d'un autre domaine (`04-architecture-front.md`, section 3).

**Plusieurs rôles vers la même référence** (`mainCategory : Category`,
`secondaryCategory : Category`) : ce qui dépend de la **référence** est produit **une
fois** et partagé (type `<Référence>Option`, `<référence>Options`,
`<référence>OptionsLoaded`, `load<Référence>Options`, son canal d'échec, sa requête) ;
ce qui dépend du **rôle** est produit **par rôle** (`<rôle>Id`, `change<Rôle>Id`, le
`<select>`, le paramètre de `save<Entité>`). Les deux combobox affichent les mêmes
options, chargées une seule fois.

## 4. Niveau 2 : composition `1` → `*` → liste éditable

Pour une composition `<Rôle> : <Partie> [*]` :

| Élément | Code |
|---|---|
| Type | `model/<Partie>.ts` : `{ readonly … }`, un champ par attribut |
| Modèle | `<rôle> : readonly <Partie>[]` ; la fenêtre modale : `<rôle>Draft : <Partie>Input \| null` (`null` = fermée) et `<rôle><Attribut>Error` pour ses champs obligatoires. `<Partie>Input` est la saisie d'une partie (un nombre obligatoire y est `number \| null`) ; `confirm<Partie>Draft` la valide puis en tire une `<Partie>` |
| Opérations (synchrones, sans stéréotype) | `open<Partie>Draft()` (Ajout : ouvre la modale vide) ; `change<Partie><Attribut>(valeur)` ; `confirm<Partie>Draft()` (valide, ajoute la ligne, ferme) ; `cancel<Partie>Draft()` ; `remove<Partie>(index)` (Suppression) |
| Vue | Tableau, une colonne par attribut de la partie sauf l'identité, en fin de ligne **Supprimer** et **Ajouter** ; la modale (`<dialog>`) contient un champ par attribut |
| Enregistrement | La liste est envoyée avec le formulaire, dans le corps de `save<Entité>` |

Aucun appel au serveur n'est fait pour une ligne : les parties sont enregistrées **avec**
le formulaire (composition).

## 5. Niveau 2 : composition `1` → `1` → cartouche repliable

Pour une composition `<Rôle> : <Partie> [1]` :

| Élément | Code |
|---|---|
| Type | `model/<Partie>.ts` |
| Modèle | `<rôle> : <Partie>Input`, `<rôle>Expanded : boolean` (déplié au départ), `<rôle><Attribut>Error` pour ses champs obligatoires, validés par le cadre de `save` ; un cartouche en erreur se redéplie |
| Opérations | `change<Rôle><Attribut>(valeur)` ; `toggle<Rôle>()` |
| Vue | `<details>` / `<summary>` (libellé = nom du rôle), ouvert d'après `<rôle>Expanded` ; un champ par attribut de la partie sauf l'identité |
| Enregistrement | Envoyée avec le formulaire, dans le corps de `save<Entité>` |

**L'état d'affichage est dans le modèle** (cartouche déplié, modale ouverte et sa
saisie) : la vue reste une lecture du modèle, sans `useState` (`04-architecture-front.md`,
section 4).

## 6. Écrans liés, bindings et API

- **Écrans présents** (`02-pim-vers-code.md`, section 3.1) : après `saveOut` ou
  `cancelOut`, la navigation revient à la fiche si la feature a un `<<Detail>>`, sinon
  ferme le formulaire (`close<Entité>Form()`).
- **Bindings** (`02-pim-vers-code.md`, section 7.2) :
  `Navigation/<ÉcranFormulaire>Binding`, `<ÉcranFormulaire>/NavigationBinding`
  (`set<Entité>Id` après `show<Entité>FormOut`) ; la liste écoute `saveOut`
  (`<ÉcranListe>/<ÉcranFormulaire>Binding`).
- **API** (`02-pim-vers-code.md`, section 8) : `get<Entité>` → `GET /api/<entités>/{id}` ;
  `save<Entité>` → `POST /api/<entités>` (création et modification), corps : `id`
  (`null` pour une création), un champ par attribut du niveau 1, `<rôle>Id` par agrégation,
  `<rôle>` (tableau ou objet) par composition ; `get<Référence>Options` →
  `GET /api/<références>` (liste complète, non paginée).

## 7. Gabarits

`.claude/rules/template/feature/form/` et son `manifeste.yaml` (`02-pim-vers-code.md`,
section 11). Les variables du niveau 2 (`combobox`, `referencesDistinctes`,
`listesEditables`, `cartouches`) et `aObligatoires` sont décrites dans
`02-pim-vers-code.md`, section 11.3. Fichiers générés et écrits à la main :
`02-pim-vers-code.md`, section 9.

## 8. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | Combobox : la décision dit `*` / `1`. Une combobox facultative (`0..1`) est-elle permise ? | Oui : `0..1` donne une option vide |
| 2 | Combobox : quel attribut de la classe de niveau 2 sert de libellé ? | Le premier attribut qui n'est pas `<<Identity>>` (`Category.name`) |
| 3 | Liste éditable : l'action **Ajout** est « en fin de ligne ». Ajoute-t-elle une ligne après celle-ci, ou un bouton unique sous la liste suffit-il (cas d'une liste vide) ? | Ajout en fin de liste depuis chaque ligne, plus un bouton sous la liste quand elle est vide |
| 4 | Une classe composée par un formulaire a-t-elle besoin d'une `<<Identity>>` (pour modifier ou supprimer une ligne côté serveur) ? | Non obligatoire |
