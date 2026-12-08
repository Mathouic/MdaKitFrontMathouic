// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> refresh, appelée par un binding.
// Un binding signale que la liste est périmée (une occurrence a été enregistrée ou
// supprimée) : le chargement repasse à « pas commencé », la vue recharge. Ne publie pas.
export interface RefreshIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  refresh(chain: EventChain): void
}
