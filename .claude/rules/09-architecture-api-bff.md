# Architecture du serveur : API exposée et BLL de type BFF

> Statut : 2026-12-01 (étape 4 : skill `refresh-bll`, variables en section 17 ; étape 4 bis : le
> mock dans le module `service-mock`, section 10). Cette règle explique l'architecture **côté serveur** du passage
> « requête HTTP du front → traitement » : une **API exposée** (Spring), mince, qui confie
> le traitement à une **BLL de type BFF** (*Backend For Frontend*), dont les composants
> s'appellent **Service**, et qui s'appuie sur la **DAL générée** du domaine. Elle porte
> le **pourquoi** et les **invariants**. Les routes, leurs corps et leurs réponses sont
> définis par `02-pim-vers-code.md`, section 8 : la section 5 ne fait que les rattacher
> aux opérations du service. La DAL est décrite par `12-architecture-dal.md` : cette
> règle s'en sert sans la changer. Les points encore ouverts sont marqués « *(à confirmer)* » et repris en
> section 16.

**Notation.** `<X>` désigne une ressource : le nom générique, utilisé à la place du nom
réel. Tous les noms de la règle sont bâtis sur lui : `<X>Controller`, `I<X>Service`,
`<X>Service`, `I<X>Repository`, `<X>Entity`… `<xs>` est son pluriel, segment des chemins
d'API (`/api/<xs>`). `<Y>` désigne une autre entité, liée à `<X>` par une association. Un nom réel n'apparaît que comme **exemple**, marqué « ex. », ou dans
les diagrammes, tracés sur la ressource `Exemple` (comme ceux de `12-architecture-dal.md`).

## 1. Objet et périmètre

Le front (`04-architecture-front.md`) parle au serveur par les ApiProxy de ses
fonctionnalités, selon les besoins d'API que le PIM fait naître (`02-pim-vers-code.md`,
section 8). Côté serveur, une requête traverse, pour une ressource `<X>` :

```text
ApiProxy du front ──HTTP──▶ <X>Controller ──▶ I<X>Service
                             (API exposée)         │
                                ┌──────────────────┴──────────────────┐
                                ▼                                     ▼
                         <X>ServiceMock                          <X>Service
                         (tester le front, en mémoire)           (production)
                                                                 ├─ <X>ServiceBusinessRule
                                                                 ├─ <X>Mapper
                                                                 └─ DAL : ITransactionRepository,
                                                                          I<X>Repository, <X>Entity
```

- **L'API exposée** ne fait que de l'HTTP : elle lit la requête, appelle **une** opération
  du service, traduit le résultat en réponse. Elle ne décide de rien.
- **Le service (BFF)** traite la requête. Il parle le **langage du front** : ses DTO ont la
  forme exacte des corps de `02-pim-vers-code.md`, section 8, taillés pour les écrans du
  PIM front (liste, fiche, formulaire, recherche), jamais celle de la persistance.
- **La DAL** parle le langage de la base : le PIM de la DAL. Le PIM du front et celui de
  la DAL ne sont **pas reliés** : la traduction entre les deux est le travail du
  **mapper** du service. Le nom d'une classe de la DAL peut donc différer de celui de la
  ressource (ex. la ressource `Product` et l'entité `ProduitEntity`) ; la règle les note
  tous deux `<X>`.
- Le **contrat** `I<X>Service` a deux implémentations interchangeables, choisies au
  démarrage par la configuration Spring (section 11) : le **mock**, pour tester le front, et
  le **service de production**.

## 2. Stack technique

| Domaine | Choix |
|---|---|
| Langage, build | Java 21, Maven |
| API exposée | Spring Boot 4.1 (`spring-boot-starter-webmvc`, Jackson 3) |
| Injection | Spring IoC (le contexte de l'application Spring Boot) |
| DAL | La DAL du domaine : Hibernate ORM 7, générée depuis le PIM de la DAL (skill `refresh-dal`, `12-architecture-dal.md`) |
| Mock | En mémoire, jeu de données `service-mock/data/*.json` (skill `refresh-backend-mock`) |

## 3. Projet d'un domaine

**Une application serveur par domaine** (`<<Domain>>` du PIM front) : elle ne sert que les
ressources de ce domaine et ne dépend jamais d'un autre domaine (même règle que
`projets-separes` côté front, `04-architecture-front.md`, section 3).

**Une ressource `<X>`** par entité (`<<Feature>>`) qui a un écran, et une par classe
**agrégée** par un `<<Form>>` ou un `<<Search>>` (référence) ; deux classes de même pluriel
sont une seule ressource, leurs champs s'unissent (comme le mock, `refresh-backend-mock`,
section 3.1). `<X>` est le nom de la `<<Feature>>` si la ressource en est une, sinon celui
de la classe agrégée (par un `<<Form>>` d'abord, à défaut par un `<<Search>>`). Les
**filtres enregistrés** d'une entité sont une sous-ressource (`/api/<xs>/filtres`) servie
par la même ressource. Une opération n'existe que si l'écran qui l'utilise existe
(`02-pim-vers-code.md`, section 3.1).

Projet Maven multi-module `<domaine>-backend/` ; paquet Java racine
`<paquetBackend>.<paquetDomaine>` (`code.paquetBackend` de `generation.conf`, puis le
domaine sans tiret : `org.mathouic.labs.serv.catalog`) ; les DTO dans son sous-paquet `dto`,
les mappers dans `mapper` (`10-mapper.md`, section 2.1) :

| Module | Contenu | Dépend de |
|---|---|---|
| `service` | Le contrat : `I<X>Service`, les DTO, les exceptions, `<X>ConventionValidator` | JDK seul |
| `service-mock` | `<X>ServiceMock`, son stockage en mémoire (`MockStore`) et son jeu de données (`data/`) | `service` |
| `service-dal` | `<X>Service`, `<X>ServiceBusinessRule(Base)`, `<X>Mapper` | `service`, la DAL du domaine |
| `api` | `<X>Controller`, `ApiErrors`, `ApiRequestLog`, l'application Spring Boot, la configuration Spring | `service`, `service-mock`, `service-dal`, la DAL |

Un module ne voit que ce qu'il déclare : une dépendance interdite (section 13) est refusée
**par le build**, comme `npm run deps` côté front.

**Paquets Java** (`<racine>` = `<paquetBackend>.<paquetDomaine>`) :

| Paquet | Module | Contenu |
|---|---|---|
| `<racine>` | `service` | `I<X>Service`, les exceptions, `<X>ConventionValidator` |
| `<racine>.dto` | `service` | Les DTO (section 5) |
| `<racine>.mapper` | `service-dal` | `<X>Mapper`, `MapperConversions` (`10-mapper.md`) |
| `<racine>.mock` | `service-mock` | `<X>ServiceMock`, `<X>Record`, `<X>MockSearchFilter`, `MockStore`, `MockCollection`, `MockDataReader` |
| `<racine>.service` | `service-dal` | `<X>Service`, `<X>ServiceBusinessRule(Base)`, `<X>SearchFilter`, `PageSlice` |
| `<racine>.api` | `api` | `<X>Controller`, `ApiErrors`, `ApiRequestLog`, `BackendApplication` |
| `<racine>.api.config` | `api` | `ProductionConfiguration`, `MockConfiguration` (section 11) |

**Coordonnées Maven** : `groupId` = `code.groupIdBackend` de `generation.conf` ; le projet
parent `<domaine>-backend` (parent `spring-boot-starter-parent`) et ses modules
`<domaine>-service`, `<domaine>-service-mock`, `<domaine>-service-dal`, `<domaine>-api`, en
`0.1.0-SNAPSHOT`. **La DAL du domaine** est `code.groupIdDal:<domaine>-dal:0.1.0-SNAPSHOT`
(`12-architecture-dal.md`, section 4.2), installée dans le dépôt Maven local par `mvn install`
dans `<domaine>-dal` ; le parent fixe `hibernate.version` sur celle de la DAL, à la place de
celle que gère Spring Boot.

## 4. Les classes et leur rôle

| Classe | Module | Rôle |
|---|---|---|
| `<X>Controller` | `api` | L'**exposition des API du BFF** : un `@RestController` ; une route de `02-pim-vers-code.md`, section 8 → une opération du service |
| `I<X>Service` | `service` | Le contrat du BFF : une opération par besoin d'API (section 5) |
| `<X>ConventionValidator` | `service` | Les contrôles **de convention** déduits du PIM front, sur les DTO, sans base (section 8) ; partagé par le mock et la production |
| `<X>ServiceMock` | `service-mock` | Implémentation **uniquement pour tester le front** : en mémoire, sans base (section 10) |
| `<X>Service` | `service-dal` | Le **service de production** : ouvre la transaction, appelle repositories, règles et mapper, dans un ordre fixé (section 7) |
| `<X>ServiceBusinessRule` | `service-dal` | Les **règles métier** : vérifie la demande, ou exécute un traitement, sur l'objet transient (le DTO) et l'objet persistant (l'entité telle qu'en base) ; peut lire la base (reçoit la transaction) (section 8) |
| `<X>Mapper` | `service-dal` | Les deux transformations : `mapDto2Entity`, d'un DTO (**transient**) vers une `<X>Entity` (**persistant**), et `mapEntity2Dto`, l'inverse, pour la réponse HTTP ; reçoit la transaction ; généré depuis le fichier de correspondance (section 9, `10-mapper.md`) |
| DAL : `ITransactionRepository`, `I<X>Repository`, `<X>Entity`, `TransactionRepositoryHibernateImpl`, `<X>RepositoryHibernateImpl` | DAL du domaine | Générée depuis le PIM de la DAL (`12-architecture-dal.md`) ; inchangée |

La correspondance entre une ressource `<X>` et sa classe de la DAL est écrite par l'analyste
dans un **fichier de correspondance** (`XMI/correspondances/`), d'où naît le mapper
(`10-mapper.md`) ; ce que le fichier ne peut pas dire est écrit à la main dans le service et
ses règles (`10-mapper.md`, section 7).

Le schéma ci-dessous résume les sections 4 à 9, sur l'exemple de la ressource `Exemple` :

```mermaid
classDiagram
    direction LR
    class ExempleController
    class IExempleService {
        <<interface>>
    }
    class ExempleConventionValidator
    class ExempleServiceMock
    class ExempleService
    class ExempleServiceBusinessRuleBase {
        <<abstract>>
    }
    class ExempleServiceBusinessRule
    class ExempleMapper {
        +mapDto2Entity(dto, entity, tx)
        +mapEntity2Dto(entity, tx)
    }
    class ITransactionRepository {
        <<interface>>
    }
    class IExempleRepository {
        <<interface>>
    }
    class TransactionRepositoryHibernateImpl
    class ExempleRepositoryHibernateImpl
    ExempleController --> "1" IExempleService : service
    ExempleServiceMock ..|> IExempleService
    ExempleService ..|> IExempleService
    ExempleServiceMock ..> ExempleConventionValidator
    ExempleServiceBusinessRuleBase ..> ExempleConventionValidator
    ExempleServiceBusinessRule --|> ExempleServiceBusinessRuleBase
    ExempleService --> "1" ExempleServiceBusinessRule : rules
    ExempleService --> "1" ExempleMapper : mapper
    ExempleService --> "1" IExempleRepository : exempleRepository
    ExempleService ..> ITransactionRepository
    ExempleServiceBusinessRule ..> IExempleRepository
    ExempleMapper ..> IExempleRepository
    IExempleRepository ..> ITransactionRepository : use
    TransactionRepositoryHibernateImpl ..|> ITransactionRepository
    ExempleRepositoryHibernateImpl ..|> IExempleRepository
```

- `<X>Service → I<X>Repository` est une **association**, pas une composition : le
  repository est un singleton partagé, injecté par Spring ; le service ne gère pas sa vie.
- Le service **dépend** de `ITransactionRepository` sans la garder : il en demande une
  neuve à chaque opération (section 7).
- Règles et mapper peuvent recevoir d'autres repositories (celui d'une référence) ; le
  schéma n'en montre qu'un.

## 5. Le contrat : `I<X>Service`, DTO et exceptions

Une opération par besoin d'API, **du même nom** dans le contrôleur et dans le service :

| Route (`02-pim-vers-code.md`, section 8) | Opération du service | Succès |
|---|---|---|
| `GET /api/<xs>?page={n}&taille={t}` | `<X>PageDto get<X>Page(int page, int size)` | `200` |
| `POST /api/<xs>/recherche?page={n}&taille={t}` | `<X>PageDto search<X>Page(int page, int size, <X>SearchDto search)` | `200` |
| `GET /api/<xs>/{id}` | `<X>Dto get<X>(String id)` | `200` |
| `POST /api/<xs>`, `id` du corps `null` | `<X>Dto create<X>(<X>InputDto input)` | `201` |
| `POST /api/<xs>`, `id` du corps renseigné | `<X>Dto update<X>(<X>InputDto input)` | `200` |
| `DELETE /api/<xs>/{id}` | `void delete<X>(String id)` | `204` |
| `GET /api/<xs>` (ressource qui est une référence) | `List<<X>OptionDto> get<X>Options()`, triées par libellé | `200` |
| `GET /api/<xs>/filtres` | `List<<X>SavedFilterDto> get<X>SavedFilters()`, triés par nom | `200` |
| `GET /api/<xs>/filtres/{id}` | `<X>SavedFilterDto get<X>Filter(String id)` | `200` |
| `POST /api/<xs>/filtres` | `<X>SavedFilterDto save<X>Filter(<X>FilterInputDto input)` | `201` |

Le front a un seul `get<X>Page` (le `GET`, ou le `POST …/recherche` quand la feature a une
recherche) et un seul `save<X>` : un `POST`, l'identité dans le corps (`02-pim-vers-code.md`,
section 8). Le serveur en fait une opération **par intention** (`search<X>Page`,
`create<X>`, `update<X>`) : chaque opération a ses paramètres, sa séquence et sa règle
métier.

**DTO** (module `service`) : des `record` Java immuables, à la forme **exacte** des corps de
`02-pim-vers-code.md`, section 8 (mêmes noms de champs que les types du front) :

| DTO | Contenu |
|---|---|
| `<X>ItemDto` | Une ligne de liste : les attributs du `<<List>>` (donnée calculée comprise) |
| `<X>PageDto` | `items`, `page`, `size`, `totalItems`, `totalPages` (≥ 1) |
| `<X>Dto` | Une occurrence lue ou enregistrée : union des attributs du `<<Detail>>` et du `<<Form>>`, `<rôle>Id`, compositions, données calculées |
| `<X>InputDto` | Le corps du `POST` d'enregistrement : `id` (`null` pour une création), attributs du `<<Form>>`, `<rôle>Id`, compositions |
| `<X>OptionDto` | `id` et les attributs de la référence |
| `<X>SearchDto` | `{ filterId, criteria }` |
| `<X>CriterionDto` | `{ String attribute, String operator, List<Object> values }` (`08-vue-search.md`, section 3) : l'opérateur et le type des valeurs sont contrôlés par le validateur (section 8), pas par Jackson |
| `<X>SavedFilterDto`, `<X>FilterInputDto` | `{ id, name, criteria }` ; `{ name, criteria }` |

Types Java des champs : `String` pour un texte et toute identité ; `Long`, `Double`,
`Boolean` pour un nombre ou un booléen (types objet : `null` possible pour `0..1`) ; une
**date** reste une `String` `AAAA-MM-JJ` dans le DTO, convertie par le mapper
(`10-mapper.md`, section 6). Une composition du `<<Form>>` est un `<Partie>Dto` (ou une
`List<<Partie>Dto>`), à l'entrée comme à la sortie : `id` si la partie a une identité, puis
ses attributs.

**Ordre des composants** d'un `record` (le mapper le construit par son constructeur) :
`id` d'abord ; puis les attributs de la classe d'écran source dans l'ordre du XMI (pour
`<X>Dto` : ceux du `<<Detail>>`, puis ceux du `<<Form>>` qui manquent ; pour `<X>InputDto` :
ceux du `<<Form>>` ; pour `<X>OptionDto` : ceux de la référence) ; puis un `<rôle>Id` par
agrégation du `<<Form>>` qui manque, puis un `<rôle>` par composition, dans l'ordre du XMI.
Ex. `ProductItemDto(id, name, category, categoryId)`, `ProductDto(id, name, categoryId,
category)`, `ProductInputDto(id, name, categoryId)`.

**Exceptions** (module `service`), non contrôlées : `ServiceException` (abstraite), et ses
formes, que l'API traduit en statut (section 12) ; le vocabulaire des erreurs, de la DAL au
front, est celui de `13-exceptions.md` :

| Exception | Sens |
|---|---|
| `InvalidServiceException(message, errors)` | La demande est refusée : `errors` associe un champ à sa raison, en français. Clés : le nom du champ du DTO (ex. `name`, `categoryId`), `criteria[<rang>]`, et pour la page les noms de l'adresse (`page`, `taille`) ; le front range chaque raison sous le champ de même nom |
| `NotFoundServiceException(message)` | L'occurrence demandée n'existe pas |
| `NotImplementedServiceException(message)` | Le service de **production** ne sait pas encore réaliser cette opération du contrat (ex. `save<X>Filter` tant que la DAL n'a pas d'entité pour les filtres enregistrés, section 16, question 2) ; le mock, qui réalise tout le contrat, ne la lève jamais |

**Réservées**, non créées tant que leur cause n'existe pas : un accès refusé (`403`, avec
l'authentification) et un conflit (`409`, avec le verrouillage optimiste)
(`13-exceptions.md`, section 4.1).

Invariants du contrat :

- Aucun type HTTP, Spring, Hibernate ni `<X>Entity` dans le module `service`.
- Une absence est une `NotFoundServiceException`, **jamais** `null` ; une liste vide est
  `[]`.
- Toute autre erreur (persistance : `RepositoryException`) **remonte telle quelle**.

## 6. L'API exposée : `<X>Controller`

- Un `@RestController` par ressource, `@RequestMapping("/api/<xs>")`.
- Il reçoit `I<X>Service` du contexte Spring IoC (section 11) : il ne connaît **aucune**
  implémentation, et ne sait pas s'il parle au mock ou à la production.
- Pour chaque route : lire les paramètres et le corps (JSON → DTO, par Jackson), appeler
  **une** opération du service, rendre le résultat avec le statut de succès de la section 5.
- Paramètres de page : `@RequestParam(name = "page", defaultValue = "1")`,
  `@RequestParam(name = "taille", defaultValue = "5")` (un `GET` sans paramètres rend la
  page 1 de taille 5, comme le mock).
- **Création et modification sur le même `POST`** : un **seul** `@PostMapping` ; il lit
  l'`id` du corps : `null`, il appelle `create<X>` (réponse `201`) ; renseigné, `update<X>`
  (réponse `200`). C'est une traduction HTTP, pas une décision : le service ne reçoit que
  l'intention.
- **Liste et options sur le même chemin** (une ressource à la fois entité et référence) :
  un **seul** `@GetMapping` (deux sur le même chemin seraient refusés au démarrage,
  « Ambiguous mapping ») ; avec `page` ou `taille`, il appelle `get<X>Page`, sans les deux,
  `get<X>Options` (`02-pim-vers-code.md`, section 8, à confirmer avec l'API).
- Il ne valide rien d'autre que la **lisibilité** de la requête (un paramètre qui n'est pas
  un entier, un corps JSON illisible) ; toute autre décision est au service.
- `ApiErrors` (`@RestControllerAdvice`) traduit les exceptions en réponses (section 12) ;
  `ApiRequestLog` journalise une ligne par requête.

## 7. Le service de production : `<X>Service`

### 7.1 L'ordre d'une opération

Chaque opération suit le même ordre : la séquence est **industrialisée**, la validation est
toujours au même endroit.

| # | Étape | Pourquoi |
|---|---|---|
| 1 | Demander au contexte Spring IoC une transaction **neuve** (`ITransactionRepository`, prototype), puis `begin()` | Une opération = une unité de travail ; une transaction porte sa session Hibernate, elle n'est jamais partagée |
| 2 | Si la demande change une association **portée par une autre entité** `<Y>` dans la DAL : mettre à jour **d'abord** `<Y>`, par la même séquence (étapes 3 à 6 : lire, valider, appliquer, enregistrer) ; pour une **création**, après la création de `<X>` (étape 6), qui doit être persistante pour entrer dans `<Y>` (section 7.6) | Pas d'interdépendance entre entités : le mapper de `<X>` ne touche pas `<Y>` (section 7.3) |
| 3 | Si l'opération porte sur une occurrence existante (modification, suppression, lecture d'une fiche) : obtenir l'**objet persistant** par le repository (`I<X>Repository.get(id, tx)`) | La règle doit voir l'occurrence telle qu'elle est en base ; une absence est un `404` |
| 4 | `<X>ServiceBusinessRule.valid<Opération>(…, tx)` : contrôles de convention, puis règles métier, sur l'**objet transient** (le DTO, ou les paramètres) **et** l'objet persistant ; ou exécution du traitement | Une règle peut lire la base (ex. le montant d'une ristourne dépend d'une chaîne délégataire paramétrée en base), d'où la transaction ; un refus lève **une** `InvalidServiceException` qui réunit toutes les erreurs |
| 5 | Si la requête porte un DTO : `<X>Mapper.mapDto2Entity(dto, entity, tx)` l'applique à l'objet persistant (une entité neuve pour une création) | Le DTO n'est appliqué qu'une fois la demande validée ; seuls les champs et les associations **portés par `<X>Entity`** sont touchés |
| 6 | Appeler le repository capable d'exécuter la commande demandée (`create`, `update`, `drop`, `getAll`), avec la transaction | Seule la DAL touche la base |
| 7 | `<X>Mapper.mapEntity2Dto(entity, tx)` transforme chaque entité rendue en DTO | **Avant** `commit()` : la session est encore ouverte, les associations chargées à la demande restent lisibles |
| 8 | `commit()` ; sur **toute** exception des étapes 2 à 7 : `rollback()`, puis relance | Une écriture est tout ou rien, entités liées comprises (l'étape 2 est dans la même transaction) ; une lecture ferme aussi sa session |
| 9 | Rendre le DTO au contrôleur | Aucune `<X>Entity` ne sort du service |

Les étapes sans objet sont sautées : une lecture de page n'a ni association à mettre à jour
(étape 2), ni objet persistant à lire (étape 3), ni DTO à appliquer (étape 5) ; une
création n'a pas d'objet persistant à lire.

**La transaction est explicite, et c'est voulu** : `begin()`, `commit()` et `rollback()`
sont écrits dans chaque opération, jamais cachés par un mécanisme (annotation,
intercepteur, méthode d'enrobage). L'ouverture et la fermeture d'une transaction sont un
élément important de la programmation, que le développeur doit voir.

Ce que la DAL ne fait pas, et que le service fait donc lui-même :

- **Absence** : `get(id)` rend `null` pour un identifiant inconnu, et `drop(id)` ignore un
  identifiant inconnu. Pour `get<X>`, `update<X>` et `delete<X>`, l'objet persistant lu à
  l'étape 3 est donc vérifié : `null` lève `NotFoundServiceException` (`404`,
  `02-pim-vers-code.md`, section 8). Une modification applique le DTO **dans** l'entité lue
  (section 9).
- **Fin de transaction** : `rollback()` après un `commit()` en échec ne fait rien (la
  session est déjà fermée) ; un `rollback()` qui lève ne doit pas masquer l'exception
  d'origine : il lui est ajouté en exception supprimée.

Ce qui s'écrit, pour une opération de lecture :

```java
public <X>PageDto get<X>Page(int page, int size) {
    ITransactionRepository transaction = transactions.get();         // 1. neuve (prototype)
    transaction.begin();
    try {
        rules.validGet<X>Page(page, size, transaction);              // 4. règles
        List<<X>Entity> all = <x>Repository.getAll(transaction);     // 6. DAL (7.5)
        List<<X>ItemDto> items = new ArrayList<>();
        for (<X>Entity entity : PageSlice.of(all, page, size)) {     // la page demandée
            items.add(mapper.mapEntity2Item(entity, transaction));   // 7. avant commit
        }
        <X>PageDto result = new <X>PageDto(items, page, size, all.size(),
                PageSlice.totalPages(all.size(), size));
        transaction.commit();                                        // 8.
        return result;                                               // 9.
    } catch (RuntimeException | Error failure) {
        try {
            transaction.rollback();
        } catch (RuntimeException rollbackFailure) {
            failure.addSuppressed(rollbackFailure);
        }
        throw failure;
    }
}
```

`PageSlice` (module `service-dal`, généré) découpe une liste : décalage
`(long) (page - 1) * size`, une page au-delà de la dernière rend une liste vide ;
`totalPages(total, size)` vaut `max(1, Math.ceilDiv(total, size))`.

### 7.2 Séquence : lecture d'une page

Sur l'exemple de la ressource `Exemple` : `GET /api/exemples?page=2&taille=50`, profil de
production.

```mermaid
sequenceDiagram
    participant S as Spring (moteur web)
    participant C as ExempleController
    participant IoC as Contexte Spring IoC
    participant Svc as ExempleService
    participant Tx as tx (TransactionRepositoryHibernateImpl)
    participant R as ExempleServiceBusinessRule
    participant Repo as IExempleRepository
    participant M as ExempleMapper
    S->>C: getExemplePage(2, 50)
    Note over C,IoC: service obtenu de IoC (singleton) : ExempleService ou ExempleServiceMock
    C->>Svc: getExemplePage(2, 50)
    Svc->>IoC: transactions.get()
    IoC-->>Svc: tx (prototype : créée)
    Svc->>Tx: begin()
    Svc->>R: validGetExemplePage(2, 50, tx)
    R-->>Svc: (aucune exception : valide)
    Note over Svc,Repo: repository obtenu de IoC (singleton)
    Svc->>Repo: getAll(tx)
    Repo-->>Svc: entities
    loop pour chaque entité de la page
        Svc->>M: mapEntity2Item(entity, tx)
        M-->>Svc: itemDto
    end
    Svc->>Tx: commit()
    Svc-->>C: ExemplePageDto
    C-->>S: 200 + JSON
```

### 7.3 Séquence : modification, le DTO appliqué à l'objet persistant

Sur l'exemple de la ressource `Exemple` : `POST /api/exemples`, corps `{ id, groupeId, … }`
(l'`id` est renseigné : c'est une modification). Cette séquence met en évidence le mapper
DTO → Entity : la règle voit l'objet transient (`dto`) et l'objet persistant (`entity`, tel
qu'en base), puis le mapper applique le DTO à l'entité.

**Pas d'interdépendance entre entités.** Dans l'exemple, un `Exemple` appartient à un
`Groupe`, mais la DAL porte l'association du côté du groupe (`GroupeEntity.exemples`, la
liste de ses exemples), et `ExempleEntity` ne connaît pas son groupe (ex. une catégorie et
la liste de ses produits). Le mapper de `Exemple` ne touche donc pas au groupe : changer de
groupe est une mise à jour **préalable** du groupe (étape 2 de la section 7.1), par la même
séquence (lire, valider, appliquer, enregistrer) — retirer l'exemple de la liste de
l'ancien groupe, l'ajouter à celle du nouveau —, dans la **même transaction**. Puis vient la
mise à jour de l'exemple lui-même.

```mermaid
sequenceDiagram
    participant S as Spring (moteur web)
    participant C as ExempleController
    participant IoC as Contexte Spring IoC
    participant Svc as ExempleService
    participant Tx as tx (TransactionRepositoryHibernateImpl)
    participant R as ExempleServiceBusinessRule
    participant RepoG as IGroupeRepository
    participant Repo as IExempleRepository
    participant M as ExempleMapper
    S->>C: POST /api/exemples { id, groupeId, … }
    Note over C,IoC: service obtenu de IoC (singleton) ; id renseigné : modification
    C->>Svc: updateExemple(dto)
    Svc->>IoC: transactions.get()
    IoC-->>Svc: tx (prototype : créée)
    Svc->>Tx: begin()
    opt étape 2 : la demande change de groupe (association portée par Groupe)
        Svc->>RepoG: lire l'ancien groupe et le nouveau (dto.groupeId), tx
        RepoG-->>Svc: ancien, nouveau (objets persistants)
        Note over Svc,R: règle, puis le service (écrit à la main, pas le mapper) : retirer l'exemple de ancien.exemples, l'ajouter à nouveau.exemples
        Svc->>RepoG: update(ancien, tx), update(nouveau, tx)
    end
    Note over Svc,Repo: repository obtenu de IoC (singleton)
    Svc->>Repo: get(dto.id, tx)
    Repo-->>Svc: entity (objet persistant)
    Svc->>R: validUpdateExemple(dto, entity, tx)
    R-->>Svc: (aucune exception : valide)
    Svc->>M: mapDto2Entity(dto, entity, tx)
    M-->>Svc: entity modifiée
    Svc->>Repo: update(entity, tx)
    Repo-->>Svc: id
    Svc->>M: mapEntity2Dto(entity, tx)
    M-->>Svc: ExempleDto
    Svc->>Tx: commit()
    Svc-->>C: ExempleDto
    C-->>S: 200 + JSON
```

### 7.4 Séquence : création refusée, puis échec de persistance

Sur l'exemple de la ressource `Exemple` : `POST /api/exemples`, corps `{ id: null, … }`.
Une création n'a pas d'objet persistant à lire : la règle ne voit que le DTO, et le mapper
crée l'entité.

```mermaid
sequenceDiagram
    participant S as Spring (moteur web)
    participant C as ExempleController
    participant IoC as Contexte Spring IoC
    participant Svc as ExempleService
    participant Tx as tx
    participant R as ExempleServiceBusinessRule
    participant M as ExempleMapper
    participant Repo as IExempleRepository
    participant E as ApiErrors
    S->>C: POST /api/exemples { id: null, … }
    C->>Svc: createExemple(dto)
    Svc->>IoC: transactions.get()
    IoC-->>Svc: tx (prototype : créée)
    Svc->>Tx: begin()
    Svc->>R: validCreateExemple(dto, tx)
    alt règle refusée
        R-->>Svc: InvalidServiceException(errors)
        Svc->>Tx: rollback()
        Svc-->>E: InvalidServiceException
        E-->>S: 400 { message, errors }
    else règle acceptée
        Svc->>M: mapDto2Entity(dto, tx)
        M-->>Svc: entity (ExempleEntity, transient)
        Svc->>Repo: create(entity, tx)
        alt échec de la base
            Repo-->>Svc: RepositoryException
            Svc->>Tx: rollback()
            Svc-->>E: RepositoryException
            E-->>S: 500 { message }
        else succès
            Svc->>M: mapEntity2Dto(entity, tx)
            M-->>Svc: ExempleDto
            Svc->>Tx: commit()
            Svc-->>C: ExempleDto
            C-->>S: 201 + JSON
        end
    end
```

### 7.5 Pagination, recherche et comptage

Pour lire une liste, la DAL n'offre que `getAll(transaction)` (`12-architecture-dal.md`,
section 3.4) : ni page, ni comptage, ni critère. **En attendant son évolution** :

- `get<X>Page` lit tout (`getAll`), découpe la page en mémoire (`PageSlice`), puis ne
  transforme que la page ;
- `search<X>Page` lit tout, transforme **toutes** les entités en `<X>ItemDto` (une
  recherche filtre les lignes de la liste, **données calculées comprises**, comme le mock),
  garde celles qui satisfont tous les critères (`08-vue-search.md`, section 2 ; les
  critères d'un filtre enregistré si `filterId` n'est pas nul), puis découpe la page.
  `totalItems` est la taille de la liste filtrée.

Une lecture paginée, un comptage et une recherche par critères dans la DAL
(`getAll(page, size, tx)`) sont une **évolution prévue** de MdaKitMathouic *(section 16)*.

Les critères sont appliqués aux `<X>ItemDto` par `<X>SearchFilter` (module `service-dal`,
généré) : mêmes comparaisons que le mock (`08-vue-search.md`, section 2), un critère qui n'est
pas un champ de la ligne (avertissement V16) ne retient que `notEquals`. Un `filterId` non nul
lève `NotImplementedServiceException` (section 16, question 2).

### 7.6 L'étape 2 déduite du fichier de correspondance

L'étape 2 (section 7.1) est écrite à la main dans `<X>Service`, mais le skill `refresh-bll` la
produit à la **première création** du fichier, quand le fichier de correspondance la dit sans
la nommer (décision du 2026-12-01) :

- **Repère** : dans le bloc `<C>Entity -> <X>Dto`, une remontée
  `(entity).<-<Y>.<rôle>.id -> (dto).<champ>` (`10-mapper.md`, section 5, B3), dont `<champ>`
  est un champ de `<X>InputDto` qu'aucune ligne du bloc `<X>InputDto -> <C>Entity` n'alimente
  (avertissement M13). Le champ désigne alors l'occurrence de `<Y>` qui porte l'association.
- **Création** : l'entité est d'abord **créée** (`create`), puis rangée dans le `<Y>` désigné
  (`get<Rôle>().add(entity)`, ou `set<Rôle>(entity)` si `<rôle>` est monovalué), qui est mis à
  jour (`update`). Une entité transiente ne peut pas entrer dans une collection sans cascade :
  c'est la seule opération où l'étape 2 vient **après** la commande de la DAL (vérifié sur H2,
  2026-12-01).
- **Modification** : l'ancien `<Y>` est retrouvé comme le fait la remontée du mapper (lecture de
  tous les `<Y>`, `find<Y>By<Rôle>`, section 16, question 8), le nouveau par
  `I<Y>Repository.get(<champ>)` ; s'ils diffèrent, l'entité quitte l'ancien et rejoint le
  nouveau, chacun mis à jour, avant que le mapper n'applique le DTO.
- **Suppression** : l'entité quitte l'ancien `<Y>` avant le `drop`.
- La règle (`validReferences`, section 8) a vérifié que `<champ>` désigne un `<Y>` existant ; si
  ce n'est pas le cas, le service lève un garde-fou `IllegalStateException` (`500`), comme le
  mapper.

Une association portée par l'autre entité que le fichier ne laisse pas repérer ainsi (aucune
remontée `.id`) n'a pas d'étape 2 produite : elle s'écrit à la main dans `<X>Service`.

## 8. Les contrôles et les règles métier

Trois classes, du plus général au plus propre au métier :

| Classe | Module, régime | Contenu |
|---|---|---|
| `<X>ConventionValidator` | `service`, généré | Les contrôles **de convention**, déduits du PIM front, sur les DTO seuls (sans base) : page et taille ≥ 1 ; champs obligatoires du `<<Form>>` (multiplicité `1`, chaîne non vide après `trim()`) et `<rôle>Id` obligatoire ; critères de recherche (attribut connu, opérateur permis pour son type, nombre et type des valeurs ; clé `criteria[<rang>]`) ; nom de filtre non vide. Une méthode par opération ; elle **ajoute** ses erreurs à une `Map<String, String>` reçue |
| `<X>ServiceBusinessRuleBase<E>` | `service-dal`, généré, abstraite | Pour chaque opération, `valid<Opération>(…, [E entity,] ITransactionRepository transaction)` : appelle le validateur, puis le corps `valid<Opération>Body(…, [entity,] transaction, errors)`, puis lève **une** `InvalidServiceException` si `errors` n'est pas vide. `E` est le type de l'entité de la DAL, que le générateur ne connaît pas |
| `<X>ServiceBusinessRule` | `service-dal`, écrit à la main | `extends <X>ServiceBusinessRuleBase<<X>Entity>` ; les **règles métier** (corps `valid<Opération>Body`) : ce que le PIM ne dit pas (unicité, cohérence entre champs, droits, traitements), et l'existence des références désignées |

- `valid<Opération>` reçoit les paramètres de l'opération (l'objet **transient** : le DTO,
  ou les paramètres d'une lecture), l'objet **persistant** quand l'opération porte sur une
  occurrence existante (lu par le repository, **non encore modifié** par le mapper), et la
  transaction (ex. `validGet<X>Page(page, size, tx)`, `validCreate<X>(dto, tx)`,
  `validUpdate<X>(dto, entity, tx)`, `validDelete<X>(id, entity, tx)`). Elle peut ainsi
  comparer la demande à l'état en base. Une demande acceptée ne lève rien ; un refus est
  l'exception.
- Une règle peut lire la base par les repositories, dans la transaction reçue. Elle
  n'ouvre, ne valide ni n'annule jamais la transaction : le service la pilote.
- **Toutes** les erreurs d'une demande sont réunies dans une seule exception (convention et
  métier), pour que le front les montre ensemble. Un `<rôle>Id` qui ne désigne rien est
  relevé par le corps de la règle (`errors[<rôle>Id]` : « … introuvable. ») ; le mapper,
  appelé ensuite, ne reçoit qu'une demande validée. S'il rencontre quand même une référence
  absente, c'est un défaut de la règle : son garde-fou lève une `IllegalStateException`
  (`500`, `10-mapper.md`, section 4).
- **Première création** de `<X>ServiceBusinessRule` (skill `refresh-bll`) : des corps vides
  (« Aucune règle métier : la demande est acceptée. »), sauf ceux de `validCreate<X>` et
  `validUpdate<X>`, qui appellent `validReferences` : pour chaque `<rôle>Id` de
  `<X>InputDto`, `errors[<rôle>Id]` = « `<Référence>` `<id>` introuvable. » si
  `I<Y>Repository.get` rend `null`. `<Y>`, la classe de la DAL de la référence, vient du
  fichier de correspondance : la cible d'une ligne A2, ou le conteneur de la remontée de
  l'étape 2 déduite (section 7.6). Les repositories lus sont reçus par le constructeur.
- Le message de l'`InvalidServiceException` est « La demande sur `<X>` est refusée. » : il ne
  sert qu'au journal.

## 9. Le mapper : `<X>Mapper`

Un seul mapper par ressource, avec les deux sens de transformation. Il est **généré** depuis
le fichier de correspondance de la ressource, qui dit, membre par membre, ce qui passe d'un
côté à l'autre : grammaire, formes, conversions, validation et code produit sont dans
`10-mapper.md`.

| Sens | Méthodes | Invariants |
|---|---|---|
| DTO → Entity | `<X>Entity mapDto2Entity(<X>InputDto dto, ITransactionRepository transaction)` (création : une entité neuve) ; `void mapDto2Entity(<X>InputDto dto, <X>Entity entity, ITransactionRepository transaction)` (modification : le DTO appliqué à l'objet persistant lu par le service) | Appelé **après** la règle : il ne reçoit qu'une demande validée ; il ne touche que les champs et les associations **portés par `<X>Entity`** (une association portée par une autre entité est mise à jour avant, section 7.1, étape 2) ; un `<rôle>Id` d'une association portée par `<X>Entity` devient l'entité référencée, lue par son repository dans la transaction ; une composition devient ses entités parties ; en modification, une collection en `all-delete-orphan` est vidée (`clear()`) puis remplie (`addAll()`), **jamais** remplacée ; l'`id` du DTO n'est jamais recopié sur l'entité (c'est celui de l'objet persistant) |
| Entity → DTO | `<X>Dto mapEntity2Dto(<X>Entity, ITransactionRepository)`, `<X>ItemDto mapEntity2Item(<X>Entity, ITransactionRepository)`, `<X>OptionDto mapEntity2Option(<X>Entity, ITransactionRepository)` | Remplit les **données calculées par le serveur** (`02-pim-vers-code.md`, section 2.2 : le libellé d'une référence) ; appelé **avant** `commit()` ; reçoit la transaction quand la donnée calculée demande une lecture (association non navigable depuis l'entité) |

- Le mapper est **sans état**, et ne connaît ni HTTP ni Spring.
- Un DTO est **transient** (il ne vit que le temps de la requête) ; une entité est
  **persistante** (gérée par la session de la transaction). Aucune entité ne sort du
  service, aucun DTO n'entre dans la DAL.
- Les noms et les formes diffèrent entre les deux PIM (ex. `name` ↔ `nom` ; une date
  `AAAA-MM-JJ` ↔ `java.time.LocalDate`, par `LocalDate.parse` et `toString`,
  `12-architecture-dal.md`, section 1) : la correspondance est écrite dans le fichier de
  correspondance, et nulle part ailleurs (`10-mapper.md`, section 6 pour les conversions).
- **Pas d'interdépendance entre entités.** Une association du PIM front peut être portée,
  dans la DAL, par l'autre entité (ex. le formulaire navigue du produit vers sa catégorie,
  la DAL de la catégorie vers ses produits). Le mapper de `<X>` ne la touche pas : la
  modifier est une mise à jour préalable de l'autre entité, écrite à la main dans
  `<X>Service`, par sa propre séquence (section 7.1, étape 2 ; section 7.3). Pour une
  lecture, `mapEntity2Dto` calcule le libellé en passant par l'autre extrémité (la
  **remontée** du fichier de correspondance, `10-mapper.md`, section 5).

## 10. Le mock : `<X>ServiceMock`

- **Pourquoi il existe** : quand une équipe est organisée en front et back, et que ses
  compétences ne permettent pas à un seul développeur de réaliser un écran de bout en bout,
  le mock permet au front d'avancer sans le serveur de production. L'équipe s'organise alors
  pour qu'un de ses membres réalise et teste l'interface back-front en production. Ce
  partage est **voulu**, avec son prix : le mock et la production peuvent diverger.
- **Uniquement pour tester le front** : il n'a pas d'autre usage.
- Il réalise `I<X>Service` et appelle le même `<X>ConventionValidator` que la production :
  pour les contrôles de convention, il rend **les mêmes erreurs**. Il vérifie lui-même, dans
  ses données, l'existence des références désignées, et celle de l'occurrence à modifier
  (`id` du corps inconnu : `404`).
- Il garde ses données en mémoire (`MockStore`, une `MockCollection` par ressource et par
  entité qui a une recherche), chargées au démarrage depuis `service-mock/data/<xs>.json` et
  `data/<xs>-filtres.json` ; les écritures sont perdues au redémarrage. Une occurrence gardée
  est un `<X>Record` : l'union des champs des écrans, sans les données calculées, qu'il
  calcule à chaque réponse. Il n'a ni transaction, ni règle métier, ni mapper. Il ne lève
  jamais `NotImplementedServiceException` : il réalise tout le contrat.
- Il ne dépend que du module `service` (jamais de la DAL, ni de Spring, ni du JSON) : le jeu
  de données lui est lu par la configuration du profil mock (`MockConfiguration`, section
  11), au travers de l'interface `MockDataReader`.
- Il applique les critères d'une recherche par sa propre copie du filtre de la production
  (`<X>MockSearchFilter`), mêmes comparaisons (`08-vue-search.md`, section 2).
- Il est **entièrement généré** par le skill `refresh-backend-mock` (gabarits
  `template/mock/`), sauf son `pom.xml` et son jeu de données, écrits à la main, produits
  complets à leur première création. Il se lance par le profil par défaut :
  `mvn -pl api spring-boot:run`.

## 11. Spring IoC

**Injection au démarrage** : le contexte Spring IoC crée les objets et les donne à ceux qui
en ont besoin, par leur **constructeur**. Les classes du service, des règles, du mapper et
du mock ne portent **aucune** annotation Spring : elles sont déclarées par des méthodes
`@Bean` dans des classes `@Configuration` du module `api`, une par profil.

| Objet | Portée | Profil | Obtenu par |
|---|---|---|---|
| `<X>Controller` | Singleton | Tous | Spring (web) |
| `<X>ServiceMock`, `MockStore` | Singleton | `mock` | Le contrôleur, comme `I<X>Service` ; le `MockStore` par le constructeur de chaque `<X>ServiceMock` |
| `<X>Service` | Singleton | `production` | Le contrôleur, comme `I<X>Service` |
| `<X>ServiceBusinessRule`, `<X>Mapper`, `I<X>Repository`, `SessionFactory` | Singleton | `production` | Le service (règles, mapper, repositories), par son constructeur ; la `SessionFactory` par la seule configuration |
| `ITransactionRepository` (`TransactionRepositoryHibernateImpl`) | **Prototype** : une instance, donc une session, par demande | `production` | Le service, **à chaque opération**, par un `Supplier<ITransactionRepository>` que la configuration construit sur l'`ObjectProvider` de Spring (`provider::getObject`) |

- Obtenir un objet du contexte (`getBean`) : pour un singleton, c'est le même objet à chaque
  fois, d'où l'injection au démarrage ; pour la transaction (prototype), chaque demande en
  crée une neuve, d'où le `Supplier`, qui garde le service en Java pur. Un service sans état
  sert ainsi plusieurs requêtes à la fois.
- **Choix de l'implémentation par profil** : `application.properties` pose
  `spring.profiles.default=mock` ; le déploiement active `production`
  (`--spring.profiles.active=production`). Un seul `I<X>Service` est actif par ressource.
- **Connexion à la base** : celle de la DAL (`hibernate.cfg.xml`), surchargée par les
  propriétés système `hibernate.*` (`-Dhibernate.connection.url=…`). Au lancement par
  `spring-boot:run`, elles passent par la propriété Maven `backend.jvmArguments` du module
  `api`, ajoutée aux arguments de la JVM (un `hibernate.properties` du classpath de test ne
  suffit pas : celui de la DAL passe devant).

**Deux classes `@Configuration`**, écrites à la main, créées complètes à leur première
création, dans `<racine>.api.config` : `ProductionConfiguration` par le skill `refresh-bll`,
`MockConfiguration` par le premier des deux skills :

| Classe | Profil | Contenu |
|---|---|---|
| `ProductionConfiguration` | `production` | La `SessionFactory` (`new org.hibernate.cfg.Configuration().configure().buildSessionFactory()`, `destroyMethod = "close"`) ; `ITransactionRepository` en `@Scope("prototype")` ; un `I<C>Repository` par classe de la DAL lue (triées par nom) ; par ressource, son `<X>Mapper`, son `<X>ServiceBusinessRule` et son `I<X>Service` (`new <X>Service(transactions::getObject, …)`, sur un `ObjectProvider<ITransactionRepository>`) |
| `MockConfiguration` | `mock` | Le `MockStore` (`new MockStore(file -> read(mapper, …), delayMs)` : le JSON du dossier `mock.data-dir` lu par l'`ObjectMapper` de Spring, un fichier absent rendant une liste vide ; le délai `mock.delay-ms`) ; un `I<X>Service` par ressource (`new <X>ServiceMock(store)`) |

**Profil par défaut** : `mock` (`spring.profiles.default=mock`, décision du 2026-12-01 : c'est
la configuration Spring IoC qui choisit l'implémentation). `application.properties` donne
aussi `mock.data-dir=${MOCK_DATA_DIR:../service-mock/data}` (relatif au dossier de
lancement, le module `api` pour `mvn -pl api spring-boot:run`) et
`mock.delay-ms=${MOCK_DELAY_MS:0}`.

Sans base joignable, le profil `production` ne démarre pas (la `SessionFactory` échoue) : c'est
voulu, le service n'a pas d'autre source.

## 12. Erreurs et statuts

`ApiErrors` (`@RestControllerAdvice`, module `api`) est **le seul** endroit où une exception
devient un statut HTTP :

| Cause | Réponse |
|---|---|
| `InvalidServiceException` | `400 { "message": …, "errors": { "<champ>": "<raison>" } }` |
| `NotFoundServiceException` | `404 { "message": "… introuvable." }` |
| Requête illisible : `HttpMessageNotReadableException` (corps), `MethodArgumentTypeMismatchException` (paramètre qui n'est pas un entier), `MissingServletRequestParameterException`, `HttpMediaTypeNotSupportedException` | `400 { "message": … }` |
| Route ou méthode inconnue : `NoResourceFoundException`, `NoHandlerFoundException`, `HttpRequestMethodNotSupportedException` | `404 { "message": "Route inconnue : <méthode> <chemin>" }` |
| `NotImplementedServiceException` | `501 { "message": … }` |
| Toute autre exception (`RepositoryException`, défaut) | `500 { "message": "Erreur interne.", "errorId": "<identifiant>" }` : `errorId`, un identifiant court tiré par `ApiErrors`, est écrit dans la ligne de journal avec la pile ; la cause n'est jamais envoyée au client |

**Un seul corps d'erreur**, `{ message, errors?, errorId? }`, pour le mock et la
production : `errors` seulement pour un `400` d'une `InvalidServiceException`, `errorId`
seulement pour un `500` (`13-exceptions.md`, section 4.2). Ce sont les réponses du mock
(`refresh-backend-mock`, sections 3.2 et 4.2), sauf le `500` et le `501`, propres à la
production.

Le front lit le **statut** (sa catégorie), `errors` (sous les champs) et `errorId` (dans le
message d'une panne) ; `message` ne sert qu'au journal (`04-architecture-front.md`,
section 13). Le front lit aussi des statuts que le serveur ne produit pas encore (`401`,
`403`, `409`, `503`) : en produire un plus tard ne demande que l'exception et sa ligne dans
`ApiErrors`.

## 13. Règle de dépendance

| Module, classe | Peut utiliser |
|---|---|
| `service` (contrat, DTO, exceptions, validateur) | JDK seul |
| `<X>Controller`, `ApiErrors` | `service`, Spring Web ; **jamais** une implémentation, ni la DAL |
| `<X>ServiceMock` | `service` ; ni la DAL, ni Spring, ni `api` |
| `<X>Service`, `<X>ServiceBusinessRule(Base)`, `<X>Mapper`, `MapperConversions`, `PageSlice` | `service`, les **contrats** de la DAL (`ITransactionRepository`, `I<X>Repository`, `<X>Entity`, `RepositoryException`) ; ni Spring, ni HTTP, ni `…HibernateImpl` |
| Configuration Spring (`api`) | Tout : c'est la seule à connaître les implémentations, `…HibernateImpl` et la `SessionFactory` |

- Aucun type Hibernate hors de `…HibernateImpl` (`12-architecture-dal.md`, section 9) et
  de la configuration Spring de la DAL.
- Aucune `<X>Entity` hors du module `service-dal` (et de la configuration).
- Jamais un domaine → un autre ; une ressource d'un autre domaine n'est pas servie ici.

## 14. Generation Gap

Mêmes régimes que le front (`04-architecture-front.md`, section 4.4). Le générateur du serveur
est le skill `refresh-bll` ; les modules partagés avec le mock (`service`, `api`) viennent des
gabarits `template/backend/`, que le skill `refresh-backend-mock` applique tels quels ; le
module `service-mock` vient des gabarits `template/mock/`. En-têtes :

| Fichier | En-tête |
|---|---|
| Généré, modules `service` et `api` | `// GÉNÉRÉ depuis le PIM (XMI/<modèle>.xmi) par les skills refresh-bll et refresh-backend-mock :` |
| Généré, module `service-dal` (règles de base, filtre de recherche) | `// GÉNÉRÉ depuis le PIM (XMI/<modèle>.xmi) par le skill refresh-bll :` |
| Généré, module `service-mock` | `// GÉNÉRÉ depuis le PIM (XMI/<modèle>.xmi) par le skill refresh-backend-mock :` |
| `<X>Mapper`, `MapperConversions`, `PageSlice` | `10-mapper.md`, section 9.3 ; `// GÉNÉRÉ par le skill refresh-bll (…) :` |
| Écrit à la main | `// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll[ ou refresh-backend-mock]), jamais réécrit :` (`<!-- … -->` en XML, `# …` en propriétés, `-- …` en SQL) |

Chaque en-tête `GÉNÉRÉ` est suivi de `// NE PAS MODIFIER. Ce fichier est réécrit à chaque
génération.`

| Généré (réécrit) | Écrit à la main (créé une fois, **complet**) |
|---|---|
| `service` : `I<X>Service`, les DTO, les exceptions, `<X>ConventionValidator` | `pom.xml` (parent et modules), `README.md` |
| `service-dal` : `<X>ServiceBusinessRuleBase`, `<X>SearchFilter`, `PageSlice`, `<X>Mapper`, `MapperConversions` | `service-dal` : `<X>Service` (séquence de la section 7.1, étape 2 déduite, section 7.6), `<X>ServiceBusinessRule` (section 8) |
| `service-mock` : `<X>ServiceMock`, `<X>Record`, `<X>MockSearchFilter`, `MockStore`, `MockCollection`, `MockDataReader` | `service-mock` : `pom.xml`, `data/<xs>.json`, `data/<xs>-filtres.json` (le jeu de données) |
| `api` : `<X>Controller`, `ApiErrors`, `ApiRequestLog` | `api` : `BackendApplication`, `config/ProductionConfiguration`, `config/MockConfiguration` (section 11), `application.properties` ; `src/test/resources/import.sql` (le jeu de vérification sur H2) |

- Le service de production et ses règles sont écrits à la main : la séquence de chaque
  opération, les règles métier et la mise à jour d'une association portée par l'autre
  entité appartiennent au développeur. Le skill les produit **complets à leur première
  création** (comme les contrôleurs écrits à la main du front), d'après les gabarits
  `template/bll/` (`regime: main`), puis ne les touche plus. Le mapper, lui, est entièrement
  dit par le fichier de correspondance, écrit par l'analyste.
- Une ressource ajoutée au PIM après la première génération n'apparaît pas dans
  `ProductionConfiguration` : le skill le signale (ses beans sont à écrire), il ne la réécrit
  pas.
- Le mock, lui, est entièrement dit par le PIM front : il est généré, sauf son jeu de données.
- La DAL suit son propre régime (skill `refresh-dal`, `12-architecture-dal.md`, section 8) :
  tout y est généré, elle ne se modifie jamais depuis le serveur.

## 15. Conventions de nommage

| Élément | Nom | Exemple (`<X>` = `Exemple`) |
|---|---|---|
| Contrôleur | `<X>Controller` | `ExempleController` |
| Contrat | `I<X>Service` | `IExempleService` |
| Validateur de convention | `<X>ConventionValidator` | `ExempleConventionValidator` |
| Mock | `<X>ServiceMock` | `ExempleServiceMock` |
| Service de production | `<X>Service` | `ExempleService` |
| Règles métier | `<X>ServiceBusinessRule`, base `<X>ServiceBusinessRuleBase` ; méthodes `valid<Opération>`, corps `valid<Opération>Body` | `validGetExemplePage` |
| Mapper | `<X>Mapper` ; méthodes `mapDto2Entity`, `mapEntity2Dto`, `mapEntity2Item`, `mapEntity2Option` | `ExempleMapper` |
| DAL | `I<X>Repository`, `<X>Entity`, `<X>RepositoryHibernateImpl` ; `ITransactionRepository`, `TransactionRepositoryHibernateImpl`, `RepositoryException` (`12-architecture-dal.md`, section 9) | `IExempleRepository` |
| Opérations | Celles de la section 5, mêmes noms dans le contrôleur et le service | `getExemplePage` |
| DTO | `<X>ItemDto`, `<X>PageDto`, `<X>Dto`, `<X>InputDto`, `<X>OptionDto`, `<X>SearchDto`, `<X>CriterionDto`, `<X>SavedFilterDto`, `<X>FilterInputDto` | `ExemplePageDto` |
| Exceptions | `ServiceException`, `InvalidServiceException`, `NotFoundServiceException`, `NotImplementedServiceException` | — |
| Mock | `<X>ServiceMock`, `<X>Record`, `<X>MockSearchFilter` ; `MockStore` (accesseurs `<x>Records()`, `<x>SavedFilters()`), `MockCollection`, `MockDataReader` | `ExempleServiceMock` |
| Profils Spring | `mock` (par défaut, section 11), `production` | — |
| Attributs du service | `transactions` (le `Supplier`), `rules`, `mapper`, `<x>Repository` (un par repository) | `exempleRepository` |
| Journal | `[api] <méthode> <chemin> → <statut>` (une ligne par requête) ; `[service] <opération> : <arguments>` (production) ; `[mock] <opération> : <arguments>` (mock) | `[api] GET /api/exemples?page=2&taille=50 → 200` |
| Instances | Le nom de la classe, première lettre en minuscule | `exempleService` |

## 16. Questions encore ouvertes

| # | Question | Hypothèse retenue en attendant |
|---|---|---|
| 1 | Lecture orientée écran dans la DAL : page, comptage, recherche par critères (`getAll(page, size, tx)`) | Évolution prévue de MdaKitMathouic ; en attendant, lecture complète et découpage en mémoire (section 7.5) |
| 2 | Où sont enregistrés les **filtres enregistrés** d'une recherche en production ? | Une entité du PIM de la DAL ; sans elle, les opérations de filtre du service de production lèvent `NotImplementedServiceException` (`501`) |
| 3 | ~~Lien entre le PIM front et le PIM de la DAL (noms, associations absentes ou inversées)~~ | Tranché le 2026-12-01 : un fichier de correspondance par ressource, d'où naît le mapper (`10-mapper.md`) |
| 4 | Une racine d'API par domaine : la variable qui donne la racine de l'API au front (`04-architecture-front.md`, section 13) devient-elle une variable par domaine ? | Oui : une application serveur par domaine, chacune sa racine |
| 5 | ~~Comment un domaine désigne-t-il sa DAL ?~~ | Tranché le 2026-12-01 : `code.groupIdDal:<domaine>-dal:0.1.0-SNAPSHOT`, installée par `mvn install` (section 3) |
| 6 | Liste et options sur le même chemin (`02-pim-vers-code.md`, section 8) | Un seul handler : avec `page` ou `taille`, la page ; sans, les options (section 6) |
| 7 | Supprimer une occurrence encore référencée | Refus par la règle métier (`validDelete<X>`) : `400` avec message ; pas de `409` |
| 8 | Mise à jour préalable d'une entité `<Y>` qui porte l'association (section 7.1, étape 2) : quelles règle et mapper l'appliquent ? Comment retrouver l'ancien `<Y>` quand `<X>Entity` ne le connaît pas ? | Le service de `<X>` l'orchestre, avec `I<Y>Repository` ; le skill la produit à la première création quand le fichier de correspondance la repère (section 7.6) ; le mapper, généré, n'y prend pas part (`10-mapper.md`, section 7) ; l'ancien `<Y>` est celui dont la liste contient l'occurrence (lecture de tous les `<Y>` en attendant une lecture dédiée dans la DAL, comme la remontée du mapper) |

## 17. Variables des gabarits

Les gabarits `template/backend/` (modules `service` et `api`, partagés par les deux skills),
`template/bll/` (projet parent, module `service-dal`, configuration du profil production) et
`template/mock/` (module `service-mock`) suivent la syntaxe de `02-pim-vers-code.md`, section 11.2, et un manifeste de même forme, dont
`sortie` est relative au projet `<domaine>-backend` ; une `condition` d'un fichier répété est
évaluée pour chaque élément. Le générateur **calcule** les valeurs ci-dessous (imports, listes,
noms) ; les gabarits ne font que les placer. Une variable qui manque est un défaut du gabarit.
Les variables du mapper sont celles de `10-mapper.md`, section 11.

**Imports.** Toute liste `imports…` est une liste d'éléments `{ importe }`, triée comme le dit
`12-architecture-dal.md`, section 9 : `java.*` d'abord, puis le reste, chaque groupe par nom
qualifié, caractère par caractère ; jamais une classe du même paquet ni de `java.lang` ; une
classe n'y figure que si le fichier produit l'emploie.

**Domaine**

| Variable | Valeur | Ex. |
|---|---|---|
| `Domaine`, `domaine`, `paquetDomaine` | Nom du `<<Domain>>` ; en minuscules, mots séparés par `-` ; sans tiret | `Catalog`, `catalog` |
| `fichierModele` | Nom du fichier du modèle (`sources.xmi`, en-têtes) | `ReverseFront.xmi` |
| `paquetRacine`, `dossierRacine` | `<paquetBackend>.<paquetDomaine>` (section 3) ; en dossiers | `org.mathouic.labs.serv.catalog` |
| `paquetDto`, `paquetMapper`, `paquetService`, `paquetApi`, `paquetMock` et les `dossier…` | `<racine>.dto`, `.mapper`, `.service`, `.api`, `.mock` | |
| `groupIdBackend`, `groupIdDal` | `code.groupIdBackend`, `code.groupIdDal` | `org.mathouic.labs` |
| `port` | Le port de `code.api` | `8080` |
| `ressources` | Une par ressource (section 3), dans l'ordre des noms ; gabarits `template/backend/` | |
| `ressourcesMappees` | Les mêmes, avec leurs variables de production et du mapper ; gabarits `template/bll/` | |
| `ressourcesMock` | Les mêmes, avec leurs variables du mock ; gabarits `template/mock/` | |
| `parties` | Une par composition d'un `<<Form>>` : `Partie`, `partie`, `Ressource`, `EcranForm`, `role`, `multiple` (composition `*`), `composants` (avec, pour le mock, `lecture`) | |
| `repositoriesConfig` | Les classes de la DAL lues par un mapper, une règle ou un service, triées : `Classe`, `classe` | `Categorie` |
| `importsApiErrors`, `importsConfigProduction`, `importsConfigMock`, `importsStore` | Imports de `ApiErrors`, de `ProductionConfiguration`, de `MockConfiguration` et de `MockStore` | |

**Ressource** (élément de `ressources` et de `ressourcesMappees`)

| Variable | Valeur |
|---|---|
| `Ressource`, `ressource`, `ressources` | `<X>`, première lettre en minuscule, pluriel (`code.pluriels`) |
| `aList`, `aDetail`, `aForm`, `aDetailOuForm`, `aSearch` | La feature a cet écran (faux pour une référence seule) |
| `estReference` | La ressource est agrégée par un `<<Form>>` ou un `<<Search>>` (section 3) |
| `aPage` | `aList` ou `aSearch` |
| `aListEtReference`, `aListSeule`, `aReferenceSeule` | Le `GET` de la racine (section 6) : liste et options, liste, options |
| `EcranList`, `EcranForm`, `EcranSearch` | Nom des classes d'écran (vide sans l'écran ; commentaires) |
| `composantsItem`, `composantsDto`, `composantsInput`, `composantsOption` | Les composants de `<X>ItemDto`, `<X>Dto`, `<X>InputDto`, `<X>OptionDto`, dans l'ordre de la section 5 : `nom`, `typeJava` (`String`, `Long`, `Double`, `Boolean`, `List<<Partie>Dto>`, `<Partie>Dto`) |
| `dtoImporteList`, `inputImporteList` | `<X>Dto`, `<X>InputDto` ont une composition `*` |
| `obligatoiresInput` | Les champs contrôlés du niveau 1 (section 8) : attributs de multiplicité `1` sauf l'identité et les booléens, puis `<rôle>Id` des combobox obligatoires ; `champ`, `chaine` (texte ou date : contrôlé après `trim()`) |
| `cartouchesInput`, `listesInput` | Les compositions `1` et `*` : `role`, `Partie`, `obligatoires` (même forme) ; clés `<rôle>.<attribut>` et `<rôle>[<rang>].<attribut>` |
| `criteres` | Les critères de la recherche (`08-vue-search.md`, section 1) : `nom`, `genre` (`texte`, `nombre`, `date`, `booleen`, `identite` pour `<rôle>Id`) |
| `importsContrat`, `importsValidateur`, `importsControleur` | Imports de `I<X>Service`, `<X>ConventionValidator`, `<X>Controller` |

**Production** (élément de `ressourcesMappees`, en plus du précédent et de `10-mapper.md`,
section 11)

| Variable | Valeur | Ex. |
|---|---|---|
| `Classe`, `classe` | `<C>`, la classe de la DAL des blocs du fichier de correspondance ; première lettre en minuscule | `Produit`, `produit` |
| `repositoriesService` | Les classes dont le service reçoit le repository : `<C>`, puis les conteneurs de `etapes2`, triées : `Cible`, `cible` | `Categorie`, `Produit` |
| `etapes2` | L'étape 2 déduite (section 7.6), si la ressource a un `<<Form>>` : `Conteneur`, `conteneur`, `Role`, `role`, `champ`, `multivalue` (l'extrémité `<rôle>` est multivaluée) | `Categorie`, `Produits`, `categoryId` |
| `finders2` | Les remontées distinctes de `etapes2` (méthodes `find<Conteneur>By<Role>` du service) | |
| `referencesRegle`, `aReferencesRegle` | Les `<rôle>Id` de `<X>InputDto` à contrôler (section 8) : `champ`, `Reference` (la classe du PIM front), `cible` | `categoryId`, `Category`, `categorie` |
| `repositoriesRegle`, `aRepositoriesRegle` | Les classes de `referencesRegle`, distinctes, triées : `Cible`, `cible` | |
| `libelleOption` | Le composant libellé de `<X>OptionDto` (premier attribut qui n'est pas l'identité, `07-vue-form.md`, section 8) : tri des options | `name` |
| `criteresFiltrables` | Les éléments de `criteres` qui sont un composant de `<X>ItemDto` | |
| `importsRegleBase`, `importsRegle`, `importsServiceProduction`, `importsFiltre` | Imports de `<X>ServiceBusinessRuleBase`, `<X>ServiceBusinessRule`, `<X>Service`, `<X>SearchFilter` | |

**Mock** (élément de `ressourcesMock`, en plus des variables d'une ressource ; `libelleOption`
et `criteresFiltrables` comme en production)

| Variable | Valeur | Ex. |
|---|---|---|
| `composantsRecord` | Les composants de `<X>Record` (section 10 ; `refresh-backend-mock`, section 3.1) : `id`, puis les champs gardés ; `nom`, `typeJava`, `lecture` (l'expression qui le lit dans une ligne du jeu de données, `MockStore`), `creation` et `modification` (sa valeur dans `create<X>` et `update<X>`) | `name`, `text(row, "name")`, `input.name()`, `input.name()` |
| `valeurMock` | Dans `composantsItem`, `composantsDto`, `composantsOption` : la valeur du composant, lue dans le `record` (`record.<nom>()`) ou calculée (`<nom>Of(record)`) | `categoryOf(record)` |
| `calculs` | Les données calculées (section 10) : `nom`, `champ` (le `<rôle>Id`), `RessourceRef`, `ressourceRef` (la ressource de la référence), `libelleRef` (son libellé) | `category`, `categoryId`, `Category`, `category`, `name` |
| `referencesMock` | Les `<rôle>Id` de `<X>InputDto` à contrôler : `champ`, `Reference` (la classe du PIM front, pour le message), `RessourceRef`, `ressourceRef` | `categoryId`, `Category` |
| `aValidation` | La ressource a des contrôles de convention : `aList` ou `aForm` | |
| `aImportsRecord` | `importsRecord` n'est pas vide | |
| `importsRecord`, `importsServiceMock`, `importsFiltreMock` | Imports de `<X>Record`, `<X>ServiceMock`, `<X>MockSearchFilter` | |

Expressions du mock, calculées par le générateur :

| Composant de `<X>Record` | `lecture` | `creation` | `modification` |
|---|---|---|---|
| `id` | `text(row, "id")` | `this.store.<x>Records().nextId()` | `existing.id()` |
| Champ de `<X>InputDto`, `String` / `Long` / `Double` / `Boolean` | `text`, `integer`, `real`, `bool(row, "<nom>")` | `input.<nom>()` | `input.<nom>()` |
| Composition `1` (`<Partie>Dto`) | `<partie>Dto(object(row, "<nom>"))` | `input.<nom>()` | `input.<nom>()` |
| Composition `*` (`List<<Partie>Dto>`) | `<partie>Dtos(row, "<nom>")` | `input.<nom>() == null ? new ArrayList<<Partie>Dto> () : input.<nom>()` | idem |
| Champ gardé absent de `<X>InputDto` | comme ci-dessus | `null` | `existing.<nom>()` |

Un composant d'une partie (`composants` de `parties`) a la même `lecture`, sur sa ligne.
