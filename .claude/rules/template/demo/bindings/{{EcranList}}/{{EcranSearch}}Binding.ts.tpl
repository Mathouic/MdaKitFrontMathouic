// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { SetCriteriaIn } from '@{{domaine}}/features/{{EcranList}}'
import { searchOut, type SearchEventMessage } from '@{{domaine}}/features/{{EcranSearch}}'

// Binding : une recherche filtre la liste. Les critères publiés par la recherche sont
// donnés à la liste (SetCriteriaIn), qui revient à la première page et recharge. Les deux
// fonctionnalités ont chacune leur copie du type des critères : ils passent tels quels
// (même forme).
export class {{EcranSearch}}Binding {
  constructor({{ecranList}}: SetCriteriaIn) {
    function catchSearch(message: SearchEventMessage, chain: EventChain) {
      {{ecranList}}.setCriteria(message.criteria, chain)
    }

    eventBus.subscribe(searchOut, catchSearch)
  }
}
