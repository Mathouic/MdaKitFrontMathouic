// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { ObservableReader } from '@platform/core/Observable'
{{#entitesDuDomaine}}
import type { {{Entite}}NavigationRequest } from './{{Entite}}NavigationRequest'
import type { {{Entite}}Route } from './{{Entite}}Route'
{{#aSearch}}
import type { {{Entite}}SavedFilterEntry } from './{{Entite}}SavedFilterEntry'
{{/aSearch}}
{{/entitesDuDomaine}}

// Ce que les vues de la navigation voient de son modèle : les accesseurs, aucun
{{^entitesDuDomaine}}
// modificateur. Le domaine n'a encore aucune entité.
export interface NavigationModelReader extends ObservableReader {}
{{/entitesDuDomaine}}
{{#aEntites}}
// modificateur.
export interface NavigationModelReader extends ObservableReader {
{{#entitesDuDomaine}}
  get{{Entite}}Route(): {{Entite}}Route | null
  get{{Entite}}Request(): {{Entite}}NavigationRequest | null
{{#aSearch}}
  get{{Entite}}SavedFilters(): readonly {{Entite}}SavedFilterEntry[]
  is{{Entite}}SavedFiltersLoaded(): boolean
  isLoad{{Entite}}SavedFiltersPending(): boolean
  getLoad{{Entite}}SavedFiltersError(): string | null
{{/aSearch}}
{{/entitesDuDomaine}}
}
{{/aEntites}}
