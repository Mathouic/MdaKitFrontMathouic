// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> setFilterId, appelée par un binding.
// L'adresse donne le filtre enregistré appliqué (null : aucun) ; sans effet pour le
// filtre déjà appliqué, sinon il remplace les critères en cours et le chargement repasse
// à « pas commencé ». Ne publie pas.
export interface SetFilterIdIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  setFilterId(filterId: string | null, chain: EventChain): void
}
