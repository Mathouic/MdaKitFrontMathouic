// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { {{Entite}}FormRoute } from '../../model/{{Entite}}FormRoute'

// Contrat de SORTIE de la navigation : le formulaire de {{Entite}} affiché à côté de la
// liste (/{{entites}}/nouveau, /{{entites}}/{{{entite}}Id}/modifier), ou aucun (null).
export type Show{{Entite}}FormEventMessage = {
  readonly {{entite}}Form: {{Entite}}FormRoute | null
}

export const show{{Entite}}FormOut: Channel<Show{{Entite}}FormEventMessage> = {
  name: 'Navigation.show{{Entite}}Form',
}
