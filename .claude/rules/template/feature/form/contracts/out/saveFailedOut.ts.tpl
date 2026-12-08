// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { FailureKind } from '../../model/FailureKind'

// Contrat de SORTIE de {{Ecran}} pour l'échec de save (règle des échecs, étape 15.2) :
// les paramètres de l'opération et la raison, lisible par l'utilisateur.

// Le message : ses champs.
export type SaveFailedEventMessage = {
  readonly reason: string
  // La catégorie de l'échec (13-exceptions, section 2) : une application peut en faire
  // une politique (journal, retour à la liste après notFound).
  readonly kind: FailureKind
}

// Le canal de l'événement : son nom, et le type de son message.
export const saveFailedOut: Channel<SaveFailedEventMessage> = {
  name: '{{Ecran}}.saveFailed',
}
