// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import {
  delete{{Entite}}Out,
{{#aForm}}
  edit{{Entite}}Out,
{{/aForm}}
  type Delete{{Entite}}EventMessage,
{{#aForm}}
  type Edit{{Entite}}EventMessage,
{{/aForm}}
} from '@{{domaine}}/features/{{EcranDetail}}'
import type { Close{{Entite}}In{{#aForm}}, Open{{Entite}}FormIn{{/aForm}} } from '../../navigation'

{{#aForm}}
// Binding : ce qui SORT de la fiche devient une navigation : « Modifier » ouvre le
// formulaire de modification ; une occurrence supprimée ferme sa fiche (la navigation ne
// ferme que la bonne).
{{/aForm}}
{{^aForm}}
// Binding : ce qui SORT de la fiche devient une navigation : une occurrence supprimée
// ferme sa fiche (la navigation ne ferme que la bonne).
{{/aForm}}
export class {{EcranDetail}}Binding {
  constructor(navigation: Close{{Entite}}In{{#aForm}} & Open{{Entite}}FormIn{{/aForm}}) {
{{#aForm}}
    function catchEdit{{Entite}}(message: Edit{{Entite}}EventMessage, chain: EventChain) {
      navigation.open{{Entite}}Form(message.{{entite}}Id, chain)
    }

{{/aForm}}
    function catchDelete{{Entite}}(message: Delete{{Entite}}EventMessage, chain: EventChain) {
      navigation.close{{Entite}}(message.{{entite}}Id, chain)
    }

{{#aForm}}
    eventBus.subscribe(edit{{Entite}}Out, catchEdit{{Entite}})
{{/aForm}}
    eventBus.subscribe(delete{{Entite}}Out, catchDelete{{Entite}})
  }
}
