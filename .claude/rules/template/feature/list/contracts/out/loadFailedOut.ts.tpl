// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} pour l'échec de load (un canal d'échec par opération
// asynchrone, 05-vue-list, section 3) : les paramètres de l'opération et la raison,
// lisible par l'utilisateur.

// Le message : ses champs.
export type LoadFailedEventMessage = {
  readonly reason: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const loadFailedOut: Channel<LoadFailedEventMessage> = {
  name: '{{Ecran}}.loadFailed',
}
