---
name: refresh-front
description: Crée ou met à jour le front React du domaine décrit par le PIM, sans argument — le domaine est l'unique package <<Domain>> du PIM ; tout le reste vient de generation.conf (chemins, port, API, pluriels, libellés). Initialise ce qui manque (workspace npm, plateforme @platform/core et @platform/ui copiée de src/platform, paquet @<domaine>/features dans streams/<domaine> et sa démonstration), puis produit une fonctionnalité par classe d'écran <<List>>, <<Detail>>, <<Form>> ou <<Search>> de ses <<Feature>> et la démonstration du domaine (navigation, pages, routes, menu, bindings), en Generation Gap (fichiers générés réécrits, fichiers écrits à la main préservés). À utiliser quand l'utilisateur demande de créer, initialiser, générer, régénérer, rafraîchir ou mettre à jour le front, un domaine, une feature ou un stream depuis le PIM, ou après un nouvel export XMI de Modelio.
---

# Créer ou rafraîchir le front depuis le PIM

Ce skill traduit le PIM en code React, dans le répertoire du front donné par
`generation.conf`. Il ne prend **aucun argument** : le fichier de configuration dit où
lire, où écrire et comment paramétrer le code ; le PIM dit **quel domaine** produire.

**Une génération, un domaine** : le PIM a exactement un package `<<Domain>>`
(`01-profil.md`, section 3, règle V1) ; c'est le domaine généré. `generation.conf` ne le
nomme pas. Plusieurs domaines dans un même front : un export du PIM et une génération par
domaine.

Il fait, dans cet ordre, ce qui était autrefois partagé entre une initialisation et un
rafraîchissement :

1. **initialiser ce qui manque** : le workspace npm, la plateforme (`platform/core`,
   `platform/ui`, copiée du module), le projet `streams/<domaine>` s'il n'existe pas
   encore (section 6) ;
2. **générer** le domaine : une **fonctionnalité** `src/features/<Écran>/` par classe
   d'écran (section 7), et la **démonstration** `demo/` (section 8).

Lancé sur un front vide, il crée tout ; relancé, il ne réécrit que les fichiers générés.

| Règle | Rôle ici |
|---|---|
| `.claude/rules/01-profil.md` | Lecture et **validation** du PIM |
| `.claude/rules/02-pim-vers-code.md` | Ce que chaque élément du PIM fait naître (noms, types, écrans présents, bindings, API), variables des gabarits (section 11.3) |
| `.claude/rules/05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`, `08-vue-search.md` | Une règle par type de vue : lecture dans le PIM, données, opérations, contrats et vue de la liste, de la fiche, du formulaire (niveau 2 compris), de la recherche (critères, filtre enregistré, ce qu'elle ajoute à la liste et à la navigation) |
| `.claude/rules/04-architecture-front.md` | Architecture, style, dépendances, nommage du code produit |
| `.claude/rules/template/` | **Forme** de chaque fichier produit : `feature/list`, `feature/detail`, `feature/form`, `feature/search`, `demo` (gabarits `.tpl` et `manifeste.yaml`, `02-pim-vers-code.md` section 11) |
| `assets/` de ce skill | Fichiers **écrits à la main** du workspace et d'un projet de domaine, créés une seule fois (section 6) |
| `<module>/src/platform/` | Sources de la plateforme, **copiées** sans transformation (section 6.2) |

Les règles et les gabarits du module suffisent : ce skill ne lit **aucun autre projet**.
En cas de désaccord entre ce skill, une règle et un gabarit, la règle fait foi ; signaler
l'écart à l'utilisateur.

Le PIM est la source, le code en est la traduction **régulière** : deux classes de même
stéréotype donnent du code de même forme. Ce que le PIM ne dit pas va dans les fichiers
écrits à la main, que la génération ne touche jamais (**Generation Gap**).

Toute la prose adressée à l'utilisateur est en français.

## 1. La configuration : `generation.conf`

`<racine>` est le dossier du module, parent du `.claude/` qui contient ce skill ;
`<racine>/generation.conf` est la **seule** entrée. Absent : le signaler, montrer la
forme ci-dessous, proposer de le créer et attendre.

```yaml
generation:
  front: <répertoire du front>             # workspace npm (platform/, streams/<domaine>/)
  dal: <répertoire>                        # lu par refresh-dal seulement
  backend: <répertoire>                    # lu par refresh-bll et refresh-backend-mock
sources:
  module: <racine du module MDA>           # src/platform ; par défaut <racine>
  xmi: XMI                                 # le modèle Modelio (PIM front, PIM de la DAL, Frontend) ; par défaut <racine>/XMI
  correspondances: XMI/correspondances     # lu par refresh-bll seulement
code:                                      # paramètres du domaine du PIM
  portDemo: 5176                           # port de la démonstration ; par défaut 5176
  api: http://localhost:8080               # cible du relais /api ; par défaut celle-ci
  pluriels: { <Entité>: <entités> }
  libelles: { <Entité>: …, <Classe>.<attribut>: …, <Classe>.<rôle>: … }
```

- Un chemin relatif se lit depuis `<racine>` ; « / » accepté sous Windows.
- **`<front>`** = `generation.front`. Absent du fichier : le demander et le ranger. Le
  répertoire peut ne pas exister : il est créé (section 6.1). Dans la suite, **le dépôt**
  est `<front>`.
- **`<module>`** = `sources.module`, sinon `<racine>`. Il doit contenir
  `src/platform/core` et `src/platform/ui` ; sinon, le signaler et s'arrêter.
- **`<XMI>`** = `sources.xmi`, sinon `<racine>/XMI` : le dossier du **modèle unique**
  (`01-profil.md`, section 6.2). Les anciennes clés `sources.xmiFront`, `sources.xmiDal`
  (un fichier par PIM, avant le 2026-12-02) : les signaler ; proposer d'exporter le modèle
  complet de Modelio dans `XMI/`, de remplacer ces clés par `xmi: XMI` et de retirer
  `XMI/front/` et `XMI/dal/`, et attendre.
- **`code`** : les paramètres du code du domaine, **à plat** : aucune clé ne porte le nom
  d'un domaine. Les noms des paquets npm ne s'y règlent pas : ils sont fixés
  (`02-pim-vers-code.md`, section 2). Une ancienne clé `portee` est signalée et ignorée.
  - `portDemo` : absent, lu dans `<front>/<projet>/vite.config.ts` si le projet existe,
    sinon `5176` (5173 à 5175 sont pris par CatalogFront). `api` : absent, lu de même,
    sinon `http://localhost:8080`. Une valeur prise ainsi est rangée dans le fichier et
    annoncée dans le plan.
  - `pluriels`, `libelles` : vides s'ils sont absents.
  - Un ancien `code.domaines` (clés par domaine) : le signaler ; proposer de remonter les
    valeurs de l'entrée du domaine du PIM d'un cran (`code.portDemo`, `code.api`…) et de
    retirer `domaines`, et attendre.
  - Paramètres d'un **autre** domaine que celui du PIM (le projet `streams/<domaine>`
    existant a un autre port que `code.portDemo`, par exemple) : le signaler ; le
    `vite.config.ts` d'un projet existant n'est jamais réécrit.
- **Écrire dans `generation.conf`** (valeur par défaut, pluriels, chemin manquant) : en
  modifiant le texte du fichier, à l'endroit voulu, **sans** le réécrire entier ; les
  commentaires et l'ordre des clés sont gardés.
- Un ancien `<XMI>/generation.json` : le signaler ; proposer de reporter les valeurs de
  son domaine dans `code` de `generation.conf` puis de le supprimer, et attendre. Il n'est
  plus lu.

Noms dérivés du domaine (`<Domaine>` : nom du package `<<Domain>>` du PIM) : `<domaine>` (minuscules, mots séparés par `-` : `PriceList` →
`price-list`) et `<projet>` = `streams/<domaine>`, relatif à `<front>`. Aucun fichier ne
l'écrit (`02-pim-vers-code.md`, section 2).

## 2. Lire et valider le PIM

| Fichier | Absent |
|---|---|
| Le modèle : l'unique `.xmi` de `<XMI>` qui n'est pas un `*.profile.xmi` | Aucun : demander de l'exporter de Modelio dans `<XMI>` et s'arrêter ; plusieurs : les nommer et s'arrêter |
| Le profil `PIMFront` désigné par `xsi:schemaLocation` du modèle, dans `<XMI>` (`PIMFront.profile.xmi`) | Signaler et s'arrêter |

Seul le PIM front est lu ici : le package `<<Domain>>` et son contenu, hors du package
`Frontend` et du PIM de la DAL (`01-profil.md`, section 6.2).

Lecture : `01-profil.md`, section 6 (stéréotypes en fin de fichier, résolus par
`base_Package` / `base_Class` / `base_Property` ; multiplicités ; agrégation et
composition sur l'extrémité en `ownedAttribute` de la classe `<<Form>>` ou `<<Search>>` ;
type nommé `Date` ; nom de rôle lu avec une minuscule).

**Ancienne forme.** Un PIM sans `<<Domain>>` (où `<<Feature>>` était le domaine), ou qui
déclare le préfixe `PMIFront:`, n'est **pas** lu (`01-profil.md`, section 8) : le
signaler, rappeler le tableau du ré-export et s'arrêter.

**Un seul domaine.** Plusieurs packages `<<Domain>>` : écart V1 ; les nommer, demander
d'exporter chaque domaine à part, et s'arrêter (aucun écart à accepter ici : le skill ne
choisirait pas le domaine).

Inventaire du domaine :

- ses `<<Feature>>` : chacune est une **entité** (`<Entité>` = nom de la feature), avec
  ses écrans (au plus une liste, une fiche, un formulaire, une recherche) ;
- les classes d'écran, leurs attributs (nom, type, multiplicité, `<<Identity>>`) dans
  l'ordre du XMI ;
- pour chaque `<<Form>>`, ses relations de niveau 2 : rôle, classe, agrégation ou
  composition, multiplicités, et la forme retenue (combobox, liste éditable, cartouche)
  d'après `07-vue-form.md`, section 1 ;
- pour chaque `<<Search>>`, ses critères (attributs sauf l'identité, avec leur type et
  leurs opérateurs) et ses critères combobox (agrégations), d'après `08-vue-search.md`,
  section 1 ;
- les classes non stéréotypées, où elles sont rangées et le `<<Form>>` ou le `<<Search>>`
  qui les relie.

**Validation** : vérifier **chaque** règle V1 à V17 de `01-profil.md`, section 7, et
dresser la liste des écarts (règle, élément, `xmi:id`, correction attendue dans
Modelio). Les points ouverts de `01-profil.md`, section 9, et de `07-vue-form.md`,
section 8, sont appliqués avec leur
hypothèse retenue, et **rappelés** quand le PIM les rencontre.

**Rien n'est généré tant qu'un écart reste ouvert** : montrer la liste, et attendre que
l'utilisateur corrige le PIM (nouvel export) ou accepte explicitement chaque écart. Les
avertissements (V12, V13, V14, V16, V17) n'arrêtent pas la génération : ils sont rappelés
dans le compte rendu.

## 3. Préparer la génération

### 3.1 Pluriels

Pour chaque entité **et** chaque classe agrégée par un `<<Form>>` ou un `<<Search>>` qui n'a pas d'entrée
dans `code.pluriels` : **demander** `<entités>`, en une seule question qui les
liste toutes, avec une proposition pour chacune. Ne jamais le calculer. Ranger les
réponses dans `generation.conf` avant d'écrire.

### 3.2 Écrans présents, éléments omis

Pour chaque entité, appliquer `02-pim-vers-code.md`, section 3.1 : les écrans trouvés, et
les éléments omis faute de l'écran qu'ils demandent. Une entité qui n'a qu'une partie du
trio n'est pas une anomalie : c'est annoncé, pas demandé.

### 3.3 Les variables des gabarits

Le contenu de chaque écran **se déduit** de sa classe par sa règle de vue
(`05-vue-list.md`, `06-vue-detail.md`, `07-vue-form.md`, `08-vue-search.md`). En tirer les
variables des gabarits (`02-pim-vers-code.md`, section 11.3) : domaine et écran (dont
`aSearch` et `EcranSearch`), `attributs` / `affiches` / `obligatoires`, `combobox`,
`referencesDistinctes`, `listesEditables`, `cartouches`, et pour la démonstration
`entitesDuDomaine`, `recherchesDuDomaine`, `aRecherches` et `port`. Les variables propres à
un manifeste (`aEntites`, `aListEtDetail`, `aListEtForm` de `template/demo/manifeste.yaml` ;
`aOperateurs`, `intervalle`, `operateurDefaut` de `template/feature/search/manifeste.yaml`)
sont décrites dans son en-tête.

**Libellés** : `code.libelles`. Sans entrée : le nom de l'entité, de l'attribut ou
du rôle, première lettre en majuscule ; lister dans le compte rendu les libellés pris par
défaut. Un libellé ajouté après la première génération ne change que les fichiers
générés : la vue écrite à la main garde les siens.

## 4. Le plan

Montrer, avant d'écrire :

1. la configuration retenue : le domaine du PIM et son paquet `@<domaine>/features`,
   `<front>`, `<module>`, `<XMI>`, `portDemo`, `api` (avec leur origine : `generation.conf` ou défaut ajouté) ;
2. l'inventaire du domaine (entités, écrans, relations de niveau 2 et leur composant) ;
3. les écarts acceptés et les avertissements ;
4. les éléments omis (3.2) ;
5. ce qui est **initialisé** (section 6) : workspace, plateforme, projet du domaine ;
6. l'arborescence prévue, chaque fichier avec son régime et son sort : **créé**,
   **réécrit**, **supprimé** (généré qui ne correspond plus à rien), **laissé tel quel**
   (écrit à la main déjà présent, ou copié identique) ;
7. les points à décider (pluriels ; fichier sans en-tête, section 5 ; fichier de la
   plateforme différent de sa source, section 6.2 ; `package.json` du dépôt sans les
   `workspaces` attendus, section 6.1).

**Attendre** la réponse s'il y a un point à décider ou un fichier à supprimer ; sinon,
écrire directement.

## 5. Les régimes de fichiers

| Régime | En-tête | À la génération |
|---|---|---|
| **Généré** | `// GÉNÉRÉ …` puis `// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).` (celui du gabarit) | Toujours réécrit en entier |
| **Écrit à la main** | `// ÉCRIT À LA MAIN. Créé une seule fois …` (ou `/* … */`, `# …` selon le langage) | Créé s'il n'existe pas ; sinon **jamais touché**, même s'il ne compile plus |
| **Copié** (plateforme) | Aucun : copie exacte de `<module>/src/platform/…` | Copié s'il manque ou diffère (section 6.2) ; jamais modifié dans le dépôt |

Les fichiers sans commentaire possible ou sans en-tête de `assets/` (JSON, `.env`,
`index.html`, CSS, `favicon.svg`) sont écrits à la main par leur emplacement. Un fichier
de `platform/` est copié, quel que soit son en-tête.

Un `.gitkeep` est retiré dès que son dossier n'est plus vide (sous-dossiers compris :
`src/features/`, `demo/bindings/`, `contracts/in/`…), et recréé si le dossier redevient
vide. Il ne se signale pas.

**Fichier sans en-tête** à un emplacement que ce skill doit écrire (code ajouté à la
main) : ne jamais l'écraser ; le signaler et demander.

## 6. Initialiser ce qui manque

Rien de cette section n'est réécrit : un élément présent est gardé tel quel (sauf la
plateforme, comparée à sa source).

### 6.1 Le dépôt `<front>`

Le « dépôt » est ici le **workspace npm** : le répertoire `<front>` et son
`package.json`. Ce skill crée l'arborescence et les fichiers nécessaires, mais **ne crée
jamais de dépôt git** : ni `git init`, ni `git add`, ni commit, dans `<front>` comme
ailleurs. Le `.gitignore` copié n'est qu'un fichier, prêt pour un dépôt git que
l'utilisateur créera s'il le souhaite.

| Cas | Traitement |
|---|---|
| `<front>` absent ou vide | Le créer ; y copier `assets/workspace/` (`package.json`, `.gitignore`), repère `__racine__` = nom du dossier `<front>` en minuscules, mots séparés par `-` : un mot commence à chaque majuscule qui suit une minuscule ou un chiffre, `_` devient `-`, deux `-` de suite n'en font qu'un (`CatalogFrontMda_Lab-2` → `catalog-front-mda-lab-2`) |
| `package.json` dont `workspaces` couvre `platform/*` et `streams/*` | Garder le dépôt |
| `package.json` sans ces `workspaces` | **Point à décider** : ajouter les deux motifs, ou changer `generation.front`. Ne rien écrire dans `<front>` avant la réponse |

### 6.2 La plateforme

Elle n'est **pas générée** : ses sources sont livrées par le module et se **copient
telles quelles**, à chaque exécution, **avant** les fonctionnalités qui l'importent.

| Source | Cible |
|---|---|
| `<module>/src/platform/core/` | `<front>/platform/core/` (`@platform/core`) |
| `<module>/src/platform/ui/` | `<front>/platform/ui/` (`@platform/ui`) |

- Copier **tous** les fichiers, cachés compris, sauf `node_modules/` et `dist/`, par
  copie de fichiers (`cp`, `Copy-Item`), **sans aucune transformation** : le contenu
  reste identique octet pour octet.
- Comparer chaque fichier à celui du dépôt : **absent** → créé ;
  **identique** → laissé tel quel ; **différent** → réécrit, annoncé avec un résumé de
  la différence, et **point à décider** (une évolution du module à propager, ou une
  modification faite dans le dépôt, à reporter d'abord dans `<module>/src/platform`) ;
  **présent dans le dépôt seulement** → orphelin signalé, jamais supprimé.
- Un `package.json` de la plateforme créé ou réécrit : `npm install` est relancé
  (section 10).

### 6.3 Le projet du domaine

Si `<front>/<projet>` n'existe pas : copier
`assets/stream/` en entier (fichiers cachés compris : `.dependency-cruiser.cjs`,
`demo/.env`, `.gitkeep`), en remplaçant les repères :

| Repère | Valeur |
|---|---|
| `__domaine__`, `__Domaine__` | `<domaine>`, `<Domaine>` |
| `__PORT__` | `code.portDemo` |
| `__API__` | `code.api` |

Ces fichiers sont **écrits à la main** : créés ici, jamais réécrits, à une exception près,
le champ `exports` du `package.json` (section 7). Les fichiers **générés** de la
démonstration (`App.tsx`, `navigation/` sauf le CSS du menu, `pages/<Entité>…`,
`bindings/`) ne sont pas dans `assets/` : ils viennent des gabarits (section 8), même pour
un domaine qui n'a encore aucun écran (démonstration sans entité).

Après substitution, **aucun** repère `__…__` ne doit rester : le vérifier par une
recherche dans les fichiers écrits.

Un projet de domaine déjà présent : vérifier que son `package.json` porte le nom
`@<domaine>/features` et dépend de `@platform/core` et `@platform/ui`. Sinon (ancien nom
`@catalogfront/…`, par exemple) : le signaler, avec la correction à faire à la main
(nom, dépendances, imports des fichiers écrits à la main) ; ce fichier n'est pas réécrit.

### 6.4 `.claude/launch.json`

Dans `<racine>/.claude/launch.json` (créé s'il manque, forme
`{ "version": "0.0.1", "configurations": [ … ] }`), ajouter ou mettre à jour, par son nom,
la configuration du domaine (les configurations des autres domaines sont gardées) :

```json
{
  "name": "<domaine>-demo",
  "runtimeExecutable": "npm",
  "runtimeArgs": ["--prefix", "<front>/<projet>", "run", "dev"],
  "port": <portDemo>
}
```

`<front>/<projet>` s'écrit relatif à `<racine>` s'il en est un sous-dossier, absolu sinon.

## 7. Écrire les fonctionnalités

Pour chaque classe d'écran, appliquer le manifeste de son stéréotype
(`template/feature/list`, `detail`, `form` ou `search`, `manifeste.yaml`) : chaque entrée donne le
gabarit, la sortie (relative à `<front>/<projet>`), le régime, la condition et la
répétition. Les variables viennent de 3.3 ; la syntaxe est celle de
`02-pim-vers-code.md`, section 11.2. Après substitution, **aucune** balise `{{…}}` ne doit
rester : le vérifier. Une variable manquante est un défaut du gabarit : le signaler, ne
rien inventer.

Les fichiers écrits à la main (corps du contrôleur, proxys, vue et sous-composants) sont
produits **complets** à leur première création, d'après leurs gabarits.

Ensuite, dans `<projet>/package.json`, champ `exports` : pour chaque écran,
`"./<Écran>": "./src/features/<Écran>/index.ts"` et
`"./<Écran>/composition": "./src/features/<Écran>/composition.tsx"`, triés par nom ;
retirer ceux des écrans disparus. C'est la seule modification de ce fichier.

## 8. Écrire la démonstration

Règle : `02-pim-vers-code.md`, section 3.2. Appliquer `template/demo/manifeste.yaml`
pour **toutes** les entités du domaine (la démonstration est réécrite d'un bloc). Sans
entité, les fichiers communs donnent la démonstration sans entité (accueil et page
introuvable), qui doit compiler.

Hors gabarits, restent à ce skill (en-tête du manifeste) : les `.gitkeep` des dossiers
vides (`bindings/`, `navigation/contracts/in/`, `navigation/contracts/out/` ; pas de
`navigation/api/` sans recherche), la
suppression des fichiers d'une entité ou d'un écran disparus (section 9), et l'**absence
de cycle** dans le graphe des bindings, vérifiée **avant** de les écrire
(`04-architecture-front.md`, section 8) : un nœud par opération appelée par un binding,
un arc vers chaque opération qu'appelle un binding qui écoute un canal qu'elle publie
(seules les `<<InOut>>` publient à l'appel d'un binding). Avec les seules conventions, il
n'y en a pas (recherche comprise : `searchOut` → `open<Entité>ListFilter` →
`show<Entité>ListOut` → `setPage`, `setFilterId`, qui ne publient pas) ; un binding écrit à
la main peut en créer un : le signaler.

**Recherche et projet déjà initialisé.** `.dependency-cruiser.cjs` et
`pages/<Entité>Page.module.css` sont écrits à la main : un domaine initialisé avant
l'arrivée de `<<Search>>` ne reçoit ni la règle `navigation-api` (et `api` dans les règles
`navigation` et `navigation-controller`), ni la colonne de la page (recherche au-dessus de
la liste). Le signaler dans le plan, avec la correction à reporter depuis `assets/` et le
gabarit.

Hors convention (filtre par une autre entité, sélection publiée, suppression depuis la
liste, modification ou suppression d'un filtre enregistré, lien vers un autre domaine,
`02-pim-vers-code.md`, section 10) : écrit à la main, dans des fichiers à soi ; un fichier
généré de la démonstration ne se modifie pas.

## 9. Régénération : supprimer et relire

- Un fichier **généré** sans correspondant dans le PIM (opération, écran ou entité
  retirés) est supprimé, après l'avoir annoncé dans le plan.
- Un fichier **écrit à la main** n'est jamais supprimé : le lister comme orphelin. Un
  dossier de fonctionnalité qui ne contient plus que des fichiers écrits à la main est
  signalé tel quel.
- Les projets des autres domaines (`streams/*` hors `<projet>`) ne sont jamais touchés.

**Revue des fichiers écrits à la main.** Un fichier écrit à la main qui compile peut ne
plus suivre une convention. Relire chaque fichier écrit à la main déjà présent et lister
(sans corriger) :

- les **conventions qu'il porte** et qui ont changé depuis sa création (comparer à ce que
  son gabarit produirait aujourd'hui) : tailles de page, « pas commencé » dans les
  corps, dépendances du `useEffect` de chargement, libellés et messages, garde « déjà
  chargée », chemins et corps des requêtes du proxy ;
- les **redéfinitions et corps devenus redondants** avec le cadre généré : « à retirer » ;
- les **noms de paramètres** d'un corps qui ne suivent plus l'opération générée.

Chaque point donne le fichier, l'écart et la correction ; corriger seulement si
l'utilisateur le demande.

## 10. Vérifier

1. Aucun repère `__…__` ni balise `{{…}}` dans les fichiers écrits.
2. `npm install` à la racine de `<front>` si le dépôt ou le projet du domaine vient d'être
   créé, ou si un `package.json` de la plateforme a changé (en arrière-plan s'il dure).
3. `npm run build --workspace <projet>` dans `<front>`
   (dependency-cruiser, `tsc -b`, vite).
   - Erreur dans un fichier **généré** : corriger le gabarit (ou signaler un défaut du
     PIM), puis régénérer ; jamais à la main dans le fichier, jamais dans les règles de
     dépendance.
   - Erreur dans un fichier de la **plateforme** : la corriger dans `<module>/src/platform`,
     puis recopier ; jamais dans la copie.
   - Erreur dans un fichier de `assets/` à sa création : corriger `assets/` **et** le
     fichier créé, puis le signaler.
   - Erreur dans un fichier **écrit à la main** après une régénération : attendue
     (`TS2515 … <opération>Body`, paramètres changés, accesseur disparu). La lister ; la
     corriger seulement sur demande.
   - L'avertissement `missing-tsc-transpiler` de dependency-cruiser est rapporté comme une
     limite du garde-fou (`04-architecture-front.md`, section 12), sans être corrigé.
4. Ne pas lancer la démonstration sans demande. Ne **jamais** créer de dépôt git
   (`git init`, section 6.1) ; ne faire ni `git add` ni commit sans demande.

## 11. Rendre compte

- **Configuration** : valeurs lues et valeurs ajoutées dans `generation.conf`.
- **Initialisation** : dépôt, plateforme (créés, réécrits, identiques, orphelins),
  projet du domaine créé ou non, configuration de `launch.json`.
- **Traçabilité** : élément du PIM (classe, attribut, relation, `xmi:id`) → fichier(s),
  avec leur régime.
- Fichiers **créés**, **réécrits**, **supprimés**, **laissés tels quels**, orphelins ; la
  **revue des fichiers écrits à la main** (section 9).
- **Écarts** acceptés, **avertissements** (V12, V13, V14, V16, V17), hypothèses de `01-profil.md`
  section 9 et de `07-vue-form.md` section 8 appliquées ; **éléments omis** par entité (3.2) ; **libellés** pris par
  défaut.
- **Besoins d'API** : chaque requête produite et sa réponse attendue
  (`02-pim-vers-code.md`, section 8), regroupées par méthode et chemin (réponse =
  **union** des champs quand plusieurs écrans lisent la même), et les données calculées
  par le serveur. Rappeler que `refresh-backend-mock` met le mock à jour d'après ces
  besoins.
- Le résultat de `npm install` et du **build** du domaine.
- Pour voir le résultat : `npm run dev --workspace <projet>` dans `<front>`, puis
  `http://localhost:<portDemo>` (configuration `<domaine>-demo` de `.claude/launch.json`).
