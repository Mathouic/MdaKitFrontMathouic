// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'
import type { {{Entite}}Criterion } from '../../model/{{Entite}}Criterion'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> setCriteria, appelée par un binding
// (la recherche {{EcranSearch}} a publié searchOut). Les critères remplacent le filtre
// enregistré ; la liste revient à la première page et recharge, filtrée. Ne publie pas.
export interface SetCriteriaIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  setCriteria(criteria: readonly {{Entite}}Criterion[], chain: EventChain): void
}
