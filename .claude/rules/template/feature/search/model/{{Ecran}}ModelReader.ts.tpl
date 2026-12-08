// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { ObservableReader } from '@platform/core/Observable'
{{#aOperateurs}}
import type { {{Entite}}Operator } from './{{Entite}}Operator'
{{/aOperateurs}}
{{#referencesDistinctes}}
import type { {{Reference}}Option } from './{{Reference}}Option'
{{/referencesDistinctes}}

// Ce que la VUE voit de son modèle : un accesseur par attribut, et l'abonnement
// (ObservableReader). Aucun modificateur : la vue ne peut que lire le modèle.
export interface {{Ecran}}ModelReader extends ObservableReader {
{{#affiches}}
{{#texte}}
  get{{Nom}}Operator(): {{Entite}}Operator
  get{{Nom}}Value(): string
{{/texte}}
{{#intervalle}}
  get{{Nom}}Operator(): {{Entite}}Operator
  get{{Nom}}Value(): string
  get{{Nom}}Value2(): string
  get{{Nom}}Error(): string | null
{{/intervalle}}
{{#booleen}}
  get{{Nom}}Value(): boolean | null
{{/booleen}}
{{/affiches}}
{{#combobox}}
  get{{Role}}Id(): string | null
{{/combobox}}
{{#referencesDistinctes}}
  get{{Reference}}Options(): readonly {{Reference}}Option[]
  is{{Reference}}OptionsLoaded(): boolean
{{/referencesDistinctes}}
  getFilterId(): string | null
  getFilterName(): string
  getFilterNameError(): string | null
  isLoaded(): boolean
  isLoadPending(): boolean
  getLoadError(): string | null
  isSaveFilterPending(): boolean
  getSaveFilterError(): string | null
{{#referencesDistinctes}}
  isLoad{{Reference}}OptionsPending(): boolean
  getLoad{{Reference}}OptionsError(): string | null
{{/referencesDistinctes}}
}
