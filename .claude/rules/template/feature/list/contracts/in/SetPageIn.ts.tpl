// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> setPage, appelée par un binding.
// L'adresse donne la page (à partir de 1) ; sans effet si c'est la page affichée, sinon
// le chargement repasse à « pas commencé » et la vue recharge. Ne publie pas.
export interface SetPageIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  setPage(page: number, chain: EventChain): void
}
