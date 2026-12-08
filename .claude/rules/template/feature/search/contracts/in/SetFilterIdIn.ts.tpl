// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> setFilterId, appelée par un binding.
// L'adresse donne le filtre enregistré appliqué à la liste : ses critères seront chargés
// et montrés (chargement « pas commencé ») ; null : plus de filtre enregistré, la saisie en
// cours est gardée. Ne publie pas.
export interface SetFilterIdIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  setFilterId(filterId: string | null, chain: EventChain): void
}
