// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} pour l'échec de load{{Reference}}Options (règle des échecs,
// étape 15.2) : les options des combobox de référence {{Reference}} n'ont pu être lues.

// Le message : ses champs.
export type Load{{Reference}}OptionsFailedEventMessage = {
  readonly reason: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const load{{Reference}}OptionsFailedOut: Channel<Load{{Reference}}OptionsFailedEventMessage> = {
  name: '{{Ecran}}.load{{Reference}}OptionsFailed',
}
