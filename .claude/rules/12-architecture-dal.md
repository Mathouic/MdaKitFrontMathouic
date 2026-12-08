# Architecture de la DAL produite

> Statut : 2026-12-01. Cette règle reprend `ArchitectureLogicielle.md` du module
> MdaKitMathouic, **réécrit pour le simulateur** : elle dit quel code naît du PIM de la DAL
> (`11-profil-dal.md`), et pourquoi. La forme ligne à ligne des fichiers est dans les
> gabarits `.claude/rules/template/dal/` ; un gabarit qui contredit cette règle est
> signalé, la règle fait foi. La couche au-dessus (API exposée, BLL de type BFF, mock) est
> dans `09-architecture-api-bff.md`.

**Notation.** `<C>` désigne une classe persistante du PIM de la DAL : le nom générique,
utilisé à la place du nom réel. Les diagrammes sont tracés sur la classe `Exemple`. Un nom
réel n'apparaît que comme exemple, marqué « ex. ».

## 1. Objet et périmètre

La **Data Access Layer** (DAL) d'un domaine persiste ses données. Elle suit le pattern
**Repository** ; son implémentation utilise **Hibernate ORM 7**, avec un mapping **XML
externe** standard (`orm.xml`) : les entités ne dépendent pas d'Hibernate (aucune annotation de
mapping).

**Le générateur définitif de la DAL existe déjà** : le module Modelio MdaKitMathouic
(commandes `SetupEntityModel`, `SetupIRepositoryModel`, `SetupRepositoryModel`,
`GenerateHibernateMapping`), dont JavaDesigner écrit le Java. Le simulateur (skill
`refresh-dal`) en est la **spécification** : il produit le **même** code (mêmes classes,
même ordre des membres, mêmes corps, mêmes messages d'erreur), avec six différences
voulues :

| Différence | Pourquoi |
|---|---|
| Ni `@objid`, ni `@mdl`, ni dépendance `org.modelio:javadesigner` | Les identifiants `@objid` viennent du modèle Modelio ; le simulateur n'en a pas, et en inventer rendrait la sortie instable. Fins de ligne LF (JavaDesigner : CRLF) |
| Une association n-n dont l'extrémité opposée n'est pas navigable devient un `many-to-many` (section 6.3) | Le module la mappe en `one-to-many` : une occurrence cible ne peut alors appartenir qu'à une seule source. **Évolution à porter dans MdaKitMathouic** (étape 6) |
| Une composition monovaluée devient un `one-to-one` avec suppression des orphelins (section 6.3) | Le module la mappe en `many-to-one` en cascade : une partie remise à `null` resterait en base, sans propriétaire (décision du 2026-12-01). **Évolution à porter dans MdaKitMathouic** (étape 6) |
| Le mapping est un `orm.xml` standard (section 6), et non un `hbm.xml` | Le format `hbm.xml` est déprécié par Hibernate 7 et annoncé retiré en 8.0. **Évolution à porter dans MdaKitMathouic** (étape 6) |
| Une date (`EDate`) est un `java.time.LocalDate`, et non un `java.util.Date` (section 6.2) | `java.util.Date` demande `<temporal>DATE</temporal>`, déprécié par Jakarta Persistence 3.2 ; `LocalDate` est une date sans heure, mappée en `DATE` sans rien préciser (décision du 2026-12-01). **Évolution à porter dans MdaKitMathouic** (étape 6 : type Java de `EDate` dans `SetupEntityModel`) |
| Un projet Maven complet (`pom.xml`, `hibernate.cfg.xml`, `hibernate.properties`, un test des mappings) | Le module ne produit que les classes et les `.hbm.xml` ; le reste était écrit à la main dans chaque projet consommateur |

Chaque section dit, en une ligne « Module : … », ce que fait MdaKitMathouic : c'est la
traçabilité vers le générateur définitif.

## 2. Ce que le PIM fait naître

| Élément du PIM (`11-profil-dal.md`) | Code |
|---|---|
| Le package racine (`<domaine>` sans tiret) | Le projet Maven `<domaine>-dal` (section 4) ; le segment racine des paquets Java (`…entity.catalog`) |
| Un package `p` | Un paquet Java `p` dans chacun des trois arbres (entity, dal, dalimpl) |
| Une classe `<C>` | `<C>Entity` (section 3.1), `I<C>Repository` (section 3.4), `<C>RepositoryHibernateImpl` (section 5.2), `<C>Entity.orm.xml` (section 6), une ligne `mapping` de `hibernate.cfg.xml`, un aller-retour de `MappingTest` |
| — (par convention) | L'identifiant `id : String`, **en tête** des propriétés de chaque entité, généré (UUID) |
| Un attribut | Une propriété de l'entité (champ privé, getter, setter) ; une colonne |
| Une extrémité navigable | Une propriété de l'entité vers l'autre entité (`<C>Entity`, ou `List<<C>Entity>` si multivaluée) ; une clé étrangère ou une table de jointure |
| Une extrémité non navigable | Rien dans l'entité ; sa multiplicité décide du mapping de l'extrémité opposée (section 6.3) |
| Une composition | La cascade et la suppression des orphelins, monovaluée ou multivaluée (section 6.3) |

Ordre des propriétés d'une entité : `id`, puis les attributs, puis les extrémités
navigables, chacun dans l'ordre du XMI. Les classes communes (`RepositoryException`,
`ITransactionRepository`, `TransactionRepositoryHibernateImpl`) ne dépendent pas du PIM.

## 3. Les couches et leurs contrats

La DAL est découpée en trois composants :

| Couche | Composant | Contenu |
|---|---|---|
| Entités | `Entity` | Les classes entités : les données persistées |
| DAL : contrats | `IRepository` | Les interfaces des repositories, la transaction, l'exception de la couche |
| DAL : implémentation | `RepositoryHibernateImpl` | L'implémentation Hibernate des interfaces de `IRepository`, et le mapping |

Les couches supérieures (le service, `09-architecture-api-bff.md`) ne dépendent que des
**contrats** : l'implémentation peut être remplacée sans les modifier.

### 3.1 `<C>Entity`

- Une classe publique, sans héritage, sans constructeur déclaré.
- Chaque propriété (identifiant, attribut, extrémité navigable) est un **champ privé** et
  son **getter** et son **setter** publics. Le getter d'un `boolean` est `is<Nom>()`, les
  autres `get<Nom>()` ; le setter est `set<Nom>(final <Type> value)`. `<Nom>` : le nom,
  première lettre en majuscule (accent compris : `décline` → `getDécline()`).
- Une propriété multivaluée est une `List<…>` **initialisée** à une liste vide
  (`= new ArrayList<…> ()`) : une collection n'est jamais `null`.
- Le corps de chaque accesseur commence par
  `// Automatically generated method. Please do not modify this code.`
- Aucune annotation, aucun type Hibernate : Hibernate y accède par les accesseurs (accès
  par propriété, défaut du mapping XML).
- Le composant `Entity` ne dépend d'aucune autre couche (une entité référence seulement
  d'autres entités).

Module : `SetupEntityModel` crée `<C>Entity` (suffixe `EntityClass.NAME_SUFFIX`), ajoute
`id` en tête s'il manque, pose `JavaAttributeProperty` / `JavaAssociationEndProperty`
(public, lecture/écriture) ; JavaDesigner écrit les champs et les accesseurs.

### 3.2 `RepositoryException`

L'exception de la DAL, **non contrôlée** (`extends java.lang.RuntimeException`, écrit en nom
qualifié) : les méthodes des repositories n'ont pas à la déclarer. Deux constructeurs,
`(String message)` et `(String message, Throwable cause)` ; le message dit ce qui a échoué,
la cause est l'exception d'Hibernate s'il y en a une.

Module : `SetupIRepositoryModel` (tag `JavaExtends`, notes `JavaCode` `super(…)`).

### 3.3 `ITransactionRepository`

L'interface qui pilote une transaction : `begin()` ouvre, `rollback()` annule, `commit()`
valide. Toutes trois peuvent lever `RepositoryException`. Une instance porte **une**
transaction à la fois (section 5.1) : le service en demande une neuve à chaque opération
(`09-architecture-api-bff.md`, section 7).

### 3.4 `I<C>Repository`

Les opérations d'accès (CRUD) de l'entité `<C>Entity`, dans cet ordre :

| Opération | Rôle |
|---|---|
| `<C>Entity get(final String id, final ITransactionRepository transaction)` | L'entité d'identifiant `id`, ou `null` si elle n'existe pas |
| `List<<C>Entity> getAll(final ITransactionRepository transaction)` | Toutes les entités ; une liste vide, jamais `null` |
| `String create(final <C>Entity item, final ITransactionRepository transaction)` | Crée `item` ; renvoie son identifiant (généré) |
| `String update(final <C>Entity item, final ITransactionRepository transaction)` | Met à jour `item` ; renvoie son identifiant |
| `void drop(final String id, final ITransactionRepository transaction)` | Supprime l'entité d'identifiant `id` ; sans effet si elle n'existe pas |
| `void drop(final <C>Entity item, final ITransactionRepository transaction)` | Supprime `item` |

- Chaque opération reçoit **en dernier** la transaction dans laquelle elle s'exécute : le
  repository est **sans état**, un singleton partagé.
- L'identifiant est une chaîne. Aucun type Hibernate dans les contrats.
- Ce que la DAL ne fait pas, et que le service fait donc lui-même : une absence n'est pas
  une exception (`get` rend `null`, `drop(id)` ignore l'inconnu) ; pas de lecture paginée,
  de comptage ni de critère (section 10).

Module : `SetupIRepositoryModel` (préfixe `IRepositoryInterface.NAME_PREFIX`, suffixe
`NAME_SUFFIX`).

## 4. Paquets Java et projet

### 4.1 Paquets

Trois racines, données par `code.paquetsDal` de `generation.conf` (les paramètres
`PackageEntityRoot`, `PackageIRepositoryRoot`, `PackageRepositoryRoot` du module) :

| Racine | Clé | Valeur (ex.) | Contient |
|---|---|---|---|
| Entités | `entity` | `org.mathouic.labs.entity` | `<racine>.<chemin>.<C>Entity` |
| Contrats | `dal` | `org.mathouic.labs.dal` | `RepositoryException`, `ITransactionRepository` ; `<racine>.<chemin>.I<C>Repository` |
| Implémentation | `dalimpl` | `org.mathouic.labs.dalimpl` | `TransactionRepositoryHibernateImpl` ; `<racine>.<chemin>.<C>RepositoryHibernateImpl` ; le test `MappingTest` |

`<chemin>` est le chemin de la classe dans le PIM (`catalog.gnl`, `11-profil-dal.md`,
section 4.3). Ex. : `org.mathouic.labs.entity.catalog.gnl.ProduitEntity`,
`org.mathouic.labs.dal.catalog.gnl.IProduitRepository`,
`org.mathouic.labs.dalimpl.catalog.gnl.ProduitRepositoryHibernateImpl`.

### 4.2 Le projet Maven `<domaine>-dal`

Dans le répertoire `generation.dal` de `generation.conf`, mise en page Maven standard :

```text
<domaine>-dal/
  pom.xml                                   écrit à la main
  README.md                                 écrit à la main
  src/main/java/<entity>/<chemin>/<C>Entity.java
  src/main/java/<dal>/RepositoryException.java, ITransactionRepository.java
  src/main/java/<dal>/<chemin>/I<C>Repository.java
  src/main/java/<dalimpl>/TransactionRepositoryHibernateImpl.java
  src/main/java/<dalimpl>/<chemin>/<C>RepositoryHibernateImpl.java
  src/main/resources/<entity>/<chemin>/<C>Entity.orm.xml    (le paquet de l'entité, en dossiers)
  src/main/resources/hibernate.cfg.xml      généré
  src/main/resources/hibernate.properties   écrit à la main
  src/test/java/<dalimpl>/MappingTest.java  généré
```

`<entity>`, `<dal>`, `<dalimpl>` : les racines, en dossiers (`org/mathouic/labs/entity`).

| Élément du `pom.xml` | Valeur |
|---|---|
| Coordonnées | `groupId` : `code.groupIdDal` ; `artifactId` : `<domaine>-dal` ; `version` : `0.1.0-SNAPSHOT` ; `jar` |
| Java | 21 (`maven.compiler.release`), UTF-8 |
| Dépendances | `org.hibernate.orm:hibernate-core` 7.4.14.Final ; `org.postgresql:postgresql` 42.7.14 (`runtime`) ; `com.h2database:h2` 2.5.252 et `org.junit.jupiter:junit-jupiter` (BOM 6.1.3) (`test`) |

Le service (`<domaine>-backend`, module `service-dal`) dépend de ce projet.

## 5. L'implémentation Hibernate

### 5.1 `TransactionRepositoryHibernateImpl`

Réalise `ITransactionRepository`. Reçoit une `SessionFactory` à la construction ; garde la
`Session` de la transaction en cours (`null` hors transaction).

| Opération | Comportement |
|---|---|
| `begin()` | Lève `RepositoryException` si une transaction est déjà ouverte ; ouvre une **nouvelle** session et y démarre une transaction ; si le démarrage échoue, referme la session et lève |
| `commit()` | Lève hors transaction (« appeler begin ») ; `flush()` puis `commit()` ; en cas d'échec, annule si la transaction est encore active et lève ; **ferme toujours** la session |
| `rollback()` | Sans effet hors transaction ; annule si la transaction est active ; **ferme toujours** la session ; lève si l'annulation échoue |
| `getHibernateSession()` | La session en cours ; lève hors transaction. Une opération CRUD appelée hors transaction échoue donc sans contrôle propre au repository |

Une instance sert une transaction **après l'autre** : elle n'est pas partagée entre deux
requêtes (portée **prototype** dans Spring, `09-architecture-api-bff.md`, section 11).

### 5.2 `<C>RepositoryHibernateImpl`

Réalise `I<C>Repository`. **Ni constructeur, ni attribut** : chaque opération caste la
transaction reçue en `TransactionRepositoryHibernateImpl` (variable `hibernateTransaction`),
en obtient la session, et convertit toute `HibernateException` en `RepositoryException`
(constructeur `(message, cause)`), avec un message qui nomme l'opération et ce qui a échoué :

| Opération | Appel Hibernate | Message d'échec |
|---|---|---|
| `get` | `session.get(<C>Entity.class, id)` | `get : échec de la lecture de <C>Entity d'identifiant <id>` |
| `getAll` | `session.createQuery("from " + <C>Entity.class.getName(), <C>Entity.class).getResultList()` | `getAll : échec de la lecture des <C>Entity` |
| `create` | `session.persist(item)` ; renvoie `item.getId()` | `create : échec de la création d'un <C>Entity` |
| `update` | `session.merge(item)` ; renvoie l'identifiant du résultat | `update : échec de la mise à jour d'un <C>Entity` |
| `drop(id)` | `session.get(…)`, puis `session.remove(item)` si trouvée | `drop : échec de la suppression de <C>Entity d'identifiant <id>` |
| `drop(item)` | `session.remove(session.contains(item) ? item : session.merge(item))` | `drop : échec de la suppression d'un <C>Entity` |

Module : `SetupRepositoryModel` écrit ces corps dans les notes `JavaCode` / `JavaReturned`
(`HibernateRepositoryCode.java`) ; les gabarits les recopient **verbatim**.

### 5.3 Séquence : la vie d'une session

Le diagramme ci-dessous montre ce que la DAL fait **derrière** les appels du service, sur
l'exemple de la classe `Exemple`. Il suit une modification. L'enchaînement côté service
(lecture, règle, mapper, réponse) est celui de `09-architecture-api-bff.md`, section 7.3 ; il
n'est pas répété ici, seulement nommé dans des notes.

```mermaid
sequenceDiagram
    participant Svc as ExempleService
    participant Tx as tx (TransactionRepositoryHibernateImpl)
    participant Repo as ExempleRepositoryHibernateImpl
    participant SF as SessionFactory
    participant S as Session
    Svc->>Tx: begin()
    Tx->>SF: openSession()
    SF-->>Tx: session neuve
    Tx->>S: beginTransaction()
    Svc->>Repo: get(id, tx)
    Note over Repo: cast de tx en TransactionRepositoryHibernateImpl
    Repo->>Tx: getHibernateSession()
    Tx-->>Repo: session
    Repo->>S: get(ExempleEntity.class, id)
    S-->>Repo: entity (objet persistant), ou null
    Repo-->>Svc: entity
    Note over Svc: règle puis mapper (09, section 7.3) : l'entité est modifiée en mémoire
    Svc->>Repo: update(entity, tx)
    Repo->>Tx: getHibernateSession()
    Tx-->>Repo: session
    Repo->>S: merge(entity)
    alt succès
        S-->>Repo: result
        Repo-->>Svc: result.getId()
        Note over Svc,S: mapEntity2Dto : la session est encore ouverte, les associations se chargent à la demande
        Svc->>Tx: commit()
        Tx->>S: flush(), getTransaction().commit()
        alt échec du commit (HibernateException)
            Tx->>S: getTransaction().rollback(), si la transaction est active
            Tx-->>Svc: RepositoryException("commit : échec …", cause)
        end
        Tx->>S: close(), toujours (finally)
    else HibernateException
        S-->>Repo: HibernateException
        Repo-->>Svc: RepositoryException("update : échec …", cause)
        Svc->>Tx: rollback()
        Tx->>S: getTransaction().rollback(), si la transaction est active
        Tx->>S: close(), toujours (finally)
    end
    Note over Tx: session à null : tx peut servir une autre transaction, après un nouveau begin()
```

Ce que le diagramme fait voir :

- **Une transaction, une session.** `begin()` ouvre une session neuve ; `commit()` et
  `rollback()` la **ferment toujours**, même en échec. Une entité lue reste donc lisible
  (associations chargées à la demande) **jusqu'au** `commit` : c'est pourquoi le service
  transforme ses entités en DTO avant de valider (`09-architecture-api-bff.md`, section 7.1,
  étape 7).
- **Le repository ne garde rien.** Il obtient la session de la transaction à chaque appel ;
  deux repositories appelés avec la même transaction travaillent dans la même session, donc
  dans la même unité de travail.
- **Aucune exception d'Hibernate ne sort de la DAL.** Une `HibernateException` devient une
  `RepositoryException` qui porte le nom de l'opération et la cause. Un échec du `commit`
  annule lui-même la transaction ; un échec d'une opération CRUD laisse le service appeler
  `rollback()` (`09-architecture-api-bff.md`, section 7.1, étape 8).
- **`get`, `create`, `getAll` et les deux `drop`** suivent le même schéma que `update` :
  cast, session, appel Hibernate, conversion de l'exception. `get` rend `null` pour un
  identifiant inconnu ; c'est le service qui en fait un `404`.

## 6. Le mapping XML (`orm.xml`)

Un fichier `<C>Entity.orm.xml` par classe : le mapping **standard** de Jakarta Persistence
(schéma `orm_3_2.xsd`, racine `<entity-mappings version="3.2">`), lu par Hibernate en mode
natif (`hibernate.cfg.xml`, section 6.4). Les entités restent sans annotation. Élément
`<package>` = le paquet Java de l'entité ; `<entity class="<C>Entity" access="PROPERTY">`.

Pourquoi `orm.xml` (décision du 2026-12-01) : le format propre à Hibernate (`hbm.xml`), que
produit le module, est **déprécié** par Hibernate 7 (avertissement `HHH90000028` pour chaque
fichier, à chaque démarrage) et annoncé retiré en 8.0. Le simulateur spécifie le format
standard ; **évolution à porter dans MdaKitMathouic** (étape 6), dans
`GenerateHibernateMapping`. Le schéma de la base est **le même** qu'avec `hbm.xml` : mêmes
tables, mêmes colonnes.

Module : `GenerateHibernateMapping` (seule commande qui écrit des fichiers elle-même : UTF-8,
LF, orphelins supprimés) produit aujourd'hui des `<C>Entity.hbm.xml` (DTD
`hibernate-mapping-3.0`) ; la correspondance des deux formats est donnée cas par cas
ci-dessous.

### 6.1 Classe et identifiant

- `<table name="<C>"/>` : la table porte le nom de la classe du PIM.
- `<id name="id">`, `<column name="id"/>`, `<generated-value strategy="UUID"/>` (module :
  `<generator class="uuid2"/>`).
- `access="PROPERTY"` est **écrit** : Hibernate passe par les getters et les setters, comme
  avec `hbm.xml`, où c'était le défaut. Sans lui, l'accès se déduirait de l'identifiant.
- Le nom d'entité est le défaut, le nom court de la classe (`ExempleEntity`) ; la requête de
  `getAll` (`"from " + <C>Entity.class.getName()`, nom qualifié) est acceptée par Hibernate,
  ce que vérifie `MappingTest`.
- Aucune contrainte : ni `nullable`, ni `length`, ni `unique`. Les multiplicités minimales
  sont la règle du service. Seule exception : l'unicité qu'Hibernate pose sur la colonne
  d'un `one-to-one` (composition monovaluée, section 6.3).
- Seuls `&`, `<`, `>` et `"` sont échappés ; les accents restent.
- **Ordre des éléments** de `<attributes>`, imposé par le schéma : `id`, `basic`,
  `many-to-one`, `one-to-many`, `one-to-one`, `many-to-many`, `element-collection` ; dans
  chaque groupe, l'ordre du XMI.

### 6.2 Attributs

| Cas | Mapping (`orm.xml`) | Module (`hbm.xml`) |
|---|---|---|
| Monovalué | `<basic name="a">`, `<column name="a"/>` | `<property name="a" type="<type>" column="a"/>` |
| Multivalué (D13) | `<element-collection name="a">`, `<column name="a"/>`, `<collection-table name="<Table>_a">` et sa `<join-column name="<Table>_id"/>` | `<bag name="a" table="<Table>_a">`, `<key column="<Table>_id"/>`, `<element …/>` |

Le type SQL se déduit du type Java de la propriété (`11-profil-dal.md`, section 4.4), sans
rien préciser : un `LocalDate` donne une colonne `DATE` (le jour, sans l'heure), comme
`type="date"` dans le module. Le cas multivalué n'est couvert par aucun PIM livré :
`MappingTest` ne l'a pas encore éprouvé.

### 6.3 Associations

Seules les extrémités **navigables** sont mappées, dans l'entité qui les possède.
`<Source>` : la table de la classe qui possède l'extrémité ; `<Cible>` : celle de son type ;
`<r>` : le nom de l'extrémité ; `target-entity` : le nom Java **qualifié** de l'entité cible.

| Extrémité | Extrémité opposée | Mapping (`orm.xml`) |
|---|---|---|
| Monovaluée, non composée | (quelconque) | `<many-to-one name="r" target-entity="…">`, `<join-column name="<r>_id"/>` |
| Monovaluée, **composée** | (quelconque) | `<one-to-one name="r" target-entity="…" orphan-removal="true">`, `<join-column name="<r>_id"/>` : même colonne, mais la partie retirée (propriété remise à `null`) est supprimée ; Hibernate ajoute une contrainte d'unicité sur `<r>_id` (une partie n'a qu'un propriétaire) |
| Multivaluée | Monovaluée, **non** navigable | `<one-to-many name="r" target-entity="…">`, `<join-column name="<Source>_id"/>` : la clé est dans la table cible |
| Multivaluée | Monovaluée, navigable (1-n bidirectionnel) | `<one-to-many name="r" target-entity="…" mapped-by="<nom de l'opposée>">` : la colonne est celle du `many-to-one` opposé (`<opposée>_id`) |
| Multivaluée | **Multivaluée** (n-n), navigable ou non | `<many-to-many name="r" target-entity="…">`, `<join-table name="<A>_<B>">`, `<join-column name="<Source>_id"/>`, `<inverse-join-column name="<Cible>_id"/>` ; `<A>_<B>` : les deux tables dans l'ordre lexicographique. Si l'opposée est navigable **et** que `<Source>` > `<Cible>`, ce côté est le côté inverse : `mapped-by="<nom de l'opposée>"`, sans `join-table` (un seul côté écrit la table) |

**Cascade** : une composition cascade tout (`<cascade><cascade-all/></cascade>`) et supprime
ses orphelins (`orphan-removal="true"`), qu'elle soit multivaluée (`one-to-many`,
équivalent de `all-delete-orphan` du module) ou monovaluée (`one-to-one`). Toute autre
association n'a pas de `<cascade>`.

**Écart avec le module** (décision du 2026-12-01) : MdaKitMathouic mappe une composition
monovaluée en `many-to-one` avec `cascade="all"`, sans suppression des orphelins : une partie
remise à `null` resterait en base, sans propriétaire. Le simulateur la mappe en `one-to-one`
avec `orphan-removal`, pour que la composition ait le même sens, monovaluée ou non (la
partie vit et meurt avec son tout). Mêmes table et colonne, plus une contrainte d'unicité. À
porter dans `GenerateHibernateMapping`.

**Écart avec le module** (décision du 2026-12-01) : MdaKitMathouic ne fait un n-n que si
l'extrémité opposée est **navigable** et multivaluée ; une opposée multivaluée **non
navigable** donne chez lui un one-to-many (clé `<Source>_id` dans la table cible), qui
interdit à une occurrence cible d'appartenir à deux sources. Ex. : `Catalogue.reference →
Produit [*]`, opposée `category [*]` non navigable : un produit appartient à plusieurs
catalogues ; le simulateur produit la table de jointure `Catalogue_Produit`
(`Catalogue_id`, `Produit_id`). La règle est la multiplicité de l'opposée, pas sa
navigabilité. À porter dans `GenerateHibernateMapping`.

**Collisions** : les noms de colonnes se déduisent des tables et des rôles ; deux colonnes
de même nom dans une table (ou un n-n d'une classe vers elle-même, dont les deux colonnes
seraient `<C>_id`) sont refusées par la validation (D9, `11-profil-dal.md`).

### 6.4 Configuration

| Fichier | Régime | Contenu |
|---|---|---|
| `hibernate.cfg.xml` | Généré | DTD `hibernate-configuration-3.0` ; une `session-factory` qui ne contient **que** les `<mapping resource="<entity en dossiers>/<chemin en dossiers>/<C>Entity.orm.xml"/>` (Hibernate reconnaît un `orm.xml` à sa racine `entity-mappings`), regroupés par package (commentaire `<!-- <chemin> -->`) |
| `hibernate.properties` | Écrit à la main | La connexion (`hibernate.connection.driver_class`, `url`, `username`, `password` : PostgreSQL, base `<domaine>` sans tiret, sur `localhost:5432`), `hibernate.hbm2ddl.auto=update`, `show_sql`, `format_sql` |

Hibernate lit `hibernate.properties` à la racine du classpath ; `new
Configuration().configure()` y ajoute `hibernate.cfg.xml`. Une propriété système
`-Dhibernate.*` les surcharge (`09-architecture-api-bff.md`, section 11). La `SessionFactory`
n'est pas construite par la DAL : c'est la configuration Spring du serveur qui la construit
(`09-architecture-api-bff.md`, section 11).

## 7. Le test des mappings : `MappingTest`

Généré, JUnit, sur une base **H2 en mémoire** : il prouve que la DAL produite fonctionne,
sans PostgreSQL.

- Avant tout : `new Configuration().configure()` (tous les `.orm.xml`), puis la connexion H2
  (`jdbc:h2:mem:<domaine>;DB_CLOSE_DELAY=-1`) et `hbm2ddl.auto=create-drop`, posées par
  `setProperty` ; la `SessionFactory` est construite. Son échec (un mapping refusé, une
  propriété sans accesseur) fait échouer le test.
- Pour chaque classe : un aller-retour par son repository, chaque étape dans sa propre
  transaction (`TransactionRepositoryHibernateImpl`) : `create` d'une entité vide (toutes les
  colonnes sont facultatives, section 6.1), `get` et `getAll` la retrouvent, `drop(id)` la
  supprime, `get` rend `null`.
- Pour chaque extrémité n-n qui écrit sa table de jointure (non `inverse`) : une cible
  rangée dans **deux** sources ; relue, chaque source la contient.

## 8. Generation Gap

Mêmes régimes que le front (`04-architecture-front.md`, section 4.4) :

| Généré (réécrit) | Écrit à la main (créé une fois) |
|---|---|
| `<C>Entity`, `RepositoryException`, `ITransactionRepository`, `I<C>Repository`, `TransactionRepositoryHibernateImpl`, `<C>RepositoryHibernateImpl`, `<C>Entity.orm.xml`, `hibernate.cfg.xml`, `MappingTest` | `pom.xml`, `hibernate.properties`, `README.md` |

- En-tête d'un fichier généré : `// GÉNÉRÉ depuis le PIM de la DAL (XMI/<modèle>.xmi) par le
  skill refresh-dal :` puis `// NE PAS MODIFIER. Ce fichier est réécrit à chaque
  génération.` (`<!-- … -->` en XML, placé après la déclaration `<?xml … ?>`). Écrit à la
  main : `ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-dal), jamais
  réécrit : …`.
- **Tout le code de la DAL est généré** : une requête que la DAL ne sait pas faire (lecture
  par critère) ne s'ajoute pas dans un repository généré ; c'est une évolution du générateur
  (section 10). Le service compose avec ce que la DAL offre.
- Un fichier généré qui ne correspond plus au PIM (classe retirée, renommée, déplacée) est
  supprimé, après annonce ; un dossier vidé aussi.

## 9. Nommage et dépendances

| Élément | Nom | Ex. (`<C>` = `Exemple`) |
|---|---|---|
| Entité | `<C>Entity` | `ExempleEntity` |
| Interface de repository | `I<C>Repository` | `IExempleRepository` |
| Implémentation | `<C>RepositoryHibernateImpl` | `ExempleRepositoryHibernateImpl` |
| Mapping | `<C>Entity.orm.xml`, table `<C>` | `ExempleEntity.orm.xml` |
| Communs | `RepositoryException`, `ITransactionRepository`, `TransactionRepositoryHibernateImpl` | — |

| Composant | Dépend de |
|---|---|
| `Entity` | — |
| `IRepository` | `Entity` |
| `RepositoryHibernateImpl` | `IRepository` (réalisation), `Entity`, Hibernate |

- Les dépendances vont de l'implémentation vers les contrats, jamais l'inverse.
- **Seul** `RepositoryHibernateImpl` (et la configuration Spring du serveur) utilise
  Hibernate.

**Style du Java produit** (celui de JavaDesigner) : indentation de 4 espaces ; paramètres
`final` ; méthodes d'interface sans `public` ; un membre par bloc, séparés par une ligne
vide, et une ligne vide avant l'accolade finale ; un `if` à une instruction sans accolades
(corps du module) ; **imports** : `java.*` d'abord, puis le reste, chaque groupe trié par
nom qualifié (ordre des caractères), sans import d'une classe du même paquet ni de
`java.lang`.

```mermaid
classDiagram
    direction TB
    class RuntimeException["java.lang.RuntimeException"]
    namespace IRepository {
        class RepositoryException
        class ITransactionRepository {
            <<interface>>
            +begin()
            +rollback()
            +commit()
        }
        class IExempleRepository {
            <<interface>>
            +get(id, transaction) ExempleEntity
            +getAll(transaction) List~ExempleEntity~
            +create(item, transaction) String
            +update(item, transaction) String
            +drop(id, transaction)
            +drop(item, transaction)
        }
    }
    namespace Entity {
        class ExempleEntity
    }
    namespace RepositoryHibernateImpl {
        class TransactionRepositoryHibernateImpl
        class ExempleRepositoryHibernateImpl
    }
    RepositoryException --|> RuntimeException
    ITransactionRepository ..> RepositoryException
    IExempleRepository ..> ITransactionRepository
    IExempleRepository ..> ExempleEntity
    TransactionRepositoryHibernateImpl ..|> ITransactionRepository
    ExempleRepositoryHibernateImpl ..|> IExempleRepository
    ExempleRepositoryHibernateImpl ..> TransactionRepositoryHibernateImpl
    ExempleRepositoryHibernateImpl ..> ExempleEntity
```

## 10. Limites et évolutions prévues

| Limite | Conséquence | Évolution |
|---|---|---|
| Lecture par `getAll` seulement | Le service lit tout et découpe en mémoire (`09-architecture-api-bff.md`, section 7.5) | Lecture paginée, comptage, critères dans la DAL (`09`, section 16, question 1) |
| Aucune contrainte de multiplicité en base | Une colonne obligatoire dans le PIM accepte `null` | La règle du service la vérifie |
| `orm.xml` à la place du `hbm.xml` du module (section 6) | Écart entre le simulateur et le module | À porter dans `GenerateHibernateMapping` |
| Une date en `java.time.LocalDate` à la place du `java.util.Date` de JavaDesigner (section 1) | Écart entre le simulateur et le module | À porter dans `SetupEntityModel` (type Java de `EDate`) |
| n-n à opposée non navigable (section 6.3) | Écart entre le simulateur et le module | À porter dans `GenerateHibernateMapping` |
| Composition monovaluée en `one-to-one` avec suppression des orphelins (section 6.3) | Écart entre le simulateur et le module | À porter dans `GenerateHibernateMapping` |
| Pas de verrouillage optimiste | La dernière écriture l'emporte | Prévu plus tard |

## 11. Variables des gabarits

Les gabarits `template/dal/` suivent la syntaxe de `02-pim-vers-code.md`, section 11.2, et
un manifeste de même forme (section 11.1), dont `sortie` est relative au projet
`<domaine>-dal`. Le générateur **calcule** les valeurs ci-dessous (tri des imports, noms de
colonnes, cas d'association) ; les gabarits ne font que les placer. Une variable qui manque
est un défaut du gabarit.

**Domaine**

| Variable | Valeur | Ex. |
|---|---|---|
| `domaine`, `paquetDomaine` | `<domaine>` ; sans tiret | `catalog` |
| `fichierModele` | Nom du fichier du modèle (`sources.xmi`), qui porte le PIM de la DAL | `ReverseFront.xmi` |
| `racineEntity`, `racineDal`, `racineDalimpl` | Les racines de `code.paquetsDal` | `org.mathouic.labs.entity` |
| `dossierEntity`, `dossierDal`, `dossierDalimpl` | Les mêmes, en dossiers | `org/mathouic/labs/entity` |
| `classes` | Une par classe `PimClassType`, dans l'ordre du XMI (packages, puis classes) | |
| `packages` | Une par package qui contient au moins une classe : `chemin` et sa liste `classes` | |
| `associationsNN` | Une par extrémité n-n non `inverse` : `Source`, `Cible` (noms des classes), `Role` (nom de l'extrémité, première lettre en majuscule) | `Catalogue`, `Produit`, `Reference` |
| `importsTest` | Les imports de `MappingTest`, triés (section 9) : `org.hibernate.SessionFactory`, `org.hibernate.cfg.Configuration`, `org.junit.jupiter.api.AfterAll`, `BeforeAll`, `Test`, `ITransactionRepository`, chaque `<C>Entity` et chaque `<C>RepositoryHibernateImpl` (qui n'est pas dans la racine `dalimpl`) | |

**Classe** (élément de `classes`)

| Variable | Valeur | Ex. |
|---|---|---|
| `Classe`, `classe` | Nom de la classe ; première lettre en minuscule | `Produit`, `produit` |
| `chemin`, `dossier` | Chemin dans le PIM ; en dossiers | `catalog.gnl`, `catalog/gnl` |
| `table` | `Classe` | `Produit` |
| `paquetEntity`, `paquetDal`, `paquetDalimpl` | `<racine>.<chemin>` | `org.mathouic.labs.entity.catalog.gnl` |
| `importsEntity`, `importsInterface`, `importsImpl` | Listes triées (section 9), chaque élément `{ importe }` ; `importsEntity` : `java.util.ArrayList` et `java.util.List` (une collection), `java.time.LocalDate` (une date), les entités cibles d'un autre paquet ; `importsInterface` : `java.util.List`, `ITransactionRepository`, `<C>Entity` ; `importsImpl` : `java.util.List`, `org.hibernate.HibernateException`, `org.hibernate.Session`, `ITransactionRepository`, `RepositoryException`, `I<C>Repository`, `TransactionRepositoryHibernateImpl`, `<C>Entity` | `java.util.List` |
| `aImportsEntity` | `importsEntity` n'est pas vide | vrai / faux |
| `proprietes` | `id`, puis les attributs, puis les extrémités navigables (Java) | |
| `attributs` | Les attributs, sans `id` (mapping) | |
| `associations` | Les extrémités navigables (mapping) | |

**Propriété** (élément de `proprietes`) : `nom`, `Nom`, `typeJava` (`String`, `int`,
`List<VarianteEntity>`…), `initialisation` (vide, ou ` = new ArrayList<VarianteEntity> ()`),
`prefixeGetter` (`get` ou `is`).

**Attribut** (élément de `attributs`) : `nom`, `monovalue` ou `multivalue` ; pour un attribut multivalué : `tableElements`
(`<Table>_<attribut>`), `cle` (`<Table>_id`).

**Association** (élément de `associations`) : `nom`, `classeCible` (nom qualifié de
l'entité cible), `composition` (cascade et suppression des orphelins), et **un** des
booléens :

| Booléen | Autres variables |
|---|---|
| `manyToOne` | `colonne` (`<r>_id`) ; extrémité monovaluée **non** composée |
| `oneToOne` | `colonne` (`<r>_id`) ; extrémité monovaluée composée (`composition` toujours vrai) |
| `oneToMany` | `inverse` ; sinon `cle` ; si `inverse`, `mappedBy` (nom de l'extrémité opposée) |
| `manyToMany` | `inverse` ; sinon `tableJointure`, `cle`, `colonneCible` ; si `inverse`, `mappedBy` |
