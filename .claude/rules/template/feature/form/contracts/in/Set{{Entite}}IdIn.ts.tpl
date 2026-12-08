// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> set{{Entite}}Id, appelée par un
// binding. Un binding ouvre le formulaire (null : une création). Même occurrence : saisie
// gardée ; sinon saisie vidée, chargement « pas commencé » (rien à charger pour une
// création){{#referencesDistinctes}}{{#dernier}}, options de la combobox relues{{/dernier}}{{/referencesDistinctes}}. Ne publie pas.
export interface Set{{Entite}}IdIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  set{{Entite}}Id({{entite}}Id: string | null, chain: EventChain): void
}
