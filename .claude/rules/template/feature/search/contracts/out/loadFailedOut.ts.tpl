// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { FailureKind } from '../../model/FailureKind'

// Contrat de SORTIE de {{Ecran}} pour l'échec de load (règle des échecs) : le filtre
// enregistré n'a pu être lu ; la raison, lisible par l'utilisateur.

// Le message : ses champs.
export type LoadFailedEventMessage = {
  readonly reason: string
  // La catégorie de l'échec (13-exceptions, section 2) : une application peut en faire
  // une politique (journal, retour à la liste après notFound).
  readonly kind: FailureKind
}

// Le canal de l'événement : son nom, et le type de son message.
export const loadFailedOut: Channel<LoadFailedEventMessage> = {
  name: '{{Ecran}}.loadFailed',
}
