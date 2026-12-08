// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Contrat publié de la fonctionnalité {{Ecran}} : ce qu'elle promet aux AUTRES (les
// bindings des applications). Ni vue, ni modèle, ni contrôleur : ceux-là passent par
// composition.tsx.

// Ce qui ENTRE : un contrat par opération <<In>> ou <<InOut>>.
export type { Set{{Entite}}IdIn } from './contracts/in/Set{{Entite}}IdIn'

// Ce qui SORT : un canal par événement (et par échec), avec son message.
export { saveOut, type SaveEventMessage } from './contracts/out/saveOut'
export { saveFailedOut, type SaveFailedEventMessage } from './contracts/out/saveFailedOut'
export { cancelOut, type CancelEventMessage } from './contracts/out/cancelOut'
export { loadFailedOut, type LoadFailedEventMessage } from './contracts/out/loadFailedOut'
{{#referencesDistinctes}}
export {
  load{{Reference}}OptionsFailedOut,
  type Load{{Reference}}OptionsFailedEventMessage,
} from './contracts/out/load{{Reference}}OptionsFailedOut'
{{/referencesDistinctes}}

// Les types du modèle transportés par un contrat (saveOut).
export type { {{Entite}} } from './model/{{Entite}}'
{{#listesEditables}}
export type { {{Partie}} } from './model/{{Partie}}'
{{/listesEditables}}
{{#cartouches}}
export type { {{Partie}} } from './model/{{Partie}}'
{{/cartouches}}

// La catégorie d'échec, transportée par les canaux d'échec (13-exceptions).
export type { FailureKind } from './model/FailureKind'
