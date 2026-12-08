// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.goToPage
// (<<Out>>). « Précédente » / « Suivante » : la liste a déjà changé de page (elle se
// pagine seule) ; un binding peut porter la page dans l'adresse.

// Le message : ses champs.
export type GoToPageEventMessage = {
  readonly page: number
}

// Le canal de l'événement : son nom, et le type de son message.
export const goToPageOut: Channel<GoToPageEventMessage> = {
  name: '{{Ecran}}.goToPage',
}
