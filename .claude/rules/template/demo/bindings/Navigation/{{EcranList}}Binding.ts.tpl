// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import {
  changePageSizeOut,
  goToPageOut,
{{#aForm}}
  new{{Entite}}Out,
{{/aForm}}
{{#aDetail}}
  open{{Entite}}Out,
{{/aDetail}}
  type ChangePageSizeEventMessage,
  type GoToPageEventMessage,
{{#aForm}}
  type New{{Entite}}EventMessage,
{{/aForm}}
{{#aDetail}}
  type Open{{Entite}}EventMessage,
{{/aDetail}}
} from '@{{domaine}}/features/{{EcranList}}'
import type { {{#aForm}}Open{{Entite}}FormIn, {{/aForm}}{{#aDetail}}Open{{Entite}}In, {{/aDetail}}Open{{Entite}}ListPageIn } from '../../navigation'

{{#aDetail}}
{{#aForm}}
// Binding : ce qui SORT de la liste devient une navigation : un clic sur une ligne ouvre
// la fiche, « Nouveau » ouvre le formulaire de création, une page demandée est portée
// dans l'adresse, et une taille de page changée ramène l'adresse à la première page (la
// taille est une préférence : elle n'entre pas dans l'adresse).
{{/aForm}}
{{^aForm}}
// Binding : ce qui SORT de la liste devient une navigation : un clic sur une ligne ouvre
// la fiche, une page demandée est portée dans l'adresse, et une taille de page changée
// ramène l'adresse à la première page (la taille est une préférence : elle n'entre pas
// dans l'adresse).
{{/aForm}}
{{/aDetail}}
{{^aDetail}}
{{#aForm}}
// Binding : ce qui SORT de la liste devient une navigation : « Nouveau » ouvre le
// formulaire de création, une page demandée est portée dans l'adresse, et une taille de
// page changée ramène l'adresse à la première page (la taille est une préférence : elle
// n'entre pas dans l'adresse).
{{/aForm}}
{{^aForm}}
// Binding : ce qui SORT de la liste devient une navigation : une page demandée est portée
// dans l'adresse, et une taille de page changée ramène l'adresse à la première page (la
// taille est une préférence : elle n'entre pas dans l'adresse).
{{/aForm}}
{{/aDetail}}
export class {{EcranList}}Binding {
  constructor(navigation: Open{{Entite}}ListPageIn{{#aDetail}} & Open{{Entite}}In{{/aDetail}}{{#aForm}} & Open{{Entite}}FormIn{{/aForm}}) {
{{#aDetail}}
    function catchOpen{{Entite}}(message: Open{{Entite}}EventMessage, chain: EventChain) {
      navigation.open{{Entite}}(message.{{entite}}Id, chain)
    }

{{/aDetail}}
{{#aForm}}
    function catchNew{{Entite}}(_message: New{{Entite}}EventMessage, chain: EventChain) {
      navigation.open{{Entite}}Form(null, chain)
    }

{{/aForm}}
    function catchGoToPage(message: GoToPageEventMessage, chain: EventChain) {
      navigation.open{{Entite}}ListPage(message.page, chain)
    }

    function catchChangePageSize(_message: ChangePageSizeEventMessage, chain: EventChain) {
      navigation.open{{Entite}}ListPage(1, chain)
    }

{{#aDetail}}
    eventBus.subscribe(open{{Entite}}Out, catchOpen{{Entite}})
{{/aDetail}}
{{#aForm}}
    eventBus.subscribe(new{{Entite}}Out, catchNew{{Entite}})
{{/aForm}}
    eventBus.subscribe(goToPageOut, catchGoToPage)
    eventBus.subscribe(changePageSizeOut, catchChangePageSize)
  }
}
