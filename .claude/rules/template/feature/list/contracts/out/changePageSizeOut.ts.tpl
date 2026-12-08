// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.changePageSize
// (<<Out>>). Choix d'une autre taille de page : elle est gardée (preferenceStorage) et la
// liste revient à la page 1 ; un binding peut ramener l'adresse à la première page. Rien
// n'est publié pour la taille déjà affichée.

// Le message : ses champs.
export type ChangePageSizeEventMessage = {
  readonly pageSize: number
}

// Le canal de l'événement : son nom, et le type de son message.
export const changePageSizeOut: Channel<ChangePageSizeEventMessage> = {
  name: '{{Ecran}}.changePageSize',
}
