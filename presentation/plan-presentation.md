# Découper une application pour l'autonomie des équipes : plan de la présentation

> Statut : 2026-12-08, plan (pas encore les diapositives). Chaque section donne son **message
> clé**, les **points** à dérouler, le **visuel** prévu et ses **sources** dans le dépôt (les
> règles `.claude/rules/`, citées par leur numéro et leur section). Les points à trancher sont
> marqués « *(à préciser)* ».

| | |
|---|---|
| Public | Architectes logiciels, dont des architectes non codants ; techleads |
| Durée | *(à préciser)* |
| Fil rouge | Le domaine `Catalog` du laboratoire : la feature `Product` (liste, fiche, formulaire ; la recherche, éprouvée sur une variante) et la référence `Category`, choisie dans le formulaire (`docs/exemple-bout-en-bout.md`) |
| Ce que l'exemple est | Une preuve que le découpage est possible, et une source d'idées. Pas un modèle à recopier |
| Fil conducteur | Chaque diapositive technique porte un **bandeau** : *Indépendance servie · Bénéfice · Garde-fou*. L'auditoire n'a jamais à refaire lui-même le lien entre une technique et l'autonomie qu'elle donne |

---

## Partie 1 : Les enjeux

**Message clé** : une frontière n'existe que si elle est écrite comme un contrat, et que
l'outillage la fait respecter.

- **L'autonomie, à tous les niveaux de la réalisation** :

  | Niveau | Autonomie de… | … face à | Ce qu'elle coûte quand elle manque |
  |---|---|---|---|
  | Développeur | Le développeur | Ses coéquipiers | Attendre le code de l'autre, casser le code de l'autre |
  | Compétences | Le développeur front | Le développeur back de la même équipe | Attendre l'API pour avancer l'écran ; une équipe qui ne livre que si un profil « bout en bout » est disponible |
  | Équipe | La squad | Les autres squads | Synchronisations, livraisons couplées, régressions croisées |
  | Service | Le service en charge d'un domaine | Les services des autres domaines | Comités d'arbitrage, versions alignées de force, effet domino d'une évolution |

- **Clarifier les rôles.** L'application est découpée en niveaux emboîtés, et chaque frontière a
  quelqu'un qui en répond. Pour la présentation, ces niveaux sont illustrés par le vocabulaire
  de l'urbanisation des SI (zones, quartiers, îlots, blocs) : **ce n'est qu'un exemple**. Le bon
  découpage, celui qui sert le mieux la mission de Training Orchestra, est à définir par les
  architectes fonctionnels et métier. L'**architecte non codant** écrit les contrats de service
  **entre domaines**, le **techlead** ceux **entre features** de son équipe, le **développeur**
  celui de **son bloc** (partie 5).
- Un contrat de service dit les **entrées** et les **sorties** d'un composant, d'une feature ou
  d'un domaine, et rien de son implémentation.

**Visuel** : les niveaux en cercles concentriques, avec à chaque frontière son contrat et celui
qui l'écrit.

---

## Partie 2 : Les objectifs de la présentation

**Message clé** : montrer, sur un exemple qui tourne, qu'on peut découper une application pour
répondre à ces enjeux. Il doit donner aux équipes l'envie de proposer leur propre découpage.

- **Démontrer** : un domaine complet, de l'écran à la base, découpé selon ces principes,
  construit et lancé (sur PostgreSQL et sur un mock).
- **Inspirer, pas imposer** : l'exemple n'est pas à retenir intégralement. Les architectes
  repartent avec une **grille de lecture** : les couches techniques (horizontales) croisées
  avec les blocs fonctionnels (verticaux), et les contrats à écrire à chaque niveau.
- **Ce que l'exemple montre, et ce qu'il ne montre pas** (à dire franchement, dès le début) :

  | Niveau d'indépendance | Dans l'exemple |
  |---|---|
  | Développeur, compétences front / back, feature | **Montré** : construit, lancé, vérifié par scénarios |
  | Domaine | **Prouvé par construction** : si chaque composant d'un composite est indépendant, le composite est indépendant des autres composites. Aucun bloc ne dépend d'un bloc d'un autre domaine, et le build le vérifie (`projets-separes`). Un second domaine répéterait la même construction. Seul partage, hors de la plateforme : la DAL, gouvernée (préambule de la partie 3) |
  | Livraison | **Partiel** : une application serveur par domaine, mais un seul livrable front (§3.6) |
  | Évolution des contrats dans le temps | **Non traité** : question ouverte, posée aux architectes (partie 5) |
  | Données de test | **Démontré** : chaque niveau est derrière un contrat, donc remplaçable par un mock (proxy, exposition et BLL, DAL) ; un test utilise son propre mock au niveau où il s'exécute, et embarque les données de test dont il est responsable, indépendantes de celles des autres tests (§3.4). Les tests automatisés eux-mêmes ne sont pas l'objet de la présentation |

- **Hors périmètre** :
  - **le générateur MDA**, qui a produit l'exemple : c'est le moyen, pas le propos. Il revient
    une fois, comme ce qui compense le coût de la copie (préambule de la partie 3), et en
    annexe ;
  - **l'identification et les autorisations**. Une seule remarque : un découpage en niveaux
    emboîtés (dans l'exemple : zones, quartiers, îlots, blocs) permet des **droits d'accès très
    fins** sur les métiers. On peut ouvrir ou fermer chaque niveau : un regroupement de domaines,
    un domaine (son API), une feature (sa ressource `I<X>Service`) ou un bloc (un écran, une
    opération de son contrat), parce que chacun a déjà une frontière nommée. Dans l'exemple, le
    front lit déjà les statuts `401` et `403`, et la catégorie d'échec `forbidden` est réservée
    (`13` §2, §4.1). Les mêmes frontières servent à la livraison (§3.6).

---

## Partie 3 : Le découpage de l'exemple

### Préambule : des couches fonctionnelles et techniques indépendantes (synthèse)

**Message clé** : on a deux découpages indépendants. Les couches **horizontales** (les tiers
techniques) et les couches **verticales** (les blocs fonctionnels). Chaque bloc fonctionnel est
autonome de l'IHM jusqu'à une DAL partagée, seul point de couplage, assumé et gouverné.

- **La matrice** :

  ```text
                       Bloc ProductList  Bloc ProductDetail  Bloc ProductForm  …  (verticales)
  IHM (MVC, stateful)        │                 │                  │
  Exposition (BFF)           │                 │                  │
  BLL (stateless)            │                 │                  │
  DAL (stateless, partagée) ─┴─────────────────┴──────────────────┴──
  (horizontales)
  ```

- **Chaque couche technique cherche à respecter SOLID** : une seule responsabilité, un contrat,
  une implémentation interchangeable.

  | Couche | Responsabilité | État | Contrat | Implémentation |
  |---|---|---|---|---|
  | **IHM** | Porter l'état du processus métier dans le navigateur ; Modèle-Vue-Contrôleur ; règles métier **dynamiques** | Avec état (stateful) | Opérations `In` / `Out` / `InOut` du contrôleur, publiées par `index.ts` | Une fonctionnalité par écran |
  | **Exposition** | Backend For Frontend : une route, une opération du service ; aucune décision | Sans état | Les routes REST et leurs DTO, taillés pour les écrans | `<X>Controller` (Spring) |
  | **BLL** | **Seule** en charge des règles métier **statiques** | Sans état | `I<X>Service` | Injectée (Spring IoC) : `<X>Service` ou `<X>ServiceMock` |
  | **DAL** | **Seule** à accéder à la persistance | Sans état | `I<X>Repository`, `ITransactionRepository` | Injectée (Spring IoC) : `<X>RepositoryHibernateImpl` |

- **Un exemple de niveaux de découpage, emprunté à l'urbanisation des SI** : **Zone › Quartier ›
  Îlot › Bloc**.

  > **Attention, à dire à l'oral et à écrire sur la diapositive** : ces quatre niveaux ne sont
  > qu'un **support d'exemple**, tiré de la discipline de l'urbanisation des SI. Ni leur nombre,
  > ni leurs noms, ni leurs frontières ne sont une proposition pour Training Orchestra. Le
  > découpage qui répondra le mieux à la mission de Training Orchestra est à définir par les
  > **architectes fonctionnels et métier**. Ce qui est à retenir, c'est le principe : à chaque
  > niveau, une frontière, un contrat, quelqu'un qui en répond, et un garde-fou.

  Correspondance avec le code de l'exemple :

  | Niveau (exemple) | Dans l'exemple | Contrat à sa frontière | Écrit par | Autonomie qu'il donne | Garde-fou |
  |---|---|---|---|---|---|
  | **Zone** | Un regroupement de domaines, réuni par l'application d'assemblage (prévue, pas encore produite) | Les bindings entre domaines, écrits par l'application | Architecte non codant | Entre services | Aucun domaine ne dépend d'un autre |
  | **Quartier** | Un domaine (`<<Domain>>` Catalog) : un stream front `@catalog/features` et une application serveur `catalog-backend` | Son API REST (les besoins d'API, les DTO) et les `exports` de son paquet | Architecte non codant | Le service d'un domaine face aux autres domaines | `projets-separes`, modules Maven |
  | **Îlot** | Une feature (`<<Feature>>` Product) : une entité, ses écrans, sa ressource serveur `I<X>Service` | Les contrats de navigation (`02` §7.1) et `I<X>Service` | Techlead | La squad face aux autres squads | `fonctionnalites-separees` |
  | **Bloc** | Un composant fonctionnel (un écran : `ProductList`, `ProductForm`…) | Son contrat `In` / `Out` / `InOut`, publié par `index.ts` | Développeur | Le développeur face à ses coéquipiers | dependency-cruiser, `contrat-public` |

  Les tiers techniques traversent chaque bloc, avec leurs propres contrats (`I<X>Service`,
  `I<X>Repository`), séparés en modules Maven.

- **La DAL partagée : le point de couplage assumé, et comment on le gouverne.** C'est là que les
  architectes chercheront le couplage, et ils auront raison : une évolution du schéma par un
  domaine peut toucher les autres. On ne le cache pas, on le gouverne :
  - un **diagramme de classes navigable, sans cycle de dépendance**, modélise la persistance et
    la découpe selon les niveaux de responsabilité retenus (dans l'exemple : zones, quartiers,
    îlots, blocs) ;
  - le **sens de navigation** d'une association dit qui dépend de qui ; sans cycle, chaque
    niveau s'appuie sur celui du dessous sans le modifier ;
  - *(proposé, à préciser)* chaque classe a un niveau propriétaire, seul à la faire évoluer ;
    les autres ne la lisent que dans le sens de navigation permis ;
  - le **mapper** DTO ↔ Entity isole les écrans du schéma : une colonne renommée ne touche que
    le fichier de correspondance, pas le front.

  Dans l'exemple : le PIM de la DAL est rangé en packages (`catalog.gnl`, `variante`, `prix`)
  et ses associations ont un sens. Quand une association est portée par l'autre entité, le
  service met d'abord celle-ci à jour, sans dépendance croisée (`09` §7.3, §7.6 ; `10` §1 ;
  `11` §4 ; `12` §6.3).

- **Un principe transverse : copier plutôt que partager.** On le retrouve partout dans la suite :
  un ApiProxy par fonctionnalité, des types du modèle recopiés dans chaque fonctionnalité, des
  bindings qui traduisent d'un vocabulaire à l'autre, des DTO distincts des entités.
  - **Pourquoi** : **mutualiser du code crée nécessairement une dépendance entre tous ses
    consommateurs**. Une bibliothèque commune modifiée pour l'un touche les autres, et oblige à
    se coordonner. La copie est le prix à payer pour que le code reste indépendant.
  - **Ce qu'elle coûte** : de la productivité. Plus de code à écrire, à relire, à faire évoluer
    au même rythme.
  - **Ce qui compense** : une démarche **MDA**, avec ou sans IA. Le code répétitif est produit
    depuis le modèle ; chaque copie reste indépendante à l'exécution, mais toutes viennent
    d'une seule source. C'est le rôle du générateur dans l'exemple.
  - **Ce qu'on mutualise quand même** : la plateforme (`@platform/core`, `@platform/ui` : le
    bus, `Observable`, les composants présentationnels). Elle est stable, sans métier, et
    portée par une équipe dédiée : sa dépendance est assumée.

**Visuel** : la matrice ; puis le trajet d'une requête :

```text
ApiProxy du front ──HTTP──▶ <X>Controller ──▶ I<X>Service ──▶ <X>ServiceMock (tester le front)
                                                         └──▶ <X>Service ──▶ règles, mapper ──▶ DAL
```

**Sources** : `04` §1, §3, §12, §13 ; `09` §1, §3, §13.

### §3.1 Le Modèle-Vue-Contrôleur

> *Indépendance servie* : développeur, compétences · *Bénéfice* : un composant se comprend, se
> montre et se réutilise seul · *Garde-fou* : la vue ne reçoit que la lecture du modèle
> (refusé par le compilateur), règle `components` de dependency-cruiser

**Message clé** : un composant est une boîte noire, et son seul visage est son contrat. Le MVC
garde l'intérieur hors de vue des autres.

- **Modèle** : l'état du processus métier en cours (la saisie, la page, l'occurrence ouverte,
  l'attente et l'erreur de chaque appel). Il **porte** les données, il ne décide de rien.
- **Vue** : ce qui s'affiche. Elle ne voit du modèle que sa lecture (`<Écran>ModelReader`) : un
  `model.set…()` est refusé par le compilateur. Elle demande au contrôleur, sans jamais publier.
- **Contrôleur** : le traitement de l'état du processus, les règles métier **dynamiques**. Il
  est le seul à modifier le modèle, et il publie **en dernier**.
- **Règles dynamiques et statiques : où vit une règle ?**
  - *Dynamique* : liée au déroulement de la saisie dans le navigateur (validation à la frappe,
    bouton inactif pendant l'attente, enchaînement des écrans). Elle vit dans le contrôleur.
  - *Statique* : vraie quelle que soit l'IHM (unicité d'un nom, référence qui doit exister,
    cohérence entre champs). Elle vit dans la BLL, seule garante.
  - Exemple : « champ obligatoire » existe des deux côtés, avec le **même texte**, tiré du même
    modèle. Le front donne une réponse immédiate, le serveur garantit. « Ce nom est déjà pris »
    n'existe que côté serveur, et s'affiche pourtant sous son champ (`13` §4.2, §7).
- **Invariants de la vue** : autonome (elle tient son état de son modèle), embarquable (posée
  dans une page, elle fonctionne sans autre branchement), découplée (elle n'importe aucune autre
  vue ni fonctionnalité). Chaque composant se montre seul dans la démonstration du domaine ; dans un
  test, son proxy se remplace par un mock (§3.4).
- **Point d'extension** : le contrôleur de base est généré (le cadre de chaque opération) ; le
  contrôleur écrit à la main en hérite et redéfinit ce qu'il veut (les corps, les gardes).

**Visuel** : diagramme de séquence simplifié, sur le formulaire du produit (version détaillée
en annexe).

```mermaid
sequenceDiagram
    actor U as Utilisateur
    participant V as Vue
    participant C as Contrôleur
    participant M as Modèle
    participant A as ApiProxy
    participant B as Bus
    U->>V: tape « Chaise »
    V->>C: changeName("Chaise")
    C->>M: setName("Chaise")
    M-->>V: notify() : la vue relit le modèle
    U->>V: clique « Enregistrer »
    V->>C: save()
    Note over C: valide, puis appelle le serveur
    C->>A: saveProduct(…)
    A-->>C: product
    C->>M: range le produit
    C->>B: publish(saveOut, { product }) : en dernier
```

**Sources** : `04` §4, §5, §6 ; `07` §2 ; `13` §4.2.

### §3.2 La communication entre composants fonctionnels (IHM)

> *Indépendance servie* : développeur, squad, domaine · *Bénéfice* : écrire, remplacer ou
> réutiliser un composant sans toucher aux autres · *Garde-fou* : `fonctionnalites-separees`,
> chaîne d'événements, absence de cycle des bindings

**Message clé** : un développeur est complètement indépendant s'il respecte le contrat `In` /
`Out` / `InOut` de son composant. Il ne sait pas qui l'écoute.

- **Observer / observable par un bus** : des **canaux dédiés**, un par événement
  (`'ProductForm.save'`). Un composant **publie** sur ses canaux de sortie ; un **binding**
  **écoute** ces canaux et appelle le contrat d'entrée d'un autre composant.
- **Le binding traduit** le modèle de celui qui publie dans le modèle de celui qui écoute
  (anti-corruption : une application du principe « copier plutôt que partager »). Il appartient
  à l'application qui assemble, pas aux composants.
- **Le contrat d'un composant** :

  | Stéréotype | Appelée par | Publie |
  |---|---|---|
  | `In` | Un binding (contrat d'entrée) | Jamais |
  | `Out` | La vue seulement | Son succès, sur `<opération>Out` |
  | `InOut` | Un binding **et** la vue | Son succès, sur `<opération>Out` |

**Visuel** : diagramme de séquence publish / subscribe simplifié, après l'enregistrement d'un
produit (version détaillée, avec la navigation et le changement d'adresse, en annexe).

```mermaid
sequenceDiagram
    participant F as Formulaire
    participant B as Bus
    participant BL as Binding liste
    participant L as Liste
    participant BN as Binding navigation
    participant N as Navigation
    participant BF as Binding fiche
    participant D as Fiche
    F->>B: 1. publish(saveOut, { product })
    B->>BL: 2. saveOut
    BL->>L: 3. refresh(), In : la liste se recharge
    B->>BN: 4. saveOut
    BN->>N: 5. openProduct(product.id), InOut
    N->>B: 6. publish(showProductOut, { productId })
    B->>BF: 7. showProductOut
    BF->>D: 8. setProductId(productId), In : la fiche se relit
```

- **La séquence expliquée** :
  1. Le formulaire publie `saveOut`. Il ne sait pas qui écoute.
  2. et 3. La liste est rafraîchie par un binding qui traduit « un produit enregistré » en
     « la liste est périmée ».
  4. à 6. La navigation ouvre la fiche : l'adresse change, et publie ce qu'elle montre.
  7. et 8. La fiche reçoit l'identifiant à afficher, et relit le produit.
  Une même **chaîne d'événements** suit tout le parcours : une boucle serait refusée.
- **L'indépendance du développeur** : le formulaire, la liste et la fiche sont écrits sans se
  connaître ; seul leur contrat est partagé. Changer qui écoute `saveOut` ne touche pas au
  formulaire.
- **Le même principe à l'échelle des domaines** (l'indépendance du composite découle de celle
  de ses composants) : deux
  domaines ne se connaissent pas. Un événement d'un autre domaine arrive par un binding de
  l'application d'assemblage ; une donnée de référence d'un autre domaine (les options d'une
  combobox) est lue par l'ApiProxy **propre** à la fonctionnalité qui en a besoin, comme une
  copie (`<Référence>Option`) qui la protège des changements de l'autre domaine.

**Sources** : `04` §3, §5, §7, §8, §9 ; `02` §7.

### §3.3 La couche proxy et l'exposition (succinct)

> *Indépendance servie* : compétences front / back, domaine · *Bénéfice* : le front avance
> sans le back ; les écrans ne voient jamais la base · *Garde-fou* : les modules Maven (le
> contrat ne voit ni Spring ni la DAL)

**Message clé** : peu de concepts d'architecture ici, mais deux frontières nettes. Le proxy est
le seul à parler au serveur, l'exposition est la seule à parler HTTP.

- **ApiProxy** : un par fonctionnalité, même si deux fonctionnalités lisent la même ressource
  (copier plutôt que partager). **StorageProxy** pour le stockage local (la taille de page).
- **Exposition BFF** : des DTO taillés pour les écrans, jamais pour la base ; un contrôleur
  mince ; un seul corps d'erreur, `{ message, errors?, errorId? }`. Le front classe chaque échec
  par famille de statut.
- **Le mock et la production réalisent le même contrat `I<X>Service`** et appellent le même
  validateur de convention : le front avance sans le back, et les deux répondent les mêmes
  erreurs. C'est le partage voulu des compétences front et back dans l'équipe (`09` §10).

**Sources** : `04` §13 ; `09` §5, §6, §10, §12 ; `13`.

### §3.4 L'injection de dépendances : règles métier et accès aux données

> *Indépendance servie* : couches techniques, client · *Bénéfice* : remplacer une
> implémentation, faire du spécifique sans toucher au code commun · *Garde-fou* : le service
> ne connaît que des interfaces ; seule la configuration connaît les implémentations

**Message clé** : le service ne connaît que des contrats. La configuration choisit
l'implémentation, ce qui ouvre la porte au spécifique sans toucher au code commun.

- **BLL** : `I<X>Service` et son implémentation. Les règles métier **statiques** sont dans
  `<X>ServiceBusinessRule` (une base générée, un corps écrit à la main). Injecter une autre
  règle permet par exemple le **spécifique** d'un client (illustration : une règle de remise
  propre à un client, injectée par sa configuration).
- **DAL** : `I<X>Repository`, l'implémentation Hibernate injectée ; une transaction neuve à
  chaque opération (portée prototype), ouverte et fermée explicitement par le service.
- **Profils Spring** `mock` et `production` : un seul `I<X>Service` actif par ressource, choisi
  par la configuration.
- **Le mapper DTO ↔ Entity** fait le pont entre le langage des écrans et celui de la
  persistance : les deux côtés évoluent sans se toucher. Le pont est écrit une fois, dans un
  fichier de correspondance.
- **Un mock à chaque niveau, donc des données de test indépendantes.** Chaque niveau est
  derrière un contrat, donc remplaçable :

  | Niveau | Mock |
  |---|---|
  | Proxy (front) | L'ApiProxy, un module de fonctions remplaçable dans un test : le front sans serveur |
  | Exposition, BLL | `<X>ServiceMock`, réalisé dans l'exemple : il réalise `I<X>Service` en mémoire (`09` §10) |
  | DAL | Une implémentation mock de `I<X>Repository`, permise par le contrat injecté ; l'exemple teste déjà la DAL seule, sur une base H2 en mémoire (`12` §7) |

  Un test utilise **son propre mock, au niveau où il s'exécute**, et **embarque les données de
  test dont il est responsable** : elles ne dépendent d'aucun autre test, et aucun autre test
  ne dépend d'elles. Les tests automatisés ne sont pas l'objet de la présentation ; leur
  faisabilité, elle, est démontrée.

**Visuel** : le diagramme de classes de `09` §4 (contrôleur → contrat → mock ou production →
règles, mapper, repositories), ou la séquence de modification de `09` §7.3.

**Sources** : `09` §4, §7, §8, §11 ; `10` §1 ; `12` §3.

### §3.5 Faire respecter les frontières

> *Indépendance servie* : tous les niveaux · *Bénéfice* : une frontière ne s'érode pas avec le
> temps ni avec la pression des délais · *Garde-fou* : le build lui-même

**Message clé** : une frontière n'existe que si le build refuse de la franchir. C'est la
promesse de la partie 1, tenue.

- **La surface publique** : une fonctionnalité ne publie que deux fichiers, `index.ts` (ses
  contrats, pour les bindings) et `composition.tsx` (sa vue et ses instances, pour
  l'application), par le champ `exports` de son paquet. Rien d'autre n'est atteignable.
- **La règle de dépendance, vérifiée au build** (dependency-cruiser, une règle par frontière) :

  | Règle | Ce qu'elle interdit |
  |---|---|
  | `fonctionnalites-separees` | Qu'une fonctionnalité importe une autre fonctionnalité |
  | `projets-separes` | Qu'un domaine importe un autre domaine |
  | `contrat-public`, `demo-par-le-paquet` | Qu'une application atteigne autre chose que la surface publique |
  | `bus-reserve` | Qu'autre chose qu'un contrôleur ou un binding touche au bus |
  | `fonctionnalites-sans-routeur` | Qu'une fonctionnalité lise l'adresse |
  | `pas-de-cycle` | Tout cycle d'imports |

- **Côté serveur** : les modules Maven. Le contrat (`service`) ne voit que le JDK ; le contrôleur
  ne voit aucune implémentation ; seule la configuration connaît Hibernate.
- **Le compilateur** : la vue ne reçoit que la lecture du modèle ; un message hors contrat sur
  un canal est refusé.
- **À l'exécution** : la chaîne d'événements refuse une boucle ; avant d'écrire les bindings,
  leur graphe est vérifié sans cycle.
- **Quand un contrat change** : après une régénération, le build dit ce qui manque dans le code
  écrit à la main (opération disparue, paramètre changé). La rupture est vue au build, pas en
  production.

**Visuel** : démonstration en direct. Ajouter dans `ProductForm` un import de `ProductList`,
lancer `npm run build` : le build s'arrête sur `fonctionnalites-separees`, avant la
compilation. *(À répéter avant la séance, pour capturer le message exact.)*

**Sources** : `04` §3, §4.4, §7, §8, §12 ; `09` §3, §13.

### §3.6 Livrer : un livrable, des niveaux activables

> *Indépendance servie* : service, client · *Bénéfice* : chaque client reçoit ce qu'il a acheté,
> sans livraison spécifique · *Garde-fou* : les frontières nommées des §3.2 et §3.5

**Message clé** : l'indépendance de développement ne donne pas, à elle seule, l'indépendance de
livraison. Ici, on livre tout, et on **active** par niveau.

- **Aujourd'hui, dans l'exemple** :
  - côté serveur, **une application par domaine** : chaque domaine se déploie seul ;
  - côté front, un **monolithe modulaire** : les paquets des domaines sont assemblés à la
    construction, en un seul livrable (`04` §2, §3). Les équipes développent seules, mais livrent
    ensemble.
- **Perspective : Maestro pilote le découpage.** Dans un futur plus ou moins proche, l'application
  Maestro pourrait gérer elle-même ce découpage. Training Orchestra pourrait alors **activer ou
  désactiver** une zone, un quartier, un îlot ou un bloc pour un client, et vendre des modules
  en plus (**upselling**) sans rien livrer de spécifique. Le découpage technique devient un
  levier commercial. (Les niveaux restent ceux de l'exemple : ce sont ceux que définiront les
  architectes fonctionnels et métier qui seraient activés.)
- **Pourquoi c'est possible** : chaque niveau a déjà une frontière nommée, un contrat et un point
  d'assemblage (l'application qui crée les bindings et place les vues). Les mêmes frontières
  servent les droits d'accès (partie 2) et l'activation.
- **Ce qui reste ouvert** : l'évolution d'un contrat dans le temps. Quand un domaine change son
  API, comment ses consommateurs suivent-ils, et qui négocie ? (partie 5).

**Sources** : `04` §1, §2, §3 ; `09` §3.

---

## Partie 4 : Les bénéfices, et ce qu'ils coûtent

**Message clé** : l'indépendance a un prix, connu et compensable. Le bilan est positif, à
condition de le regarder en face.

- **Les bénéfices, et leur preuve dans l'exemple** :

  | Bénéfice | Preuve dans l'exemple |
  |---|---|
  | Développer en parallèle | Formulaire, liste et fiche écrits sans se connaître (§3.2) |
  | Le front avance sans le back | Le mock et la production réalisent le même `I<X>Service` (§3.3) |
  | Réutiliser une fonctionnalité | Une vue embarquable, branchée par les seuls bindings : démonstration aujourd'hui, assemblage demain (§3.1, §3.2) |
  | Faire du spécifique sans toucher au code commun | Une règle métier injectée par la configuration (§3.4) |
  | Remplacer une implémentation | Profils `mock` / `production`, persistance derrière `I<X>Repository` (§3.4) |
  | Tester chaque niveau avec ses propres données | Un mock par niveau, derrière chaque contrat : proxy, `<X>ServiceMock`, `I<X>Repository` (§3.4) |
  | Faire évoluer le schéma sans toucher aux écrans | Le mapper et son fichier de correspondance (préambule) |
  | Une frontière qui ne s'érode pas | Le build refuse de la franchir (§3.5) |
  | Vendre par module (upselling) | Perspective Maestro : activer ou désactiver chaque niveau par client (§3.6) |

- **Les coûts, et ce qui les compense** :

  | Coût | Compensation |
  |---|---|
  | Du code dupliqué (copier plutôt que partager) : une perte de productivité | Une démarche MDA, avec ou sans IA : une seule source, des copies produites |
  | Plus de fichiers et d'intermédiaires (un binding par paire de composants) | Des conventions régulières, sans cas particulier ; le code répétitif est généré |
  | Un bus plus difficile à suivre qu'un appel direct | La chaîne d'événements et le journal `[bus]` donnent le chemin causal de chaque événement |
  | Le mock peut diverger de la production | Même contrat, même validateur de convention ; la divergence est voulue et bornée (`09` §10) |
  | Une copie de donnée peut être périmée | Chaque contrat de sortie dit les copies qu'il invalide (`04` §10, §17) |
  | La persistance est lue en entier pour une page | Évolution prévue de la DAL (`09` §7.5, §16) |

**Visuel** : la balance, bénéfices d'un côté, coûts et compensations de l'autre.

---

## Partie 5 : Qui écrit quel contrat

**Message clé** : la responsabilité d'un contrat suit le niveau de découpage. Les niveaux
ci-dessous sont ceux de l'exemple ; le découpage réel est défini par les architectes
fonctionnels et métier, et chacun de ses niveaux reçoit de même son responsable.

- **L'architecte non codant** ne donne que les contrats **entre domaines**, aux frontières des
  quartiers et des zones : l'API REST d'un domaine (besoins d'API, DTO) et ce qu'un domaine
  publie ou reçoit d'un autre (les bindings de l'application d'assemblage).
- **Le techlead** de l'équipe donne les contrats **entre features** de son domaine, aux
  frontières des îlots : contrats de navigation, canaux publiés et bindings entre features,
  interfaces `I<X>Service`.
- **Le développeur** donne le contrat **de son bloc**, à l'intérieur d'une feature : les
  opérations `In`, `Out` et `InOut` de son composant, dans le cadre des contrats posés par le
  techlead entre les features.
- **À quoi ressemble ce que livre l'architecte** : la table des besoins d'API d'un domaine
  (`02` §8), une ligne par opération : la requête, le corps, la réponse, les erreurs. Pas une
  ligne de code.

  | Opération | Requête | Réponse attendue |
  |---|---|---|
  | `getProductPage` | `GET /api/products?page={n}&taille={t}` | `{ items, page, size, totalItems, totalPages }` ; `400` |
  | `getProduct` | `GET /api/products/{id}` | Le produit ; `404` |
  | `saveProduct` | `POST /api/products`, `id` à `null` pour une création | `201` ou `200` et le produit ; `400` ; `404` |
  | `deleteProduct` | `DELETE /api/products/{id}` | `204` ; `404` |

- **L'évolution d'un contrat** *(à préciser)* : celui qui écrit un contrat en négocie
  l'évolution avec ses consommateurs. Comment rester compatible, combien de temps, avec quelle
  annonce ? L'exemple ne le traite pas ; c'est la première question à poser aux architectes.
- Dans l'exemple, ces contrats sont portés par le modèle (PIM), et le reverse les documente
  (`14`).

---

## Partie 6 : Conclusion

- **Ce qu'il faut retenir** : deux découpages indépendants (technique et fonctionnel), des
  frontières écrites comme des contrats, des garde-fous qui les font respecter au build, et une
  copie préférée au partage, compensée par le MDA.
- **Ce qu'il faut adapter** : le découpage lui-même (les niveaux zone, quartier, îlot, bloc
  n'étaient qu'un exemple tiré de l'urbanisation des SI ; c'est aux architectes fonctionnels et
  métier de définir celui qui sert la mission de Training Orchestra), les noms, les outils, le
  nombre de couches. Le principe reste : un contrat par frontière, et quelqu'un qui en répond.
- **Ce que l'exemple ne prouve pas encore** : la livraison séparée du front (un seul
  livrable), l'évolution des contrats dans le temps. Les tests automatisés ne sont pas l'objet,
  mais leur faisabilité est démontrée (un mock par niveau, §3.4). L'indépendance
  entre domaines, elle, est prouvée par construction : un composite dont chaque composant est
  indépendant est indépendant des autres composites.
- **Une perspective** : un découpage aux frontières nommées pourrait un jour être piloté par
  Maestro, qui activerait ou désactiverait chaque niveau par client (upselling, §3.6).
- **Des questions pour lancer les équipes** : quels niveaux de découpage servent la mission de
  Training Orchestra, et qui, parmi les architectes fonctionnels et métier, les définit ? Qui
  écrit aujourd'hui le contrat entre deux domaines, et qui en négocie l'évolution ? Où notre
  modèle de persistance a-t-il des cycles ?
- **Ouvrir sur un plan d'action concret** : deux projets sont éligibles à ce modèle.
  - **Maestro** lui-même, pour la gestion centralisée des déploiements ou du monitoring ;
  - **le portail apprenant**, avec une **DAL qui embarque Maestro et ses APIs**.

---

## Annexes

- Les règles du dépôt (`.claude/rules/`), qui détaillent chaque point.
- La démonstration de bout en bout : `docs/exemple-bout-en-bout.md` (le domaine Catalog,
  construit de zéro, 12 scénarios dont un `400` sous son champ, un `404`, un `500` avec
  `errorId`, un `502`).
- Le générateur MDA, en une diapositive : le modèle Modelio, les PIM, les `refresh-*`, le
  reverse ; ce qui compense le coût de la copie.
- Les diagrammes détaillés, pour les questions des architectes codants.

### Annexe A : §3.1 en détail (formulaire du produit)

```mermaid
sequenceDiagram
    actor U as Utilisateur
    participant V as ProductFormView
    participant C as ProductFormController
    participant M as ProductFormModel
    participant A as productApi (ApiProxy)
    participant B as eventBus
    U->>V: tape « Chaise »
    V->>C: changeName("Chaise")
    C->>M: setName("Chaise"), setNameError(null)
    M-->>V: notify() : la vue relit le modèle
    U->>V: clique « Enregistrer »
    V->>C: save()
    Note over C: cadre généré : validation des champs obligatoires
    C->>B: beginEventChain()
    C->>M: setSavePending(true)
    M-->>V: notify() : bouton inactif
    C->>A: saveProduct(productId, name, categoryId)
    A-->>C: product
    C->>M: setSavePending(false), puis le corps saveBody(product)
    M-->>V: notify()
    C->>B: publish(saveOut, { product }, chain) : en dernier
```

### Annexe B : §3.2 en détail (avec la navigation et le changement d'adresse)

```mermaid
sequenceDiagram
    participant FC as ProductFormController
    participant B as eventBus
    participant LB as ProductList/ProductFormBinding
    participant LC as ProductListController
    participant NB as Navigation/ProductFormBinding
    participant NC as NavigationController
    participant RO as ProductRouteObserver
    participant DB as ProductDetail/NavigationBinding
    participant DC as ProductDetailController
    FC->>B: 1. publish(saveOut, { product }, chain)
    B->>LB: 2. catchSave(message, chain)
    LB->>LC: 3. refresh(chain), In
    Note over LC: la liste repasse à « pas commencé » : sa vue recharge
    B->>NB: 4. catchSave(message, chain)
    NB->>NC: 5. openProduct(product.id, chain), InOut
    Note over NC: la demande et sa chaîne sont rangées dans le modèle
    NC-->>RO: 6. notify() : une demande attend
    RO->>RO: 7. navigate("/products/42")
    RO->>NC: 8. showProduct("42"), Out
    NC->>B: 9. publish(showProductOut, { productId }, chaîne poursuivie)
    B->>DB: 10. catchShowProduct(message, chain)
    DB->>DC: 11. setProductId("42", chain), In
    Note over DC: la fiche repasse à « pas commencé » : sa vue relit le produit
```
