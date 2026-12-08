// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import {
  saveFilterOut,
  searchOut,
  type SaveFilterEventMessage,
  type SearchEventMessage,
} from '@{{domaine}}/features/{{EcranSearch}}'
import type {
  Add{{Entite}}SavedFilterIn,
  Open{{Entite}}ListFilterIn,
  {{Entite}}SavedFilterEntry,
} from '../../navigation'

// Binding : ce qui SORT de la recherche devient une navigation. Une recherche quitte le
// filtre enregistré de l'adresse et revient à la première page (les critères vont à la
// liste par un autre binding) ; un filtre enregistré entre au menu (traduit : son identité
// et son nom seulement).
export class {{EcranSearch}}Binding {
  constructor(navigation: Open{{Entite}}ListFilterIn & Add{{Entite}}SavedFilterIn) {
    function catchSearch(_message: SearchEventMessage, chain: EventChain) {
      navigation.open{{Entite}}ListFilter(null, chain)
    }

    function catchSaveFilter(message: SaveFilterEventMessage, chain: EventChain) {
      const savedFilter = message.{{entite}}SavedFilter
      const entry: {{Entite}}SavedFilterEntry = {
        id: savedFilter.id,
        name: savedFilter.name,
      }
      navigation.add{{Entite}}SavedFilter(entry, chain)
    }

    eventBus.subscribe(searchOut, catchSearch)
    eventBus.subscribe(saveFilterOut, catchSaveFilter)
  }
}
