{{! Gabarit du contrat publié d'une fiche <<Detail>> : les contrats in/ et out/ produits, }}
{{! edit<Entité>Out seulement si aForm (02-pim-vers-code, section 3.1). }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Contrat publié de la fonctionnalité {{Ecran}} : ce qu'elle promet aux AUTRES (les
// bindings des applications). Ni vue, ni modèle, ni contrôleur : ceux-là passent par
// composition.tsx.

// Ce qui ENTRE : un contrat par opération <<In>> ou <<InOut>>.
export type { Set{{Entite}}IdIn } from './contracts/in/Set{{Entite}}IdIn'

// Ce qui SORT : un canal par événement (et par échec), avec son message.
{{#aForm}}
export { edit{{Entite}}Out, type Edit{{Entite}}EventMessage } from './contracts/out/edit{{Entite}}Out'
{{/aForm}}
export { delete{{Entite}}Out, type Delete{{Entite}}EventMessage } from './contracts/out/delete{{Entite}}Out'
export {
  delete{{Entite}}FailedOut,
  type Delete{{Entite}}FailedEventMessage,
} from './contracts/out/delete{{Entite}}FailedOut'
export { loadFailedOut, type LoadFailedEventMessage } from './contracts/out/loadFailedOut'

// La catégorie d'échec, transportée par les canaux d'échec (13-exceptions).
export type { FailureKind } from './model/FailureKind'
