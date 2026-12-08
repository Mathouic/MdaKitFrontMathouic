// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { SetFilterIdIn } from '@{{domaine}}/features/{{EcranSearch}}'
import { show{{Entite}}ListOut, type Show{{Entite}}ListEventMessage } from '../../navigation'

// Binding : l'adresse alimente la recherche : le filtre enregistré qu'elle applique à la
// liste (SetFilterIdIn), dont la recherche montre les critères ; null : aucun (la saisie
// en cours est gardée). La recherche ne sait pas qu'il y a une adresse.
export class NavigationBinding {
  constructor({{ecranSearch}}: SetFilterIdIn) {
    function catchShow{{Entite}}List(message: Show{{Entite}}ListEventMessage, chain: EventChain) {
      {{ecranSearch}}.setFilterId(message.filterId, chain)
    }

    eventBus.subscribe(show{{Entite}}ListOut, catchShow{{Entite}}List)
  }
}
