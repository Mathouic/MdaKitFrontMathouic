// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.new{{Entite}}
// (<<Out>>). Bouton « Nouveau » : un binding de l'application ouvre le formulaire de
// création.

// Le message : aucun champ, le canal dit tout.
export type New{{Entite}}EventMessage = Record<string, never>

// Le canal de l'événement : son nom, et le type de son message.
export const new{{Entite}}Out: Channel<New{{Entite}}EventMessage> = {
  name: '{{Ecran}}.new{{Entite}}',
}
