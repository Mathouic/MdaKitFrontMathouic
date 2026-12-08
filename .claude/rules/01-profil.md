# Explication du profil UML (PIMFront.profile.xmi)

> Statut : décisions du 2026-11-27 intégrées, dont la hiérarchie **Domain › Feature ›
> écrans**. Le PIM et son profil sont à ré-exporter de Modelio avec cette hiérarchie
> (section 8). Les points encore ouverts sont marqués « *(à confirmer)* » et repris en
> section 9 (et, pour le formulaire, dans `07-vue-form.md`, section 8). Chaque type de vue
> a sa propre règle : `05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`,
> `08-vue-search.md` (stéréotype `<<Search>>`, ajouté le 2026-11-27).

## 1. Rôle du profil

Le profil `PIMFront` est le vocabulaire du **PIM** (*Platform Independent Model*) du
module MDA. Il permet à un analyste de décrire un front **en termes fonctionnels** (des
domaines, leurs features, et pour chaque feature sa liste, sa fiche, son formulaire, sa
recherche) sans
rien dire de React, du bus d'événements ni des contrôleurs.

Le module déplie ensuite chaque écran en une fonctionnalité complète, selon
l'architecture de `04-architecture-front.md` et les gabarits de `.claude/rules/template/`
(`02-pim-vers-code.md`, section 11). Les règles du module se suffisent : aucun autre
projet n'est lu.

```text
PIM (profil PIMFront)  ──02-pim-vers-code──▶  code React (04-architecture-front, gabarits)
```

Les deux profils ne se mélangent pas :

| Profil | Niveau | Qui l'utilise | Stéréotypes |
|---|---|---|---|
| `PIMFront` (ce fichier) | PIM, fonctionnel | L'analyste | `Domain`, `Feature`, `List`, `Detail`, `Form`, `Search`, `Identity` |
| `PSMFeatureFront` (profil du PSM du front) | PSM, technique | Le reverse (`reverse-XMI`), le développeur | Vues `List`, `Detail`, `Form`, `Search` ; interfaces `Contract`, `Proxy`, `Local storage` ; opérations `In`, `Out`, `InOut` |

Un élément du PIM ne porte **jamais** un stéréotype du `PSMFeatureFront`, et inversement.
Claude signale tout mélange. L'ancien `LocalProfile` n'est plus utilisé.

Le PIM front, le PIM de la DAL (`11-profil-dal.md`) et le PSM du front sont dans **un seul
modèle** Modelio, exporté en XMI dans `sources.xmi` de `generation.conf` (`XMI/`). Le PSM
n'est pas produit par la génération : le skill `reverse-XMI` le tire du code et l'écrit dans
le package `Frontend` du modèle, qui est ensuite réimporté dans Modelio
(`14-reverse-xmi.md`).

**Le profil reste minimal** : il n'a **aucune valeur étiquetée**. Le comportement d'un
écran (pagination, filtre, sélection publiée, suppression, navigation) est fixé **par
convention** pour chaque stéréotype, dans `02-pim-vers-code.md`. Une valeur étiquetée
ne sera ajoutée que pour un besoin réel qu'aucune convention ne couvre.

## 2. Le fichier du profil

- Export **Modelio**, XMI 2.1, métamodèle Eclipse UML2 3.0.0, exporteur « Objing ».
- Racine : `uml:Profile name="PIMFront"` ; fichier `PIMFront.profile.xmi`.
- Paquet Ecore associé : `nsPrefix="PIMFront"`. C'est ce préfixe qui apparaît dans le
  PIM (`<PIMFront:…>`). Le `nsURI` est attribué par Modelio : Claude ne s'appuie pas
  sur sa valeur.
- Métaclasses étendues : **`Package`** (`Domain`, `Feature`), **`Class`** (`List`,
  `Detail`, `Form`, `Search`), **`Property`** (`Identity`). Aucune autre n'est lue : les
  règles ne stéréotypent ni opération, ni association, ni interface, ni diagramme.
- Le profil exporté déclare aussi `pimfront Navigation IntraFeature` (sur `Dependency`,
  `Extend`, `Include`, valeur étiquetée `TagType`). **Aucune règle ne le lit** : la navigation
  entre les écrans d'une feature reste fixée par convention (section 3). S'il est appliqué dans
  un PIM, Claude le signale et l'ignore (section 9).
- Annotations `Objing` (`Module`, `ID`) : identifiants internes de Modelio. Claude ne
  s'appuie pas sur elles.

### Deux noms par stéréotype

Modelio donne à chaque stéréotype un **libellé** (avec espace) et l'exporteur en tire un
**nom sans espace** pour la classe Ecore :

| Libellé (`uml:Stereotype name`) | Nom exporté (utilisé dans le PIM) |
|---|---|
| `pimfront Domain` | `pimfrontDomain` |
| `pimfront Feature` | `pimfrontFeature` |
| `pimfront List` | `pimfrontList` |
| `pimfront Detail` | `pimfrontDetail` |
| `pimfront Form` | `pimfrontForm` |
| `pimfront Search` | `pimfrontSearch` |
| `pimfront Identity` | `pimfrontIdentity` |

**Seul le nom exporté fait foi** pour la lecture du PIM (le libellé `pimfront Form ` de
l'export, avec une espace finale, donne bien `pimfrontForm`). Dans les règles et la
documentation, on écrit le stéréotype sans préfixe : `<<Domain>>`, `<<Feature>>`,
`<<List>>`, `<<Detail>>`, `<<Form>>`, `<<Search>>`, `<<Identity>>`.

## 3. Les stéréotypes

Le PIM est une hiérarchie à trois niveaux :

```text
<<Domain>> Catalog                    un domaine : un projet streams/catalog
  <<Feature>> Catalog                 une feature : une entité et ses écrans
  <<Feature>> Product
    <<List>>   ProductList            au plus une liste
    <<Detail>> ProductDetail          au plus une fiche
    <<Form>>   ProductForm            au plus un formulaire
    <<Search>> ProductSearch          au plus une recherche (filtre de la liste)
  <<Feature>> Category
    <<List>>   CategoryList
    …
```

| Stéréotype | Porté par | Lecture | Code produit |
|---|---|---|---|
| `<<Domain>>` | Package (`base_Package`) | Un **domaine** : un ensemble cohérent de features, confié à une équipe | Un projet d'équipe `streams/<domaine>` (`@<domaine>/features`) et sa démonstration |
| `<<Feature>>` | Package (`base_Package`), dans un `<<Domain>>` | Une **feature** : une entité du domaine et ses écrans (liste, fiche, formulaire, recherche) | Les fonctionnalités de ses écrans, branchées entre elles ; une entrée du menu de la démonstration |
| `<<List>>` | Classe (`base_Class`), dans une `<<Feature>>` | L'écran **liste** de la feature : plusieurs lignes, une colonne par attribut | `features/<Écran>` (ex. `ProductList`) |
| `<<Detail>>` | Classe (`base_Class`), dans une `<<Feature>>` | L'écran **fiche** de la feature : **une** occurrence, en lecture | `features/<Écran>` (ex. `ProductDetail`) |
| `<<Form>>` | Classe (`base_Class`), dans une `<<Feature>>` | Le **formulaire** de la feature : création ou modification d'une occurrence | `features/<Écran>` (ex. `ProductForm`) |
| `<<Search>>` | Classe (`base_Class`), dans une `<<Feature>>` qui a une `<<List>>` | La **recherche** de la feature : les critères d'un filtre de sa liste, appliqué ou enregistré | `features/<Écran>` (ex. `ProductSearch`) |
| `<<Identity>>` | Propriété (`base_Property`) | L'attribut qui **identifie** une occurrence | L'identifiant : paramètre de route, `selectedId`, segment `{id}` des chemins d'API ; jamais affiché |

Les classes `<<List>>`, `<<Detail>>`, `<<Form>>` et `<<Search>>` sont appelées **classes
d'écran**.

### `<<Domain>>` : le domaine

- Porté par un **package** du modèle, rangé hors du package `Frontend` (le PSM) et hors du
  PIM de la DAL ; son nom est celui du domaine (`Catalog`). Les packages qui le contiennent
  (`PIM › PIMFront` dans l'export) ne sont pas stéréotypés et ne sont pas lus.
- **Un PIM, un domaine** : le modèle exporté contient **exactement un** package
  `<<Domain>>`, et une génération ne porte que sur lui. **Le domaine vient du PIM**, et de
  lui seul : `generation.conf` ne le nomme pas (aucune clé n'y porte le nom d'un domaine).
  Le projet du domaine se déduit de son nom (`streams/<domaine>`,
  `02-pim-vers-code.md`, section 2). Plusieurs domaines dans un même front : un export et
  une génération par domaine.
- Il contient ses `<<Feature>>` et, au besoin, des classes non stéréotypées partagées par
  plusieurs features (section 5). Il ne contient **aucune** classe d'écran directement.
- Un domaine ne dépend jamais d'un autre : aucune relation ne traverse deux domaines.

### `<<Feature>>` : la feature

- Porté par un **package** rangé dans un `<<Domain>>` ; son nom est celui de l'**entité**
  (`Product`). Une feature n'est **pas** un domaine : le domaine `Catalog` contient les
  features `Catalog`, `Product` et `Category`. Une feature peut porter le nom de son
  domaine.
- Elle contient **au plus une** classe de chaque stéréotype d'écran : une liste, une
  fiche, un formulaire, une recherche. Une recherche demande une liste (V15). Elle peut n'en avoir qu'une partie (une liste seule, une fiche
  sans formulaire…) : les éléments qui demandent un écran absent ne sont pas produits
  (`02-pim-vers-code.md`, section 3.1).
- Elle contient aussi les classes non stéréotypées reliées à son formulaire ou à sa
  recherche (section 5).
- **Navigation par convention** : les liens entre les écrans d'une même feature (la
  liste ouvre la fiche et le formulaire, la fiche ouvre le formulaire, la recherche
  filtre la liste) ne sont pas
  modélisés ; ils se déduisent de la feature, selon `02-pim-vers-code.md`. Les écrans
  d'une entité sont ceux de **sa** feature : aucun appariement par le nom.
- Le nom des classes d'écran est libre ; l'usage est `<Entité>List`, `<Entité>Detail`,
  `<Entité>Form`, `<Entité>Search`. Deux classes d'écran d'un même domaine ont des noms différents (le nom
  de la classe est celui de sa fonctionnalité, dans un même projet).
- Pas de feature dans une feature.

### `<<List>>`, `<<Detail>>`, `<<Form>>`, `<<Search>>` : les écrans

Chaque stéréotype d'écran a **sa propre règle**, qui dit sa lecture dans le PIM, son
modèle, le code qu'il fait naître et sa vue :

| Stéréotype | Lecture | Règle |
|---|---|---|
| `<<List>>` | Plusieurs lignes ; une seule classe, chaque attribut est une **colonne** | `05-vue-list.md` |
| `<<Detail>>` | **Une** occurrence, ouverte à partir de son identité ; une seule classe, chaque attribut est un champ **en lecture** | `06-vue-detail.md` |
| `<<Form>>` | Création (identité absente) ou modification (identité connue) d'une occurrence ; un graphe d'objets de niveau 2 | `07-vue-form.md` |
| `<<Search>>` | Un filtre de la liste de la feature ; chaque attribut (sauf l'identité) est un **critère**, chaque agrégation un critère **combobox** ; l'identité est celle du filtre enregistré | `08-vue-search.md` |

### `<<Identity>>` : l'identité

- Porté par un **attribut** d'une classe, de type primitif.
- **Au plus une** identité par classe : pas d'identité composée.
- Une classe d'écran **doit** en avoir une. Celle d'une `<<Search>>` identifie le **filtre
  enregistré** (`filterId`), pas une occurrence de l'entité. Une classe agrégée par un
  formulaire ou une recherche (combobox) **doit** en avoir une : c'est la valeur choisie. Une classe composée par un
  formulaire **peut** ne pas en avoir *(à confirmer, `07-vue-form.md`, section 8)*.
- Un attribut qui **désigne** une autre occurrence (`categoryId` dans une liste) n'est
  **pas** une identité : il n'est pas stéréotypé.

## 4. Le modèle d'un écran

Chaque classe d'écran définit le **modèle** de son écran : la classe elle-même et, pour
un formulaire, les classes qui lui sont reliées.

| Écran | Modèle | Détail |
|---|---|---|
| `<<List>>` | **Une et une seule classe**, attributs de type primitif, **aucune association** ; une donnée d'une autre entité y est un attribut simple, calculé par le serveur | `05-vue-list.md`, section 1 |
| `<<Detail>>` | Idem | `06-vue-detail.md`, section 1 |
| `<<Form>>` | Un **graphe d'objets de niveau 2** : la classe `<<Form>>` (niveau 1) et les classes non stéréotypées qui lui sont reliées (niveau 2) par une agrégation `*` / `1` (combobox), une composition `1` / `*` (liste éditable) ou une composition `1` / `1` (cartouche repliable) | `07-vue-form.md`, section 1 |
| `<<Search>>` | La classe `<<Search>>` (attributs de type primitif : les critères) et, au niveau 2, les classes non stéréotypées qu'elle **agrège** (critère combobox) ; aucune composition | `08-vue-search.md`, section 1 |

## 5. Classes non stéréotypées

Une classe sans stéréotype n'a pas d'écran propre. **Son rôle se déduit de la relation
qui la relie à une classe `<<Form>>` ou `<<Search>>`** : donnée de référence (agrégation,
par un formulaire ou une recherche) ou partie du formulaire (composition). Elle est rangée
dans la feature de son écran ou, pour une donnée de référence agrégée par plusieurs
features, dans le `<<Domain>>`. Une même donnée de référence peut être agrégée à la fois par
le formulaire et la recherche d'une feature (usage recommandé : une seule classe, `Category`,
plutôt qu'une copie `CategorySearch`). Rôles, code produit, rangement et exemple :
`07-vue-form.md`, section 1, et `08-vue-search.md`, section 1.

Une classe non stéréotypée qui n'est reliée à **aucun** `<<Form>>` ni `<<Search>>` est une
**erreur** :
Claude la signale.

## 6. Lecture du PIM au format XMI

### 6.1 Le XMI Modelio

| Élément XMI | Signification |
|---|---|
| `packagedElement xmi:type="uml:Package"` | Package (domaine ou feature selon son stéréotype) |
| `packagedElement xmi:type="uml:Class"` | Classe |
| `type href="pathmap://UML_LIBRARIES/UMLPrimitiveTypes.library.uml#String"` | Type primitif (`String`, `Integer`, `Real`, `Boolean`) |
| `type="<id>"` | Type = autre élément du modèle, résolu par son `xmi:id` |
| Type **nommé `Date`** : `type href="…#Date"`, ou `type="<id>"` résolu vers un `uml:PrimitiveType` ou un `uml:DataType` de nom `Date` (casse ignorée) | Date (`02-pim-vers-code.md`, section 2.1) ; tout autre type défini dans le modèle est signalé |
| `ownedAttribute` (`type`, `lowerValue`, `upperValue`) | Attribut, ou extrémité navigable d'une association (avec `association`) |
| `packagedElement xmi:type="uml:Association"` + `memberEnd` / `ownedEnd` | Association |
| `aggregation="composite"` / `"shared"` sur l'extrémité | Composition / agrégation |
| `generalization`, `uml:Dependency`, `uml:Interface`, `ownedOperation` | Hors du profil : signalés (V8, V9) |
| `ownedComment` (`body`) | Note de l'analyste : reprise dans les commentaires du code généré |

- **Multiplicité** : `lowerValue` sans `value` = 0 ; `upperValue` absent = 1 ;
  `value="*"` = illimité. Sans `lowerValue` ni `upperValue` : `1`.
- **Navigabilité** : une extrémité en `ownedAttribute` d'une classe est navigable depuis
  cette classe ; une extrémité en `ownedEnd` de l'association ne l'est pas.
- **Rangement** : un élément appartient au package qui le contient (`packagedElement`
  imbriqué) ; une classe d'une feature est un `packagedElement` du package de la
  feature, lui-même `packagedElement` du package du domaine.
- Les références passent par `xmi:id` : Claude les résout pour retrouver les noms.
- Les annotations `eAnnotations source="Objing"` (`MultiMin`, `MultiMax`,
  `AccessMode`…) dépendent des options d'export : Claude ne s'appuie jamais sur elles.

### 6.2 Points propres au PIM

- **Le modèle unique.** Le PIM front est une partie du modèle Modelio exporté dans
  `sources.xmi` de `generation.conf` (`XMI/`) : l'unique `.xmi` du dossier qui n'est pas un
  `*.profile.xmi` (nom libre, ex. `ReverseFront.xmi`). Le même fichier porte le PIM de la DAL
  (`11-profil-dal.md`) et le PSM du front (package `Frontend`, `14-reverse-xmi.md`). Aucun
  `.xmi`, ou plusieurs : signalé, rien n'est lu. Les fichiers de correspondance restent à
  part (`XMI/correspondances/`).
- Le modèle déclare le profil par `xmlns:PIMFront="…"` et `xsi:schemaLocation` vers
  `PIMFront.profile.xmi`, puis par un `profileApplication` dans le `uml:Model`, à côté de
  ceux des autres profils (`Pim`, `PSMFeatureFront`) ; chaque profil est livré dans le même
  dossier que le modèle. Les stéréotypes des autres profils ne sont pas lus par cette règle.
- Seule la partie **hors du package `Frontend`** est lue comme PIM front ; le `<<Domain>>`
  n'y est pas forcément de premier niveau (`PIM › PIMFront › Catalog` dans l'export).
- Les stéréotypes appliqués sont déclarés **en fin de fichier**, hors du `uml:Model` :

  ```xml
  <PIMFront:pimfrontDomain   base_Package="<id du package du domaine>"/>
  <PIMFront:pimfrontFeature  base_Package="<id du package de la feature>"/>
  <PIMFront:pimfrontList     base_Class="<id de la classe>"/>
  <PIMFront:pimfrontSearch   base_Class="<id de la classe>"/>
  <PIMFront:pimfrontIdentity base_Property="<id de l'attribut>"/>
  ```

  Pour savoir si un élément est stéréotypé, Claude cherche son `xmi:id` dans ces
  déclarations ; rien dans l'élément lui-même ne l'indique. L'attribut `base_X` doit
  correspondre à la métaclasse du stéréotype.
- Agrégation et composition : attribut `aggregation` (`shared` / `composite`) sur
  l'extrémité en `ownedAttribute` de la classe `<<Form>>` (ou `<<Search>>`).
- **Nom de rôle** : il est écrit tel quel dans le PIM (`Category`) ; dans le code, sa première
  lettre est toujours en minuscule (`category`, `categoryId`). Un rôle qui commence par une
  majuscule est signalé (V17).
- Le PIM ne référence pas `default.profile.xmi` : il n'utilise pas les stéréotypes
  standard de Modelio.
- Un stéréotype inconnu (absent de la section 2), ou l'ancien préfixe `PMIFront:`, est
  signalé.

## 7. Validation d'un PIM

Avant toute transformation, Claude vérifie chaque règle et **signale chaque écart** ;
il ne génère rien tant qu'un écart n'est pas corrigé ou explicitement accepté.

| # | Règle |
|---|---|
| V1 | Le modèle a **exactement un** package `<<Domain>>`, hors du package `Frontend` et hors du PIM de la DAL ; il n'est rangé ni dans un autre domaine, ni dans une feature. |
| V2 | Un package `<<Feature>>` est rangé directement dans un `<<Domain>>` ; pas de feature dans une feature. |
| V3 | Une classe d'écran est rangée directement dans une `<<Feature>>`. |
| V4 | Une classe porte **au plus un** stéréotype d'écran (`List`, `Detail`, `Form` ou `Search`). |
| V5 | Une feature a **au plus une** classe de chaque stéréotype d'écran, et au moins une classe d'écran. |
| V6 | Deux classes d'écran d'un même domaine n'ont pas le même nom. |
| V7 | Une classe d'écran (recherche comprise : identité du filtre enregistré) a **exactement un** attribut `<<Identity>>`, de type primitif ; une classe a **au plus un** attribut `<<Identity>>`, porté par un attribut (pas par l'extrémité d'une association). |
| V8 | Une classe `<<List>>` ou `<<Detail>>` n'a **aucune** association. |
| V9 | Une classe `<<Form>>` n'a que des relations vers des classes **non stéréotypées** du même domaine, de l'une des trois formes de `07-vue-form.md`, section 1 ; une classe `<<Search>>` n'a que des **agrégations** vers des classes non stéréotypées du même domaine (`08-vue-search.md`, section 1) ; une classe de niveau 2 n'a aucune relation vers une autre classe que son `<<Form>>` ou son `<<Search>>` (pas de niveau 3). |
| V10 | Une classe non stéréotypée est rangée dans une feature ou dans un domaine (section 5 ; `07-vue-form.md`, section 1), est reliée à au moins un `<<Form>>` ou un `<<Search>>` du même domaine, et a un attribut `<<Identity>>` si elle est agrégée. |
| V11 | Tous les stéréotypes appartiennent au profil `PIMFront` ; `pimfrontNavigationIntraFeature`, déclaré par le profil mais lu par aucune règle, est signalé et ignoré (section 2). |
| V12 | *(avertissement)* Une classe `<<List>>` ou `<<Detail>>` n'a pas d'attribut nommé `<x>Id` autre que son identité : il serait affiché. |
| V13 | *(avertissement)* Un attribut `Boolean [0..1]` est lu comme `Boolean [1]`. |
| V14 | *(avertissement)* Une feature dont le formulaire, la liste, la fiche ou la recherche ne suit pas l'usage de nom `<Entité>List`, `<Entité>Detail`, `<Entité>Form`, `<Entité>Search`. |
| V15 | Une feature qui a un `<<Search>>` a un `<<List>>` (la recherche filtre la liste de sa feature). |
| V16 | *(avertissement)* Un critère d'un `<<Search>>` (attribut, ou `<rôle>Id` d'une agrégation) qui n'est pas un attribut de la classe `<<List>>` de sa feature : le serveur doit savoir filtrer sur ce nom. |
| V17 | *(avertissement)* Un nom de rôle d'association qui commence par une majuscule (`Category`) : il est lu avec une minuscule (`category`). |

## 8. Ré-export depuis Modelio

Le PIM et le profil livrés avant la hiérarchie Domain › Feature ont été retirés de
`XMI/` (2026-11-27). Depuis le 2026-12-02, un export unique du modèle (PIM front, PIM de
la DAL, `Frontend`) est rangé dans `XMI/` avec ses profils. Il doit :

| Élément | À faire dans Modelio |
|---|---|
| Profil | Nommé `PIMFront` (fichier `PIMFront.profile.xmi`, préfixe `PIMFront:`), avec les sept stéréotypes de la section 2, dont le nouveau `pimfront Domain` ; `pimfront Form` sans espace finale ; `pimfront Detail` (et non `pimfront File`) |
| Domaine | **Un seul** package `<<Domain>>` par export (`Catalog`), hors du package `Frontend` ; un autre domaine s'exporte à part |
| Features | Dans chaque domaine, un package `<<Feature>>` par entité (`Product`, `Category`…), qui contient ses écrans |
| Écrans | Au plus une liste, une fiche, un formulaire et une recherche par feature ; `categoryId` retiré des listes et des fiches (V12) |
| Recherche | Profil avec `pimfront Search` (sur `Class`) ; une classe `<<Search>>` avec une `<<Identity>>` (le filtre enregistré), ses critères en attributs, ses critères de référence en agrégations |

Un PIM sans `<<Domain>>` (ancienne forme, où `<<Feature>>` était le domaine), ou qui
déclare le préfixe `PMIFront:`, n'est **pas** lu : Claude le signale, rappelle ce tableau
et s'arrête.

## 9. Questions encore ouvertes

Les questions propres au formulaire (combobox facultative, libellé de la combobox, action
Ajout de la liste éditable, identité d'une classe composée) sont dans `07-vue-form.md`,
section 8.

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | ~~Le nom exporté du nouveau stéréotype de domaine est-il bien `pimfrontDomain` ?~~ | Confirmé par l'export du 2026-11-27, comme `pimfrontSearch` |
| 2 | À quoi sert `pimfront Navigation IntraFeature` (sur `Dependency`, `Extend`, `Include`, valeur `TagType`), déclaré par le profil ? | Lu par aucune règle : la navigation d'une feature reste une convention ; signalé s'il est appliqué (V11) |
