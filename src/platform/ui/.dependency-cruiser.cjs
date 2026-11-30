// Règle de dépendance des composants graphiques (@platform/ui, équipe plateforme,
// étape 19.5), vérifiée par dependency-cruiser au début de `npm run build`.
// Des composants PRÉSENTATIONNELS : ils reçoivent tout par leurs props. Ils n'importent
// que leurs propres fichiers (composants et CSS Modules) et React : ni le socle
// (@platform/core : pas de bus, pas d'Observable), ni un domaine (règle
// uml-to-react.md, section 4, « Règle de dépendance »).

module.exports = {
  forbidden: [
    {
      name: 'ui',
      comment:
        "Les composants graphiques n'importent rien d'autre qu'eux-mêmes et React : ni le " +
        'socle, ni une équipe stream.',
      severity: 'error',
      from: { path: '^src/' },
      to: { pathNot: ['^src/', 'node_modules/react/'] },
    },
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
    doNotFollow: { path: 'node_modules/' },
    // Un paquet du dépôt (@platform/core) reste vu par son lien dans node_modules,
    // sans que l'outil descende dans son dossier (son lecteur swc refuse un fichier hors
    // du projet) : un import interdit du socle est ainsi signalé par la règle `ui`.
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
