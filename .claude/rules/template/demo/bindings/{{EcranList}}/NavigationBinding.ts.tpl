// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { {{#aDetailOuForm}}Select{{Entite}}In, {{/aDetailOuForm}}{{#aSearch}}SetFilterIdIn, {{/aSearch}}SetPageIn } from '@{{domaine}}/features/{{EcranList}}'
import {
{{#aForm}}
  show{{Entite}}FormOut,
{{/aForm}}
  show{{Entite}}ListOut,
{{#aDetail}}
  show{{Entite}}Out,
  type Show{{Entite}}EventMessage,
{{/aDetail}}
{{#aForm}}
  type Show{{Entite}}FormEventMessage,
{{/aForm}}
  type Show{{Entite}}ListEventMessage,
} from '../../navigation'

{{#aDetail}}
{{#aForm}}
// Binding : l'adresse alimente la liste : la page qu'elle montre (SetPageIn), et
// l'occurrence ouverte à côté (fiche ou formulaire de modification), mise en évidence
// (Select{{Entite}}In). La liste ne sait pas qu'il y a une adresse.
{{/aForm}}
{{^aForm}}
// Binding : l'adresse alimente la liste : la page qu'elle montre (SetPageIn), et
// l'occurrence dont la fiche est ouverte à côté, mise en évidence (Select{{Entite}}In). La
// liste ne sait pas qu'il y a une adresse.
{{/aForm}}
{{/aDetail}}
{{^aDetail}}
{{#aForm}}
// Binding : l'adresse alimente la liste : la page qu'elle montre (SetPageIn), et
// l'occurrence dont le formulaire de modification est ouvert à côté, mise en évidence
// (Select{{Entite}}In). La liste ne sait pas qu'il y a une adresse.
{{/aForm}}
{{/aDetail}}
{{^aDetailOuForm}}
// Binding : l'adresse alimente la liste : la page qu'elle montre (SetPageIn). La liste ne
// sait pas qu'il y a une adresse.
{{/aDetailOuForm}}
{{#aSearch}}
// Avec la recherche : l'adresse donne aussi le filtre enregistré appliqué (SetFilterIdIn).
{{/aSearch}}
export class NavigationBinding {
  constructor({{ecranList}}: SetPageIn{{#aDetailOuForm}} & Select{{Entite}}In{{/aDetailOuForm}}{{#aSearch}} & SetFilterIdIn{{/aSearch}}) {
    function catchShow{{Entite}}List(message: Show{{Entite}}ListEventMessage, chain: EventChain) {
      {{ecranList}}.setPage(message.page, chain)
{{#aSearch}}
      {{ecranList}}.setFilterId(message.filterId, chain)
{{/aSearch}}
    }
{{#aDetail}}

    function catchShow{{Entite}}(message: Show{{Entite}}EventMessage, chain: EventChain) {
      {{ecranList}}.select{{Entite}}(message.{{entite}}Id, chain)
    }
{{/aDetail}}
{{#aForm}}

    // Un formulaire de modification ouvert : son occurrence est mise en évidence. Un
    // formulaire de création, ou plus de formulaire : rien (la fiche le dit).
    function catchShow{{Entite}}Form(message: Show{{Entite}}FormEventMessage, chain: EventChain) {
      if (message.{{entite}}Form !== null && message.{{entite}}Form.{{entite}}Id !== null) {
        {{ecranList}}.select{{Entite}}(message.{{entite}}Form.{{entite}}Id, chain)
      }
    }
{{/aForm}}

    eventBus.subscribe(show{{Entite}}ListOut, catchShow{{Entite}}List)
{{#aDetail}}
    eventBus.subscribe(show{{Entite}}Out, catchShow{{Entite}})
{{/aDetail}}
{{#aForm}}
    eventBus.subscribe(show{{Entite}}FormOut, catchShow{{Entite}}Form)
{{/aForm}}
  }
}
