// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de la navigation : la page de la liste de {{Entite}} que montre
// l'adresse (validée : absente, non entière ou inférieure à 1 donne 1).
{{#aSearch}}
// Avec une recherche : le filtre enregistré qu'elle applique (paramètre `filtre`), ou null.
{{/aSearch}}
export type Show{{Entite}}ListEventMessage = {
  readonly page: number
{{#aSearch}}
  readonly filterId: string | null
{{/aSearch}}
}

export const show{{Entite}}ListOut: Channel<Show{{Entite}}ListEventMessage> = {
  name: 'Navigation.show{{Entite}}List',
}
