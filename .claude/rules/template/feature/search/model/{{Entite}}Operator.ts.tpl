// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// L'opérateur d'un critère de recherche (08-vue-search, section 2) : le code envoyé au
// serveur. Tous les codes sont réunis ici ; chaque type de critère n'en propose qu'une
// partie (texte : contains, startsWith, endsWith, equals ; nombre et date : equals,
// notEquals, lessThan, lessOrEqual, greaterThan, greaterOrEqual, between ; booléen et
// combobox : equals).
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
