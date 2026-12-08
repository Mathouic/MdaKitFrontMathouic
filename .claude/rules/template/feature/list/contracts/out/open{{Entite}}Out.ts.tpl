// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.open{{Entite}}
// (<<Out>>). Clic sur une ligne : la ligne est mise en évidence et la fiche est demandée.
// La liste ne l'ouvre pas elle-même : un binding de l'application ouvre la fiche.

// Le message : ses champs.
export type Open{{Entite}}EventMessage = {
  readonly {{entite}}Id: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const open{{Entite}}Out: Channel<Open{{Entite}}EventMessage> = {
  name: '{{Ecran}}.open{{Entite}}',
}
