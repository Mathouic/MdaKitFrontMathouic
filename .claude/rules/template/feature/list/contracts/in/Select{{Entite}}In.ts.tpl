// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> select{{Entite}}, appelée par un
// binding. Un binding signale l'occurrence ouverte (fiche ou formulaire), pour mettre sa
// ligne en évidence ; null : aucune. Ne publie pas.
export interface Select{{Entite}}In {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  select{{Entite}}({{entite}}Id: string | null, chain: EventChain): void
}
