// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'
import type { {{Entite}}SavedFilterEntry } from '../../model/{{Entite}}SavedFilterEntry'

// Contrat d'ENTRÉE de la navigation : un binding signale un filtre de {{Entite}} qui vient
// d'être enregistré ; il s'ajoute aux entrées du menu. En UML : opération <<In>> du
// contrôleur de la navigation (ne publie pas).
export interface Add{{Entite}}SavedFilterIn {
  add{{Entite}}SavedFilter({{entite}}SavedFilter: {{Entite}}SavedFilterEntry, chain: EventChain): void
}
