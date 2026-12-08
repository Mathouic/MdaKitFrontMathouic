// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de la navigation : la fiche de {{Entite}} affichée à côté de la liste
// (/{{entites}}/{{{entite}}Id}), ou aucune (null).
export type Show{{Entite}}EventMessage = {
  readonly {{entite}}Id: string | null
}

export const show{{Entite}}Out: Channel<Show{{Entite}}EventMessage> = {
  name: 'Navigation.show{{Entite}}',
}
