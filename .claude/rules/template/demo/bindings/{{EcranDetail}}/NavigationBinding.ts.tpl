// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { Set{{Entite}}IdIn } from '@{{domaine}}/features/{{EcranDetail}}'
import { show{{Entite}}Out, type Show{{Entite}}EventMessage } from '../../navigation'

// Binding : la fiche demandée par l'adresse est donnée à {{EcranDetail}} (Set{{Entite}}IdIn ;
// null : aucune). Elle est relue à chaque demande, même pour la même occurrence.
export class NavigationBinding {
  constructor({{ecranDetail}}: Set{{Entite}}IdIn) {
    function catchShow{{Entite}}(message: Show{{Entite}}EventMessage, chain: EventChain) {
      {{ecranDetail}}.set{{Entite}}Id(message.{{entite}}Id, chain)
    }

    eventBus.subscribe(show{{Entite}}Out, catchShow{{Entite}})
  }
}
