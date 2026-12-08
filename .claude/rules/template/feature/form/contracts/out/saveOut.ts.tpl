// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { {{Entite}} } from '../../model/{{Entite}}'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.save (<<Out>>),
// après la réponse du serveur, en cas de succès. Soumission du formulaire, après la
// validation générée (champs obligatoires). Asynchrone : dépend de
// {{entite}}Api.save{{Entite}}({{entite}}Id{{#affiches}}, {{nom}}{{/affiches}}{{#combobox}}, {{role}}Id{{/combobox}}{{#listesEditables}}, {{role}}{{/listesEditables}}{{#cartouches}}, {{role}}{{/cartouches}}), les valeurs étant lues dans le
// modèle (R2). Succès : saveOut { {{entite}} }, l'occurrence renvoyée par le serveur (R3).
// Copies à invalider{{#aList}} : la liste{{#aDetail}}, la fiche{{/aDetail}}{{/aList}}{{^aList}}{{#aDetail}} : la fiche{{/aDetail}}{{/aList}}. Échec : saveFailedOut { reason }.

// Le message : ses champs.
export type SaveEventMessage = {
  readonly {{entite}}: {{Entite}}
}

// Le canal de l'événement : son nom, et le type de son message.
export const saveOut: Channel<SaveEventMessage> = {
  name: '{{Ecran}}.save',
}
