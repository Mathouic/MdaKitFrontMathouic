// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { FailureKind } from '../../model/FailureKind'

// Contrat de SORTIE de la navigation pour l'échec de load{{Entite}}SavedFilters : les filtres
// enregistrés de {{Entite}} n'ont pu être lus (le menu n'en montre aucun) ; la raison,
// lisible par l'utilisateur.
export type Load{{Entite}}SavedFiltersFailedEventMessage = {
  readonly reason: string
  // La catégorie de l'échec (13-exceptions, section 2) : une application peut en faire
  // une politique (journal, retour à la liste après notFound).
  readonly kind: FailureKind
}

export const load{{Entite}}SavedFiltersFailedOut: Channel<Load{{Entite}}SavedFiltersFailedEventMessage> = {
  name: 'Navigation.load{{Entite}}SavedFiltersFailed',
}
