// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de la navigation : un binding demande d'ouvrir le formulaire de
// {{Entite}} (/{{entites}}/nouveau si null, /{{entites}}/{{{entite}}Id}/modifier sinon). En UML :
// opération <<InOut>> du contrôleur de la navigation.
export interface Open{{Entite}}FormIn {
  open{{Entite}}Form({{entite}}Id: string | null, chain: EventChain): void
}
