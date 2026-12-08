// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Contrat publié de la fonctionnalité {{Ecran}} : ce qu'elle promet aux AUTRES (les
// bindings des applications). Ni vue, ni modèle, ni contrôleur : ceux-là passent par
// composition.tsx.

// Ce qui ENTRE : un contrat par opération <<In>> ou <<InOut>>.
{{#aDetailOuForm}}
export type { Select{{Entite}}In } from './contracts/in/Select{{Entite}}In'
{{/aDetailOuForm}}
export type { SetPageIn } from './contracts/in/SetPageIn'
{{#aSearch}}
export type { SetCriteriaIn } from './contracts/in/SetCriteriaIn'
export type { SetFilterIdIn } from './contracts/in/SetFilterIdIn'
{{/aSearch}}
{{#aDetailOuForm}}
export type { RefreshIn } from './contracts/in/RefreshIn'
{{/aDetailOuForm}}

// Ce qui SORT : un canal par événement (et par échec), avec son message.
{{#aDetail}}
export { open{{Entite}}Out, type Open{{Entite}}EventMessage } from './contracts/out/open{{Entite}}Out'
{{/aDetail}}
{{#aForm}}
export { new{{Entite}}Out, type New{{Entite}}EventMessage } from './contracts/out/new{{Entite}}Out'
{{/aForm}}
export { goToPageOut, type GoToPageEventMessage } from './contracts/out/goToPageOut'
export {
  changePageSizeOut,
  type ChangePageSizeEventMessage,
} from './contracts/out/changePageSizeOut'
export { loadFailedOut, type LoadFailedEventMessage } from './contracts/out/loadFailedOut'
{{#aSearch}}

// Les types du modèle transportés par un contrat (SetCriteriaIn).
export type { {{Entite}}Criterion, {{Entite}}CriterionValue } from './model/{{Entite}}Criterion'
export type { {{Entite}}Operator } from './model/{{Entite}}Operator'
{{/aSearch}}

// La catégorie d'échec, transportée par les canaux d'échec (13-exceptions).
export type { FailureKind } from './model/FailureKind'
