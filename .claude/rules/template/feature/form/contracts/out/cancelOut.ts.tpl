// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.cancel (<<Out>>).
// Bouton « Annuler » : la saisie est oubliée, puis cancelOut { {{entite}}Id } est publié ;
// un binding revient à la fiche (modification) ou à la liste (création, null). Le
// paramètre est donné par la vue (l'occurrence du formulaire, ou null).

// Le message : ses champs.
export type CancelEventMessage = {
  readonly {{entite}}Id: string | null
}

// Le canal de l'événement : son nom, et le type de son message.
export const cancelOut: Channel<CancelEventMessage> = {
  name: '{{Ecran}}.cancel',
}
