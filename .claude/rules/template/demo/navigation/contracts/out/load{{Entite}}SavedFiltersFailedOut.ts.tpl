// GÉNÉRÉ depuis le PIM (XMI/front/PIM.xmi), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de la navigation pour l'échec de load{{Entite}}SavedFilters : les filtres
// enregistrés de {{Entite}} n'ont pu être lus (le menu n'en montre aucun) ; la raison,
// lisible par l'utilisateur.
export type Load{{Entite}}SavedFiltersFailedEventMessage = {
  readonly reason: string
}

export const load{{Entite}}SavedFiltersFailedOut: Channel<Load{{Entite}}SavedFiltersFailedEventMessage> = {
  name: 'Navigation.load{{Entite}}SavedFiltersFailed',
}
