// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// L'opérateur d'un critère de recherche (08-vue-search, section 2) : le code envoyé au
// serveur. COPIE propre à la liste du type de même nom de {{EcranSearch}} : une
// fonctionnalité n'importe pas une autre ; le binding passe les critères tels quels.
export type {{Entite}}Operator =
  | 'equals'
  | 'notEquals'
  | 'contains'
  | 'startsWith'
  | 'endsWith'
  | 'lessThan'
  | 'lessOrEqual'
  | 'greaterThan'
  | 'greaterOrEqual'
  | 'between'
