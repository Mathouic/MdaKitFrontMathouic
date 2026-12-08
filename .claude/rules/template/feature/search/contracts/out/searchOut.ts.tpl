// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { {{Entite}}Criterion } from '../../model/{{Entite}}Criterion'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.search (<<Out>>), bouton
// « Rechercher », après la construction et la validation générées des critères
// (08-vue-search, section 4). Synchrone : aucun appel au serveur. searchOut { criteria } :
// les critères non vides (liste vide : aucun filtre). N'invalide aucune copie : la liste
// de {{Entite}}, à l'écoute (binding), se recharge avec ces critères.

// Le message : ses champs.
export type SearchEventMessage = {
  readonly criteria: readonly {{Entite}}Criterion[]
}

// Le canal de l'événement : son nom, et le type de son message.
export const searchOut: Channel<SearchEventMessage> = {
  name: '{{Ecran}}.search',
}
