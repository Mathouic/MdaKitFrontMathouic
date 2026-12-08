# Le mapper DTO ↔ Entity et ses fichiers de correspondance

> Statut : 2026-12-01 (étape 3 ; appliquée par le skill `refresh-bll`, étape 4). Cette règle dit comment l'analyste décrit, dans un **fichier
> de correspondance**, le passage entre les DTO d'une ressource (langage du front, PIM front)
> et l'entité de la DAL qui la persiste (PIM de la DAL), et quel `<X>Mapper` en naît. Le rôle
> du mapper dans le service est dans `09-architecture-api-bff.md`, section 9 ; la DAL dans
> `12-architecture-dal.md`. La forme ligne à ligne du code est dans les gabarits
> `.claude/rules/template/bll/` ; un gabarit qui contredit cette règle est signalé, la règle
> fait foi. Le skill qui applique la règle, `refresh-bll`, est l'étape 4. Les points encore
> ouverts sont marqués « *(à confirmer)* » et repris en section 12.

**Notation.** Celle de `09-architecture-api-bff.md` : `<X>` désigne une ressource (nom tiré
du PIM front), `<C>` la classe de la DAL qui la persiste (nom tiré du PIM de la DAL). Les deux
noms peuvent différer (ex. la ressource `Product` et la classe `Produit`). Les exemples sont
ceux du domaine `Catalog` du laboratoire ; ils illustrent la règle.

## 1. Objet

Le PIM front et le PIM de la DAL ne sont **pas reliés** (`11-profil-dal.md`, section 1) :
noms différents (`name` ↔ `nom`), types différents (date `AAAA-MM-JJ` ↔ `LocalDate`),
associations absentes, ou portées par l'autre extrémité (le formulaire du produit choisit sa
catégorie ; la DAL range les produits dans la catégorie). Le pont entre les deux est écrit
**une fois**, par l'analyste, dans un fichier de correspondance par ressource : c'est une
**entrée** de la génération, comme les deux PIM.

```text
PIM front (XMI/<modèle>.xmi) ──▶ DTO de <X> (09, section 5) ─┐
                                                 ├─ XMI/correspondances/<…>.<X>Mapper.map ──▶ <X>Mapper (généré)
PIM DAL  (XMI/<modèle>.xmi) ──▶ <C>Entity (12, section 3) ─┘
```

- **Une ressource, un fichier, un mapper.** Toute ressource `<X>` du domaine
  (`09-architecture-api-bff.md`, section 3) a un fichier de correspondance ; il produit
  `<X>Mapper`, dans le module `service-dal` du serveur.
- **Le mapper est entièrement généré** (Generation Gap, section 9.3) : tout ce qu'il fait est
  dit par le fichier. Ce que le fichier ne peut pas dire s'écrit à la main **ailleurs** :
  dans `<X>Service` ou `<X>ServiceBusinessRule` (section 7).
- **Deux sens**, un bloc par DTO : DTO → Entity (`mapDto2Entity`, l'objet transient appliqué
  à l'objet persistant) et Entity → DTO (`mapEntity2Dto`, `mapEntity2Item`,
  `mapEntity2Option`, la réponse HTTP).

## 2. Le fichier de correspondance

| Point | Règle |
|---|---|
| Dossier | `sources.correspondances` de `generation.conf` (`XMI/correspondances/`) |
| Nom | Le nom qualifié du mapper, suivi de `.map` : `<paquetBackend>.<paquetDomaine>.mapper.<X>Mapper.map` (ex. `org.mathouic.labs.serv.catalog.mapper.ProductMapper.map`) |
| Encodage | UTF-8 ; fins de ligne LF ou CRLF |
| Commentaire | `#` jusqu'à la fin de la ligne, partout ; une ligne qui ne contient qu'un commentaire est ignorée |
| Bloc | Un **en-tête**, au début de la ligne (colonne 1), puis ses **membres**, une ligne chacun, qui commencent par un blanc (tabulation ou espace) ; un bloc finit à la ligne vide, au prochain en-tête ou à la fin du fichier |
| Blancs | Entre les éléments d'une ligne, les blancs (tabulations, espaces) ne comptent pas : on peut aligner les colonnes |
| Ordre | Libre entre les blocs ; dans un bloc DTO → Entity, l'ordre des membres est celui des affectations produites |

### 2.1 Paquets

| Élément | Paquet (ex.) |
|---|---|
| DTO de la ressource et de ses parties (module `service`) | `<paquetBackend>.<paquetDomaine>.dto` (`org.mathouic.labs.serv.catalog.dto`) |
| Mapper et `MapperConversions` (module `service-dal`) | `<paquetBackend>.<paquetDomaine>.mapper` (`org.mathouic.labs.serv.catalog.mapper`) |
| Entité de la DAL | `<racine entity>.<chemin>` (`org.mathouic.labs.entity.catalog.gnl`, `12-architecture-dal.md`, section 4.1) |

`<paquetBackend>` : `code.paquetBackend` de `generation.conf` ; `<paquetDomaine>` : le
domaine sans tiret.

### 2.2 Les DTO d'une ressource

Les DTO sont ceux de `09-architecture-api-bff.md`, section 5, avec l'ordre de leurs
composants (le `record` est construit par son constructeur, section 9.1). Un bloc **principal**
par DTO qui porte une occurrence :

| DTO | Existe si la ressource a | Bloc | Méthode produite |
|---|---|---|---|
| `<X>InputDto` | un `<<Form>>` | `<X>InputDto -> <C>Entity` | `mapDto2Entity` (création et modification) |
| `<X>Dto` | un `<<Detail>>` ou un `<<Form>>` | `<C>Entity -> <X>Dto` | `mapEntity2Dto` |
| `<X>ItemDto` | un `<<List>>` | `<C>Entity -> <X>ItemDto` | `mapEntity2Item` |
| `<X>OptionDto` | la ressource est une référence (agrégée par un `<<Form>>` ou un `<<Search>>`) | `<C>Entity -> <X>OptionDto` | `mapEntity2Option` |

Les blocs principaux d'un fichier portent tous sur **la même** classe `<C>` : la classe de
la DAL de la ressource. Les autres DTO (`<X>PageDto`, `<X>SearchDto`, `<X>CriterionDto`,
`<X>SavedFilterDto`, `<X>FilterInputDto`) n'ont pas de bloc : le service les construit.

Un DTO de **partie** (`<Partie>Dto`, une composition du `<<Form>>`) a un bloc **de partie**
par sens où il circule : `<Partie>Dto -> <P>Entity` si une ligne `-new ine-` le désigne,
`<P>Entity -> <Partie>Dto` si une ligne d'un bloc Entity → DTO le désigne ; `<P>` est la
classe de la DAL de l'extrémité composée.

## 3. Grammaire

```ebnf
fichier     = { ligneVide | commentaire | bloc } ;
bloc        = entete , { membre } ;
entete      = nomQualifie , "->" , nomQualifie , [ commentaire ] , finDeLigne ;
membre      = blanc , [ "-for each-" ] , source , "->" , cible , [ commentaire ] , finDeLigne ;

source      = "(dto)." , nom                                    (* bloc DTO → Entity *)
            | "(entity)." , nom , [ "." , nom ]                  (* bloc Entity → DTO *)
            | "(entity).<-" , nom , "." , nom , [ "." , nom ] ;  (* remontée, Entity → DTO *)
cible       = "(entity)." , [ "-error ine-" | "-new ine-" ] , nom   (* bloc DTO → Entity *)
            | "(dto)." , nom ;                                   (* bloc Entity → DTO *)

nomQualifie = nom , { "." , nom } ;
nom         = identifiant Java (lettres accentuées permises, 11-profil-dal.md, section 4.5) ;
commentaire = "#" , { caractère } ;
```

- **Le sens se lit dans l'en-tête** : `<…>Dto -> <…>Entity` est un bloc DTO → Entity, ses
  membres vont de `(dto)` vers `(entity)` ; `<…>Entity -> <…>Dto`, l'inverse.
- `(dto)` désigne l'objet **transient** (il ne vit que le temps de la requête), `(entity)`
  l'objet **persistant** (géré par la session de la transaction).
- `-error ine-` (*error if not exists*) : l'occurrence désignée est lue par son repository ;
  absente, c'est une erreur. `-new ine-` (*new if not exists*) : la partie existante est
  reprise, sinon une partie neuve est créée. `-for each-` : le membre est multivalué, la
  ligne s'applique à chacun de ses éléments.
- Un nom est celui du PIM, **tel quel** : champ du DTO (nom de l'attribut du PIM front,
  `<rôle>Id`, nom de rôle d'une composition), attribut ou extrémité navigable de la DAL
  (`décline`, accent compris).

## 4. DTO → Entity

Un bloc `<Dto> -> <C>Entity`. Chaque membre affecte **un** membre de l'entité ; l'ordre des
membres est celui des affectations.

| # | Forme | Côté DTO | Côté DAL | Effet |
|---|---|---|---|---|
| A1 | `(dto).<champ> -> (entity).<attribut>` | Un champ simple | Un attribut monovalué | La valeur, convertie (section 6) |
| A2 | `(dto).<rôle>Id -> (entity).-error ine-<extrémité>` | `String` : l'identité de la référence | Une extrémité monovaluée, non composée | L'occurrence lue par `I<Cible>Repository.get(id, transaction)` ; absente : garde-fou (ci-dessous) ; `null` : `null` si l'extrémité est `0..1`, garde-fou si elle est `1` |
| A3 | `-for each-(dto).<champ> -> (entity).-error ine-<extrémité>` | `List<String>` : des identités | Une extrémité multivaluée, non composée | Chaque occurrence lue de même ; la collection est vidée puis remplie ; `null` : liste vide |
| A4 | `(dto).<rôle> -> (entity).-new ine-<extrémité>` | Un `<Partie>Dto` | Une extrémité composée monovaluée | La partie existante, ou une neuve, reçoit le DTO de la partie (bloc de partie) ; `null` : `null` si l'extrémité est `0..1` (la partie retirée devient orpheline et la DAL la supprime : `one-to-one` avec `orphan-removal`, `12-architecture-dal.md`, section 6.3), garde-fou si elle est `1` |
| A5 | `-for each-(dto).<rôle> -> (entity).-new ine-<extrémité>` | `List<<Partie>Dto>` | Une extrémité composée multivaluée | Pour chaque DTO de partie : la partie de **même identité** dans la collection, si la partie en a une (`07-vue-form.md`, section 8, question 4), sinon une neuve, reçoit le DTO ; la collection est vidée puis remplie avec le résultat (**jamais** remplacée : `all-delete-orphan`, `09-architecture-api-bff.md`, section 9) ; les parties absentes deviennent orphelines et sont supprimées |

- **L'identité n'est jamais recopiée** : ni `id` du DTO vers l'entité, ni d'une partie vers
  sa partie. L'`id` de l'objet persistant est celui de la base ; une entité neuve reçoit le
  sien de la DAL (UUID).
- **Absence de ligne** : un champ du DTO sans ligne n'est **pas** recopié (avertissement
  M13) ; un membre de l'entité sans ligne garde sa valeur (en création : la valeur par
  défaut de Java).
- **Garde-fou** (A2, A3, A4). L'existence d'une référence est relevée **avant** le mapper,
  par le corps de la règle (`09-architecture-api-bff.md`, section 8 : `400`,
  `errors[<rôle>Id]`) ; un champ obligatoire par le validateur de convention. Le mapper ne
  rencontre donc ni référence absente, ni `null` interdit, sauf défaut de la règle : il lève
  alors une `IllegalStateException` qui nomme le champ, et l'API répond `500`
  (`13-exceptions.md`, section 2).
- **Bloc de partie** `<Partie>Dto -> <P>Entity` : seulement des membres A1 (une partie du
  front n'a aucune relation, `01-profil.md`, V9). Il produit une méthode privée
  `map<Partie>Dto2Entity`.

## 5. Entity → DTO

Un bloc `<C>Entity -> <Dto>`. Chaque membre alimente **un** composant du DTO ; le `record` est
construit d'un coup, composants dans l'ordre du `record` (section 2.2), quel que soit l'ordre
des membres.

| # | Forme | Côté DAL | Côté DTO | Valeur |
|---|---|---|---|---|
| B1 | `(entity).<attribut> -> (dto).<champ>` | Un attribut | Un champ simple | La valeur, convertie |
| B2 | `(entity).<extrémité>.<attribut> -> (dto).<champ>` | Une extrémité monovaluée (composée ou non), puis un attribut ou `id` de sa cible | Un champ simple | La valeur de l'occurrence liée ; `null` si l'extrémité est `null` |
| B3 | `(entity).<-<Classe>.<rôle>.<attribut> -> (dto).<champ>` | **Remontée** : l'occurrence de `<Classe>` dont l'extrémité `<rôle>` contient l'entité (ou la désigne), puis un attribut ou `id` | Un champ simple | La valeur du conteneur ; `null` s'il n'y en a pas |
| B4 | `-for each-(entity).<extrémité>.id -> (dto).<champ>` | Une extrémité multivaluée, non composée | `List<String>` | Les identités des occurrences liées |
| B5 | `(entity).<extrémité> -> (dto).<rôle>` | Une extrémité composée monovaluée | Un `<Partie>Dto` | La partie, par son bloc de partie ; `null` si elle est `null` |
| B6 | `-for each-(entity).<extrémité> -> (dto).<rôle>` | Une extrémité composée multivaluée | `List<<Partie>Dto>` | Chaque partie, par son bloc de partie, dans l'ordre de la collection |

- **L'identité est toujours recopiée**, sans ligne : le composant `id` du DTO reçoit
  `entity.getId()` (ressource et parties qui en ont une).
- **Composant sans ligne** : `null` (avertissement M13).
- **Remontée (B3)**. C'est la lecture d'une association **portée par l'autre entité**
  (`09-architecture-api-bff.md`, section 9) : ex. `ProductDto.category`, le libellé de la
  catégorie, alors que la DAL range les produits dans la catégorie (`Categorie.produits`).
  Elle n'est permise que si l'extrémité opposée à `<rôle>` (côté de l'entité, souvent non
  navigable) est **monovaluée** : l'entité a au plus un conteneur. Le code produit lit toutes
  les occurrences de `<Classe>` (`getAll`) et garde la première qui contient l'entité ;
  l'entité et ses conteneurs viennent de la même session, l'égalité est donc l'identité.
  Une lecture dédiée dans la DAL est une évolution prévue (`09-architecture-api-bff.md`,
  section 16, question 1). Deux lignes qui remontent par la même `<Classe>.<rôle>` partagent
  une seule lecture.
- **Une navigation, un pas** : B2 et B3 ne traversent qu'une extrémité ; un chemin plus long
  est un écart (M8).
- **Bloc de partie** `<P>Entity -> <Partie>Dto` : des membres B1 et B2. Il produit une méthode
  privée `mapEntity2<Partie>Dto`.

## 6. Conversions

Le type d'un champ du DTO vient du PIM front (`09-architecture-api-bff.md`, section 5) ;
celui d'un membre de l'entité du PIM de la DAL (`11-profil-dal.md`, section 4.4). Seules les
paires ci-dessous sont permises ; toute autre est un écart (M7). Les fonctions sont celles
de `MapperConversions`, généré (section 9.2).

| Type UML (front) | DTO | Type de la DAL | Entité | DTO → Entity | Entity → DTO |
|---|---|---|---|---|---|
| `String` | `String` | `String` | `String` | — | — |
| `Integer` | `Long` | `Integer` | `int` | `toInt` : `Math.toIntExact` ; `null` → `0` | `toLong` |
| `Real` | `Double` | `EFloat` | `float` | `toFloat` ; `null` → `0` | `toDouble`, par l'écriture décimale du `float` (`0.1f` → `0.1`) |
| `Boolean` | `Boolean` | `Boolean` | `boolean` | `toBoolean` ; `null` → `false` | `toBooleanObject` |
| `Date` | `String` (`AAAA-MM-JJ`) | `EDate` | `LocalDate` | `toLocalDate` : `LocalDate.parse` ; `null` → `null` | `toIsoDate` : `toString` ; `null` → `null` |
| Identité, `<rôle>Id` | `String` | Identité | `String` | — | — |

- Un champ `0..1` du front vers un type primitif de l'entité (`int`, `float`, `boolean`) :
  `null` devient la valeur par défaut (décision du 2026-12-01) ; avertissement M14.
- Une date illisible (autre que `AAAA-MM-JJ`) lève `DateTimeParseException` : `500`. Le
  front n'envoie que des dates de `<input type="date">` ; le validateur de convention ne les
  vérifie pas *(à confirmer)*.
- Un entier qui dépasse `int` lève `ArithmeticException` : `500`.

## 7. Ce que le fichier ne dit pas

| Besoin | Où il s'écrit |
|---|---|
| **Écrire** une association portée par l'autre entité (changer la catégorie d'un produit, quand la DAL range les produits dans la catégorie) | À la main, dans `<X>Service` : mise à jour **préalable** de l'autre entité, dans la même transaction (`09-architecture-api-bff.md`, section 7.1, étape 2, et section 7.3). Le fichier ne peut pas l'exprimer : une remontée n'existe qu'en lecture (M9). Mais une remontée `.id` vers un `<rôle>Id` de `<X>InputDto` sans ligne (M13) la **repère** : le skill `refresh-bll` en tire l'étape 2 à la première création de `<X>Service` (`09-architecture-api-bff.md`, section 7.6) |
| Existence d'une référence désignée, règles métier, unicité | À la main, dans le corps de `<X>ServiceBusinessRule` (`09-architecture-api-bff.md`, section 8) |
| Champs obligatoires, critères de recherche | `<X>ConventionValidator`, généré depuis le PIM front |
| Recherche, pagination, filtres enregistrés | `<X>Service` (`09-architecture-api-bff.md`, section 7.5), sur les `<X>ItemDto` rendus par le mapper |
| Une conversion hors de la section 6 | Une évolution de cette règle ; jamais un mapper écrit à la main |

## 8. Validation des fichiers de correspondance

Avant toute génération, après la validation des deux PIM (V1 à V17, D1 à D14), Claude vérifie
chaque règle et **signale chaque écart** (fichier, ligne, règle, correction attendue). Rien
n'est généré tant qu'un écart bloquant (M1 à M12) reste ouvert, sauf accord explicite ; les
avertissements (M13 à M15) sont repris dans le compte rendu.

| # | Règle |
|---|---|
| M1 | Chaque ressource du domaine a **un** fichier, au nom de la section 2 ; un fichier `.map` qui ne correspond à aucune ressource est signalé. |
| M2 | Le fichier suit la grammaire (section 3) : en-tête en colonne 1, membres indentés, deux membres séparés par `->`, préfixes `(dto)` et `(entity)` dans le sens de l'en-tête. |
| M3 | Chaque en-tête relie un DTO (nom qualifié de la section 2.1, DTO de la section 2.2) et une entité (`<C>Entity` d'une classe `PimClassType`, nom qualifié de `12-architecture-dal.md`, section 4.1). |
| M4 | Un et un seul bloc principal par DTO qui existe (section 2.2), tous sur la même classe `<C>` ; aucun bloc pour un DTO qui n'existe pas ; un et un seul bloc de partie par partie désignée, dans le sens où elle est désignée ; un bloc de partie inutilisé est signalé. |
| M5 | Chaque nom désigne un membre qui existe : champ du DTO, attribut ou extrémité navigable de l'entité (ou de la classe d'une remontée). Un membre de la cible est alimenté **au plus une fois** par bloc. L'identité du bloc (`id`) n'apparaît dans aucun membre (elle n'est permise qu'après une extrémité : `.id`). Aucun membre de l'entité ne s'appelle `dto`, `entity`, `transaction`, `id`, `item`, `part`, `partDto`, `existing` ou `candidate` (noms des variables du code produit). |
| M6 | La forme convient à la nature des membres (sections 4 et 5) : attribut ↔ A1, B1 ; extrémité non composée ↔ A2, A3, B2, B4 ; extrémité composée ↔ A4, A5, B2, B5, B6 ; `-for each-` si et seulement si le membre est multivalué ; `-error ine-` seulement vers une extrémité non composée, `-new ine-` seulement vers une extrémité composée ; aucun marqueur dans un bloc Entity → DTO. |
| M7 | Les types sont convertibles (section 6) ; un `<rôle>Id` et une liste d'identités sont des chaînes. |
| M8 | B2 et B3 ne traversent qu'**une** extrémité, puis un attribut ou `id`. |
| M9 | Une remontée n'apparaît que dans un bloc principal Entity → DTO ; `<Classe>` est une classe `PimClassType`, `<rôle>` une de ses extrémités navigables dont la cible est `<C>`, et l'extrémité opposée est monovaluée. |
| M10 | Un bloc de partie ne contient que les formes permises (section 4 : A1 ; section 5 : B1, B2). |
| M11 | Un champ `<rôle>Id` d'une combobox **obligatoire** du front (`1`) n'est relié qu'à une extrémité de la DAL ; une extrémité `1` de la DAL n'est alimentée que par une combobox obligatoire (sinon le garde-fou se déclencherait sur une saisie permise). |
| M12 | Le fichier est lisible (UTF-8 valide) ; deux blocs n'ont pas le même en-tête. |
| M13 | *(avertissement)* Un champ du DTO qu'aucune ligne ne relie : DTO → Entity, il n'est pas recopié (ex. `categoryId`, écrit par le service, section 7) ; Entity → DTO, il vaut `null`. |
| M14 | *(avertissement)* Un champ `0..1` du front vers un type primitif de la DAL (section 6). |
| M15 | *(avertissement)* Un attribut ou une extrémité de `<C>` qu'aucune ligne DTO → Entity n'alimente : il garde sa valeur, et en création celle de Java (colonnes de la DAL que le front ne connaît pas). |

## 9. Le code produit

### 9.1 `<X>Mapper`

Classe publique, sans état, sans annotation, ni Spring ni HTTP (`09-architecture-api-bff.md`,
section 13), dans `<paquetBackend>.<paquetDomaine>.mapper`. Membres, dans cet ordre :

| Membre | Quand | Forme |
|---|---|---|
| `private final I<Cible>Repository <cible>Repository` | Une par classe lue (A2, A3, B3), triées par nom de classe (ordre des caractères) | Un attribut par repository |
| Constructeur | S'il y a au moins un repository | Reçoit les repositories dans le même ordre ; la configuration Spring les donne (`09-architecture-api-bff.md`, section 11). Sans repository : pas de constructeur déclaré |
| `public <C>Entity mapDto2Entity(<X>InputDto dto, ITransactionRepository transaction)` | Bloc `<X>InputDto -> <C>Entity` | Création : `new <C>Entity()`, puis la méthode suivante |
| `public void mapDto2Entity(<X>InputDto dto, <C>Entity entity, ITransactionRepository transaction)` | Idem | Modification : une affectation par membre, dans l'ordre du bloc (section 4) |
| `public <X>Dto mapEntity2Dto(<C>Entity entity, ITransactionRepository transaction)` | Bloc `<C>Entity -> <X>Dto` | Les remontées lues (variables `<classe><Rôle>`), les listes construites, puis `return new <X>Dto(…)`, un argument par composant |
| `public <X>ItemDto mapEntity2Item(…)`, `public <X>OptionDto mapEntity2Option(…)` | Blocs correspondants | Idem |
| `private void map<Partie>Dto2Entity(<Partie>Dto dto, <P>Entity entity, ITransactionRepository transaction)` | Bloc de partie DTO → Entity | Une affectation par membre A1 |
| `private <Partie>Dto mapEntity2<Partie>Dto(<P>Entity entity, ITransactionRepository transaction)` | Bloc de partie Entity → DTO | `return new <Partie>Dto(…)` |
| `private <Classe>Entity find<Classe>By<Rôle>(<C>Entity entity, ITransactionRepository transaction)` | Une par remontée distincte | `getAll`, puis le premier conteneur (`contains` pour une extrémité multivaluée, `==` sinon), ou `null` |

- Les méthodes publiques sont celles de `09-architecture-api-bff.md`, section 9 ; le
  paramètre `transaction` est toujours présent, même inutilisé (signature stable pour le
  service).
- Les arguments d'un `record` suivent l'ordre de ses composants
  (`09-architecture-api-bff.md`, section 5) ; un composant sans ligne reçoit `null`.
- Un garde-fou lève `IllegalStateException("mapDto2Entity : …")`, qui nomme le champ du DTO
  et, pour une référence absente, l'identité.
- Style : celui de `12-architecture-dal.md`, section 9 (4 espaces, paramètres `final`, un
  membre par bloc et une ligne vide avant l'accolade finale, `if` à une instruction sans
  accolades, imports `java.*` d'abord puis les autres, triés par nom qualifié, sans classe du
  même paquet). Commentaires en français : ce que fait chaque méthode, et pourquoi.

### 9.2 `MapperConversions`

Une classe par domaine, dans le même paquet : `public final`, constructeur privé, les
fonctions statiques de la section 6, chacune avec son traitement de `null`. Elle ne dépend que
du JDK.

### 9.3 Generation Gap

| Généré (réécrit) | Écrit à la main |
|---|---|
| `<X>Mapper`, `MapperConversions` | — (le fichier de correspondance est une **entrée**, écrite par l'analyste) |

- En-tête : `// GÉNÉRÉ depuis le fichier de correspondance (XMI/correspondances/<fichier>)
  par le skill refresh-bll :` puis `// NE PAS MODIFIER. Ce fichier est réécrit à chaque
  génération.` ; pour `MapperConversions` : `// GÉNÉRÉ par le skill refresh-bll
  (10-mapper.md, section 6) :`.
- Une erreur dans un mapper se corrige dans le fichier de correspondance, cette règle ou le
  gabarit, jamais dans le mapper. Un `<X>Mapper` dont la ressource a disparu est supprimé,
  après annonce.

## 10. Exemple : le domaine Catalog

Ressources : `Product` (`<<List>>`, `<<Detail>>`, `<<Form>>`), et `Category` (référence agrégée
par `ProductForm`). DTO (`09-architecture-api-bff.md`, section 5) :
`ProductItemDto(id, name, category, categoryId)`, `ProductDto(id, name, categoryId, category)`,
`ProductInputDto(id, name, categoryId)`, `CategoryOptionDto(id, name)`. La DAL range les
produits dans la catégorie (`Categorie.produits [*]`, opposée `0..1` non navigable).

`XMI/correspondances/org.mathouic.labs.serv.catalog.mapper.ProductMapper.map` :

```text
# Ressource Product ↔ classe Produit de la DAL.
org.mathouic.labs.serv.catalog.dto.ProductInputDto -> org.mathouic.labs.entity.catalog.gnl.ProduitEntity
	(dto).name                              -> (entity).nom
	# categoryId : la DAL range les produits dans la catégorie (Categorie.produits) ;
	# ProductService met d'abord la catégorie à jour (09, section 7.1, étape 2).

org.mathouic.labs.entity.catalog.gnl.ProduitEntity -> org.mathouic.labs.serv.catalog.dto.ProductDto
	(entity).nom                            -> (dto).name
	(entity).<-Categorie.produits.id        -> (dto).categoryId
	(entity).<-Categorie.produits.libelle   -> (dto).category

org.mathouic.labs.entity.catalog.gnl.ProduitEntity -> org.mathouic.labs.serv.catalog.dto.ProductItemDto
	(entity).nom                            -> (dto).name
	(entity).<-Categorie.produits.libelle   -> (dto).category
	(entity).<-Categorie.produits.id        -> (dto).categoryId
```

Le mapper produit (extrait) :

```java
public class ProductMapper {
    private final ICategorieRepository categorieRepository;

    public ProductMapper(final ICategorieRepository categorieRepository) {
        this.categorieRepository = categorieRepository;
    }

    public void mapDto2Entity(final ProductInputDto dto, final ProduitEntity entity, final ITransactionRepository transaction) {
        entity.setNom(dto.name());
    }

    public ProductDto mapEntity2Dto(final ProduitEntity entity, final ITransactionRepository transaction) {
        CategorieEntity categorieProduits = findCategorieByProduits(entity, transaction);
        return new ProductDto(
                entity.getId(),
                entity.getNom(),
                categorieProduits == null ? null : categorieProduits.getId(),
                categorieProduits == null ? null : categorieProduits.getLibelle());
    }

    private CategorieEntity findCategorieByProduits(final ProduitEntity entity, final ITransactionRepository transaction) {
        for (CategorieEntity candidate : this.categorieRepository.getAll(transaction)) {
            if (candidate.getProduits().contains(entity))
                return candidate;
        }
        return null;
    }

}
```

Avertissements : M13 (`ProductInputDto.categoryId`, écrit par `ProductService`) ; M15
(`Produit.reference`, `description`, `dateCreation`, `dateModification`, `fabrique`,
`décline`, `caractérise` : la DAL en sait plus que les écrans).

## 11. Variables des gabarits

Les gabarits `template/bll/` suivent la syntaxe de `02-pim-vers-code.md`, section 11.2, et un
manifeste de même forme, dont `sortie` est relative au projet `<domaine>-backend`. Le
générateur **calcule** les expressions (`valeur`, `ajout`) et les imports ; les gabarits ne
font que les placer. Une variable qui manque est un défaut du gabarit.

**Domaine** : `dossierMapper` (le paquet des mappers, en dossiers), `paquetMapper`,
`ressourcesMappees` (une par fichier de correspondance, dans l'ordre des noms de ressource).
Les éléments de `ressourcesMappees` portent aussi les variables du service de production
(`09-architecture-api-bff.md`, section 17), pour les gabarits de `template/bll/service/`.

**Ressource** (élément de `ressourcesMappees`)

| Variable | Valeur | Ex. |
|---|---|---|
| `Ressource` | `<X>` | `Product` |
| `Classe` | `<C>` | `Produit` |
| `fichierCorrespondance` | Nom du fichier | `org.mathouic.labs.serv.catalog.mapper.ProductMapper.map` |
| `imports` | Liste triée (section 9.1), chaque élément `{ importe }` : `ITransactionRepository`, les DTO et entités employés (parties comprises), les `I<Cible>Repository`, `java.util.ArrayList` et `java.util.List` si une liste est construite | |
| `repositories`, `aRepositories` | Les classes lues, triées : `Cible`, `cible`, `dernier` | `Categorie`, `categorie` |
| `entree` | Zéro ou un élément (le bloc `<X>InputDto`) : `Dto`, `lignes` | |
| `sorties` | Les blocs principaux Entity → DTO, dans l'ordre `mapEntity2Dto`, `mapEntity2Item`, `mapEntity2Option` : `Dto`, `methode`, `remontees`, `listes`, `composants` | |
| `partiesEntree`, `partiesSortie` | Les blocs de partie, dans l'ordre du fichier : `DtoPartie`, `Cible`, `lignes` ou `composants` | |
| `finders` | Les remontées distinctes : `Conteneur`, `conteneur`, `Role`, `role`, `multivalue` | `Categorie`, `Produits` |

**Ligne DTO → Entity** (élément de `lignes`) : **un** des booléens `attribut`, `reference`,
`references`, `partie`, `parties`, et `champ` (le champ du DTO), `membre`, `Membre` (le membre
de l'entité, première lettre en majuscule : nom du setter et du getter), `valeur` (A1 :
l'expression convertie, ex. `MapperConversions.toInt(dto.stock())`), `Cible`, `cible` (classe
de la cible), `obligatoire` (borne min de l'extrémité à `1`), `DtoPartie`, `partieAIdentite`.

**Bloc Entity → DTO** : `remontees` (`Conteneur`, `Role`, `variable`), `listes`
(`typeElement`, `variable`, `Cible`, `Membre`, `ajout` : `item.getId()` ou
`mapEntity2<Partie>Dto(item, transaction)`), `composants` (`valeur`, `dernier`), `valeur`
étant, pour un composant :

| Composant | `valeur` |
|---|---|
| `id` | `entity.getId()` |
| B1 | `<conv>(entity.<get\|is><Membre>())` |
| B2 | `entity.get<Extrémité>() == null ? null : <conv>(entity.get<Extrémité>().<get\|is><Attribut>())` |
| B3 | `<variable> == null ? null : <conv>(<variable>.<get\|is><Attribut>())` |
| B4, B6 | `<variable>` (la liste construite, nommée comme le champ du DTO) |
| B5 | `entity.get<Extrémité>() == null ? null : mapEntity2<Partie>Dto(entity.get<Extrémité>(), transaction)` |
| Sans ligne | `null` |

`<conv>(x)` : `MapperConversions.<fonction>(x)` de la section 6, ou `x` seul.

## 12. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | ~~Un champ `0..1` du front vers un type primitif de la DAL~~ | Tranché le 2026-12-01 : `null` devient la valeur par défaut (`0`, `false`) ; avertissement M14 |
| 2 | ~~Composition monovaluée remise à `null` : une partie en `many-to-one` resterait en base, sans propriétaire~~ | Tranché le 2026-12-01 : la DAL mappe une composition monovaluée en `one-to-one` avec `orphan-removal` (`12-architecture-dal.md`, section 6.3) ; la partie retirée est supprimée, comme une partie retirée d'une collection composée |
| 3 | `-for each-` de références (A3, B4) : aucun écran du front n'en produit encore (une combobox choisit une occurrence) | Gardé dans la grammaire pour un écran à venir |
| 4 | Remontée par `getAll` : une lecture de toute la table par ligne rendue | Lecture dédiée dans la DAL, évolution prévue (`09-architecture-api-bff.md`, section 16, question 1) |
| 5 | Vérifier le format d'une date dans le validateur de convention | Non : `400` à ajouter si un client autre que le front apparaît |
| 6 | Attribut multivalué de la DAL (collection d'éléments, D13) | Hors de la grammaire : écart M6 |
