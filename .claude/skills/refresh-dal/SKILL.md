---
name: refresh-dal
description: Crée ou met à jour la Data Access Layer (DAL) du domaine depuis le PIM de la DAL, sans argument — le domaine est l'unique package <<Domain>> du PIM front ; tout le reste vient de generation.conf (répertoire de la DAL, modèle Modelio qui porte le PIM de la DAL, racines des paquets Java, groupId) : un projet Maven <domaine>-dal (Java 21, Hibernate ORM 7) avec une entité, une interface de repository, son implémentation Hibernate et un mapping orm.xml (Jakarta Persistence) par classe persistante, la transaction, la configuration Hibernate et un test des mappings sur H2, en Generation Gap (fichiers générés réécrits, fichiers écrits à la main préservés). À utiliser quand l'utilisateur demande de générer, régénérer, rafraîchir ou mettre à jour la DAL, la couche d'accès aux données, les entités, les repositories ou le mapping Hibernate, ou après un nouvel export XMI du PIM de la DAL depuis Modelio.
---

# Rafraîchir la DAL depuis le PIM de la DAL

Ce skill produit, dans le répertoire `generation.dal` de `generation.conf`, le projet Maven
**`<domaine>-dal`** : la Data Access Layer du domaine, telle que la produit le module Modelio
MdaKitMathouic (avec JavaDesigner), sans les annotations de Modelio, et avec les
écarts voulus de `12-architecture-dal.md`, section 1 (n-n à opposée non navigable,
composition monovaluée en `one-to-one` avec suppression des orphelins, mapping `orm.xml`
au lieu de `hbm.xml`, dates en `LocalDate`). Le service de production
(`<domaine>-backend`, module `service-dal`) en dépend.

| Règle | Rôle ici |
|---|---|
| `.claude/rules/11-profil-dal.md` | Lecture et **validation** du PIM de la DAL (D1 à D14) |
| `.claude/rules/12-architecture-dal.md` | Ce que le PIM fait naître, invariants, mapping, Generation Gap, **variables** des gabarits (section 11) |
| `.claude/rules/template/dal/` | Les gabarits et leur `manifeste.yaml` (syntaxe : `02-pim-vers-code.md`, section 11) |
| `.claude/rules/01-profil.md` | Seulement pour trouver le domaine dans le PIM front (section 3) |
| `assets/` (à côté de ce fichier) | Les fichiers écrits à la main, créés une fois : `pom.xml`, `hibernate.properties`, `README.md` |

Le simulateur sert à **spécifier** le générateur : deux exécutions sur le même PIM doivent
produire les mêmes fichiers, octet pour octet. Toute décision qui n'est pas dans les règles
ou les gabarits est un défaut à signaler, jamais une invention.

Toute la prose adressée à l'utilisateur est en français.

## 1. La configuration : `generation.conf`

Ce skill ne prend **aucun argument**. Il lit `<racine>/generation.conf`, `<racine>` étant le
dossier du module (parent du `.claude/` qui contient ce skill). Un chemin relatif se lit
depuis `<racine>`.

| Entrée | Ce que ce skill en lit | Absente |
|---|---|---|
| `generation.conf` lui-même | Tout ce qui suit | Le signaler et s'arrêter |
| `generation.dal` | **`<dal>`** : le répertoire où créer `<domaine>-dal` | Demander le répertoire (proposer celui de `generation.front`) et le ranger dans le fichier |
| `sources.xmi` (défaut `XMI`) | **`<XMI>`** : le modèle Modelio (l'unique `.xmi` du dossier hors `*.profile.xmi`) et ses profils : le PIM front, **seulement** pour le nom du `<<Domain>>`, et le PIM de la DAL (l'élément `PimModelType`, `11-profil-dal.md`, section 4.1) | Aucun modèle, ou plusieurs : demander de l'exporter de Modelio dans `<XMI>` et s'arrêter ; pas de `PimModelType` : D1 |
| `code.paquetsDal` (`entity`, `dal`, `dalimpl`) | Les trois racines des paquets Java (`12-architecture-dal.md`, section 4.1) | Proposer `org.mathouic.labs.entity`, `org.mathouic.labs.dal`, `org.mathouic.labs.dalimpl`, et les ranger après accord |
| `code.groupIdDal` | Le `groupId` du `pom.xml` | Proposer `org.mathouic.labs` et le ranger après accord |

- Écrire dans `generation.conf` en modifiant son texte à l'endroit voulu, sans le réécrire
  entier : commentaires et ordre des clés gardés.
- Les autres clés servent aux autres skills. Aucune ne porte le nom d'un domaine.
- **Projet** : `<dal>/<domaine>-dal`, `<domaine>` étant le nom du `<<Domain>>` en minuscules,
  mots séparés par `-` (`02-pim-vers-code.md`, section 2) ; `<paquetDomaine>` : le même, sans
  tiret.

## 2. Lire et valider les PIM

1. Lire le PIM front dans le modèle : son **unique** package `<<Domain>>`
   (`01-profil.md`, section 3, V1). Rien d'autre n'en est lu ; ses écarts propres sont
   l'affaire de `refresh-front`. Pas de `<<Domain>>` (ou plusieurs) : le signaler et
   s'arrêter.
2. Lire le PIM de la DAL (l'élément `PimModelType` du modèle) et son profil
   (`11-profil-dal.md`, section 4) : résoudre les
   `xmi:id`, les stéréotypes de fin de fichier, les multiplicités, les extrémités opposées.
3. Dresser l'**inventaire** : par package, chaque classe (`xmi:id`), ses attributs (nom,
   type, multiplicité), ses extrémités navigables (rôle, cible, multiplicité, composition,
   extrémité opposée : nom, multiplicité, navigable ou non) et le **cas de mapping** qui en
   découle (`12-architecture-dal.md`, section 6.3), avec ses colonnes.
4. Vérifier **D1 à D14** (`11-profil-dal.md`, section 5). Lister chaque écart : règle,
   élément, `xmi:id`, correction attendue dans Modelio. **Rien n'est généré tant qu'un écart
   bloquant (D1 à D10) reste ouvert**, sauf accord explicite de l'utilisateur ; un élément
   non stéréotypé (D10) ne s'accepte **jamais** : il se corrige dans Modelio, sinon la DAL
   perdrait la donnée sans rien dire. Les avertissements (D11 à D14) n'arrêtent pas la
   génération.

## 3. Préparer les variables

Calculer, pour le domaine, chaque classe, chaque propriété, chaque attribut et chaque
association, **toutes** les variables de `12-architecture-dal.md`, section 11 :

- les **imports**, triés comme le dit la section 9 de la règle : `java.*` d'abord, puis le
  reste ; dans chaque groupe, par nom qualifié, caractère par caractère (ordre Unicode :
  une majuscule avant une minuscule) ; jamais une classe du même paquet ;
- les **types Java** : `11-profil-dal.md`, section 4.4 ; une extrémité multivaluée :
  `List<<C>Entity>` et `initialisation` = ` = new ArrayList<<C>Entity> ()` (espace avant
  les parenthèses, comme JavaDesigner) ;
- `Nom` : la première lettre du nom en majuscule (`décline` → `Décline`) ;
- les **colonnes** et le cas de chaque association (`12-architecture-dal.md`, section 6.3) ;
  la table de jointure d'un n-n : les deux tables dans l'ordre des caractères, jointes par
  `_` ; `inverse` seulement si l'opposée est navigable et que la table source est après la
  table cible ;
- `associationsNN` : les extrémités n-n non `inverse`.

Une valeur que la règle ne permet pas de calculer est un défaut de la règle : la signaler,
ne rien inventer.

## 4. Le plan

Montrer, avant d'écrire :

1. le domaine, `<dal>/<domaine>-dal`, les racines des paquets et le `groupId`, et d'où ils
   viennent ;
2. les écarts acceptés et les avertissements de la validation ;
3. par classe : son paquet, sa table, ses colonnes, et le mapping de chaque association
   (cas, colonnes, cascade, table de jointure) ; les écarts avec le module MdaKitMathouic
   (n-n à opposée non navigable, composition monovaluée en `one-to-one`,
   `12-architecture-dal.md`, section 6.3) ;
4. l'arborescence prévue, chaque fichier avec son régime et son sort : **créé**,
   **réécrit**, **supprimé**, **laissé tel quel** ;
5. les points à décider (valeur de configuration proposée, fichier sans en-tête, écart
   bloquant à accepter).

**Attendre** la réponse s'il y a un point à décider ou un fichier à supprimer ; sinon,
écrire directement.

## 5. Initialiser

Si `<dal>/<domaine>-dal` n'existe pas, ou qu'un fichier écrit à la main y manque, le créer
depuis `assets/` en remplaçant les repères :

| Repère | Valeur |
|---|---|
| `__domaine__` | `<domaine>` |
| `__paquetDomaine__` | `<paquetDomaine>` |
| `__groupId__` | `code.groupIdDal` |

Après substitution, aucun `__…__` ne doit rester. Un fichier écrit à la main existant n'est
**jamais** touché.

## 6. Générer

Pour chaque entrée de `.claude/rules/template/dal/manifeste.yaml` :

1. `repetition: classes` : un fichier par classe, ses variables ajoutées à celles du domaine ;
   `aucune` : un fichier.
2. Appliquer le gabarit (`02-pim-vers-code.md`, section 11.2) : balises, blocs, lignes de
   balise seule retirées, commentaires `{{! … }}` retirés.
3. Écrire la `sortie` (relative à `<dal>/<domaine>-dal`), en UTF-8 sans BOM, fins de ligne
   **LF**, avec une ligne finale.
4. Régime `genere` : réécrire. Un fichier présent **sans** l'en-tête `GÉNÉRÉ` n'est jamais
   écrasé : le signaler et demander.

Aucune balise `{{…}}` ne doit rester dans un fichier produit.

## 7. Orphelins

Sous `src/main/java/<racines>`, `src/main/resources/<racine entity>` et `src/test/java`,
un fichier qui porte l'en-tête `GÉNÉRÉ … refresh-dal` et que la génération n'a pas produit
(classe retirée, renommée, déplacée) est **supprimé**, après annonce dans le plan ; un
dossier qui en devient vide aussi. Un fichier sans en-tête n'est jamais supprimé : il est
signalé (un ajout à la main dans un paquet généré).

Régénération : relire les fichiers écrits à la main et signaler, sans corriger, ce qui ne
suit plus la règle (version de Java ou d'Hibernate du `pom.xml`, base de
`hibernate.properties` qui ne correspond plus au domaine).

## 8. Vérifier

1. Aucune balise `{{` ni repère `__…__` dans `<dal>/<domaine>-dal`.
2. `mvn -q -f <dal>/<domaine>-dal/pom.xml verify` : compilation et `MappingTest`
   (`12-architecture-dal.md`, section 7). Une erreur dans un fichier **généré** se corrige
   dans la règle, le gabarit ou le calcul des variables, puis le fichier est régénéré ;
   jamais à la main dans le fichier.
3. **Déterminisme** : régénérer une seconde fois et vérifier qu'aucun fichier ne change
   (somme de contrôle de l'arborescence avant et après).
4. Si un projet produit par Modelio est disponible pour le même PIM, le comparer (sans
   `@objid` / `@mdl`, fins de ligne normalisées) : seuls les écarts voulus
   (`12-architecture-dal.md`, section 1) doivent rester.

Ne pas commiter sans demande.

## 9. Rendre compte

- **Traçabilité** : élément du PIM (`xmi:id`) → fichiers produits.
- Fichiers **créés**, **réécrits**, **supprimés**, **laissés tels quels**, orphelins signalés.
- Le mapping de chaque association, et les écarts avec le module MdaKitMathouic.
- Écarts acceptés, avertissements, et les **questions ouvertes** de `11-profil-dal.md`,
  section 6, que le PIM rend actuelles (ex. une classe composée par plusieurs classes, D11).
- Le résultat du build et de `MappingTest`, test par test, et celui du contrôle de
  déterminisme.
- Pour utiliser la DAL : `mvn install` dans `<dal>/<domaine>-dal`, puis la dépendance
  `<groupId>:<domaine>-dal` dans le module `service-dal` du serveur ; la base PostgreSQL de
  `hibernate.properties`.
