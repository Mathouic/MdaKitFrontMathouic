// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de la navigation : un binding demande d'afficher une page de la liste
// de {{Entite}} (/{{entites}}?page=2). En UML : opération <<InOut>> du contrôleur de la
// navigation.
export interface Open{{Entite}}ListPageIn {
  open{{Entite}}ListPage(page: number, chain: EventChain): void
}
