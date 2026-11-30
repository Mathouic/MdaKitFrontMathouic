// Règle de dépendance du projet de l'équipe __Domaine__ (@__domaine__/features), créée par le skill
// refresh-front (04-architecture-front.md, section 12), vérifiée par dependency-cruiser au début
// de `npm run build`. ÉCRIT À LA MAIN : créée une seule fois, jamais réécrite par
// refresh-front.
// Elle reprend celle de l'application d'assemblage (app/.dependency-cruiser.cjs de CatalogFront, où chaque
// règle est expliquée en détail), pour les deux parties du projet :
// - src/features/ : les fonctionnalités livrées aux applications (mêmes règles) ;
// - demo/ : la démonstration de l'équipe, une application (mêmes règles que celles de
//   l'application d'assemblage, chemins `^demo/` au lieu de `^src/`).
// Plus deux règles propres aux projets d'équipe : un projet n'importe pas un autre projet
// d'équipe, ni rien hors de son dossier ; la démonstration n'atteint les fonctionnalités
// que par le paquet, comme l'application d'assemblage.
//
// Lecture d'une règle : `from.path`, les fichiers concernés ; `to.pathNot`, ce qu'ils
// ONT LE DROIT d'importer ; `$1`, ce qui a été capturé entre parenthèses dans `from.path`.
// Les bibliothèques sont dans le node_modules de la racine du dépôt
// (`../../node_modules/…`), d'où des expressions sans `^`.

// Le socle (paquet @platform/core de l'équipe plateforme).
const socle = 'node_modules/@platform/core/'

// Les composants graphiques de l'équipe plateforme (paquet @platform/ui, étape 19.5) :
// présentationnels, permis aux vues (components/), à App, aux pages et aux vues de la
// navigation ; refusés aux modèles, contrôleurs, contrats, api, index.ts, bindings et au
// cadre, qui n'affichent rien (ou, pour le cadre, ne connaissent que React).
const plateforme = 'node_modules/@platform/ui/'

// Les fonctionnalités de ce projet, vues de sa démonstration. Elle les importe par le nom
// du paquet, comme l'application d'assemblage (`@__domaine__/features/<Écran>`) ; un
// paquet qui se désigne lui-même est résolu par l'outil vers ses propres fichiers
// (`src/features/<Écran>/index.ts`, dépendance de type « undetermined »), alors qu'un
// import relatif (`../src/…`) est de type « local » : règle `demo-par-le-paquet`.
const produit = '^src/features/'

module.exports = {
  forbidden: [
    // --- Entre projets (étape 19.1) ---------------------------------------------------
    {
      name: 'projets-separes',
      comment:
        "Un projet d'équipe stream n'importe aucun autre projet d'équipe " +
        '(@<autre domaine>/features) : deux domaines ne se connaissent pas, ce sont les ' +
        "bindings de l'application d'assemblage qui les relient. Seuls les paquets de " +
        "l'équipe plateforme (@platform/core et @platform/ui) sont partagés.",
      severity: 'error',
      from: {},
      to: { path: 'node_modules/@(?!__domaine__/)[^/]+/features/' },
    },
    {
      name: 'hors-du-projet',
      comment:
        "Aucun fichier hors du dossier du projet (l'application d'assemblage, un autre " +
        'projet), sinon par un paquet : une équipe ne voit pas le code des autres.',
      severity: 'error',
      from: {},
      to: { path: '^\\.\\./', pathNot: 'node_modules/' },
    },
    {
      name: 'demo-par-le-paquet',
      comment:
        'La démonstration est une application comme une autre : elle importe les ' +
        'fonctionnalités par les points d\'entrée du paquet (@__domaine__/features/…, ' +
        'champ exports du package.json), jamais par leurs fichiers (../src/…).',
      severity: 'error',
      from: { path: '^demo/' },
      to: { path: '^src/', dependencyTypes: ['local'] },
    },
    {
      name: 'contrat-public',
      comment:
        "Par le paquet, la démonstration n'atteint que les deux fichiers publics de chaque " +
        'fonctionnalité, index.ts et composition.ts (tenu aussi par le champ exports).',
      severity: 'error',
      from: { path: '^demo/' },
      to: { path: '^src/', pathNot: produit + '[^/]+/(index\\.ts|composition\\.tsx?)$' },
    },

    // --- Entre fonctionnalités ------------------------------------------------------
    {
      name: 'fonctionnalites-separees',
      comment:
        "features/X n'importe jamais features/Y, ni par un chemin, ni par le nom du paquet " +
        '(@__domaine__/features/Y : l\'outil le résout vers src/features/Y).',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/' },
      to: { path: '^src/features/', pathNot: '^src/features/$1/' },
    },
    {
      name: 'fonctionnalites-sans-routeur',
      comment: "Une fonctionnalité ne connaît pas React Router : l'URL appartient à l'application.",
      severity: 'error',
      from: { path: '^src/features/' },
      to: { path: 'node_modules/react-router/' },
    },
    {
      name: 'composition',
      comment:
        "composition.ts (vue, modèle, contrôleur concret) n'est importé que par App et " +
        "les pages de l'application ; un binding ne voit que les contrats (index.ts).",
      severity: 'error',
      from: { pathNot: '^demo/(App\\.tsx$|pages/)' },
      to: { path: [produit + '[^/]+/composition\\.tsx?$', '^demo/navigation/composition\\.tsx?$'] },
    },
    {
      name: 'index-contrats-seulement',
      comment:
        "index.ts est le contrat publié : contrats d'entrée et de sortie, et types du " +
        'modèle qu\'ils transportent ; ni vue, ni modèle, ni contrôleur.',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/index\\.ts$' },
      to: {
        pathNot: ['^src/features/$1/contracts/', '^src/features/$1/model/(?!$1Model\\.tsx?$)'],
      },
    },

    // --- À l'intérieur d'une fonctionnalité ----------------------------------------
    {
      name: 'components',
      comment:
        'Une vue : ses composants, son modèle (sauf la classe du modèle : son interface ' +
        'de lecture), son contrôleur, ses contrats, le socle, les composants graphiques ' +
        'de la plateforme et des bibliothèques. Jamais ' +
        'son api.',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/components/' },
      to: {
        pathNot: [
          '^src/features/$1/(components|controller|contracts)/',
          '^src/features/$1/model/(?!$1Model\\.tsx?$)',
          'node_modules/',
        ],
      },
    },
    {
      name: 'contracts',
      comment:
        'Les contrats : les types du modèle (pas le modèle lui-même) et le socle ; un ' +
        'contrat ne dépend pas de qui le réalise.',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/contracts/' },
      to: {
        pathNot: [
          '^src/features/$1/contracts/',
          '^src/features/$1/model/(?!$1Model\\.tsx?$)',
          socle,
        ],
      },
    },
    {
      name: 'api',
      comment:
        "L'ApiProxy (et le StorageProxy) : les types du modèle et les autres modules " +
        "d'accès de son dossier ; ni React, ni le bus, ni les contrats, ni le modèle.",
      severity: 'error',
      from: { path: '^src/features/([^/]+)/api/' },
      to: { pathNot: ['^src/features/$1/model/(?!$1Model\\.tsx?$)', '^src/features/$1/api/'] },
    },
    {
      name: 'model',
      comment: 'Le modèle : son dossier et le socle (Observable).',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/model/' },
      to: { pathNot: ['^src/features/$1/model/', socle] },
    },
    {
      name: 'controller',
      comment: 'Le contrôleur : son modèle, ses contrats, son api et le socle (le bus).',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/controller/' },
      to: { pathNot: ['^src/features/$1/(model|controller|contracts|api)/', socle] },
    },

    // --- La démonstration : branchement ----------------------------------------------
    {
      name: 'bindings',
      comment:
        'Un binding de la démonstration : son dossier, le socle, les fonctionnalités par ' +
        'leur index.ts (par le paquet), la navigation par son index.ts.',
      severity: 'error',
      from: { path: '^demo/bindings/([^/]+)/' },
      to: {
        pathNot: [
          '^demo/bindings/$1/',
          socle,
          produit + '[^/]+/index\\.ts$',
          '^demo/navigation/index\\.ts$',
        ],
      },
    },
    {
      name: 'bus-reserve',
      comment:
        "Le bus (@platform/core/bus/EventBus) n'est importé que par les contrôleurs " +
        '(des fonctionnalités et de la navigation) et les bindings.',
      severity: 'error',
      from: {
        pathNot: [
          '^src/features/[^/]+/controller/',
          '^demo/navigation/controller/',
          '^demo/bindings/',
        ],
      },
      to: { path: socle + 'src/bus/EventBus\\.ts$' },
    },

    // --- La démonstration : cadre, navigation, App et pages ----------------------------
    {
      name: 'layout',
      comment: 'Le cadre visuel ne connaît aucune vue : il importe seulement React.',
      severity: 'error',
      from: { path: '^demo/layout/' },
      to: { pathNot: ['^demo/layout/', 'node_modules/react/'] },
    },
    {
      name: 'navigation',
      comment:
        'La navigation (chemins, menu, vues) : ses fichiers sauf la classe du modèle et ' +
        'son api, le socle, React et React Router.',
      severity: 'error',
      from: {
        path: '^demo/navigation/',
        pathNot: [
          '^demo/navigation/(model|controller|contracts|api)/',
          '^demo/navigation/(index\\.ts|composition\\.tsx?)$',
        ],
      },
      to: {
        pathNot: [
          '^demo/navigation/(?!model/NavigationModel\\.tsx?$|api/)',
          socle,
          plateforme,
          'node_modules/(react|react-router)/',
        ],
      },
    },
    {
      name: 'navigation-model',
      comment: 'Le modèle de la navigation : son dossier et le socle.',
      severity: 'error',
      from: { path: '^demo/navigation/model/' },
      to: { pathNot: ['^demo/navigation/model/', socle] },
    },
    {
      name: 'navigation-controller',
      comment: 'Le contrôleur de la navigation : son modèle, ses contrats, son api et le socle.',
      severity: 'error',
      from: { path: '^demo/navigation/controller/' },
      to: { pathNot: ['^demo/navigation/(model|controller|contracts|api)/', socle] },
    },
    {
      name: 'navigation-api',
      comment:
        "L'ApiProxy de la navigation (filtres enregistrés, 08-vue-search) : les types de son " +
        'modèle et son dossier ; ni React, ni le bus, ni les contrats, ni la classe du modèle.',
      severity: 'error',
      from: { path: '^demo/navigation/api/' },
      to: {
        pathNot: ['^demo/navigation/api/', '^demo/navigation/model/(?!NavigationModel\\.tsx?$)'],
      },
    },
    {
      name: 'navigation-contracts',
      comment: 'Les contrats de la navigation : les types de son modèle et le socle.',
      severity: 'error',
      from: { path: '^demo/navigation/contracts/' },
      to: {
        pathNot: [
          '^demo/navigation/contracts/',
          '^demo/navigation/model/(?!NavigationModel\\.tsx?$)',
          socle,
        ],
      },
    },
    {
      name: 'navigation-index',
      comment: 'navigation/index.ts : ses contrats et les types de son modèle.',
      severity: 'error',
      from: { path: '^demo/navigation/index\\.ts$' },
      to: {
        pathNot: [
          '^demo/navigation/contracts/',
          '^demo/navigation/model/(?!NavigationModel\\.tsx?$)',
        ],
      },
    },
    {
      name: 'navigation-composition',
      comment: 'navigation/composition.ts : ses propres fichiers seulement.',
      severity: 'error',
      from: { path: '^demo/navigation/composition\\.tsx?$' },
      to: { pathNot: '^demo/navigation/' },
    },
    {
      name: 'app-et-pages',
      comment:
        'App et les pages de la démonstration : les fonctionnalités (par le paquet), les ' +
        'bindings, le cadre, les pages, la navigation et des bibliothèques ; rien du socle.',
      severity: 'error',
      from: { path: '^demo/(App\\.tsx$|main\\.tsx$|pages/)' },
      to: {
        pathNot: [
          '^demo/(App\\.tsx$|index\\.css$|bindings/|layout/|pages/|navigation/)',
          produit + '[^/]+/(index\\.ts|composition\\.tsx?)$',
          'node_modules/(?!@platform/core/)',
        ],
      },
    },

    // --- Règles générales ----------------------------------------------------------
    {
      name: 'pas-de-cycle',
      comment: "Deux fichiers ne s'importent pas l'un l'autre, même par un détour.",
      severity: 'error',
      from: {},
      to: { circular: true },
    },
    {
      name: 'import-introuvable',
      comment: 'Un import doit désigner un fichier qui existe.',
      severity: 'error',
      from: {},
      to: { couldNotResolve: true },
    },
  ],

  options: {
    // Ni dans les bibliothèques, ni hors du projet : l'outil note l'import (la règle
    // `hors-du-projet` le refuse), sans lire le fichier (son lecteur swc échouerait).
    doNotFollow: { path: ['node_modules/', '^\\.\\./'] },
    // Les paquets du dépôt restent vus par leur lien dans node_modules (voir
    // app/.dependency-cruiser.cjs).
    preserveSymlinks: true,
    parser: 'swc',
    tsPreCompilationDeps: true,
    enhancedResolveOptions: {
      extensions: ['.ts', '.tsx', '.js'],
      exportsFields: ['exports'],
      conditionNames: ['import', 'require', 'node', 'default', 'types'],
    },
  },
}
