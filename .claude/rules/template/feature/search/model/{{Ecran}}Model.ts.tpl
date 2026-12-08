// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Observable } from '@platform/core/Observable'
{{#aOperateurs}}
import type { {{Entite}}Operator } from './{{Entite}}Operator'
{{/aOperateurs}}
{{#referencesDistinctes}}
import type { {{Reference}}Option } from './{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Ecran}}ModelReader } from './{{Ecran}}ModelReader'

// Modèle de la recherche {{Ecran}} (convention <<Search>>, 08-vue-search) : il PORTE la
// saisie des critères (chaînes brutes, comme les champs), les options des combobox, le
// filtre enregistré montré, le nom sous lequel enregistrer, et les états d'attente et
// d'échec ; rien d'autre. Les critères construits ne sont pas gardés : le contrôleur
// (controller/{{Ecran}}Controller) les construit au moment de rechercher ou d'enregistrer.
// Il hérite d'Observable (core) : la vue s'y abonne (useObservable).
// Les attributs « déduits » viennent des opérations asynchrones (attente et échec, R1).
export class {{Ecran}}Model extends Observable implements {{Ecran}}ModelReader {
{{#affiches}}
{{#texte}}
  // Critère « {{libelle}} » (attribut UML `{{nom}} : {{typeUml}}`) : l'opérateur choisi, et la
  // valeur saisie ('' : critère non appliqué).
  private {{nom}}Operator: {{Entite}}Operator = {{operateurDefaut}}
  private {{nom}}Value: string = ''
{{/texte}}
{{#intervalle}}
  // Critère « {{libelle}} » (attribut UML `{{nom}} : {{typeUml}}`) : l'opérateur choisi, la
  // valeur saisie ('' : critère non appliqué) et la borne haute de « entre ».
  private {{nom}}Operator: {{Entite}}Operator = {{operateurDefaut}}
  private {{nom}}Value: string = ''
  private {{nom}}Value2: string = ''
  // Erreur de validation du critère (nombre illisible, borne manquante), ou null.
  private {{nom}}Error: string | null = null
{{/intervalle}}
{{#booleen}}
  // Critère « {{libelle}} » (attribut UML `{{nom}} : {{typeUml}}`) : oui, non, ou null
  // (indifférent : critère non appliqué).
  private {{nom}}Value: boolean | null = null
{{/booleen}}
{{/affiches}}
{{#combobox}}
  // Critère « {{libelle}} » (agrégation UML `{{role}} : {{Reference}}`) : l'identité de
  // l'occurrence choisie, ou null (indifférent : critère non appliqué).
  private {{role}}Id: string | null = null
{{/combobox}}
{{#referencesDistinctes}}
  // Les options des combobox de recherche {{Reference}}.
  private {{reference}}Options: readonly {{Reference}}Option[] = []
  // Vrai quand les options sont arrivées du serveur.
  private {{reference}}OptionsLoaded: boolean = false
{{/referencesDistinctes}}
  // Le filtre enregistré montré (venu de l'adresse), ou null. Lu par load (R2).
  private filterId: string | null = null
  // Le nom sous lequel enregistrer le filtre (obligatoire pour saveFilter). Lu par
  // saveFilter (R2).
  private filterName: string = ''
  // Erreur de validation du nom (vide), ou null.
  private filterNameError: string | null = null
  // Vrai quand le filtre enregistré est chargé, ou quand il n'y en a pas (rien à charger).
  private loaded: boolean = true
  // Attribut déduit `loadPending : Boolean`.
  // Attente de load (déduite : load dépend de {{entite}}Api.get{{Entite}}Filter, R1).
  private loadPending: boolean = false
  // Attribut déduit `loadError : String [0..1]`.
  // Raison du dernier échec de load, ou null (déduite, R1).
  private loadError: string | null = null
  // Attribut déduit `saveFilterPending : Boolean`.
  // Attente de saveFilter (déduite : saveFilter dépend de {{entite}}Api.save{{Entite}}Filter, R1).
  private saveFilterPending: boolean = false
  // Attribut déduit `saveFilterError : String [0..1]`.
  // Raison du dernier échec de saveFilter, ou null (déduite, R1).
  private saveFilterError: string | null = null
{{#referencesDistinctes}}
  // Attribut déduit `load{{Reference}}OptionsPending : Boolean`.
  // Attente de load{{Reference}}Options (déduite : dépend de {{entite}}Api.get{{Reference}}Options, R1).
  private load{{Reference}}OptionsPending: boolean = false
  // Attribut déduit `load{{Reference}}OptionsError : String [0..1]`.
  // Raison du dernier échec de load{{Reference}}Options, ou null (déduite, R1).
  private load{{Reference}}OptionsError: string | null = null
{{/referencesDistinctes}}
{{#affiches}}
{{^booleen}}

  get{{Nom}}Operator(): {{Entite}}Operator {
    return this.{{nom}}Operator
  }

  set{{Nom}}Operator({{nom}}Operator: {{Entite}}Operator): void {
    this.{{nom}}Operator = {{nom}}Operator
    this.notify()
  }

  get{{Nom}}Value(): string {
    return this.{{nom}}Value
  }

  set{{Nom}}Value({{nom}}Value: string): void {
    this.{{nom}}Value = {{nom}}Value
    this.notify()
  }
{{/booleen}}
{{#intervalle}}

  get{{Nom}}Value2(): string {
    return this.{{nom}}Value2
  }

  set{{Nom}}Value2({{nom}}Value2: string): void {
    this.{{nom}}Value2 = {{nom}}Value2
    this.notify()
  }

  get{{Nom}}Error(): string | null {
    return this.{{nom}}Error
  }

  set{{Nom}}Error({{nom}}Error: string | null): void {
    this.{{nom}}Error = {{nom}}Error
    this.notify()
  }
{{/intervalle}}
{{#booleen}}

  get{{Nom}}Value(): boolean | null {
    return this.{{nom}}Value
  }

  set{{Nom}}Value({{nom}}Value: boolean | null): void {
    this.{{nom}}Value = {{nom}}Value
    this.notify()
  }
{{/booleen}}
{{/affiches}}
{{#combobox}}

  get{{Role}}Id(): string | null {
    return this.{{role}}Id
  }

  set{{Role}}Id({{role}}Id: string | null): void {
    this.{{role}}Id = {{role}}Id
    this.notify()
  }
{{/combobox}}
{{#referencesDistinctes}}

  get{{Reference}}Options(): readonly {{Reference}}Option[] {
    return this.{{reference}}Options
  }

  set{{Reference}}Options({{reference}}Options: readonly {{Reference}}Option[]): void {
    this.{{reference}}Options = {{reference}}Options
    this.notify()
  }

  is{{Reference}}OptionsLoaded(): boolean {
    return this.{{reference}}OptionsLoaded
  }

  set{{Reference}}OptionsLoaded({{reference}}OptionsLoaded: boolean): void {
    this.{{reference}}OptionsLoaded = {{reference}}OptionsLoaded
    this.notify()
  }

  isLoad{{Reference}}OptionsPending(): boolean {
    return this.load{{Reference}}OptionsPending
  }

  setLoad{{Reference}}OptionsPending(load{{Reference}}OptionsPending: boolean): void {
    this.load{{Reference}}OptionsPending = load{{Reference}}OptionsPending
    this.notify()
  }

  getLoad{{Reference}}OptionsError(): string | null {
    return this.load{{Reference}}OptionsError
  }

  setLoad{{Reference}}OptionsError(load{{Reference}}OptionsError: string | null): void {
    this.load{{Reference}}OptionsError = load{{Reference}}OptionsError
    this.notify()
  }
{{/referencesDistinctes}}

  getFilterId(): string | null {
    return this.filterId
  }

  setFilterId(filterId: string | null): void {
    this.filterId = filterId
    this.notify()
  }

  getFilterName(): string {
    return this.filterName
  }

  setFilterName(filterName: string): void {
    this.filterName = filterName
    this.notify()
  }

  getFilterNameError(): string | null {
    return this.filterNameError
  }

  setFilterNameError(filterNameError: string | null): void {
    this.filterNameError = filterNameError
    this.notify()
  }

  isLoaded(): boolean {
    return this.loaded
  }

  setLoaded(loaded: boolean): void {
    this.loaded = loaded
    this.notify()
  }

  isLoadPending(): boolean {
    return this.loadPending
  }

  setLoadPending(loadPending: boolean): void {
    this.loadPending = loadPending
    this.notify()
  }

  getLoadError(): string | null {
    return this.loadError
  }

  setLoadError(loadError: string | null): void {
    this.loadError = loadError
    this.notify()
  }

  isSaveFilterPending(): boolean {
    return this.saveFilterPending
  }

  setSaveFilterPending(saveFilterPending: boolean): void {
    this.saveFilterPending = saveFilterPending
    this.notify()
  }

  getSaveFilterError(): string | null {
    return this.saveFilterError
  }

  setSaveFilterError(saveFilterError: string | null): void {
    this.saveFilterError = saveFilterError
    this.notify()
  }
}
