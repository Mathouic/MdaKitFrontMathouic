// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { {{Entite}}SavedFilter } from '../../model/{{Entite}}SavedFilter'

// Contrat de SORTIE de {{Ecran}} : publié par {{Ecran}}Controller.saveFilter (<<Out>>),
// bouton « Enregistrer », après la réponse du serveur, en cas de succès. Asynchrone :
// dépend de {{entite}}Api.save{{Entite}}Filter(filterName, criteria), le nom étant lu dans le
// modèle (R2). Succès : saveFilterOut { {{entite}}SavedFilter }, le filtre renvoyé par le
// serveur, avec son identité (R3). Copies à invalider : la liste des filtres enregistrés
// d'un menu (la navigation de la démonstration en ajoute un). Échec : saveFilterFailedOut
// { reason }.

// Le message : ses champs.
export type SaveFilterEventMessage = {
  readonly {{entite}}SavedFilter: {{Entite}}SavedFilter
}

// Le canal de l'événement : son nom, et le type de son message.
export const saveFilterOut: Channel<SaveFilterEventMessage> = {
  name: '{{Ecran}}.saveFilter',
}
