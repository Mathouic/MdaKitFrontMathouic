// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { ObservableReader } from '@platform/core/Observable'
{{#aSearch}}
import type { {{Entite}}Criterion } from './{{Entite}}Criterion'
{{/aSearch}}
import type { {{Entite}}Item } from './{{Entite}}Item'

// Ce que la VUE voit de son modèle : un accesseur par attribut, et l'abonnement
// (ObservableReader). Aucun modificateur : la vue ne peut que lire le modèle.
export interface {{Ecran}}ModelReader extends ObservableReader {
  getItems(): readonly {{Entite}}Item[]
  getSelectedId(): string | null
  getPage(): number
  getPageSize(): number
  getTotalItems(): number
  getTotalPages(): number
{{#aSearch}}
  getCriteria(): readonly {{Entite}}Criterion[]
  getFilterId(): string | null
{{/aSearch}}
  isLoaded(): boolean
  isLoadPending(): boolean
  getLoadError(): string | null
}
