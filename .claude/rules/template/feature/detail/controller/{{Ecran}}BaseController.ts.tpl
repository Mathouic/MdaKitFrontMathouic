{{! Gabarit du contrôleur de base d'une fiche <<Detail>> (06-vue-detail, section 3 ; skill }}
{{! refresh-front, section 6) : les cadres de set<Entité>Id, edit<Entité> (si aForm), }}
{{! delete<Entité> (écriture : jamais ignorée) et load (lecture : réponse périmée ignorée), }}
{{! et markLoadNotStarted. Une accolade ouvrante d'expression collée à une balise en est }}
{{! séparée par une espace : trois accolades de suite seraient lues comme une balise. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération ; le code écrit à la main
// va dans {{Ecran}}Controller.ts, qui en hérite (Generation Gap, skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import * as {{entite}}Api from '../api/{{entite}}Api'
import type { Set{{Entite}}IdIn } from '../contracts/in/Set{{Entite}}IdIn'
import {
  delete{{Entite}}FailedOut,
  type Delete{{Entite}}FailedEventMessage,
} from '../contracts/out/delete{{Entite}}FailedOut'
import { delete{{Entite}}Out, type Delete{{Entite}}EventMessage } from '../contracts/out/delete{{Entite}}Out'
{{#aForm}}
import { edit{{Entite}}Out, type Edit{{Entite}}EventMessage } from '../contracts/out/edit{{Entite}}Out'
{{/aForm}}
import { loadFailedOut, type LoadFailedEventMessage } from '../contracts/out/loadFailedOut'
import type { {{Entite}} } from '../model/{{Entite}}'
import type { {{Ecran}}Model } from '../model/{{Ecran}}Model'

// Partie générée du contrôleur de la fiche {{Ecran}} (convention <<Detail>>,
// 06-vue-detail, section 3) : le modèle contrôlé, reçu à la création (injecté par
// composition.tsx), et le CADRE de chaque opération, toujours le même selon son
// stéréotype et selon qu'elle appelle le serveur (opération asynchrone, R1 à R4). Le
// cadre porte aussi la remise à « pas commencé » (markLoadNotStarted) et l'abandon d'une
// réponse périmée. Le CORPS de chaque opération est une méthode abstraite,
// `<opération>Body`, écrite dans {{Ecran}}Controller.ts.
export abstract class {{Ecran}}BaseController implements Set{{Entite}}IdIn {
  // Le modèle contrôlé. `protected` : la classe écrite à la main le modifie dans ses
  // corps ; `readonly` : le contrôleur ne change jamais de modèle.
  protected readonly model: {{Ecran}}Model

  // Compteur des demandes de chargement (non dessiné) : markLoadNotStarted l'incrémente,
  // le cadre de load ignore une réponse arrivée après une nouvelle demande.
  private loadRequest: number = 0

  constructor(model: {{Ecran}}Model) {
    this.model = model
  }

  // set{{Entite}}Id (<<In>>) : un binding donne l'occurrence à afficher (null : aucune) ;
  // le corps la range et remet TOUJOURS le chargement à « pas commencé ». Ne publie pas.
  /**@stereotype In */
  set{{Entite}}Id({{entite}}Id: string | null, _chain: EventChain): void {
    console.log(`[controller] set{{Entite}}Id : ${ {{entite}}Id }`)
    this.set{{Entite}}IdBody({{entite}}Id)
  }

  // Corps de set{{Entite}}Id : modifier le modèle d'après les paramètres.
  protected abstract set{{Entite}}IdBody({{entite}}Id: string | null): void

{{#aForm}}
  // edit{{Entite}} (<<Out>>) : bouton « Modifier » ; le formulaire est demandé
  // (edit{{Entite}}Out { {{entite}}Id }).
  /**@stereotype Out */
  edit{{Entite}}({{entite}}Id: string): void {
    const chain = eventBus.beginEventChain()
    console.log(`[controller] edit{{Entite}} : ${ {{entite}}Id }`)
    this.edit{{Entite}}Body({{entite}}Id)

    const message: Edit{{Entite}}EventMessage = {
      {{entite}}Id: {{entite}}Id,
    }
    eventBus.publish(edit{{Entite}}Out, message, chain)
  }

  // Corps de edit{{Entite}} : modifier le modèle d'après les paramètres.
  protected abstract edit{{Entite}}Body({{entite}}Id: string): void

{{/aForm}}
  // delete{{Entite}} (<<Out>>) : bouton « Supprimer ». Asynchrone : dépend de
  // {{entite}}Api.delete{{Entite}}. Succès : delete{{Entite}}Out { {{entite}}Id } ; échec :
  // delete{{Entite}}FailedOut { {{entite}}Id, reason }. Une écriture : sa réponse n'est jamais
  // ignorée (le serveur a agi).
  /**@stereotype Out */
  async delete{{Entite}}({{entite}}Id: string): Promise<void> {
    if (this.model.isDelete{{Entite}}Pending()) {
      return
    }
    const chain = eventBus.beginEventChain()
    console.log(`[controller] delete{{Entite}} : ${ {{entite}}Id }`)
    this.model.setDelete{{Entite}}Pending(true)
    this.model.setDelete{{Entite}}Error(null)
    let failure: string | null = null
    try {
      await {{entite}}Api.delete{{Entite}}({{entite}}Id)
    } catch (caught) {
      failure = reasonOf(caught)
    } finally {
      this.model.setDelete{{Entite}}Pending(false)
    }

    if (failure !== null) {
      this.model.setDelete{{Entite}}Error(failure)
      const failedMessage: Delete{{Entite}}FailedEventMessage = {
        {{entite}}Id: {{entite}}Id,
        reason: failure,
      }
      eventBus.publish(delete{{Entite}}FailedOut, failedMessage, chain)
      return
    }

    this.delete{{Entite}}Body({{entite}}Id)

    const message: Delete{{Entite}}EventMessage = {
      {{entite}}Id: {{entite}}Id,
    }
    eventBus.publish(delete{{Entite}}Out, message, chain)
  }

  // Corps de delete{{Entite}} : modifier le modèle après le succès.
  protected abstract delete{{Entite}}Body({{entite}}Id: string): void

  // load (sans stéréotype) : chargement de la fiche, appelé par la vue. Asynchrone :
  // dépend de {{entite}}Api.get{{Entite}}({{entite}}Id), {{entite}}Id étant lu dans le modèle (R2).
  // Échec publié sur loadFailedOut { reason }. Réponse périmée (occurrence ou demande
  // changée pendant l'attente) : ignorée. La garde « déjà chargée » est écrite à la main.
  async load(): Promise<void> {
    if (this.model.isLoadPending()) {
      return
    }
    // R2 : `{{entite}}Id` du proxy est lu dans l'attribut de même nom du modèle.
    const {{entite}}Id = this.model.get{{Entite}}Id()
    if ({{entite}}Id === null) {
      return
    }
    const loadRequest = this.loadRequest
    const chain = eventBus.beginEventChain()
    console.log('[controller] load')
    this.model.setLoadPending(true)
    this.model.setLoadError(null)
    let result: {{Entite}} | null = null
    let failure: string | null = null
    try {
      result = await {{entite}}Api.get{{Entite}}({{entite}}Id)
    } catch (caught) {
      failure = reasonOf(caught)
    } finally {
      this.model.setLoadPending(false)
    }

    // Réponse périmée : l'attribut lu par R2, ou la demande, a changé pendant l'attente.
    if ({{entite}}Id !== this.model.get{{Entite}}Id() || loadRequest !== this.loadRequest) {
      console.log(`[controller] load : réponse ignorée (occurrence ${ {{entite}}Id } périmée)`)
      return
    }

    if (failure !== null) {
      this.model.setLoadError(failure)
      const failedMessage: LoadFailedEventMessage = {
        reason: failure,
      }
      eventBus.publish(loadFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.loadBody(result)
  }

  // Corps de load : modifier le modèle après le succès (result : la réponse du serveur).
  protected abstract loadBody(result: {{Entite}}): void

  // « Pas commencé » : loaded à faux, l'erreur de chargement oubliée, une demande de plus.
  // L'attente (loadPending) n'est PAS touchée. La vue recharge quand loaded ou
  // loadPending change.
  protected markLoadNotStarted(): void {
    this.loadRequest = this.loadRequest + 1
    this.model.setLoadError(null)
    this.model.setLoaded(false)
  }
}

// La raison d'un échec, lisible par l'utilisateur. `caught` est de type `unknown`
// (JavaScript permet de lancer n'importe quoi).
function reasonOf(caught: unknown): string {
  if (caught instanceof Error) {
    return caught.message
  }
  return String(caught)
}
