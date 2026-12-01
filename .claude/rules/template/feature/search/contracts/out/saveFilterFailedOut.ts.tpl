// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} pour l'échec de saveFilter (règle des échecs) : la raison,
// lisible par l'utilisateur.

// Le message : ses champs.
export type SaveFilterFailedEventMessage = {
  readonly reason: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const saveFilterFailedOut: Channel<SaveFilterFailedEventMessage> = {
  name: '{{Ecran}}.saveFilterFailed',
}
