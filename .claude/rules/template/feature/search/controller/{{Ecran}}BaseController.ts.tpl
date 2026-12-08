// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération ; le code écrit à la main
// va dans {{Ecran}}Controller.ts, qui en hérite (Generation Gap, skill refresh-front).
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
{{! Les messages de validation sont écrits en place (pas de constante de module) : une constante inutilisée, faute de critère nombre ou date, serait refusée par noUnusedLocals. }}
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import { failureOf, type ApiError } from '../api/ApiError'
import * as {{entite}}Api from '../api/{{entite}}Api'
import type { SetFilterIdIn } from '../contracts/in/SetFilterIdIn'
{{#referencesDistinctes}}
import {
  load{{Reference}}OptionsFailedOut,
  type Load{{Reference}}OptionsFailedEventMessage,
} from '../contracts/out/load{{Reference}}OptionsFailedOut'
{{/referencesDistinctes}}
import { loadFailedOut, type LoadFailedEventMessage } from '../contracts/out/loadFailedOut'
import {
  saveFilterFailedOut,
  type SaveFilterFailedEventMessage,
} from '../contracts/out/saveFilterFailedOut'
import { saveFilterOut, type SaveFilterEventMessage } from '../contracts/out/saveFilterOut'
import { searchOut, type SearchEventMessage } from '../contracts/out/searchOut'
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
{{#aOperateurs}}
import type { {{Entite}}Operator } from '../model/{{Entite}}Operator'
{{/aOperateurs}}
import type { {{Entite}}SavedFilter } from '../model/{{Entite}}SavedFilter'
import type { {{Ecran}}Model } from '../model/{{Ecran}}Model'

// Partie générée du contrôleur de la recherche {{Ecran}} (convention <<Search>>,
// 08-vue-search, section 4) : le modèle contrôlé, reçu à la création (injecté par
// composition.tsx), et le CADRE de chaque opération, toujours le même selon son
// stéréotype et selon qu'elle appelle le serveur (opération asynchrone, R1 à R4). Le
// cadre porte aussi ce que la convention fixe : la construction et la validation des
// critères (readCriteria), la validation du nom du filtre, l'effacement d'une erreur à la
// frappe, la remise à « pas commencé » (markLoadNotStarted) et l'abandon d'une réponse
// périmée. Le CORPS de chaque opération est une méthode abstraite, `<opération>Body`,
// écrite dans {{Ecran}}Controller.ts.
export abstract class {{Ecran}}BaseController implements SetFilterIdIn {
  // Le modèle contrôlé. `protected` : la classe écrite à la main le modifie dans ses
  // corps ; `readonly` : le contrôleur ne change jamais de modèle.
  protected readonly model: {{Ecran}}Model

  // Compteur des demandes de chargement (non dessiné) : markLoadNotStarted l'incrémente,
  // le cadre de load ignore une réponse arrivée après une nouvelle demande.
  private loadRequest: number = 0

  constructor(model: {{Ecran}}Model) {
    this.model = model
  }

  // setFilterId (<<In>>) : un binding donne le filtre enregistré de l'adresse (null :
  // aucun ; la saisie en cours est gardée). Ne publie pas.
  /**@stereotype In */
  setFilterId(filterId: string | null, _chain: EventChain): void {
    console.log(`[controller] setFilterId : ${filterId}`)
    this.setFilterIdBody(filterId)
  }

  // Corps de setFilterId : modifier le modèle d'après les paramètres.
  protected abstract setFilterIdBody(filterId: string | null): void

  // load (sans stéréotype) : chargement du filtre enregistré montré, appelé par la vue.
  // Asynchrone : dépend de {{entite}}Api.get{{Entite}}Filter(filterId), filterId étant lu dans le
  // modèle (R2) ; sans effet sans filtre. Échec publié sur loadFailedOut { reason, kind }.
  // Réponse périmée (filtre ou demande changés pendant l'attente) : ignorée. La garde
  // « déjà chargé » est écrite à la main.
  async load(): Promise<void> {
    if (this.model.isLoadPending()) {
      return
    }
    // R2 : `filterId` du proxy est lu dans l'attribut de même nom du modèle.
    const filterId = this.model.getFilterId()
    if (filterId === null) {
      return
    }
    const loadRequest = this.loadRequest
    const chain = eventBus.beginEventChain()
    console.log('[controller] load')
    this.model.setLoadPending(true)
    this.model.setLoadError(null)
    let result: {{Entite}}SavedFilter | null = null
    let failure: ApiError | null = null
    try {
      result = await {{entite}}Api.get{{Entite}}Filter(filterId)
    } catch (caught) {
      failure = failureOf(caught)
    } finally {
      this.model.setLoadPending(false)
    }

    // Réponse périmée : l'attribut lu par R2, ou la demande, a changé pendant l'attente.
    if (filterId !== this.model.getFilterId() || loadRequest !== this.loadRequest) {
      console.log(`[controller] load : réponse ignorée (filtre ${filterId} périmé)`)
      return
    }

    if (failure !== null) {
      this.model.setLoadError(failure.message)
      const failedMessage: LoadFailedEventMessage = {
        reason: failure.message,
        kind: failure.kind,
      }
      eventBus.publish(loadFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.loadBody(result)
  }

  // Corps de load : modifier le modèle après le succès (result : le filtre enregistré).
  protected abstract loadBody(result: {{Entite}}SavedFilter): void
{{#affiches}}
{{#texte}}

  // change{{Nom}}Operator (sans stéréotype) : un choix d'opérateur pour le critère
  // « {{libelle}} ». Le corps range la valeur.
  change{{Nom}}Operator(operator: {{Entite}}Operator): void {
    console.log(`[controller] change{{Nom}}Operator : ${operator}`)
    this.change{{Nom}}OperatorBody(operator)
  }

  // Corps de change{{Nom}}Operator : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}OperatorBody(operator: {{Entite}}Operator): void

  // change{{Nom}}Value (sans stéréotype) : une frappe dans le critère « {{libelle}} ». Le
  // corps range la valeur.
  change{{Nom}}Value(value: string): void {
    console.log(`[controller] change{{Nom}}Value : ${value}`)
    this.change{{Nom}}ValueBody(value)
  }

  // Corps de change{{Nom}}Value : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}ValueBody(value: string): void
{{/texte}}
{{#intervalle}}

  // change{{Nom}}Operator (sans stéréotype) : un choix d'opérateur pour le critère
  // « {{libelle}} ». Le cadre efface l'erreur du critère, puis le corps range la valeur.
  change{{Nom}}Operator(operator: {{Entite}}Operator): void {
    console.log(`[controller] change{{Nom}}Operator : ${operator}`)
    this.model.set{{Nom}}Error(null)
    this.change{{Nom}}OperatorBody(operator)
  }

  // Corps de change{{Nom}}Operator : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}OperatorBody(operator: {{Entite}}Operator): void

  // change{{Nom}}Value (sans stéréotype) : une frappe dans le critère « {{libelle}} ». Le
  // cadre efface l'erreur du critère, puis le corps range la valeur.
  change{{Nom}}Value(value: string): void {
    console.log(`[controller] change{{Nom}}Value : ${value}`)
    this.model.set{{Nom}}Error(null)
    this.change{{Nom}}ValueBody(value)
  }

  // Corps de change{{Nom}}Value : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}ValueBody(value: string): void

  // change{{Nom}}Value2 (sans stéréotype) : une frappe dans la borne haute du critère
  // « {{libelle}} » (opérateur « entre »). Le cadre efface l'erreur du critère, puis le
  // corps range la valeur.
  change{{Nom}}Value2(value: string): void {
    console.log(`[controller] change{{Nom}}Value2 : ${value}`)
    this.model.set{{Nom}}Error(null)
    this.change{{Nom}}Value2Body(value)
  }

  // Corps de change{{Nom}}Value2 : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}Value2Body(value: string): void
{{/intervalle}}
{{#booleen}}

  // change{{Nom}}Value (sans stéréotype) : un choix pour le critère « {{libelle}} » (null :
  // indifférent). Le corps range la valeur.
  change{{Nom}}Value(value: boolean | null): void {
    console.log(`[controller] change{{Nom}}Value : ${value}`)
    this.change{{Nom}}ValueBody(value)
  }

  // Corps de change{{Nom}}Value : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}ValueBody(value: boolean | null): void
{{/booleen}}
{{/affiches}}
{{#combobox}}

  // change{{Role}}Id (sans stéréotype) : un choix dans la combobox « {{libelle}} » (null :
  // indifférent). Le corps range la valeur.
  change{{Role}}Id({{role}}Id: string | null): void {
    console.log(`[controller] change{{Role}}Id : ${ {{role}}Id }`)
    this.change{{Role}}IdBody({{role}}Id)
  }

  // Corps de change{{Role}}Id : modifier le modèle d'après les paramètres.
  protected abstract change{{Role}}IdBody({{role}}Id: string | null): void
{{/combobox}}

  // changeFilterName (sans stéréotype) : une frappe dans le nom du filtre. Le cadre efface
  // l'erreur du nom, puis le corps range la valeur.
  changeFilterName(filterName: string): void {
    console.log(`[controller] changeFilterName : ${filterName}`)
    this.model.setFilterNameError(null)
    this.changeFilterNameBody(filterName)
  }

  // Corps de changeFilterName : modifier le modèle d'après les paramètres.
  protected abstract changeFilterNameBody(filterName: string): void

  // search (<<Out>>) : bouton « Rechercher ». Construction et validation générées des
  // critères d'abord : un critère en erreur reçoit son message, et search s'arrête sans
  // publication. Synchrone : aucun appel au serveur. Publie searchOut { criteria }.
  /**@stereotype Out */
  search(): void {
    const criteria = this.readCriteria()
    if (criteria === null) {
      console.log('[controller] search : critère en erreur, refusé')
      return
    }
    const chain = eventBus.beginEventChain()
    console.log('[controller] search', criteria)
    this.searchBody(criteria)

    const message: SearchEventMessage = {
      criteria: criteria,
    }
    eventBus.publish(searchOut, message, chain)
  }

  // Corps de search : modifier le modèle d'après les critères publiés.
  protected abstract searchBody(criteria: readonly {{Entite}}Criterion[]): void

  // saveFilter (<<Out>>) : bouton « Enregistrer ». Validation générée d'abord : le nom est
  // obligatoire, les critères sont construits et validés ; une erreur arrête saveFilter
  // sans appel ni publication. Asynchrone : dépend de
  // {{entite}}Api.save{{Entite}}Filter(filterName, criteria), le nom étant lu dans le modèle (R2).
  // Succès : saveFilterOut { {{entite}}SavedFilter } (R3) ; échec : saveFilterFailedOut
  // { reason, kind }. Une écriture : sa réponse n'est jamais ignorée.
  /**@stereotype Out */
  async saveFilter(): Promise<void> {
    if (this.model.isSaveFilterPending()) {
      return
    }
    // Validation générée : le nom, puis les critères.
    let valid = true
    if (this.model.getFilterName().trim() === '') {
      this.model.setFilterNameError('Ce champ est obligatoire.')
      valid = false
    }
    const criteria = this.readCriteria()
    if (!valid || criteria === null) {
      console.log('[controller] saveFilter : nom vide ou critère en erreur, refusé')
      return
    }
    // R2 : `filterName` du proxy est lu dans l'attribut de même nom du modèle.
    const filterName = this.model.getFilterName().trim()
    const chain = eventBus.beginEventChain()
    console.log(`[controller] saveFilter : ${filterName}`)
    this.model.setSaveFilterPending(true)
    this.model.setSaveFilterError(null)
    let result: {{Entite}}SavedFilter | null = null
    let failure: ApiError | null = null
    try {
      result = await {{entite}}Api.save{{Entite}}Filter(filterName, criteria)
    } catch (caught) {
      failure = failureOf(caught)
    } finally {
      this.model.setSaveFilterPending(false)
    }

    if (failure !== null) {
      // Demande refusée par le serveur (400, 13-exceptions section 5.3) : l'erreur du nom
      // (clé `name`) est rangée sous le champ « Nom du filtre » ; les autres (critères
      // `criteria[<rang>]`…) rejoignent la raison, près du bouton. Hors d'un refus,
      // fieldErrors est vide.
      let reason = failure.message
      for (const [field, fieldReason] of Object.entries(failure.fieldErrors)) {
        switch (field) {
          case 'name':
            this.model.setFilterNameError(fieldReason)
            break
          default:
            reason = reason + ' ' + fieldReason
        }
      }
      this.model.setSaveFilterError(reason)
      const failedMessage: SaveFilterFailedEventMessage = {
        reason: reason,
        kind: failure.kind,
      }
      eventBus.publish(saveFilterFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.saveFilterBody(result)

    const message: SaveFilterEventMessage = {
      {{entite}}SavedFilter: result,
    }
    eventBus.publish(saveFilterOut, message, chain)
  }

  // Corps de saveFilter : modifier le modèle après le succès (result : le filtre
  // enregistré, avec son identité).
  protected abstract saveFilterBody(result: {{Entite}}SavedFilter): void
{{#referencesDistinctes}}

  // load{{Reference}}Options (sans stéréotype) : chargement des options des combobox de
  // recherche {{Reference}}, appelé par la vue. Asynchrone : dépend de
  // {{entite}}Api.get{{Reference}}Options() (GET /api/{{references}}), sans argument lu dans le modèle.
  // Échec publié sur load{{Reference}}OptionsFailedOut { reason, kind }. La garde « déjà chargées »
  // est écrite à la main.
  async load{{Reference}}Options(): Promise<void> {
    if (this.model.isLoad{{Reference}}OptionsPending()) {
      return
    }
    const chain = eventBus.beginEventChain()
    console.log('[controller] load{{Reference}}Options')
    this.model.setLoad{{Reference}}OptionsPending(true)
    this.model.setLoad{{Reference}}OptionsError(null)
    let result: readonly {{Reference}}Option[] | null = null
    let failure: ApiError | null = null
    try {
      result = await {{entite}}Api.get{{Reference}}Options()
    } catch (caught) {
      failure = failureOf(caught)
    } finally {
      this.model.setLoad{{Reference}}OptionsPending(false)
    }

    if (failure !== null) {
      this.model.setLoad{{Reference}}OptionsError(failure.message)
      const failedMessage: Load{{Reference}}OptionsFailedEventMessage = {
        reason: failure.message,
        kind: failure.kind,
      }
      eventBus.publish(load{{Reference}}OptionsFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.load{{Reference}}OptionsBody(result)
  }

  // Corps de load{{Reference}}Options : modifier le modèle après le succès.
  protected abstract load{{Reference}}OptionsBody(result: readonly {{Reference}}Option[]): void
{{/referencesDistinctes}}

  // « Pas commencé » : loaded à faux, l'erreur de chargement oubliée, une demande de plus.
  // L'attente (loadPending) n'est PAS touchée. La vue recharge quand loaded ou
  // loadPending change.
  protected markLoadNotStarted(): void {
    this.loadRequest = this.loadRequest + 1
    this.model.setLoadError(null)
    this.model.setLoaded(false)
  }

  // Construit les critères d'après la saisie (08-vue-search, section 4), dans l'ordre du
  // PIM : un critère vide n'est pas appliqué. Validation générée : un nombre illisible ou
  // une borne manquante de « entre » reçoit son erreur ; null si un critère est en erreur.
  private readCriteria(): {{Entite}}Criterion[] | null {
    const criteria: {{Entite}}Criterion[] = []
    let valid = true
{{#affiches}}
{{#texte}}

    // Critère « {{libelle}} » ({{typeUml}}) : une chaîne, sans les blancs autour.
    const {{nom}}Value = this.model.get{{Nom}}Value().trim()
    if ({{nom}}Value !== '') {
      criteria.push({
        attribute: '{{nom}}',
        operator: this.model.get{{Nom}}Operator(),
        values: [{{nom}}Value],
      })
    }
{{/texte}}
{{#intervalle}}

    // Critère « {{libelle}} » ({{typeUml}}) : une valeur ; deux pour « entre ».
    const {{nom}}Operator = this.model.get{{Nom}}Operator()
    const {{nom}}Value = this.model.get{{Nom}}Value().trim()
    const {{nom}}Value2 = this.model.get{{Nom}}Value2().trim()
    if ({{nom}}Operator === 'between') {
      if ({{nom}}Value !== '' || {{nom}}Value2 !== '') {
        if ({{nom}}Value === '' || {{nom}}Value2 === '') {
          this.model.set{{Nom}}Error('Les deux bornes sont nécessaires.')
          valid = false
        } else {
{{#nombre}}
          const {{nom}}Low = Number({{nom}}Value)
          const {{nom}}High = Number({{nom}}Value2)
          if (!Number.isFinite({{nom}}Low) || !Number.isFinite({{nom}}High)) {
            this.model.set{{Nom}}Error('Ce nombre est illisible.')
            valid = false
          } else {
            criteria.push({
              attribute: '{{nom}}',
              operator: {{nom}}Operator,
              values: [{{nom}}Low, {{nom}}High],
            })
          }
{{/nombre}}
{{#date}}
          criteria.push({
            attribute: '{{nom}}',
            operator: {{nom}}Operator,
            values: [{{nom}}Value, {{nom}}Value2],
          })
{{/date}}
        }
      }
    } else if ({{nom}}Value !== '') {
{{#nombre}}
      const {{nom}}Number = Number({{nom}}Value)
      if (!Number.isFinite({{nom}}Number)) {
        this.model.set{{Nom}}Error('Ce nombre est illisible.')
        valid = false
      } else {
        criteria.push({
          attribute: '{{nom}}',
          operator: {{nom}}Operator,
          values: [{{nom}}Number],
        })
      }
{{/nombre}}
{{#date}}
      criteria.push({
        attribute: '{{nom}}',
        operator: {{nom}}Operator,
        values: [{{nom}}Value],
      })
{{/date}}
    }
{{/intervalle}}
{{#booleen}}

    // Critère « {{libelle}} » ({{typeUml}}) : oui ou non (null : indifférent).
    const {{nom}}Value = this.model.get{{Nom}}Value()
    if ({{nom}}Value !== null) {
      criteria.push({
        attribute: '{{nom}}',
        operator: 'equals',
        values: [{{nom}}Value],
      })
    }
{{/booleen}}
{{/affiches}}
{{#combobox}}

    // Critère « {{libelle}} » (référence {{Reference}}) : l'identité choisie (null : indifférent).
    const {{role}}Id = this.model.get{{Role}}Id()
    if ({{role}}Id !== null) {
      criteria.push({
        attribute: '{{role}}Id',
        operator: 'equals',
        values: [{{role}}Id],
      })
    }
{{/combobox}}

    if (!valid) {
      return null
    }
    return criteria
  }
}
