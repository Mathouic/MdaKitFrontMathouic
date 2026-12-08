// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Contrat publié de la navigation de la démonstration : ce qu'elle promet aux bindings.
{{^entitesDuDomaine}}
// Le domaine n'a encore aucune entité : rien n'entre, rien ne sort.
export {}
{{/entitesDuDomaine}}
{{#aEntites}}

// Ce qui SORT : la page de la liste, la fiche et le formulaire que montre l'adresse.
{{#entitesDuDomaine}}
{{#aList}}
export {
  show{{Entite}}ListOut,
  type Show{{Entite}}ListEventMessage,
} from './contracts/out/show{{Entite}}ListOut'
{{/aList}}
{{#aDetail}}
export { show{{Entite}}Out, type Show{{Entite}}EventMessage } from './contracts/out/show{{Entite}}Out'
{{/aDetail}}
{{#aForm}}
export {
  show{{Entite}}FormOut,
  type Show{{Entite}}FormEventMessage,
} from './contracts/out/show{{Entite}}FormOut'
export type { {{Entite}}FormRoute } from './model/{{Entite}}FormRoute'
{{/aForm}}
{{#aSearch}}
export {
  load{{Entite}}SavedFiltersFailedOut,
  type Load{{Entite}}SavedFiltersFailedEventMessage,
} from './contracts/out/load{{Entite}}SavedFiltersFailedOut'
export type { {{Entite}}SavedFilterEntry } from './model/{{Entite}}SavedFilterEntry'
{{/aSearch}}
{{/entitesDuDomaine}}

// Ce qui ENTRE : afficher une page de la liste, ouvrir ou fermer une fiche, un formulaire.
{{#entitesDuDomaine}}
{{#aList}}
export type { Open{{Entite}}ListPageIn } from './contracts/in/Open{{Entite}}ListPageIn'
{{/aList}}
{{#aSearch}}
export type { Open{{Entite}}ListFilterIn } from './contracts/in/Open{{Entite}}ListFilterIn'
export type { Add{{Entite}}SavedFilterIn } from './contracts/in/Add{{Entite}}SavedFilterIn'
{{/aSearch}}
{{#aDetail}}
export type { Open{{Entite}}In } from './contracts/in/Open{{Entite}}In'
export type { Close{{Entite}}In } from './contracts/in/Close{{Entite}}In'
{{/aDetail}}
{{#aForm}}
export type { Open{{Entite}}FormIn } from './contracts/in/Open{{Entite}}FormIn'
export type { Close{{Entite}}FormIn } from './contracts/in/Close{{Entite}}FormIn'
{{/aForm}}
{{/entitesDuDomaine}}
{{#aRecherches}}

// La catégorie d'échec, transportée par les canaux d'échec des filtres enregistrés
// (13-exceptions).
export type { FailureKind } from './model/FailureKind'
{{/aRecherches}}
{{/aEntites}}
