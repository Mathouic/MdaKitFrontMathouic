// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de la navigation : un binding demande de fermer la fiche de cette
// occurrence de {{Entite}}, si c'est elle qui est ouverte (retour à la liste seule). En
// UML : opération <<InOut>> du contrôleur de la navigation.
export interface Close{{Entite}}In {
  close{{Entite}}({{entite}}Id: string, chain: EventChain): void
}
