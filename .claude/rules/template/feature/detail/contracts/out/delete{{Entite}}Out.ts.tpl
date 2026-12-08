{{! Gabarit du contrat de sortie delete<Entité> d'une fiche <<Detail>> (06-vue-detail, }}
{{! section 3) : toujours produit, la suppression est sur la fiche. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.delete{{Entite}}
// (<<Out>>), après la réponse du serveur, en cas de succès. Bouton « Supprimer ».
// Asynchrone : dépend de {{entite}}Api.delete{{Entite}}. Copies à invalider : {{#aList}}la liste, {{/aList}}la
// fiche ouverte. Échec : delete{{Entite}}FailedOut { {{entite}}Id, reason }.

// Le message : ses champs.
export type Delete{{Entite}}EventMessage = {
  readonly {{entite}}Id: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const delete{{Entite}}Out: Channel<Delete{{Entite}}EventMessage> = {
  name: '{{Ecran}}.delete{{Entite}}',
}
