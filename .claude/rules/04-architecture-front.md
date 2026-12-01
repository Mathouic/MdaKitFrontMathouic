# Architecture du code front produit

> Statut : 2026-11-27 ; erreurs du 2026-12-01 (`13-exceptions.md`). Cette règle est **autonome** : elle dit tout ce que le générateur
> et le développeur doivent savoir de l'architecture du code React produit depuis le PIM.
> Elle porte le **pourquoi** et les **invariants**. Elle ne dit ni quels éléments le PIM
> fait naître (`02-pim-vers-code.md` et les règles de vue `05-vue-list.md`,
> `06-vue-detail.md`, `07-vue-form.md`), ni la forme ligne à ligne des fichiers : celle-ci
> est dans les gabarits, `.claude/rules/template/` (section 11 de `02-pim-vers-code.md`).
> Un gabarit qui contredit cette règle est signalé ; la règle fait foi.

## 1. Objet et périmètre

Le code produit est un **monolithe modulaire** : des fonctionnalités autonomes, reliées
par un bus d'événements et branchées par l'application qui les assemble. Le générateur
produit, pour un domaine :

- les **fonctionnalités** (`src/features/<Écran>`), une par classe d'écran ;
- les **bindings** qui branchent les écrans entre eux et sur la navigation ;
- la **démonstration** du domaine (`demo/`) : navigation, pages, routes, menu, `App`.

Il ne produit **ni** le layout, **ni** les pages, **ni** les routes, **ni** le menu,
**ni** la navigation de l'**application d'assemblage** : son équipe les écrit, en offrant
les contrats de navigation attendus (`02-pim-vers-code.md`, section 7.1).

**Applications, pour l'instant** : la seule application est la **démonstration** de
chaque domaine, un premier assemblage automatique de ses features. Une application
d'assemblage, qui réunit des features de plusieurs domaines, viendra plus tard ; les
règles qui la concernent préparent ce cas sans qu'aucune ne soit produite.

Chaque concept a une traduction **régulière**, sans cas particulier : ce qu'un
développeur assurerait par discipline (transmettre la chaîne, publier en dernier) est
assuré par le cadre généré. Une règle se juge sur les cas généraux (plusieurs écrans,
plusieurs domaines), jamais sur « ce cas n'existe pas dans le PIM livré ».

## 2. Stack technique

| Domaine | Choix (versions des `package.json` produits) |
|---|---|
| Langage | TypeScript `~7.0.2` (compilateur natif), `strict` |
| Interface | React et React DOM `^19.3.1` (`@types/react`, `@types/react-dom` `^19.3.0`), composants fonctions, `StrictMode` |
| Build, serveur de développement | Vite `^8.3.5`, `@vitejs/plugin-react` `^6.1.2` ; `@types/node` `^24.19.2` pour `vite.config.ts` |
| Style | CSS Modules (`<Composant>.module.css`) |
| Routage | React Router `^8.5.2`, mode déclaratif (paquet `react-router`) ; **dans les applications seulement** |
| État | Classes du modèle (`Observable`), lues par `useSyncExternalStore` (`useObservable`) ; aucune bibliothèque d'état |
| Accès aux données | `fetch`, enveloppé par l'ApiProxy de chaque fonctionnalité ; `localStorage` par son StorageProxy |
| Entre fonctionnalités | Bus d'événements de la plateforme (`@platform/core/bus`) |
| Dépôt | Un dépôt, *workspaces* npm (`platform/*`, `streams/*`), un `npm install` à la racine ; assemblage **à la construction** (paquets livrés en sources TypeScript, un seul livrable) |
| Règle de dépendance | dependency-cruiser `^18.7.2`, analyseur `swc` (`@swc/core` `^1.16.22`), une configuration par projet |
| Back-end de développement | API REST bouchonnée (skill `refresh-backend-mock`) ou API réelle, derrière le relais `/api` de Vite |
| Tests | À réaliser (Vitest et Testing Library envisagés) |

Les noms des paquets sont fixés (section 3) : `@platform/core`, `@platform/ui`, et
`@<domaine>/features` par domaine. Un projet d'équipe se construit par `npm run build` = `npm run deps && tsc -b && vite build` :
une dépendance interdite arrête le build avant la compilation.

### Contraintes de compilation (`tsconfig.app.json`)

| Option | Conséquence pour le code produit |
|---|---|
| `strict` | Aucun `any` implicite ; `null` traité partout (`T \| null`, jamais `undefined` dans le modèle) |
| `verbatimModuleSyntax` | Un import de type s'écrit `import type` (ou `type X` dans l'accolade) |
| `noUnusedLocals`, `noUnusedParameters` | Aucun import, variable ni paramètre inutilisé ; un paramètre volontairement ignoré commence par `_` (`_chain`) |
| `erasableSyntaxOnly` | Ni `enum`, ni `namespace`, ni propriété déclarée dans le constructeur (`this.model = model` explicite) |
| `noFallthroughCasesInSwitch` | Chaque `case` se termine |

Autres options : `moduleResolution: bundler`, `module: esnext`, `target: es2023`,
`jsx: react-jsx` (imports sans extension, modules ES seulement) ; `types: ["vite/client"]`
et `allowArbitraryExtensions` (`import.meta.env` et CSS Modules typés) ;
`include: ["src", "demo"]`. La plateforme a les mêmes options, sans Vite.

## 3. Équipes, projets et paquets

| Projet | Paquet | Équipe | Contenu |
|---|---|---|---|
| `platform/core` | `@platform/core` | Plateforme | `Observable`, `useObservable`, `bus/` (`EventBus`, `EventChain`, `Channel`, `EventMessage`, `EventMessageListener`) |
| `platform/ui` | `@platform/ui` | Plateforme | Composants **présentationnels** : `ErrorAlert`, `ViewErrorBoundary` ; ni bus, ni modèle |
| `streams/<domaine>` | `@<domaine>/features` | *Stream* du domaine | Ses fonctionnalités (`src/features/`) et sa démonstration (`demo/`) |
| Application d'assemblage | — | Application | Navigation, layout, pages, bindings entre domaines |

- La plateforme est **copiée** des sources du module (`src/platform`) ; elle se corrige
  dans le module, jamais dans la copie.
- Un paquet publie ses sources fichier par fichier par le champ `exports` de son
  `package.json` : `./<Écran>` → `index.ts`, `./<Écran>/composition` →
  `composition.tsx`. Rien d'autre n'est public.
- React, `@platform/core` et `@platform/ui` sont en `peerDependencies` (et
  `devDependencies`) ; `resolve.dedupe` de Vite garde **une seule copie** : **un seul
  bus**.
- **Un domaine ne dépend jamais d'un autre domaine** (`projets-separes`) : deux domaines
  ne se connaissent pas ; les bindings entre eux sont dans l'application d'assemblage.
- **Donnée de référence d'un autre domaine** (options d'une combobox) : lue par la
  fonctionnalité qui en a besoin, par son **propre** ApiProxy (copie anti-corruption,
  `<Référence>Option`). Un **événement** d'un autre domaine lui arrive par un binding de
  l'application.
- **Démonstration** (`streams/<domaine>/demo`) : une application à part entière, qui
  importe ses fonctionnalités **par le nom du paquet** (`demo-par-le-paquet`), sur son
  propre port, avec un relais `/api` vers le back-end (en-tête `Origin` retiré : un
  appel de serveur à serveur échappe à CORS).

## 4. Une fonctionnalité

### 4.1 Les vues

Une **vue** est :

1. **autonome** : elle tient son état de son modèle et s'y abonne elle-même ; ses props
   ne servent qu'à lui donner son modèle et son contrôleur, jamais l'état d'une autre
   vue ;
2. **embarquable** : posée dans une page avec son modèle et son contrôleur, elle
   fonctionne sans autre branchement ; sans binding, elle montre son état par défaut (une
   liste se pagine seule, un formulaire s'ouvre en création) ;
3. **découplée** : elle ne référence, n'importe ni n'appelle aucune autre vue ni aucune
   autre fonctionnalité.

Une fonctionnalité est ainsi **réutilisable** d'une application à l'autre : seuls les
bindings changent.

### 4.2 Les pièces

| Pièce | Fichier | Rôle et invariants |
|---|---|---|
| Types du domaine | `model/<Type>.ts` | `type X = { readonly … }` ; publics en lecture, jamais modifiés en place |
| Modèle | `model/<Écran>Model.ts` | **Porte** les données, ne décide de rien : `extends Observable implements <Écran>ModelReader` ; attributs privés, un accesseur (`get…`, `is…` pour un booléen) et un modificateur (`set…`, qui appelle `notify()`) par attribut ; porte l'état des appels (R1). Ne connaît ni contrôleur, ni contrat, ni api |
| Lecteur du modèle | `model/<Écran>ModelReader.ts` | `interface … extends ObservableReader` : les accesseurs seuls ; ce que la vue voit du modèle |
| Contrôleur de base | `controller/<Écran>BaseController.ts` | Généré, `abstract` : le modèle reçu par le constructeur (`protected readonly model`), le **cadre** de chaque opération, un corps `protected abstract <opération>Body(…)` par opération |
| Contrôleur | `controller/<Écran>Controller.ts` | Écrit à la main, `extends <Écran>BaseController` : les corps, les gardes R4 (par redéfinition), ce que le modèle ignore (attribut `private`) |
| ApiProxy | `api/<entité>Api.ts` | Module de fonctions `async`, importé par espace de noms ; **seul** à parler au serveur ; appelé par le contrôleur seul ; un échec est toujours un `ApiError` |
| Erreur d'API | `api/ApiError.ts` | Généré : la classe `ApiError` (catégorie, statut, erreurs par champ, `errorId`) et la **classification** d'une réponse en échec (section 13) ; vue par l'api et le contrôleur seulement |
| Catégorie d'échec | `model/FailureKind.ts` | Généré : `type FailureKind = 'invalid' \| …` (`13-exceptions.md`, section 2) ; un type du modèle, parce qu'il est transporté par les canaux d'échec (un contrat n'importe pas `api/`) |
| StorageProxy | `api/<donnée>Storage.ts` | Module de fonctions **synchrones** ; **seul** à toucher `localStorage` ; jamais en échec visible (valeur illisible ou non permise → `null`, écriture refusée → journalisée) ; clé préfixée et versionnée |
| DTO | `api/<Nom>Dto.ts` | Objet de **transport** que le modèle ne garde pas (`<Entité>PageDto`) ; vu par l'api et le contrôleur seulement |
| Contrat d'entrée | `contracts/in/<Opération>In.ts` | Une interface par opération `<<In>>` / `<<InOut>>`, dans le vocabulaire de la fonctionnalité ; dernier paramètre `chain: EventChain`, obligatoire |
| Contrat de sortie | `contracts/out/<opération>Out.ts` | Le canal d'un événement et le type de son message ; un fichier par événement (et par échec) |
| Vue | `components/<Écran>View.tsx` (+ sous-composants) | Écrite à la main ; props `<Écran>ViewProps` (exporté) : `model: <Écran>ModelReader` et `controller: <Écran>Controller`, **toujours les deux** |
| Contrat publié | `index.ts` | Pour les **bindings** : contrats d'entrée (`export type`), contrats de sortie, types du modèle qu'ils transportent. Ni vue, ni modèle, ni contrôleur |
| Composition | `composition.tsx` | Pour l'**application** (`App`, pages) : la vue protégée par `ViewErrorBoundary` (importée sous le nom `Bare<Écran>View`, publiée sous son nom, mêmes props, `viewName="<Écran>View"`) ; les instances uniques, créées au chargement du module : le modèle, puis le contrôleur qui le reçoit |

Un type du modèle transporté par un contrat **fait partie du contrat**. La classe du
modèle n'est jamais transportée. Un type partagé par le modèle et son lecteur est importé
de son propre fichier, jamais de `<Écran>Model.ts` (sinon cycle d'imports).

### 4.3 Garde-fou : la vue ne voit que la lecture du modèle

La vue reçoit `model: <Écran>ModelReader` (un `model.set…()` est refusé par `tsc`) ; la
règle `components` lui refuse `model/<Écran>Model.ts` (pas de conversion) ; le
contrôleur garde son modèle `protected`. Reste possible un contournement délibéré
(`as unknown as …`), visible à la relecture.

La vue s'abonne par `useObservable(model)`, puis **lit le modèle directement** à chaque
affichage, sans copie : ni `useState` (l'état d'affichage, modale ouverte ou cartouche
déplié, est dans le modèle), ni `useEffect` d'abonnement. Elle ne modifie pas le modèle
et ne publie pas : elle demande au contrôleur. Elle appelle `controller.load()` dans un
`useEffect` qui dépend de ce qui rend le chargement nécessaire (`loaded`,
`loadPending`).

### 4.4 Generation Gap

Chaque fichier appartient à **un seul** régime, annoncé par son en-tête :

| Régime | En-tête | À la génération |
|---|---|---|
| **Généré** | `// GÉNÉRÉ depuis … (XMI/front/PIM.xmi) :` puis `// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération …` | Réécrit en entier ; supprimé (après annonce) s'il ne correspond plus au PIM |
| **Écrit à la main** | `// ÉCRIT À LA MAIN. Créé une seule fois par le générateur, jamais réécrit : …` (suivi de ce qu'on y met) | Créé complet s'il n'existe pas ; sinon **jamais touché**, même s'il ne compile plus |

- La répartition des fichiers est celle de `02-pim-vers-code.md`, section 9.
- Un fichier présent **sans** l'un des deux en-têtes n'est jamais écrasé : signalé.
- Après une régénération, le build dit ce qui manque dans les fichiers écrits à la main
  (`TS2515 … <opération>Body`, paramètres changés, accesseur disparu) : c'est voulu.
- Une erreur dans un fichier généré se corrige dans le générateur (ou dans le PIM),
  jamais dans le fichier, jamais en assouplissant la règle de dépendance.
- Un commentaire écrit à la main dans un fichier généré serait perdu : il va dans le
  fichier écrit à la main.

## 5. Le contrôleur : stéréotypes d'opération et cadres

Le **contrôleur contrôle son modèle**, et rien d'autre : il reçoit les commandes de la
vue et des bindings, appelle ses proxys, modifie le modèle par ses modificateurs, puis
publie, **en dernier**. Il n'est pas observable. Chaque opération porte, au-dessus de sa
(première) signature, `/**@stereotype In|Out|InOut */`.

| Stéréotype | Appelée par | Chaîne d'événements | Publie |
|---|---|---|---|
| `<<In>>` | Un binding (contrat d'entrée) | Reçue, inutilisée (`_chain`) | Jamais |
| `<<Out>>` | La vue seulement ; absente des contrats d'entrée | **Ouverte au début**, avant toute attente | Son succès sur `<opération>Out` |
| `<<InOut>>` | Un binding **et** la vue : surcharge, deux signatures (`(…)` et `(…, chain)`), un seul corps à `chain?` ; le contrat d'entrée ne déclare que la forme avec chaîne | Reçue et transmise ; ouverte si la vue appelle sans chaîne | Son succès sur `<opération>Out` |
| (aucun) | La vue ; ne touche aucun contrat | Synchrone : aucune ; asynchrone : ouverte au début, pour publier l'échec | Seulement son échec |

Invariants des cadres (générés dans `<Écran>BaseController`) :

- journalisation `[controller] <opération> : <arguments>` dans le cadre (un primitif dans
  le gabarit de chaîne, un objet en second argument de `console.log`) ;
- le corps d'abord, la publication **en dernier** (le bus est synchrone : un écouteur
  peut rappeler le contrôleur pendant `publish`) ;
- le cadre n'appelle **pas** `notify()` : les modificateurs le font ;
- le message est rangé dans une constante typée (`const message: <Opération>EventMessage`)
  avant `publish` ; une opération sans paramètre publie `{}` (type
  `Record<string, never>`) ;
- une garde fixée par convention (`05-vue-list.md`, `07-vue-form.md` : la même taille de page,
  validation de `save`, effacement de l'erreur d'un champ à la frappe) est **dans le
  cadre** ; une garde que la convention ne dit pas est écrite à la main, en redéfinissant
  l'opération (`override`) puis en appelant `super` (R4).

Un paramètre d'opération nommé `model` masquerait l'attribut du contrôleur : à signaler.

## 6. Opérations asynchrones et échecs

Une opération qui appelle **une** opération de son ApiProxy est **asynchrone** ; rien
d'autre ne la distingue. Toute opération qui appelle le serveur **peut échouer**.

| # | Règle |
|---|---|
| R1 | **Attente et échec déduits** : le modèle reçoit `<opération>Pending : boolean` (`is<Opération>Pending()`) et `<opération>Error : string \| null` (`get<Opération>Error()`) ; un chargement ajoute `loaded` (`isLoaded()`). La vue les lit (bouton inactif, film d'attente, `ErrorAlert`) sans écouter le bus |
| R2 | **Arguments du proxy par leur nom** : un paramètre du proxy prend la valeur du paramètre de même nom de l'opération, sinon de l'attribut de même nom du modèle, lu **au début** du cadre. Un attribut `null` qui alimente un paramètre obligatoire rend l'opération sans effet (rien n'est appelé, rien n'est publié) |
| R3 | **Résultat publié** : le message de succès d'une opération `<<Out>>` / `<<InOut>>` dont le proxy renvoie une valeur porte ses paramètres **et** ce résultat, nommé d'après son type (`saveOut { product }`) |
| R4 | **Ce que le modèle ne dit pas** (garde « déjà chargé », règle de saisie plus fine) s'écrit à la main, par redéfinition puis `super` |

Cadre d'une opération asynchrone, dans cet ordre : sans effet pendant l'attente ; gardes
de convention ; lectures R2 ; chaîne ouverte (ou reçue) ; attente levée, erreur effacée ;
appel du proxy dans un `try` / `catch` / `finally` qui ne contient **que** cet appel ;
attente levée dans le `finally`. Puis, en cas d'échec : raison rangée
(`<opération>Error`) et `<opération>FailedOut { <paramètres>, reason, kind }` publié ;
sinon le corps `<opération>Body(…, result)` et le succès publié (R3). La raison et la
catégorie viennent de fonctions de module `reasonOf(caught: unknown): string` (le message
d'un `ApiError` ; toute autre exception : « Erreur inattendue. », journalisée par
`console.error`) et `kindOf(caught: unknown): FailureKind` (`'server'` pour une
exception qui n'est pas un `ApiError`). Catégories et messages : `13-exceptions.md`.

**Erreurs par champ venues du serveur** (écritures seulement : `save`, `saveFilter`) :
pour un `ApiError` de catégorie `invalid`, le cadre range chaque erreur dont la clé désigne
un champ du modèle dans son `<champ>Error`, comme la validation locale, et réunit les
autres dans `<opération>Error` (`13-exceptions.md`, section 5.3). La vue ne change pas.

- La Promise est **toujours résolue** : un échec n'est jamais une exception pour
  l'appelant.
- Une exception dans le **corps** n'est jamais prise pour un échec du serveur. Une
  exception dans une opération synchrone est un défaut de développement, ni attrapée ni
  publiée ; un échec métier synchrone (validation) reste dans le modèle
  (`<attribut>Error`), sans publication.
- **Réponse périmée** (lectures seulement) : si un attribut lu par R2, ou le compteur de
  demandes, a changé pendant l'attente, la réponse est ignorée (ni corps, ni erreur, ni
  publication) et la vue redemande. La réponse d'une **écriture** n'est jamais ignorée :
  le serveur a agi, l'événement doit être publié.
- **« Pas commencé »** (`markLoadNotStarted()`, généré) : `loaded` à faux, erreur de
  chargement à `null`, compteur de demandes augmenté ; l'attente n'est **pas** touchée
  (la lever laisserait partir un second chargement pendant le premier).
- **Un paramètre d'adresse ne fait pas appeler le serveur par un contrat d'entrée** :
  l'opération `<<In>>` range la valeur et remet le chargement à « pas commencé » ; la vue
  redemande `load()`. `load()` reste la seule opération de lecture, avec un seul canal
  d'échec. Un chargement réussi n'est pas publié.

## 7. Le bus et les canaux

Le bus (`@platform/core/bus/…`, hors de React) : `EventBus.ts` (instance unique
`eventBus` : `beginEventChain()`, `publish(canal, message, chain)`,
`subscribe(canal, écouteur)` qui renvoie le désabonnement), `EventChain.ts` (chaîne
immuable : `correlationId`, chemin causal, `hasPassedThrough`, `follow`), `Channel.ts`,
`EventMessage.ts`, `EventMessageListener.ts` (un écouteur `(message, chain)`).

- **Un canal par événement** : le canal dit ce qui a eu lieu ; le message ne porte que
  ses données, **sans champ `name`**, en `readonly` (le même objet est donné à tous les
  écouteurs).
- **Nom du canal** : `'<Écran>.<opération>'` (`'ProductList.goToPage'`), `'<Écran>.<opération>Failed'`
  pour un échec, `'Navigation.<opération>'` pour la navigation. La constante ne porte pas
  le préfixe (`goToPageOut`).
- **Le contrat de sortie appartient à qui publie** (langage publié) : le contrôleur ne
  sait pas qui écoute.
- **Notification synchrone** : `publish` appelle les écouteurs aussitôt, un par un, sur
  une copie de la liste ; React regroupe les ré-affichages.
- **Typage par canal** : un message hors contrat, ou une publication sans chaîne, est
  refusé au build.
- **Qui fait quoi** : **publier**, seul un contrôleur ; **écouter le bus**, seul un
  binding ; **s'abonner à un modèle**, seule une vue (par `useObservable`). Le bus est
  réservé aux contrôleurs et aux bindings (`bus-reserve`).
- **Chorégraphie** : une fonctionnalité réagit seule à ce qu'elle reçoit ; une opération
  `<<InOut>>` peut publier à son tour.
- Un modificateur notifie **toujours**, le bus publie **toujours** : ni le modèle ni le bus
  ne comparent l'ancienne et la nouvelle valeur (une comparaison masquerait les boucles).
  Une opération sans effet pour la même valeur ne l'est que par une garde de convention
  (section 5), qui n'ouvre alors ni chaîne ni publication.

**Garde-fou 1 : la chaîne d'événements.** Une commande de l'utilisateur ouvre une chaîne
**avant** toute attente et la donne à chacun de ses `publish` ; un binding la reçoit avec
le message et la passe au contrat d'entrée qu'il appelle ; un `<<InOut>>` la redonne à
ses `publish`. Avant de publier, le bus demande `hasPassedThrough(canal)` : si oui, il
**refuse** la publication et la journalise (`console.error` d'une `Error`, avec la pile
jusqu'au binding fautif). Une boucle est un **défaut de développement**, à corriger
avant la mise en production ; arrêtée, elle peut laisser des fonctionnalités en
désaccord. Chaque ligne `[bus]` donne le numéro et le chemin de la chaîne.

**Garde-fou 3 : isolement.** `Observable.notify()` isole chaque abonné, `publish` chaque
écouteur (`try` / `catch`, `console.error`) : les suivants sont appelés. Ces erreurs sont
journalisées, jamais affichées. (La numérotation des garde-fous est gardée.)

## 8. Bindings

- Un **binding** (`bindings/<Cible>/<Source>Binding.ts`) branche deux pièces **pour une
  application** : il écoute les contrats de sortie de la source et appelle un contrat
  d'entrée de la cible, en **traduisant** d'un vocabulaire à l'autre (anti-corruption).
  Le dossier dit **qui il alimente**, le nom dit **ce qu'il écoute**.
- C'est une **classe** : son constructeur reçoit le contrat d'entrée de la cible (une
  intersection s'il en faut plusieurs : `CloseProductFormIn & OpenProductIn`), déclare
  un écouteur nommé par canal, `function catch<Événement>(message, chain)` (fermeture),
  et s'abonne (`eventBus.subscribe`).
- Il **transmet** la chaîne reçue ; il n'en ouvre jamais.
- Il ne voit les fonctionnalités que par leur `index.ts` (par le paquet), la navigation
  que par `navigation/index.ts` ; jamais `composition.tsx`, jamais un autre binding.
- Il peut garder une **mémoire** (variable de son constructeur, partagée par ses
  écouteurs) quand il en a besoin pour traduire : c'est une copie de ce qu'il a envoyé.
- Il **appartient à l'application** : `App.tsx` crée chaque binding **une fois, au
  chargement du module**, avant tout événement, hors des pages, avec le contrôleur qu'il
  alimente ; deux bindings de même nom sont importés sous l'alias `<Cible><Source>Binding`.
- **Absence de cycle** : avant d'écrire les bindings, le générateur construit le graphe
  « canal écouté → opération d'entrée appelée → canaux que cette opération publie
  (`<<InOut>>`) » et refuse tout cycle. La chaîne d'événements reste le garde-fou à
  l'exécution.

## 9. La navigation passe par le bus

**Une fonctionnalité ne connaît pas React Router** (`fonctionnalites-sans-routeur`) :
l'adresse appartient à l'application. Une vue qui lirait l'adresse ne serait plus
embarquable, et l'adresse deviendrait un second canal entre fonctionnalités, hors du bus.

La navigation (`navigation/`, propre à chaque application) a **son propre MVC** :

| Pièce | Rôle |
|---|---|
| `navigation/components/<Entité>RouteObserver` | Tient le rôle de la vue, placé par `App` hors des routes : lit l'adresse (`useMatch`, `useSearchParams`) et la signale au contrôleur ; s'abonne au modèle et appelle `navigate()` quand une demande attend (sauf si l'adresse la montre déjà). N'affiche rien |
| `navigation/controller/NavigationController` | `show<Route>` (`<<Out>>`) : range la route et publie `show<Route>Out` ; `open…` / `close…` (`<<InOut>>`) : réalisent les contrats d'entrée |
| `navigation/model/NavigationModel` (+ `…Reader`) | Les routes courantes et la **demande en attente** (la route demandée entière et sa chaîne) ; avec une recherche, les **filtres enregistrés** de l'entité (entrées du menu) et R1 de leur chargement |
| `navigation/api/<entité>FilterApi` | Avec une recherche : l'ApiProxy de la navigation, qui lit les filtres enregistrés (`GET /api/<entités>/filtres`) ; mêmes invariants que l'ApiProxy d'une fonctionnalité (section 13) |
| `navigation/menu.ts` | Les chemins, écrits une seule fois, et des fonctions typées qui construisent les adresses ; jamais de chemin écrit ailleurs |
| `navigation/components/AppMenu` | Le menu : des `Link`, `aria-current` d'après la route du modèle ; sous une entité qui a une recherche, ses filtres enregistrés, lus dans le modèle (la vue demande leur chargement au contrôleur, comme une vue de fonctionnalité) |
| `navigation/index.ts`, `navigation/composition.ts` | Contrat publié et instances, comme une fonctionnalité |

- **Un canal par route**, message typé (`show<Entité>Out { <entité>Id }`) ; en sens
  inverse, des contrats d'entrée typés (`Open<Entité>In`), jamais un `navigate(path)`
  libre.
- **La chaîne traverse le changement d'adresse** : le contrôleur range la demande et sa
  chaîne dans le modèle ; `show<Route>` **poursuit** cette chaîne quand l'adresse montre
  la part demandée (seul cas où la chaîne vient du modèle). La demande est effacée quand
  l'adresse la montre entière, ou quand l'utilisateur a changé l'adresse autrement.
- La navigation **valide** son adresse (page absente, non entière ou < 1 → 1 ; paramètre
  `filtre` vide → aucun filtre).
- Avec une recherche, l'adresse de la liste porte le **filtre enregistré** (`?filtre=<id>`,
  `08-vue-search.md`, section 7) ; changer de page le garde, rechercher l'efface.
- Les contrats que toute navigation doit offrir sont fixés par `02-pim-vers-code.md`,
  section 7.1.

## 10. Une donnée, un propriétaire

| Donnée | Propriétaire |
|---|---|
| Mémoire d'une fonctionnalité (sélection, saisie, modale, cartouche) | Son modèle ; seul son contrôleur le modifie |
| Navigation (page, fiche ou formulaire ouvert, filtre enregistré appliqué) | L'adresse |
| Critères d'une recherche en cours (non enregistrée) | Le modèle de la recherche ; la liste en garde une **copie** (`setCriteria`) |
| Filtres enregistrés | Le back-end ; la recherche en lit un, la navigation en garde la liste (identité et nom) pour son menu |
| Données du back-end | Le modèle de la fonctionnalité qui les a chargées (pas de cache partagé) |
| Préférence (taille de page) | Le stockage du navigateur, recopié dans le modèle à la création du contrôleur |

Une fonctionnalité alimentée par une autre garde une **copie** dans son modèle. Chaque
contrat de sortie documente, en commentaire, les copies qu'il **invalide** chez les
autres (suppression, enregistrement) ; Claude les signale à chaque nouvel événement.

## 11. Les erreurs

- **Chaque vue affiche ses propres échecs**, d'après son modèle (R1), avec `ErrorAlert`
  (titre facultatif, raison en `children`, `role="alert"`) : un échec de chargement **à
  la place** du contenu, un échec de commande **près de son bouton** (saisie et liste
  gardées). Aucune application n'a à les brancher.
- Une **erreur de validation** reste sous son champ (`aria-invalid`,
  `aria-describedby`), sans appel ni publication. Une demande **refusée par le serveur**
  (`400`, règle de convention ou métier) s'affiche de la même façon : chaque erreur sous son
  champ, le reste près du bouton (section 6).
- **Un message par catégorie** d'échec (demande refusée, accès refusé, introuvable,
  conflit, pas encore réalisé, indisponible, panne) : la vue affiche la raison du modèle,
  déjà en français ; elle ne lit jamais un statut HTTP (`13-exceptions.md`, section 2).
- Les canaux d'échec restent **publiés**, avec leur catégorie (`kind`) : une application
  peut en faire une politique (journal, fenêtre commune, retour à la liste après un
  `notFound`). Les bindings générés n'en écoutent aucun.
- **Une vue en panne n'emporte pas l'application** : `ViewErrorBoundary`, posée par
  `composition.tsx`, remplace la vue fautive par un `ErrorAlert` et un bouton
  **Réessayer**, et journalise `[ui] la vue « … » a échoué`. Elle n'attrape ni les
  gestionnaires d'événements ni les Promises (les contrôleurs résolvent les leurs).

## 12. Règle de dépendance

| Dossier | Peut importer |
|---|---|
| `features/X/components` | Ses fichiers, `features/X/model` **sauf** `XModel.ts`, `controller`, `contracts`, des bibliothèques (`@platform/core`, `@platform/ui`, React) **sauf React Router** ; **jamais** `features/X/api` |
| `features/X/model` | `features/X/model`, `@platform/core` |
| `features/X/controller` | `features/X/model`, `controller`, `contracts`, `api`, `@platform/core` |
| `features/X/contracts` | `features/X/contracts`, les types de `features/X/model` sauf `XModel.ts`, `@platform/core` |
| `features/X/api` | Les types de `features/X/model` sauf `XModel.ts`, `features/X/api` ; ni React, ni le socle |
| `features/X/index.ts` | `features/X/contracts`, les types du modèle sauf `XModel.ts` |
| `features/X/composition.tsx` | Sa fonctionnalité, `@platform/ui` ; importé par `App` et les pages seulement |
| `demo/bindings/<Cible>` | Ses fichiers, `@platform/core`, les `index.ts` des fonctionnalités (par le paquet), `navigation/index.ts` |
| `demo/navigation` (chemins, menu, vues) | Ses fichiers **sauf** `NavigationModel.ts`, `@platform/core`, `@platform/ui`, React, React Router |
| `demo/navigation/model`, `controller`, `contracts`, `api`, `index.ts`, `composition.ts` | Comme les dossiers de même nom d'une fonctionnalité |
| `demo/layout` | React seulement (le menu lui est donné par une prop) |
| `demo/App.tsx`, `main.tsx`, `pages` | Les `index.ts` et `composition.tsx` des fonctionnalités (par le paquet), `bindings`, `layout`, `pages`, `navigation`, des bibliothèques ; **pas** `@platform/core` |
| `@platform/core/bus/EventBus` | Contrôleurs des fonctionnalités et de la navigation, bindings (`bus-reserve`) |
| `platform/core` | React seulement |
| `platform/ui` | Lui-même et React seulement |
| Projet d'équipe | La plateforme, des bibliothèques ; jamais un autre projet d'équipe (`projets-separes`), ni un fichier hors de son dossier (`hors-du-projet`) |

`features/X` n'importe **jamais** `features/Y`, ni par un chemin, ni par le paquet
(`fonctionnalites-separees`). La démonstration n'atteint les fonctionnalités que par le
paquet (`demo-par-le-paquet`) et leurs deux fichiers publics (`contrat-public`).
L'application d'assemblage applique les mêmes règles à `src/`, plus
`fonctionnalites-separees-entre-projets` (une fonctionnalité de l'assemblage n'importe
pas un paquet d'équipe).

**Vérification** : `.dependency-cruiser.cjs` par projet (écrit à la main, créé à
l'initialisation), une règle par ligne du tableau, plus `composition`,
`index-contrats-seulement`, `pas-de-cycle` et `import-introuvable`. Lancée par
`npm run deps` et au début de `npm run build`.

- Les règles reposent sur des **noms de fichiers** (l'outil voit des fichiers, pas des
  rôles) : `model/<Écran>Model.ts` désigne la classe du modèle, `bus/EventBus.ts` le bus.
  Un nom mal formé échappe à la règle.
- Réglages : `swc` ; `preserveSymlinks` (un paquet du dépôt est vu comme une
  bibliothèque) ; chemins `node_modules/` sans `^` (bibliothèques à la racine) ;
  `exportsFields` et `conditionNames` (modules ES). TypeScript 7 ne publie pas d'API
  JavaScript : l'avertissement `missing-tsc-transpiler` est rapporté comme une limite du
  garde-fou, sans être corrigé.

## 13. Accès aux API

- Le front consomme des **API REST**. Le générateur n'invente pas d'adresse : chaque
  chemin de la convention (`02-pim-vers-code.md`, section 8) est un **besoin d'API**,
  listé en fin de génération. Côté serveur, ces besoins sont servis par l'API exposée et
  la BLL de type BFF de `09-architecture-api-bff.md`.
- Une vue ne parle jamais HTTP : elle demande au contrôleur, qui appelle son ApiProxy et
  range la réponse dans le modèle.
- **Un ApiProxy par fonctionnalité**, nommé d'après la ressource (`productApi`), même si
  deux fonctionnalités lisent la même ressource : chacune garde sa **copie** de la
  lecture de l'adresse et de la fonction `send` (fonctionnalités indépendantes ; prix :
  code dupliqué).
- **Aucune adresse dans le code** : la racine vient de `VITE_CATALOG_API_URL`, fournie
  par le `.env` de l'**application** qui assemble (ou `.env.local`), déclarée dans
  `src/env.d.ts` ; le proxy ne garde que le chemin de sa ressource (`/api/products`). Un
  « / » final est retiré ; une variable absente lève une erreur au premier appel.
- **Erreurs** (`13-exceptions.md`, sections 2 et 5) : `send` lève **toujours** un
  `ApiError`. Pas de réponse (serveur arrêté, CORS) → catégorie `unavailable` ; code hors
  200-299 → le corps d'erreur `{ message, errors?, errorId? }` est lu s'il est du JSON, et
  la catégorie vient de la **famille du statut**, jamais d'une liste fermée (`400`/`422`,
  `401`/`403`, `404`, `409`, `501`, `502`/`503`/`504`, autre `5xx`, autre code). La
  classification est dans `api/ApiError.ts`, **généré** : `send`, écrit à la main, ne fait
  que l'appeler, et une catégorie ajoutée plus tard arrive par régénération. Le corps
  n'est pas vérifié plus avant ; son `message` va au journal, jamais à l'écran.
- Nouvelles tentatives, rechargement au retour sur l'onglet : non fournis.

## 14. Méthode et style du code

- **Un concept à la fois**, avec le minimum de code : lisible par un développeur novice
  en React.
- **Commentaires en français** : en tête de chaque fichier, son régime (section 4.4) ;
  au-dessus de chaque pièce, **ce qu'elle fait et pourquoi** (l'opération, son
  stéréotype, ce qu'elle publie, la règle R appliquée). Un contrat de sortie dit ce que
  l'événement annonce et les copies qu'il invalide.
- **Style objet** : `interface` pour un contrat, `class … implements` pour sa
  réalisation ; classes pour modèles, contrôleurs, bindings ; `function nom()` plutôt
  qu'une flèche ; `for … of` plutôt que `map` / `forEach` pour un traitement (`map` admis
  dans le JSX) ; rendu conditionnel par `if` / `else` dans une variable plutôt que `&&` ou
  un ternaire dans le JSX. Seuls composants et hooks restent des fonctions.
- **Nommer** : les types de fonctions, les gestionnaires DOM (`handleClick`), un objet
  créé pour être transmis (constante typée) ; ne pas écrire un type de retour que
  TypeScript déduit (sauf les accesseurs et opérations du modèle et du contrôleur).
- **Mise en évidence** par un attribut ARIA et un sélecteur CSS d'attribut
  (`aria-current`, `aria-pressed`).
- **Formulaire contrôlé** : `value` / `onChange`, `onSubmit` avec
  `event.preventDefault()`, `noValidate`, `useId` pour les étiquettes ; une frappe, un
  appel au contrôleur ; le modèle porte la saisie.
- **Sous-composant** d'une vue : même fonctionnalité, données par props, événements par
  rappels `onX`.

### Journal

| Préfixe | Qui | Exemple |
|---|---|---|
| `[bus]` | Le bus | `[bus] chaîne #6 ProductList.openProduct` |
| `[controller]` | Les cadres des contrôleurs (fonctionnalités, navigation) | `[controller] goToPage : 2` ; `[controller] load : réponse ignorée (…)` |
| `[api]` | Les ApiProxy : requête et réponse | `[api] GET http://…/api/products/42` |
| `[storage]` | Les StorageProxy (`console.warn` pour une lecture ou écriture refusée) | `[storage] taille de page lue : 10` |
| `[ui]` | `ViewErrorBoundary` | `[ui] la vue « ProductListView » a échoué` |
| `[observable]` | `Observable.notify()` | `[observable] un abonné a échoué` |

## 15. Structure des dossiers

Le dépôt : `package.json` (workspaces), `platform/core`, `platform/ui`, et
`streams/<domaine>/` (`package.json`, `tsconfig*.json`, `vite.config.ts`,
`.dependency-cruiser.cjs`, `src/env.d.ts`, `src/features/<Écran>/`, `demo/`).

Une fonctionnalité (structure identique partout ; un dossier vide est gardé par un
`.gitkeep`) :

```text
features/<Écran>/
  components/    <Écran>View.tsx, sous-composants, CSS Modules
  model/         types du domaine, <Écran>Model.ts, <Écran>ModelReader.ts
  controller/    <Écran>BaseController.ts (généré), <Écran>Controller.ts (à la main)
  contracts/
    in/          <Opération>In.ts
    out/         <opération>Out.ts, <opération>FailedOut.ts
  api/           <entité>Api.ts, ApiError.ts, <donnée>Storage.ts, <Nom>Dto.ts
  index.ts       contrat publié (bindings)
  composition.tsx  vue protégée et instances (App, pages)
```

Une application (la démonstration, ou l'assemblage sous `src/`) :

```text
demo/
  main.tsx, index.html, index.css, .env, public/
  App.tsx        racine de composition : crée les bindings, place les RouteObserver, le
                 layout et le menu, déclare les routes
  navigation/    menu.ts, components/, model/, controller/, contracts/, api/ (avec une
                 recherche), index.ts, composition.ts
  layout/        AppLayout : cadre visuel, sans logique
  bindings/<Cible>/<Source>Binding.ts
  pages/         <Nom>Page.tsx : place ses vues (par composition.tsx) ; ne relie rien
```

## 16. Conventions de nommage

| Élément | Nom | Exemple |
|---|---|---|
| Vue | `<Écran>View`, props `<Écran>ViewProps` ; vue nue `Bare<Écran>View` dans `composition.tsx` | `ProductListView` |
| Modèle | Classe `<Écran>Model`, instance `<écran>Model` ; `get…()`, `is…()`, `set…()` | `productListModel.getPage()` |
| Lecteur du modèle | `<Écran>ModelReader` | `ProductListModelReader` |
| Contrôleur | `<Écran>Controller`, instance `<écran>Controller` ; base `<Écran>BaseController` ; corps `<opération>Body` | `goToPageBody` |
| Attributs déduits (R1) | `<opération>Pending`, `<opération>Error`, `loaded` | `isSavePending()`, `getLoadError()` |
| Contrat d'entrée | `<Opération>In`, une interface par opération | `SetPageIn` |
| Contrat de sortie | Fichier et constante `<opération>Out`, canal `'<Écran>.<opération>'` | `goToPageOut` |
| Canal d'échec | `<opération>FailedOut`, canal `'<Écran>.<opération>Failed'` ; message `{ …, reason, kind }` | `loadFailedOut` |
| Erreur d'API | `ApiError`, dans `api/ApiError.ts` ; sa catégorie `FailureKind`, dans `model/FailureKind.ts` (transportée par les canaux d'échec) | `kind: 'notFound'` |
| Message | `<Opération>EventMessage` ; échec `<Opération>FailedEventMessage` | `ChangePageSizeEventMessage { pageSize }` |
| Binding | `bindings/<Cible>/<Source>Binding` ; écouteurs `catch<Événement>` ; alias `<Cible><Source>Binding` dans `App` | `bindings/ProductList/ProductFormBinding`, `catchSave` |
| Bus | `eventBus` ; chaîne `EventChain`, paramètre `chain` | — |
| ApiProxy | `<entité>Api`, d'après la ressource | `productApi` |
| StorageProxy | `<donnée>Storage` ; clé `'<Écran>.<donnée>.v<n>'` | `preferenceStorage`, `'ProductList.pageSize.v1'` |
| DTO | `<Nom>Dto`, dans `api/` | `ProductPageDto` |
| Navigation | `show<Route>` (`<<Out>>`), canal `show<Route>Out` ; contrats `Open<…>In`, `Close<…>In` | `showProductOut`, `OpenProductIn` |
| Paquet | `@<domaine>/features` ; points d'entrée `./<Écran>`, `./<Écran>/composition` | `@catalog/features/ProductList/composition` |
| Instance | Toujours le nom complet de la classe, première lettre en minuscule ; jamais d'abréviation | `productListController` |

## 17. Limites assumées et points reportés

| Limite | Conséquence |
|---|---|
| Une désélection n'est jamais publiée | Une copie tenue par une autre fonctionnalité peut garder une occurrence périmée |
| La mémoire d'un binding est une copie | Désynchronisation possible si une seconde source alimente la même cible |
| Une page de l'adresse est comptée avec la taille de page du moment | Après un changement de taille, Précédent peut ramener à une page vide |
| Une demande ignorée ressemble à un succès | Une opération sans effet (déjà en cours, garde, identifiant `null`) résout sa Promise sans rien dire |
| Le chargement dépend de l'affichage | C'est la vue qui appelle `load()` : une fonctionnalité non affichée ne charge rien |
| Tout est global au module (modèles, contrôleurs, bus) | État partagé entre tests ; bus non injectable |
| « Publier en dernier » n'est tenu que par le cadre | Un corps écrit à la main qui publierait lui-même casserait l'ordre |
| Le langage publié est le modèle interne (types du modèle dans les messages) | L'anti-corruption n'existe que chez le consommateur (le binding) |
| Une recherche non enregistrée n'est pas dans l'adresse | Perdue au rechargement ; l'entrée de menu de la liste (sans `filtre`) n'efface pas les critères en cours (`08-vue-search.md`, section 9) |

**Point reporté : le retardataire.** Un binding créé après un événement ne l'a pas reçu
(ni message retenu par le bus, ni relecture de l'adresse). Les bindings générés sont créés
au chargement de `App.tsx`, avant tout événement ; à trancher quand un besoin
l'exigera.
