// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Contrat publié de la fonctionnalité {{Ecran}} : ce qu'elle promet aux AUTRES (les
// bindings des applications). Ni vue, ni modèle, ni contrôleur : ceux-là passent par
// composition.tsx.

// Ce qui ENTRE : un contrat par opération <<In>> ou <<InOut>>.
export type { SetFilterIdIn } from './contracts/in/SetFilterIdIn'

// Ce qui SORT : un canal par événement (et par échec), avec son message.
export { searchOut, type SearchEventMessage } from './contracts/out/searchOut'
export { saveFilterOut, type SaveFilterEventMessage } from './contracts/out/saveFilterOut'
export {
  saveFilterFailedOut,
  type SaveFilterFailedEventMessage,
} from './contracts/out/saveFilterFailedOut'
export { loadFailedOut, type LoadFailedEventMessage } from './contracts/out/loadFailedOut'
{{#referencesDistinctes}}
export {
  load{{Reference}}OptionsFailedOut,
  type Load{{Reference}}OptionsFailedEventMessage,
} from './contracts/out/load{{Reference}}OptionsFailedOut'
{{/referencesDistinctes}}

// Les types du modèle transportés par un contrat (searchOut, saveFilterOut).
export type { {{Entite}}Criterion, {{Entite}}CriterionValue } from './model/{{Entite}}Criterion'
export type { {{Entite}}Operator } from './model/{{Entite}}Operator'
export type { {{Entite}}SavedFilter } from './model/{{Entite}}SavedFilter'

// La catégorie d'échec, transportée par les canaux d'échec (13-exceptions).
export type { FailureKind } from './model/FailureKind'
