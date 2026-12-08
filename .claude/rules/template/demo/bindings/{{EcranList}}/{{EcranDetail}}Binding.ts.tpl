// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import { delete{{Entite}}Out, type Delete{{Entite}}EventMessage } from '@{{domaine}}/features/{{EcranDetail}}'
import type { RefreshIn } from '@{{domaine}}/features/{{EcranList}}'

// Binding : une occurrence supprimée depuis sa fiche rend la liste périmée ; elle est
// rechargée (RefreshIn). Invalidation d'une copie.
export class {{EcranDetail}}Binding {
  constructor({{ecranList}}: RefreshIn) {
    function catchDelete{{Entite}}(_message: Delete{{Entite}}EventMessage, chain: EventChain) {
      {{ecranList}}.refresh(chain)
    }

    eventBus.subscribe(delete{{Entite}}Out, catchDelete{{Entite}})
  }
}
