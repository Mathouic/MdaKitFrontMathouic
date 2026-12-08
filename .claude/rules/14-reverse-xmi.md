# Reverse du code dans le modèle XMI (`reverse-XMI`)

> Statut : 2026-12-02. Cette règle dit comment le skill `reverse-XMI` relit le code produit
> et l'écrit, **en place**, dans le modèle Modelio exporté en XMI, pour le documenter. Elle
> couvre aujourd'hui le **front** (package `Frontend`, profil `PSMFeatureFront`) ; le reverse
> de la DAL et de la BLL viendra plus tard, dans des packages à côté. Les points encore
> ouverts sont marqués « *(à confirmer)* » et repris en section 9.

## 1. Le cycle

```text
Modelio ──export──▶ XMI/<modèle>.xmi : PIM front (<<Domain>>), PIM de la DAL (PimModelType), Frontend
   ▲                     │
   │                     ├─ refresh-dal, refresh-bll, refresh-backend-mock, refresh-front : le code suit les PIM
   │                     ▼
   └──réimport──── reverse-XMI : vérifie que le code est à jour, puis réécrit le Frontend du modèle
```

- **Un seul modèle**, un seul fichier : l'unique `.xmi` de `sources.xmi` (`XMI/`) qui n'est
  pas un `*.profile.xmi`, avec ses profils dans le même dossier (`01-profil.md`, section
  6.2 ; `11-profil-dal.md`, section 4.1).
- **Le reverse ne régénère rien** : il ne modifie jamais le code. Il ne touche, dans le
  modèle, **que** le package `Frontend` et les stéréotypes appliqués à ses éléments
  (section 6) ; tout le reste du fichier (les PIM, leurs stéréotypes, les annotations de
  Modelio) est recopié **à l'identique**, octet pour octet.
- **Obligatoirement précédé des refresh** : le code doit être à jour par rapport aux PIM du
  modèle (section 3), sinon le reverse refuse.

## 2. Le profil `PSMFeatureFront`

Export Modelio, fichier `PSMFeatureFront.profile.xmi`, préfixe `PSMFeatureFront:`. Seul le
**nom exporté** fait foi (le libellé `psmfeature Form ` a une espace finale, comme
`pimfront Form `). Le `nsURI` est recopié du profil, jamais inventé.

| Libellé | Nom exporté | Métaclasse (`base_…`) | Valeur étiquetée | Porté par |
|---|---|---|---|---|
| `psmfeature List` | `psmfeatureList` | `Component` | — | La vue d'un écran `<<List>>` |
| `psmfeature Detail` | `psmfeatureDetail` | `Component` | — | La vue d'un écran `<<Detail>>` |
| `psmfeature Form ` | `psmfeatureForm` | `Component` | — | La vue d'un écran `<<Form>>` |
| `psmfeature Search` | `psmfeatureSearch` | `Component` | — | La vue d'un écran `<<Search>>` |
| `psmfeature Contract` | `psmfeatureContract` | `Interface` | — | `<Vue>Contract` |
| `psmfeature Proxy` | `psmfeatureProxy` | `Interface` | — | `<Vue>Proxy` |
| `psmfeature Local storage` | `psmfeatureLocalstorage` | `Interface` | — | `<Vue>Local` |
| `psmfeature In` | `psmfeatureIn` | `Operation` | — | Opération `<<In>>` du contrat |
| `psmfeature Out` | `psmfeatureOut` | `Operation` | `channel` : **jamais renseignée** | Opération `<<Out>>` du contrat |
| `psmfeature InOut` | `psmfeatureInOut` | `Operation` | — | Opération `<<InOut>>` du contrat |

Les métaclasses `Reception`, `RedefinableTemplateSignature`, `TemplateSignature` que le
profil déclare aussi pour `In`, `Out`, `InOut` ne sont pas employées. L'ancien
`LocalProfile` n'est plus employé : un de ses stéréotypes appliqué à un élément du
`Frontend` est remplacé par celui de `PSMFeatureFront` ; son `profileApplication`, hors du
`Frontend`, est laissé tel quel.

## 3. Vérification préalable : le code est à jour

Avant de lire le code, le skill vérifie, pour chaque partie reversée, que la génération ne
changerait rien :

| Partie | Vérification | En cas d'écart |
|---|---|---|
| Front | Le **plan** de `refresh-front` (section 4 de son skill), calculé sans rien écrire : aucun fichier **généré** créé, réécrit ou supprimé, aucun écart de validation du PIM ouvert | Refuser, nommer `refresh-front` et les fichiers en cause |
| DAL, BLL | *(plus tard, avec leur reverse)* | — |

Les fichiers **écrits à la main** ne sont pas comparés à leur gabarit : ce qu'ils contiennent
est justement ce que le reverse documente.

## 4. Ce que le front fait naître dans le `Frontend`

`<front>` = `generation.front` ; `<domaine>` vient du PIM front. Seul le projet
`streams/<domaine>` est reversé ; le `Frontend` des autres domaines est laissé tel quel.

### 4.1 Packages : l'arborescence du dépôt

Le package `Frontend` est au premier niveau du modèle (créé s'il manque). Dessous, un package
par dossier, **depuis la racine du dépôt** du front, jusqu'au dossier de chaque
fonctionnalité :

```text
Frontend › streams › <domaine> › src › features › <Écran>
```

Un dossier ne donne un package que s'il mène à une fonctionnalité ; ni `platform/`, ni
`demo/`, ni les sous-dossiers d'une fonctionnalité (`model/`, `api/`…) ne sont repris.

### 4.2 La vue

Pour chaque fonctionnalité `features/<Écran>` (une classe d'écran du PIM front) :

| Élément | XMI | Stéréotype |
|---|---|---|
| La vue | `packagedElement xmi:type="uml:Component" name="<Écran>"`, dans le package `<Écran>` | `psmfeature<Stéréotype>`, d'après la classe d'écran (`List`, `Detail`, `Form`, `Search`) |
| Son modèle | `ownedAttribute name="model"` du composant, `type` = la **classe d'écran du PIM** (son `xmi:id` dans le modèle), `association` vers une `uml:Association` rangée dans le même package que le composant, dont l'autre extrémité est un `ownedEnd` typé par le composant ; multiplicités `1` / `1` (aucune borne écrite) | — |
| Ses interfaces | Trois `interfaceRealization` (`client` = le composant ; `supplier` et `contract` = l'interface), dans l'ordre Contract, Proxy, Local ; listées dans `clientDependency` du composant | — |
| `<Écran>Contract` | `packagedElement xmi:type="uml:Interface" isAbstract="true"`, **dans le composant** | `psmfeatureContract` |
| `<Écran>Proxy` | Idem | `psmfeatureProxy` |
| `<Écran>Local` | Idem ; **toujours** présente, vide si la fonctionnalité n'a pas de stockage local | `psmfeatureLocalstorage` |

Pas de niveau 2 : les classes reliées à un `<<Form>>` ou un `<<Search>>` ne sont pas
associées à la vue ; l'association à la classe d'écran suffit.

### 4.3 Les opérations

Tout est repris **du code**, dans l'ordre de sa déclaration :

| Interface | Source | Opérations |
|---|---|---|
| `<Écran>Contract` | `controller/<Écran>BaseController.ts`, puis `controller/<Écran>Controller.ts` (écrit à la main) | Chaque méthode publique précédée de `/**@stereotype In\|Out\|InOut */`, stéréotypée `psmfeatureIn`, `psmfeatureOut` ou `psmfeatureInOut` ; une méthode du contrôleur écrit à la main qui **redéfinit** une méthode de la base n'est pas reprise deux fois. Les opérations sans stéréotype (`load`, `change…`, `toggle…`) ne sont pas reprises |
| `<Écran>Proxy` | `api/*Api.ts` (fichiers par nom) | Chaque fonction exportée |
| `<Écran>Local` | `api/*Storage.ts` (fichiers par nom) | Chaque fonction exportée |

### 4.4 Paramètres et types

| Code | XMI |
|---|---|
| Paramètre | `ownedParameter name="<nom du code>" isUnique="false"`, sans `direction` ; le paramètre `chain` (et `_chain`) n'est **pas** repris |
| Retour | `ownedParameter isUnique="false" direction="return"`, sans nom ; `void`, `Promise<void>` : aucun retour |
| `Promise<T>` | `T` |
| `string` | `UMLPrimitiveTypes…#String` |
| `number` | `UMLPrimitiveTypes…#Real` s'il porte la valeur d'un attribut `Real` du PIM de même nom ; sinon `UMLPrimitiveTypes…#Integer` |
| `boolean` | `UMLPrimitiveTypes…#Boolean` |
| Une chaîne `AAAA-MM-JJ` d'un attribut `Date` du PIM de même nom | `type` vers le type `Date` du modèle, comme le PIM |
| Un type du modèle de la fonctionnalité | `type` = la classe du PIM qu'il décrit (ci-dessous) |
| `T \| null` | Multiplicité `0..1` |
| `readonly T[]`, `T[]` | Multiplicité `0..*` |
| Sinon | Multiplicité `1..1` |

Multiplicités, comme Modelio les écrit : `upperValue xmi:type="uml:LiteralUnlimitedNatural"`
(`value="1"` ou `value="*"`), `lowerValue xmi:type="uml:LiteralInteger"` (`value="1"`, ou
sans `value` pour 0), puis `defaultValue xmi:type="uml:LiteralString" value=""`.

**Types du modèle → classes du PIM** :

| Type du code | Classe du PIM |
|---|---|
| `<Entité>Item` (liste) | La classe `<<List>>` de la feature |
| `<Entité>` (fiche, formulaire) | La classe d'écran de la fonctionnalité (`<<Detail>>` ou `<<Form>>`) |
| `<Entité>PageDto` (liste) | La classe `<<List>>` de la feature, multiplicité `0..*` *(à confirmer : la page porte aussi ses totaux)* |
| `<Référence>Option` | La classe agrégée par le formulaire ou la recherche |
| `<Partie>`, `<Partie>Input` | La classe composée par le formulaire |
| `<Entité>SavedFilter` | La classe `<<Search>>` de la feature *(à confirmer)* |
| `<Entité>Criterion`, `<Entité>Operator`, autre | Aucune : paramètre ou retour **sans type** *(à confirmer)* |

Un type qu'aucune ligne ne couvre est laissé sans type et signalé dans le compte rendu ; le
reverse n'invente jamais de classe.

## 5. Mise à jour en place

Modelio tire de nouveaux `xmi:id` à chaque export : un élément du `Frontend` est donc
reconnu par son **chemin** (noms des packages, du composant, de l'interface, de l'opération,
du paramètre ; un retour par `return`), jamais par son identifiant.

| Cas | Traitement |
|---|---|
| Élément du code **déjà** dans le `Frontend` | Gardé : son `xmi:id`, ses notes (`ownedComment`) et ses annotations `Objing` sont conservés ; ses attributs, son type, ses multiplicités et son stéréotype sont alignés sur le code |
| Élément du code **absent** du `Frontend` | Créé, avec un `xmi:id` déterministe : `_rev_` puis son chemin, segments séparés par `_`, chaque caractère hors `[A-Za-z0-9]` remplacé par `-` (ex. `_rev_Frontend_streams_catalog_src_features_ProductDetail_ProductDetail_ProductDetailContract_setProductId_productId`) ; ses sous-éléments (`lowerValue`, `upperValue`, `defaultValue`, extrémité d'association, réalisation) : le même suivi de `_lower`, `_upper`, `_default`, `_end`, `_real<Interface>` |
| Élément du `Frontend` **absent** du code | Supprimé, **après annonce** dans le plan (ses notes seraient perdues) |
| Nom à corriger (ex. `ProductDetialContract`) | Un élément mal nommé n'est pas reconnu : l'élément au bon nom est créé, l'ancien supprimé après annonce ; ses notes sont signalées pour être reportées |

Ordre dans le `Frontend` : packages par nom (ordre des caractères) ; dans le package d'une
fonctionnalité, le composant puis son association ; dans le composant, l'attribut `model`,
les trois réalisations, les trois interfaces (Contract, Proxy, Local) ; dans une interface,
l'ordre du code. Un élément gardé reprend la place que cet ordre lui donne.

## 6. Écrire le fichier

Le texte du fichier est modifié **à trois endroits seulement** ; tout le reste est recopié :

1. **Le package `Frontend`** : le texte de son `packagedElement`, de la balise ouvrante à la
   fermante, est remplacé par le `Frontend` mis à jour (section 5). S'il manque, il est
   inséré dans le `uml:Model`, avant le premier `profileApplication`.
2. **Les stéréotypes appliqués** : en fin de fichier, les déclarations dont la `base_…`
   désigne un élément du `Frontend` sont retirées, puis celles du `Frontend` mis à jour sont
   écrites **à la fin**, avant `</xmi:XMI>`, dans l'ordre des éléments ; leur `xmi:id` est
   celui de l'élément suivi de `_st`, ou celui de la déclaration gardée si l'élément l'était
   déjà.
3. **Le profil** : si `PSMFeatureFront` n'est pas appliqué, ajouter son `xmlns`, son couple
   dans `xsi:schemaLocation` et son `profileApplication` (après les autres), recopiés du
   fichier du profil (`nsURI`, `xmi:id` du paquet Ecore et du profil).

Mise en forme : celle de l'export (UTF-8, indentation de deux espaces, fins de ligne du
fichier lu, attributs dans l'ordre de Modelio : `xmi:type`, `xmi:id`, `name`, `visibility`,
`type`, `isUnique`, `direction`, `isAbstract`, `aggregation`, `association`) ; seuls `&`,
`<`, `>` et `"` sont échappés.

## 7. Validation

| # | Règle |
|---|---|
| P1 | Chaque `type`, `association`, `memberEnd`, `client`, `supplier`, `contract`, `clientDependency`, `base_…` désigne un `xmi:id` du fichier (ou un `href` d'une bibliothèque UML). |
| P2 | Chaque stéréotype appliqué au `Frontend` est un nom exporté de `PSMFeatureFront`, sur un élément de sa métaclasse. |
| P3 | Aucun `xmi:id` en double. |
| P4 | Aucun stéréotype `PIMFront`, `Pim` ou `LocalProfile` sur un élément du `Frontend`. |
| P5 | Hors des trois endroits de la section 6, le fichier écrit est identique au fichier lu. |
| P6 | *(avertissement)* Un type du code sans classe du PIM (section 4.4). |

**Déterminisme** : sur le même modèle et le même code, deux reverses écrivent le même
fichier.

## 8. Generation Gap

Le modèle n'est pas un fichier produit : c'est une **entrée**, que l'analyste et le reverse
modifient tour à tour. Le reverse ne garde aucune copie ; un modèle à jour se réimporte dans
Modelio, qui en reste la référence.

## 9. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | Le type d'une page (`<Entité>PageDto`) | La classe `<<List>>`, `0..*` |
| 2 | Le type des critères et des filtres enregistrés d'une recherche | Filtre : la classe `<<Search>>` ; critère, opérateur : sans type |
| 3 | Modelio garde-t-il au réimport les éléments créés (`_rev_…`) et les notes ? | À vérifier au premier cycle |
| 4 | Où ranger le reverse de la DAL et de la BLL ? | Des packages à côté de `Frontend`, à décider avec leur profil |
