// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { ObservableReader } from '@platform/core/Observable'
{{#referencesDistinctes}}
import type { {{Reference}}Option } from './{{Reference}}Option'
{{/referencesDistinctes}}
{{#listesEditables}}
import type { {{Partie}} } from './{{Partie}}'
import type { {{Partie}}Input } from './{{Partie}}Input'
{{/listesEditables}}
{{#cartouches}}
import type { {{Partie}}Input } from './{{Partie}}Input'
{{/cartouches}}

// Ce que la VUE voit de son modèle : un accesseur par attribut, et l'abonnement
// (ObservableReader). Aucun modificateur : la vue ne peut que lire le modèle.
export interface {{Ecran}}ModelReader extends ObservableReader {
  get{{Entite}}Id(): string | null
{{#affiches}}
  {{#booleen}}is{{/booleen}}{{^booleen}}get{{/booleen}}{{Nom}}(): {{typeModele}}
{{#obligatoire}}
{{^booleen}}
  get{{Nom}}Error(): string | null
{{/booleen}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}
  get{{Role}}Id(): string | null
{{#obligatoire}}
  get{{Role}}IdError(): string | null
{{/obligatoire}}
{{/combobox}}
{{#listesEditables}}
  get{{Role}}(): readonly {{Partie}}[]
  get{{Role}}Draft(): {{Partie}}Input | null
{{#obligatoires}}
{{^booleen}}
  get{{Role}}{{Nom}}Error(): string | null
{{/booleen}}
{{/obligatoires}}
{{/listesEditables}}
{{#cartouches}}
  get{{Role}}(): {{Partie}}Input
  is{{Role}}Expanded(): boolean
{{#obligatoires}}
{{^booleen}}
  get{{Role}}{{Nom}}Error(): string | null
{{/booleen}}
{{/obligatoires}}
{{/cartouches}}
{{#referencesDistinctes}}
  get{{Reference}}Options(): readonly {{Reference}}Option[]
  is{{Reference}}OptionsLoaded(): boolean
{{/referencesDistinctes}}
  isLoaded(): boolean
  isLoadPending(): boolean
  getLoadError(): string | null
  isSavePending(): boolean
  getSaveError(): string | null
{{#referencesDistinctes}}
  isLoad{{Reference}}OptionsPending(): boolean
  getLoad{{Reference}}OptionsError(): string | null
{{/referencesDistinctes}}
}
