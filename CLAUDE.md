# MdaKitFrontMathouic : simulateur du générateur MDA

Ce projet **simule** le générateur MDA : à partir des PIM exportés de Modelio, Claude produit
le code d'un domaine (DAL, serveur, mock, front), en suivant des **règles**
(`.claude/rules/`), des **gabarits** (`.claude/rules/template/`) et des **skills**
(`.claude/skills/`). Les règles et les gabarits du module se suffisent : aucun autre projet
n'est lu.

Toute la prose est en français.

## Pourquoi un simulateur

Claude est un algorithme statistique : deux générations du même PIM peuvent différer. Le
simulateur sert à **mettre au point** l'architecture produite et à en écrire la
**spécification** (règles et gabarits). Le générateur définitif, qui produit toujours le
même code, sera programmé dans le module Modelio MdaKitMathouic (`../MdaKitMathouic`).
Règles et gabarits s'écrivent donc assez précis pour se traduire en code de générateur.

## La chaîne

```text
XMI/<modèle>.xmi, PIM de la DAL ──refresh-dal──▶ <domaine>-dal  (Entity, IRepository, HibernateImpl, mapping XML)
                                                      ▲
XMI/correspondances/ ─┐                               │ dépend de
                      ├─refresh-bll──▶ <domaine>-backend : service-dal, service, api
XMI/<modèle>.xmi, ────┤
PIM front             ├─refresh-backend-mock─▶ <domaine>-backend : service-mock, service, api
                      └─refresh-front─▶ front : platform/, streams/<domaine>/ (fonctionnalités, démonstration)

front (à jour) ──reverse-XMI──▶ XMI/<modèle>.xmi, package Frontend (réécrit en place, réimporté dans Modelio)
```

Le modèle est **un seul** fichier, exporté de Modelio : le PIM front, le PIM de la DAL et le
PSM du front (`Frontend`). Le cycle : export Modelio → `refresh-*` → `reverse-XMI` →
réimport dans Modelio.

Les deux PIM ne sont **pas reliés** : le PIM front décrit les écrans, le PIM de la DAL la
persistance. Les fichiers de correspondance (`XMI/correspondances/`) font le pont : ils
décrivent, ressource par ressource, le mapper DTO ↔ Entity du service de production.

Ordre de génération : `refresh-dal`, puis `refresh-bll` et `refresh-backend-mock`, puis
`refresh-front`, puis `reverse-XMI`, qui va en sens inverse sans rien régénérer : il refuse
si le code n'est pas à jour, relit le front et en écrit le PSM dans le modèle. Le mock et le service de production réalisent le **même** contrat
(`I<X>Service`) : le front ne sait pas lequel lui répond.

## Les entrées

| Entrée | Contenu |
|---|---|
| `generation.conf` | Seule configuration des skills (aucun argument) : où écrire (`generation`), d'où lire (`sources`), paramètres du code (`code`). Ne nomme pas le domaine |
| `XMI/<modèle>.xmi` | Le modèle Modelio exporté (nom libre, ex. `ReverseFront.xmi`) : le PIM front (le `<<Domain>>`, ses features, ses écrans), le PIM de la DAL (le package `PimModelType` : la persistance du domaine) et le PSM du front (`Frontend`, écrit par `reverse-XMI`) |
| `XMI/*.profile.xmi` | Ses profils : `PIMFront`, `Pim`, `PSMFeatureFront` (et `LocalProfile`, encore appliqué par l'export, plus employé) |
| `XMI/correspondances/` | Un fichier de correspondance par ressource, écrit par l'analyste : `<paquet>.<X>Mapper.map` (`10-mapper.md`) |
| `src/platform/` | Sources de la plateforme front (`@platform/core`, `@platform/ui`), copiées dans chaque front |

Le domaine est l'unique package `<<Domain>>` du PIM front ; les noms des projets s'en
déduisent (`streams/<domaine>`, `<domaine>-dal`, `<domaine>-backend`).

## Les règles

| Règle | Objet |
|---|---|
| `01-profil.md` | Le profil `PIMFront`, la lecture et la validation du PIM front |
| `02-pim-vers-code.md` | Ce que chaque élément du PIM front fait naître ; gabarits |
| `04-architecture-front.md` | L'architecture du front produit |
| `05-vue-list.md` … `08-vue-search.md` | Un type d'écran chacune |
| `09-architecture-api-bff.md` | Le serveur : API exposée, BLL de type BFF, mock |
| `10-mapper.md` | Le mapper DTO ↔ Entity : grammaire et validation des fichiers de correspondance, code produit ; gabarits `template/bll/` |
| `11-profil-dal.md` | Le profil `Pim`, la lecture et la validation du PIM de la DAL |
| `12-architecture-dal.md` | L'architecture de la DAL produite : ce que le PIM de la DAL fait naître ; gabarits `template/dal/` |
| `13-exceptions.md` | La gestion des exceptions, de la DAL au front : catégories, corps d'erreur, `ApiError` (reportée dans les règles et les gabarits) |
| `14-reverse-xmi.md` | Le reverse du code dans le modèle (`reverse-XMI`) : cycle avec Modelio, profil `PSMFeatureFront`, vérification que le code est à jour, `Frontend` réécrit en place |

Les exemples des règles (`Product`, `Category`, `Exemple`) **illustrent** un concept : ce ne
sont pas des fonctionnalités à réaliser.

## Generation Gap

Chaque fichier produit est soit **généré** (réécrit à chaque génération, `// GÉNÉRÉ …`),
soit **écrit à la main** (créé une fois, jamais réécrit, `// ÉCRIT À LA MAIN …`). Une erreur
dans un fichier généré se corrige dans la règle, le gabarit ou le PIM, jamais dans le fichier.

## Avancement

| Étape | Objet | État |
|---|---|---|
| 0 | Cadrage : `XMI/`, `generation.conf`, ce fichier | Fait |
| 1 | DAL : profil (`11-profil-dal.md`), architecture (`12-architecture-dal.md`, rapatriement de `ArchitectureLogicielle.md` réécrit pour le simulateur), gabarits `template/dal/`, skill `refresh-dal` | Fait (2026-12-01) : `catalog-dal` généré, `MappingTest` réussi, génération déterministe |
| 2 | Gestion des exceptions, de la DAL au front | Fait (2026-12-01) : `13-exceptions.md`, règles, gabarits du front, skill `refresh-backend-mock` ; front et mock du laboratoire régénérés, build réussi, scénarios 400 (erreur sous un champ), 404 et serveur arrêté (502 du relais) vérifiés. Le 500 et le 501 de production attendent le service (étapes 3 et 4) |
| 3 | Mapper : `10-mapper.md`, fichiers de correspondance, gabarits `template/bll/` | Fait (2026-12-01) : grammaire dans les deux sens (remontée `<-` pour une association portée par l'autre entité), validation M1 à M15, `<X>Mapper` entièrement généré ; correspondances du Catalog ; gabarits appliqués à la main au Catalog et à trois ressources d'essai (toutes les formes ; la composition monovaluée sur une DAL d'essai en `one-to-one`), compilés contre `catalog-dal` et testés sur H2, génération déterministe |
| 4 | Skill `refresh-bll` (dont l'application des gabarits du mapper) | Fait (2026-12-01) : gabarits `template/backend/` (modules `service` et `api`, partagés avec le mock) et `template/bll/` (parent, `service-dal`, configuration du profil production), variables en `09-architecture-api-bff.md` section 17, étape 2 déduite (section 7.6), profil mock en commentaire ; `catalog-backend` généré, vérifié route par route sur H2 et par la démonstration, génération déterministe ; recherche et compositions éprouvées sur une variante d'essai |
| 4 bis | `refresh-backend-mock` dans `<domaine>-backend` | Fait (2026-12-01) : module `service-mock` (gabarits `template/mock/`, entièrement généré sauf `pom.xml` et `data/*.json`), `<X>ServiceMock` réalisant `I<X>Service` en Java pur (le JSON lu par `MockConfiguration` au travers de `MockDataReader`), gabarits `template/backend/` appliqués tels quels, parties mock décommentées, `spring.profiles.default=mock` ; `generation.backendMock` retiré, jeu de données de l'ancien mock repris ; `catalog-backend` vérifié route par route et par la démonstration, génération déterministe ; recherche, compositions et délai éprouvés sur une variante d'essai |
| 5 | Exemple de bout en bout | Fait (2026-12-02) : `docs/exemple-bout-en-bout.md` ; la chaîne entière appliquée à un répertoire vide (`CatalogFrontMda_Lab-2`), sans retouche : DAL et serveur identiques à Lab-1, front identique hors trois fichiers écrits à la main ; démonstration en production sur PostgreSQL (Docker) et sur le mock, 12 scénarios (dont `400` sous un champ, `404`, `500` avec `errorId`, `502`, persistance) ; configuration `backend-production` ajoutée à `refresh-bll` |
| 6 | Générateur définitif dans MdaKitMathouic | À faire |
| 7 | Modèle unique et reverse du front (`reverse-XMI`, `14-reverse-xmi.md`) | En cours (2026-12-02) : un seul XMI dans `XMI/` (`sources.xmi`), lu par tous les `refresh-*` ; règle et skill du reverse écrits (profil `PSMFeatureFront`) ; reste à éprouver le cycle Modelio (export, refresh, reverse, réimport). Reverse de la DAL et de la BLL, puis Markdown tiré des notes : plus tard |

Évolutions du simulateur à porter dans MdaKitMathouic à l'étape 6 (`12-architecture-dal.md`,
section 1) : le mapping `orm.xml` à la place du `hbm.xml` (section 6), les dates en
`java.time.LocalDate` à la place de `java.util.Date`, le mapping d'une association n-n
dont l'extrémité opposée n'est pas navigable, et celui d'une composition monovaluée en
`one-to-one` avec suppression des orphelins (section 6.3).
