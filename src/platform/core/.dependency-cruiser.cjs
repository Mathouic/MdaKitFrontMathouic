// Règle de dépendance du socle (@platform/core, équipe plateforme), vérifiée par
// dependency-cruiser au début de `npm run build`.
// Le socle sert toutes les équipes : il ne connaît aucune d'elles. Il n'importe que
// lui-même et React (règle uml-to-react.md, section 4, « Règle de dépendance »).

module.exports = {
  forbidden: [
    {
      name: 'core',
      comment: "Le socle technique n'importe rien d'autre que lui-même et React.",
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
    parser: 'swc',
    tsPreCompilationDeps: true,
    enhancedResolveOptions: {
      extensions: ['.ts', '.tsx', '.js'],
      exportsFields: ['exports'],
      conditionNames: ['import', 'require', 'node', 'default', 'types'],
    },
  },
}
