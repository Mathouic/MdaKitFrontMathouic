// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { Set{{Entite}}IdIn } from '@{{domaine}}/features/{{EcranForm}}'
import { show{{Entite}}FormOut, type Show{{Entite}}FormEventMessage } from '../../navigation'

// Binding : le formulaire demandé par l'adresse est donné à {{EcranForm}} (Set{{Entite}}IdIn ;
// null : une création). Quand le formulaire se ferme, rien ne lui est demandé : sa
// saisie reste dans son modèle.
export class NavigationBinding {
  constructor({{ecranForm}}: Set{{Entite}}IdIn) {
    function catchShow{{Entite}}Form(message: Show{{Entite}}FormEventMessage, chain: EventChain) {
      if (message.{{entite}}Form === null) {
        return
      }
      {{ecranForm}}.set{{Entite}}Id(message.{{entite}}Form.{{entite}}Id, chain)
    }

    eventBus.subscribe(show{{Entite}}FormOut, catchShow{{Entite}}Form)
  }
}
