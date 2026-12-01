# Vue `<<Detail>>` : la fiche

> Statut : décisions du 2026-11-27 intégrées. Cette règle dit tout ce qui est **propre à
> l'écran fiche** : sa lecture dans le PIM, ce qu'elle fait naître (données, opérations,
> contrats) et sa vue. Le commun aux trois écrans reste dans `01-profil.md` (profil,
> lecture et validation du PIM) et `02-pim-vers-code.md` (noms dérivés, types, identité
> masquée, écrans présents, bindings, API, Generation Gap, gabarits) ; l'architecture dans
> `04-architecture-front.md`. Règles sœurs : `05-vue-list.md`, `07-vue-form.md`.

## 1. Dans le PIM

- Une classe (`base_Class`) stéréotypée `<<Detail>>` (nom exporté `pimfrontDetail`),
  rangée directement dans une `<<Feature>>` ; **au plus une** par feature. Nom usuel
  `<Entité>Detail` (V14).
- Son modèle est **une et une seule classe** : la classe d'écran, avec ses attributs de
  type primitif. Elle n'a **aucune association** (V8).
- Elle montre **une** occurrence, ouverte à partir de son identité ; chaque attribut est
  un champ affiché **en lecture**.
- L'attribut `<<Identity>>` n'est jamais affiché (`02-pim-vers-code.md`, section 2.2).
- Une donnée tirée d'une autre entité y figure comme un attribut simple, **calculé par le
  serveur** (ex. `ProductDetail.category`). L'identifiant de cette autre entité
  (`categoryId`) n'y figure pas : il serait affiché (V12).

Règles de validation qui la concernent (`01-profil.md`, section 7) : V3, V4, V5, V6, V7,
V8, V12, V14.

## 2. Données

| Élément | Code |
|---|---|
| Type | `model/<Entité>.ts` : `type <Entité> = { readonly … }`, un champ par attribut |
| Modèle | `<Écran>Model` : `<entité>Id : string \| null`, `<entité> : <Entité> \| null`, `loaded`, R1 de `load` et de `delete<Entité>` |

## 3. Opérations du contrôleur

| Opération | Stéréotype | Effet | Contrat |
|---|---|---|---|
| `set<Entité>Id(<entité>Id \| null, chain)` | `<<In>>` | Un binding donne l'occurrence à afficher ; **toujours** « pas commencé » (`markLoadNotStarted`, `05-vue-list.md`, section 3), même pour l'occurrence déjà affichée : la fiche est relue après un enregistrement, quelle que soit l'application (décision du 2026-11-27) | `Set<Entité>IdIn` |
| `load()` | (aucun), asynchrone | `<entité>Api.get<Entité>(<entité>Id)` (R2) | `loadFailedOut { reason, kind }` |
| `edit<Entité>(<entité>Id)` | `<<Out>>` | Bouton « Modifier » | `edit<Entité>Out { <entité>Id }` |
| `delete<Entité>(<entité>Id)` | `<<Out>>`, asynchrone | Bouton « Supprimer » : `<entité>Api.delete<Entité>(<entité>Id)` | `delete<Entité>Out { <entité>Id }`, `delete<Entité>FailedOut { <entité>Id, reason, kind }` |

**La suppression est sur la fiche**, et seulement là. La fiche n'a **pas** de
`refresh` : après un enregistrement, la navigation rouvre la fiche et
`set<Entité>Id` la fait recharger.

La réponse de `load` est ignorée si elle est périmée ; celle de `delete<Entité>`, une
écriture, ne l'est jamais (`04-architecture-front.md`, section 6).

## 4. Vue

Un champ en lecture (libellé, valeur) par attribut **sauf l'identité** ; boutons
« Modifier » et « Supprimer » (inactif pendant l'attente) ; `ErrorAlert` pour
`loadError` (à la place du contenu) et `delete<Entité>Error` (près du bouton).

## 5. Écrans liés, bindings et API

- **Écrans présents** (`02-pim-vers-code.md`, section 3.1) : `edit<Entité>` (bouton
  « Modifier ») n'existe que si la feature a un `<<Form>>` ; son contrat, son cadre, son
  corps, son bouton et son export suivent.
- **Bindings** (`02-pim-vers-code.md`, section 7.2) : `Navigation/<ÉcranFiche>Binding`
  (`open<Entité>Form` après `edit<Entité>Out`, `close<Entité>` après
  `delete<Entité>Out`, toujours produit), `<ÉcranFiche>/NavigationBinding`
  (`set<Entité>Id` après `show<Entité>Out`) ; la liste écoute `delete<Entité>Out`
  (`<ÉcranListe>/<ÉcranFiche>Binding`).
- **API** (`02-pim-vers-code.md`, section 8) : `get<Entité>` → `GET /api/<entités>/{id}`,
  `delete<Entité>` → `DELETE /api/<entités>/{id}`.

## 6. Gabarits

`.claude/rules/template/feature/detail/` et son `manifeste.yaml` (`02-pim-vers-code.md`,
section 11). Fichiers générés et écrits à la main : `02-pim-vers-code.md`, section 9.
