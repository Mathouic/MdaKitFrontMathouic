// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { RefreshIn } from '@{{domaine}}/features/{{EcranList}}'
import { saveOut, type SaveEventMessage } from '@{{domaine}}/features/{{EcranForm}}'

// Binding : une occurrence enregistrée depuis le formulaire rend la liste périmée ; elle
// est rechargée (RefreshIn). Invalidation d'une copie.
export class {{EcranForm}}Binding {
  constructor({{ecranList}}: RefreshIn) {
    function catchSave(_message: SaveEventMessage, chain: EventChain) {
      {{ecranList}}.refresh(chain)
    }

    eventBus.subscribe(saveOut, catchSave)
  }
}
