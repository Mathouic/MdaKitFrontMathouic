{{! Gabarit du contrat de sortie edit<Entité> d'une fiche <<Detail>> (06-vue-detail, }}
{{! section 3) : produit seulement si l'entité a un <<Form>> (aForm, 02, section 3.1). }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.edit{{Entite}}
// (<<Out>>). Bouton « Modifier » : un binding ouvre le formulaire de modification. Le
// paramètre est donné par la vue (l'occurrence affichée), pour que le message le porte.

// Le message : ses champs.
export type Edit{{Entite}}EventMessage = {
  readonly {{entite}}Id: string
}

// Le canal de l'événement : son nom, et le type de son message.
export const edit{{Entite}}Out: Channel<Edit{{Entite}}EventMessage> = {
  name: '{{Ecran}}.edit{{Entite}}',
}
