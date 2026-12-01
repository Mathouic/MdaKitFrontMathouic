// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} pour l'échec de save (règle des échecs, étape 15.2) :
// les paramètres de l'opération et la raison, lisible par l'utilisateur.

// Le message : ses champs.
export type SaveFailedEventMessage = {
  readonly reason: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const saveFailedOut: Channel<SaveFailedEventMessage> = {
  name: '{{Ecran}}.saveFailed',
}
