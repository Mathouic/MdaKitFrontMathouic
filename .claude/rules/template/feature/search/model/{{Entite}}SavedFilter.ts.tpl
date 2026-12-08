// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { {{Entite}}Criterion } from './{{Entite}}Criterion'

// Un filtre enregistré sur le serveur (08-vue-search, section 3) : son identité (l'attribut
// <<Identity>> de {{Ecran}}), le nom donné par l'utilisateur et ses critères. Transporté par
// saveFilterOut.
// Type de données (attributs publics en lecture seule).
export type {{Entite}}SavedFilter = {
  readonly id: string
  readonly name: string
  readonly criteria: readonly {{Entite}}Criterion[]
}
