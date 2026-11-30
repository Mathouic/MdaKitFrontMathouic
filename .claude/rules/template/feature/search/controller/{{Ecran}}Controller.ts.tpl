// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : les corps des opérations et les gardes « déjà chargé » (R4). La construction
// et la validation des critères sont dans le cadre généré ({{Ecran}}BaseController.ts, dont
// cette classe hérite) ; une règle plus fine (bornes, format) se met ici, en redéfinissant
// search ou saveFilter.
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
{{#aOperateurs}}
import type { {{Entite}}Operator } from '../model/{{Entite}}Operator'
{{/aOperateurs}}
import type { {{Entite}}SavedFilter } from '../model/{{Entite}}SavedFilter'
import { {{Ecran}}BaseController } from './{{Ecran}}BaseController'

// Contrôleur de la recherche {{Ecran}} : les corps des opérations, et les gardes que le
// cadre ne porte pas (R4).
export class {{Ecran}}Controller extends {{Ecran}}BaseController {
  // R4 : rien à charger pour un filtre déjà chargé, ni après un échec (c'est setFilterId
  // qui efface l'échec). L'absence de filtre est écartée par le cadre (R2).
  override async load(): Promise<void> {
    if (this.model.isLoaded() || this.model.getLoadError() !== null) {
      return
    }
    await super.load()
  }
{{#referencesDistinctes}}

  // R4 : les options ne sont lues qu'une fois, et pas de nouveau après un échec.
  override async load{{Reference}}Options(): Promise<void> {
    if (
      this.model.is{{Reference}}OptionsLoaded() ||
      this.model.getLoad{{Reference}}OptionsError() !== null
    ) {
      return
    }
    await super.load{{Reference}}Options()
  }
{{/referencesDistinctes}}

  // Le filtre enregistré de l'adresse. null : plus de filtre enregistré, la saisie en
  // cours est gardée (une recherche vient d'être faite). Même filtre, déjà chargé : rien
  // (StrictMode fait arriver chaque demande deux fois). Sinon : chargement « pas
  // commencé », la vue le demande.
  protected setFilterIdBody(filterId: string | null): void {
    if (filterId === null) {
      this.model.setFilterId(null)
      this.markLoadNotStarted()
      this.model.setLoaded(true)
      return
    }
    if (filterId === this.model.getFilterId() && this.model.isLoaded()) {
      return
    }
    this.model.setFilterId(filterId)
    this.markLoadNotStarted()
  }

  // Le filtre enregistré est arrivé (une réponse périmée a déjà été écartée) : la saisie
  // montre ses critères, et son nom.
  protected loadBody(result: {{Entite}}SavedFilter): void {
    this.clearCriteria()
    for (const criterion of result.criteria) {
      this.showCriterion(criterion)
    }
    this.model.setFilterName(result.name)
    this.model.setLoaded(true)
  }
{{#affiches}}
{{#texte}}

  // Un choix d'opérateur : il est rangé.
  protected change{{Nom}}OperatorBody(operator: {{Entite}}Operator): void {
    this.model.set{{Nom}}Operator(operator)
  }

  // Une frappe : la valeur est rangée.
  protected change{{Nom}}ValueBody(value: string): void {
    this.model.set{{Nom}}Value(value)
  }
{{/texte}}
{{#intervalle}}

  // Un choix d'opérateur : il est rangé (le cadre a effacé l'erreur du critère).
  protected change{{Nom}}OperatorBody(operator: {{Entite}}Operator): void {
    this.model.set{{Nom}}Operator(operator)
  }

  // Une frappe : la valeur est rangée (le cadre a effacé l'erreur du critère).
  protected change{{Nom}}ValueBody(value: string): void {
    this.model.set{{Nom}}Value(value)
  }

  // Une frappe dans la borne haute : la valeur est rangée.
  protected change{{Nom}}Value2Body(value: string): void {
    this.model.set{{Nom}}Value2(value)
  }
{{/intervalle}}
{{#booleen}}

  // Un choix (null : indifférent) : il est rangé.
  protected change{{Nom}}ValueBody(value: boolean | null): void {
    this.model.set{{Nom}}Value(value)
  }
{{/booleen}}
{{/affiches}}
{{#combobox}}

  // Un choix dans la combobox (null : indifférent) : il est rangé.
  protected change{{Role}}IdBody({{role}}Id: string | null): void {
    this.model.set{{Role}}Id({{role}}Id)
  }
{{/combobox}}

  // Une frappe dans le nom du filtre : il est rangé (le cadre a effacé son erreur).
  protected changeFilterNameBody(filterName: string): void {
    this.model.setFilterName(filterName)
  }

  // Une recherche est publiée : la saisie reste affichée telle quelle.
  protected searchBody(_criteria: readonly {{Entite}}Criterion[]): void {}

  // Le filtre est enregistré : le nom est vidé (un second clic ne crée pas un doublon par
  // mégarde) ; la saisie des critères est gardée.
  protected saveFilterBody(_result: {{Entite}}SavedFilter): void {
    this.model.setFilterName('')
  }
{{#referencesDistinctes}}

  // Les options des combobox de recherche {{Reference}} sont arrivées.
  protected load{{Reference}}OptionsBody(result: readonly {{Reference}}Option[]): void {
    this.model.set{{Reference}}Options(result)
    this.model.set{{Reference}}OptionsLoaded(true)
  }
{{/referencesDistinctes}}

  // Remet chaque critère à vide, avec son opérateur par défaut.
  private clearCriteria(): void {
{{#affiches}}
{{#texte}}
    this.model.set{{Nom}}Operator({{operateurDefaut}})
    this.model.set{{Nom}}Value('')
{{/texte}}
{{#intervalle}}
    this.model.set{{Nom}}Operator({{operateurDefaut}})
    this.model.set{{Nom}}Value('')
    this.model.set{{Nom}}Value2('')
    this.model.set{{Nom}}Error(null)
{{/intervalle}}
{{#booleen}}
    this.model.set{{Nom}}Value(null)
{{/booleen}}
{{/affiches}}
{{#combobox}}
    this.model.set{{Role}}Id(null)
{{/combobox}}
    this.model.setFilterNameError(null)
  }

  // Montre un critère d'un filtre enregistré dans la saisie. Un attribut inconnu (le PIM a
  // changé depuis l'enregistrement) est ignoré.
  private showCriterion(criterion: {{Entite}}Criterion): void {
    switch (criterion.attribute) {
{{#affiches}}
      case '{{nom}}': {
{{^booleen}}
        this.model.set{{Nom}}Operator(criterion.operator)
        this.model.set{{Nom}}Value(String(criterion.values[0] ?? ''))
{{/booleen}}
{{#intervalle}}
        this.model.set{{Nom}}Value2(String(criterion.values[1] ?? ''))
{{/intervalle}}
{{#booleen}}
        const value = criterion.values[0]
        if (typeof value === 'boolean') {
          this.model.set{{Nom}}Value(value)
        }
{{/booleen}}
        break
      }
{{/affiches}}
{{#combobox}}
      case '{{role}}Id': {
        const value = criterion.values[0]
        if (value !== undefined) {
          this.model.set{{Role}}Id(String(value))
        }
        break
      }
{{/combobox}}
      default:
        console.log(`[controller] loadBody : critère ignoré (${criterion.attribute})`)
    }
  }
}
