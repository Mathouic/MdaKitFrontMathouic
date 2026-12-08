// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de la navigation : un binding demande d'appliquer un filtre enregistré
// à la liste de {{Entite}} (/{{entites}}?filtre=42), ou aucun (null : une recherche vient
// d'être faite), à la première page. En UML : opération <<InOut>> du contrôleur de la
// navigation.
export interface Open{{Entite}}ListFilterIn {
  open{{Entite}}ListFilter(filterId: string | null, chain: EventChain): void
}
