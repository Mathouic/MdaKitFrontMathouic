# Profil du PIM de la DAL (Pim.profile.xmi)

> Statut : 2026-12-01, premier export du PIM de la DAL ; depuis le 2026-12-02, le PIM de la
> DAL est une partie du modèle unique de `XMI/` (le package `PimModelType`). Cette
> règle dit comment lire et valider le PIM de la DAL. Ce qu'il fait naître (entités,
> repositories, implémentation Hibernate, mapping XML) est dans `12-architecture-dal.md` ;
> la forme des fichiers dans les gabarits `.claude/rules/template/dal/`. Les points encore
> ouverts sont repris en section 6.

## 1. Rôle du profil

Le profil `Pim` est le vocabulaire du **PIM de la DAL** : il décrit la **persistance** d'un
domaine (ses classes, leurs attributs, leurs associations), sans rien dire d'Hibernate, des
repositories ni des tables. Le skill `refresh-dal` en tire la Data Access Layer du domaine
(`12-architecture-dal.md`).

Le PIM de la DAL et le PIM front (`01-profil.md`) ne sont **pas reliés** : l'un décrit la
persistance, l'autre les écrans. Leurs noms peuvent différer (`Produit` ↔ `Product`) ; le
pont entre les deux est le mapper du service (`09-architecture-api-bff.md`, section 9 ;
`10-mapper.md`).

| Profil | PIM | Qui le lit | Règle |
|---|---|---|---|
| `PIMFront` | Le package `<<Domain>>` du modèle de `XMI/` | `refresh-front`, `refresh-backend-mock`, `refresh-bll` | `01-profil.md` |
| `Pim` (ce fichier) | Le package `PimModelType` du même modèle | `refresh-dal`, `refresh-bll` | `11-profil-dal.md` |

Les deux PIM et le PSM du front (package `Frontend`, `14-reverse-xmi.md`) sont dans **un
seul modèle** Modelio, exporté en un fichier.

Le profil `Pim` est celui du module Modelio MdaKitMathouic (`module.xml`), qui produit
aujourd'hui la DAL avec JavaDesigner : le simulateur lit le **même** PIM.

## 2. Le fichier du profil

- Export **Modelio**, XMI 2.1, métamodèle Eclipse UML2 3.0.0, exporteur « Objing ».
- Racine : `uml:Profile name="Pim"` ; fichier `Pim.profile.xmi`, à côté du modèle, désigné
  par le `xsi:schemaLocation` du modèle.
- Paquet Ecore : `nsPrefix="Pim"` ; c'est ce préfixe qui apparaît dans le PIM (`<Pim:…>`).
  Le `nsURI` est attribué par Modelio : Claude ne s'appuie pas sur sa valeur.
- Les sept stéréotypes étendent tous la métaclasse **`Element`** : ils sont appliqués par
  `base_Element`, quelle que soit la nature de l'élément (rien, dans la déclaration, ne
  distingue un package d'une classe). C'est la nature de l'élément désigné qui doit
  correspondre au stéréotype (section 3).
- Annotations `Objing` (`Module`, `ID`), icônes (`icon`) : propres à Modelio, ignorées.

## 3. Les stéréotypes

| Stéréotype (nom exporté) | Porté par (`base_Element`) | Lecture | Valeur étiquetée |
|---|---|---|---|
| `PimModelType` | Un `uml:Package` du modèle unique (dans un export séparé, plus ancien : le `uml:Model`) | Le PIM de la DAL ; son nom (`PimCatalog`) n'apparaît pas dans le code | `version` (chaîne, facultative), lue par aucune règle |
| `PimPackageType` | Un `uml:Package` | Un package de persistance : un paquet Java (section 4.3) | — |
| `PimClassType` | Une `uml:Class` | Une **classe persistante** : une entité, son repository, son mapping | — |
| `PimAttributeType` | Un `ownedAttribute` de type primitif | Un **attribut persistant** : une propriété de l'entité, une colonne | — |
| `PimAssociationType` | Un `ownedAttribute` qui porte `association` | Une **extrémité navigable** d'association : une propriété de l'entité vers une autre entité | — |
| `PimMethodType` | Une `ownedOperation` | Une opération d'une classe persistante | — |
| `PimParameterType` | Un `ownedParameter` | Un paramètre d'une opération | — |

- Une classe, un attribut ou une extrémité navigable **sans** son stéréotype `Pim` est un
  **écart bloquant** (D10) : le module, dont les accesseurs filtrent par stéréotype,
  l'ignorerait **sans rien dire**, et la DAL perdrait une donnée ou une association (cas du
  2026-12-01 : `Categorie.produits`, extrémité non stéréotypée, absente de la DAL). Le
  simulateur refuse de générer tant qu'il n'est pas stéréotypé dans Modelio (décision du
  2026-12-01).
- Une extrémité **non navigable** est un `ownedEnd` de l'association : elle n'est pas
  stéréotypée, et c'est normal ; ses multiplicités restent lues (section 4.2).
- `PimMethodType` et `PimParameterType` : le module les recopie sur l'entité ; le simulateur
  ne les produit **pas encore** (section 6, question 2) : signalés (D12), ignorés.

## 4. Lecture du PIM au format XMI

### 4.1 Le fichier du PIM

- Le modèle est **le seul** fichier `.xmi` du dossier `sources.xmi` de `generation.conf`
  (`XMI/`) qui ne finit pas par `.profile.xmi` ; son nom est libre (`ReverseFront.xmi`).
  Plusieurs candidats, ou aucun : signalé, rien n'est généré.
- Le PIM de la DAL est **l'unique** élément stéréotypé `PimModelType` du modèle (le package
  `PimCatalog` dans l'export) ; aucun, ou plusieurs : D1. Seul son contenu est lu ici ; le
  reste du modèle (PIM front, `Frontend`) appartient à d'autres règles.
- Son profil est le fichier désigné par `xsi:schemaLocation` (`Pim.profile.xmi#…`) ; il doit
  être présent dans le même dossier.
- Les stéréotypes appliqués sont déclarés **en fin de fichier**, hors du `uml:Model` :
  `<Pim:PimClassType base_Element="<id>"/>`. Pour savoir si un élément est stéréotypé,
  Claude cherche son `xmi:id` dans ces déclarations.
- Les références passent par `xmi:id` (`type`, `association`, `memberEnd`) : Claude les
  résout.
- Les annotations `eAnnotations source="Objing"` dépendent des options d'export : jamais
  lues.

### 4.2 Éléments

| Élément XMI | Lecture |
|---|---|
| L'élément `PimModelType` (un `uml:Package`) | Le PIM de la DAL ; il contient **un** package racine (section 4.3) |
| `packagedElement xmi:type="uml:Package"` (`PimPackageType`) | Un package ; imbriqué dans son package parent |
| `packagedElement xmi:type="uml:Class"` (`PimClassType`) | Une classe persistante, rangée dans le package qui la contient |
| `ownedAttribute` **sans** `association`, avec un type primitif (`PimAttributeType`) | Un attribut |
| `ownedAttribute` **avec** `association` (`PimAssociationType`) | L'extrémité **navigable** depuis la classe qui la possède, vers la classe de son `type` ; `aggregation="composite"` : composition ; `"shared"` : agrégation (traitée comme une association simple) |
| `packagedElement xmi:type="uml:Association"`, `memberEnd`, `ownedEnd` | L'association ; son `ownedEnd` est l'extrémité **non navigable** (le côté de la classe source) |
| `ownedComment` (`body`) | Note de l'analyste, reprise en commentaire Javadoc de l'entité ou de la propriété |

- **Une association peut être rangée dans un autre package** que ses classes (ex. les
  compositions de `Produit`, rangées dans `variante`) : seules comptent les classes de ses
  extrémités.
- **Multiplicité** : `lowerValue` sans `value` = 0 ; `lowerValue` absent = 1 ;
  `upperValue` absent = 1 ; `value="*"` = illimité. Une extrémité est **monovaluée** si sa
  borne max vaut 1, **multivaluée** sinon.
- **L'extrémité opposée** d'une extrémité navigable est l'autre `memberEnd` de son
  association : un `ownedEnd` (non navigable) ou un `ownedAttribute` d'une autre classe (les
  deux côtés navigables : association **bidirectionnelle**).
- Ordre : celui du XMI. Dans une classe, les attributs d'abord, puis les extrémités
  navigables (`12-architecture-dal.md`, section 2) ; les classes dans l'ordre de leurs
  packages.

### 4.3 Packages et domaine

- Le domaine vient du **PIM front** : l'unique package `<<Domain>>` (`01-profil.md`,
  section 3) ; `<domaine>` est son nom en minuscules, mots séparés par `-`
  (`02-pim-vers-code.md`, section 2). Le PIM de la DAL ne nomme pas de domaine.
- Le PIM de la DAL (l'élément `PimModelType`) contient **un seul** package, le **package
  racine**, dont le nom est `<domaine>` sans tiret (`catalog`). Ses sous-packages (`gnl`, `variante`, `prix`)
  regroupent les classes. Le nom du modèle (`PimCatalog`) n'apparaît pas dans le code.
- Le **chemin** d'une classe est la suite des noms des packages qui la contiennent, du
  package racine au sien, séparés par `.` (`catalog.gnl`) ; il devient le paquet Java, sous
  les racines de `code.paquetsDal` (`12-architecture-dal.md`, section 4).

### 4.4 Types

| Type dans le XMI (`href`) | Lecture | Java | Mapping `orm.xml` | Module (`hbm.xml`) |
|---|---|---|---|---|
| `UMLPrimitiveTypes…#String` | Texte | `String` | — (déduit du Java) | `string` |
| `UMLPrimitiveTypes…#Integer` | Entier | `int` | — | `integer` |
| `UMLPrimitiveTypes…#Boolean` | Booléen | `boolean` | — | `boolean` |
| `EcorePrimitiveTypes…#EDate` | Date | `LocalDate` (`java.time.LocalDate`) ; module : `java.util.Date` | — (colonne `DATE`) | `date` |
| `EcorePrimitiveTypes…#EFloat` | Réel | `float` | — | `float` |
| `type="<id>"` résolu vers une `PimClassType` | Une autre classe : seulement sur une extrémité d'association | `<Classe>Entity` | — | — |

- Le type est reconnu par la fin de son `href` (`#String`, `#EDate`…), quelle que soit la
  bibliothèque. Tout autre type est un écart (D4) : le simulateur n'invente pas de
  correspondance. Un type nouveau s'ajoute ici avec toutes ses colonnes. Dans le module, le
  `DataType` Modelio du type donne le type `hbm.xml` (`char` → `character`, seul cas
  renommé).
- Un attribut multivalué (borne max > 1) devient une collection d'éléments
  (`element-collection`, `12-architecture-dal.md`, section 6.2).

### 4.5 Noms

Les noms du PIM sont repris **tels quels** dans le code : classes, attributs, rôles,
packages. Les accents restent (`décline`, `getDécline()`, `name="décline"`) : Java et
Hibernate les acceptent, comme le fait le module. Un nom qui n'est pas un identifiant Java
(espace, tiret, chiffre en tête, mot réservé) est un écart (D5).

## 5. Validation d'un PIM de la DAL

Avant toute génération, Claude vérifie chaque règle et **signale chaque écart** (règle,
élément, `xmi:id`, correction attendue dans Modelio) ; il ne génère rien tant qu'un écart
bloquant n'est pas corrigé ou explicitement accepté. Les avertissements n'arrêtent pas la
génération ; ils sont repris dans le compte rendu. Bloquantes : D1 à D10 ; avertissements :
D11 à D14.

| # | Règle |
|---|---|
| D1 | Le dossier `sources.xmi` contient **un** modèle (section 4.1), qui a **un** élément `PimModelType`, et le profil `Pim` (préfixe `Pim:`) qu'il désigne. |
| D2 | Le PIM de la DAL contient **exactement un** package, nommé `<domaine>` sans tiret, le domaine du PIM front (section 4.3). |
| D3 | Toute classe `PimClassType` est rangée dans un package (le package racine ou un sous-package) ; deux classes n'ont pas le même nom dans tout le modèle (le nom de la table et des classes Java en dépend). |
| D4 | Tout attribut a un type de la section 4.4. |
| D5 | Tout nom de package, de classe, d'attribut et d'extrémité navigable est un identifiant Java (section 4.5). |
| D6 | Toute extrémité **navigable** a un nom (rôle) ; deux propriétés d'une même classe n'ont pas le même nom. |
| D7 | Aucune classe ne déclare un attribut `id` : l'identifiant est ajouté par convention (`12-architecture-dal.md`, section 2). Un attribut `id` de type `String` est toléré (lu comme l'identifiant) ; d'un autre type, c'est un écart. |
| D8 | Une extrémité navigable a pour type une classe `PimClassType` du même modèle ; une association a exactement deux extrémités. |
| D9 | **Aucune collision de colonnes** : dans une même table, deux colonnes ne portent pas le même nom (colonnes d'attributs, `<rôle>_id` des `many-to-one` et des `one-to-one`, clés `<Table>_id` des collections, `12-architecture-dal.md`, section 6.3) ; une table de jointure n'a pas deux colonnes de même nom (n-n d'une classe vers elle-même) ; deux associations n-n entre les mêmes classes ne donnent pas la même table de jointure. |
| D10 | Toute classe porte `PimClassType`, tout attribut `PimAttributeType`, toute extrémité navigable (`ownedAttribute` avec `association`) `PimAssociationType`, et chaque package `PimPackageType` (section 3) : un élément non stéréotypé serait ignoré sans rien dire. |
| D11 | *(avertissement)* Une classe **composée** par plusieurs classes (ex. `ValeurAttribut`, composée par `Produit` et par `Variante`) : sa table reçoit une clé par composant, toutes facultatives ; rien n'empêche une occurrence d'appartenir aux deux. |
| D12 | *(avertissement)* Une opération (`PimMethodType`) ou un paramètre (`PimParameterType`) : non produits par le simulateur (section 6, question 2). |
| D13 | *(avertissement)* Un attribut multivalué (borne max > 1) : collection d'éléments dans une table à part (`<Table>_<attribut>`). |
| D14 | *(avertissement)* Un nom accentué (section 4.5) : gardé tel quel. |

## 6. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | Une classe composée par plusieurs classes (D11) est-elle voulue ? Faut-il une contrainte (une seule clé renseignée) ? | Voulue ; aucune contrainte générée ; à relancer à chaque génération tant qu'elle n'est pas tranchée |
| 2 | Les opérations du PIM de la DAL (`PimMethodType`) : le module les recopie sur l'entité, et JavaDesigner en fait des méthodes vides. Le simulateur doit-il les produire ? | Non, tant qu'aucun PIM n'en a ; signalées (D12) |
| 3 | La valeur étiquetée `version` de `PimModelType` a-t-elle un rôle (version du `pom.xml`) ? | Lue par aucune règle |
| 4 | ~~Le lien entre le PIM de la DAL et le PIM front (noms, associations)~~ | Tranché le 2026-12-01 : aucun lien dans les PIM ; un fichier de correspondance par ressource, écrit par l'analyste, d'où naît le mapper (`10-mapper.md`) |
