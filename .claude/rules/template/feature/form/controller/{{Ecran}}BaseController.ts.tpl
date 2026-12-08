// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération ; le code écrit à la main
// va dans {{Ecran}}Controller.ts, qui en hérite (Generation Gap, skill refresh-front).
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import { failureOf, type ApiError } from '../api/ApiError'
import * as {{entite}}Api from '../api/{{entite}}Api'
import type { Set{{Entite}}IdIn } from '../contracts/in/Set{{Entite}}IdIn'
import { cancelOut, type CancelEventMessage } from '../contracts/out/cancelOut'
{{#referencesDistinctes}}
import {
  load{{Reference}}OptionsFailedOut,
  type Load{{Reference}}OptionsFailedEventMessage,
} from '../contracts/out/load{{Reference}}OptionsFailedOut'
{{/referencesDistinctes}}
import { loadFailedOut, type LoadFailedEventMessage } from '../contracts/out/loadFailedOut'
import { saveFailedOut, type SaveFailedEventMessage } from '../contracts/out/saveFailedOut'
import { saveOut, type SaveEventMessage } from '../contracts/out/saveOut'
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}} } from '../model/{{Entite}}'
{{#listesEditables}}
import type { {{Partie}} } from '../model/{{Partie}}'
{{/listesEditables}}
{{#cartouches}}
import type { {{Partie}} } from '../model/{{Partie}}'
{{/cartouches}}
import type { {{Ecran}}Model } from '../model/{{Ecran}}Model'

{{#aObligatoires}}
// Le message d'un champ obligatoire laissé vide (validation générée).
const requiredMessage = 'Ce champ est obligatoire.'

{{/aObligatoires}}
// Partie générée du contrôleur du formulaire {{Ecran}} (convention <<Form>>,
// 07-vue-form, section 2) : le modèle contrôlé, reçu à la création (injecté par
// composition.tsx), et le CADRE de chaque opération, toujours le même selon son
// stéréotype et selon qu'elle appelle le serveur (opération asynchrone, R1 à R4). Le
// cadre porte aussi ce que la convention fixe : la validation des champs obligatoires
// (multiplicité 1), l'effacement de leur erreur à la frappe, la remise à « pas commencé »
// (markLoadNotStarted) et l'abandon d'une réponse périmée. Le CORPS de chaque opération
// est une méthode abstraite, `<opération>Body`, écrite dans {{Ecran}}Controller.ts.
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

  // set{{Entite}}Id (<<In>>) : un binding ouvre le formulaire (null : une création). Ne
  // publie pas.
  /**@stereotype In */
  set{{Entite}}Id({{entite}}Id: string | null, _chain: EventChain): void {
    console.log(`[controller] set{{Entite}}Id : ${ {{entite}}Id }`)
    this.set{{Entite}}IdBody({{entite}}Id)
  }

  // Corps de set{{Entite}}Id : modifier le modèle d'après les paramètres.
  protected abstract set{{Entite}}IdBody({{entite}}Id: string | null): void

  // load (sans stéréotype) : chargement de l'occurrence à modifier, appelé par la vue.
  // Asynchrone : dépend de {{entite}}Api.get{{Entite}}({{entite}}Id), {{entite}}Id étant lu dans le
  // modèle (R2) ; sans effet pour une création. Échec publié sur loadFailedOut
  // { reason, kind }. Réponse périmée (occurrence ou demande changée pendant l'attente) :
  // ignorée. La garde « déjà chargée » est écrite à la main.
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
    let failure: ApiError | null = null
    try {
      result = await {{entite}}Api.get{{Entite}}({{entite}}Id)
    } catch (caught) {
      failure = failureOf(caught)
    } finally {
      this.model.setLoadPending(false)
    }

    // Réponse périmée : l'attribut lu par R2, ou la demande, a changé pendant l'attente.
    if ({{entite}}Id !== this.model.get{{Entite}}Id() || loadRequest !== this.loadRequest) {
      console.log(`[controller] load : réponse ignorée (occurrence ${ {{entite}}Id } périmée)`)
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

  // Corps de load : modifier le modèle après le succès (result : la réponse du serveur).
  protected abstract loadBody(result: {{Entite}}): void
{{#affiches}}

{{#obligatoire}}
{{^booleen}}
  // change{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} ». Le cadre efface
  // l'erreur du champ obligatoire, puis le corps range la valeur.
{{/booleen}}
{{#booleen}}
  // change{{Nom}} (sans stéréotype) : un clic sur la case « {{libelle}} ». Le corps range la
  // valeur.
{{/booleen}}
{{/obligatoire}}
{{#facultatif}}
  // change{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} », facultatif. Le
  // corps range la valeur (null quand le champ est vide).
{{/facultatif}}
  change{{Nom}}({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void {
    console.log(`[controller] change{{Nom}} : ${ {{nom}} }`)
{{#obligatoire}}
{{^booleen}}
    this.model.set{{Nom}}Error(null)
{{/booleen}}
{{/obligatoire}}
    this.change{{Nom}}Body({{nom}})
  }

  // Corps de change{{Nom}} : modifier le modèle d'après les paramètres.
  protected abstract change{{Nom}}Body({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void
{{/affiches}}
{{#combobox}}

{{#facultatif}}
  // change{{Role}}Id (sans stéréotype) : un choix dans la combobox « {{role}} » (null :
  // l'option vide, la multiplicité est 0..1).
{{/facultatif}}
{{#obligatoire}}
  // change{{Role}}Id (sans stéréotype) : un choix dans la combobox « {{role}} »
  // (multiplicité 1). Le cadre efface l'erreur du choix obligatoire, puis le corps range
  // la valeur.
{{/obligatoire}}
  change{{Role}}Id({{role}}Id: string | null): void {
    console.log(`[controller] change{{Role}}Id : ${ {{role}}Id }`)
{{#obligatoire}}
    this.model.set{{Role}}IdError(null)
{{/obligatoire}}
    this.change{{Role}}IdBody({{role}}Id)
  }

  // Corps de change{{Role}}Id : modifier le modèle d'après les paramètres.
  protected abstract change{{Role}}IdBody({{role}}Id: string | null): void
{{/combobox}}

  // save (<<Out>>) : soumission du formulaire. Validation générée d'abord : un champ
  // obligatoire vide reçoit son erreur, et save s'arrête sans appel ni publication.
  // Asynchrone : dépend de {{entite}}Api.save{{Entite}}({{entite}}Id{{#affiches}}, {{nom}}{{/affiches}}{{#combobox}}, {{role}}Id{{/combobox}}{{#listesEditables}}, {{role}}{{/listesEditables}}{{#cartouches}}, {{role}}{{/cartouches}}), les
  // valeurs étant lues dans le modèle (R2) ; un seul POST, l'identité dans le corps (null :
  // création). Succès :
  // saveOut { {{entite}} } (R3) ; échec : saveFailedOut { reason, kind }, les erreurs du
  // serveur rangées sous leurs champs. Une écriture : sa réponse n'est jamais ignorée.
  /**@stereotype Out */
  async save(): Promise<void> {
    if (this.model.isSavePending()) {
      return
    }
{{#aObligatoires}}
    // Validation générée : les champs de multiplicité 1.
    let valid = true
{{#obligatoires}}
{{#texte}}
    if (this.model.get{{Nom}}().trim() === '') {
      this.model.set{{Nom}}Error(requiredMessage)
      valid = false
    }
{{/texte}}
{{#nombre}}
    if (this.model.get{{Nom}}() === null) {
      this.model.set{{Nom}}Error(requiredMessage)
      valid = false
    }
{{/nombre}}
{{/obligatoires}}
{{#combobox}}
{{#obligatoire}}
    if (this.model.get{{Role}}Id() === null) {
      this.model.set{{Role}}IdError(requiredMessage)
      valid = false
    }
{{/obligatoire}}
{{/combobox}}
{{#cartouches}}
{{#obligatoires}}
{{#texte}}
    if (this.model.get{{Role}}().{{nom}}.trim() === '') {
      this.model.set{{Role}}{{Nom}}Error(requiredMessage)
      this.model.set{{Role}}Expanded(true)
      valid = false
    }
{{/texte}}
{{#nombre}}
    if (this.model.get{{Role}}().{{nom}} === null) {
      this.model.set{{Role}}{{Nom}}Error(requiredMessage)
      this.model.set{{Role}}Expanded(true)
      valid = false
    }
{{/nombre}}
{{/obligatoires}}
{{/cartouches}}
    if (!valid) {
      console.log('[controller] save : champ obligatoire vide, refusé')
      return
    }
{{/aObligatoires}}
    // R2 : `{{entite}}Id` du proxy est lu dans l'attribut de même nom du modèle.
    const {{entite}}Id = this.model.get{{Entite}}Id()
{{#affiches}}
    // R2 : `{{nom}}` du proxy est lu dans l'attribut de même nom du modèle.
    const {{nom}} = this.model.{{#booleen}}is{{/booleen}}{{^booleen}}get{{/booleen}}{{Nom}}()
{{#obligatoire}}
{{#nombre}}
    // Jamais null ici (la validation l'a vérifié) : le test ne sert qu'au typage.
    if ({{nom}} === null) {
      return
    }
{{/nombre}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}
    // R2 : `{{role}}Id` du proxy est lu dans l'attribut de même nom du modèle.
    const {{role}}Id = this.model.get{{Role}}Id()
{{#obligatoire}}
    // Jamais null ici (la validation l'a vérifié) : le test ne sert qu'au typage.
    if ({{role}}Id === null) {
      return
    }
{{/obligatoire}}
{{/combobox}}
{{#listesEditables}}
    // R2 : `{{role}}` du proxy est lu dans l'attribut de même nom du modèle (des lignes
    // déjà validées par confirm{{Partie}}Draft).
    const {{role}} = this.model.get{{Role}}()
{{/listesEditables}}
{{#cartouches}}
    // R2 : `{{role}}` du proxy est tiré de l'attribut de même nom du modèle (la saisie du
    // cartouche, validée ci-dessus).
    const {{role}}Input = this.model.get{{Role}}()
{{#obligatoires}}
{{#nombre}}
    const {{role}}{{Nom}} = {{role}}Input.{{nom}}
    // Jamais null ici (la validation l'a vérifié) : le test ne sert qu'au typage.
    if ({{role}}{{Nom}} === null) {
      return
    }
{{/nombre}}
{{/obligatoires}}
    const {{role}}: {{Partie}} = {
{{#attributs}}
{{#identite}}
      id: {{role}}Input.id,
{{/identite}}
{{^identite}}
{{#obligatoire}}
{{#nombre}}
      {{nom}}: {{role}}{{Nom}},
{{/nombre}}
{{^nombre}}
      {{nom}}: {{role}}Input.{{nom}},
{{/nombre}}
{{/obligatoire}}
{{#facultatif}}
      {{nom}}: {{role}}Input.{{nom}},
{{/facultatif}}
{{/identite}}
{{/attributs}}
    }
{{/cartouches}}
    const chain = eventBus.beginEventChain()
    console.log('[controller] save')
    this.model.setSavePending(true)
    this.model.setSaveError(null)
    let result: {{Entite}} | null = null
    let failure: ApiError | null = null
    try {
      result = await {{entite}}Api.save{{Entite}}({{entite}}Id{{#affiches}}, {{nom}}{{/affiches}}{{#combobox}}, {{role}}Id{{/combobox}}{{#listesEditables}}, {{role}}{{/listesEditables}}{{#cartouches}}, {{role}}{{/cartouches}})
    } catch (caught) {
      failure = failureOf(caught)
    } finally {
      this.model.setSavePending(false)
    }

    if (failure !== null) {
      // Demande refusée par le serveur (400, 13-exceptions section 5.3) : une erreur dont la
      // clé désigne un champ validé est rangée sous ce champ, comme la validation locale ;
      // les autres rejoignent la raison, près du bouton. Hors d'un refus, fieldErrors est vide.
      let reason = failure.message
      for (const [field, fieldReason] of Object.entries(failure.fieldErrors)) {
        switch (field) {
{{#affiches}}
{{#obligatoire}}
{{^booleen}}
          case '{{nom}}':
            this.model.set{{Nom}}Error(fieldReason)
            break
{{/booleen}}
{{/obligatoire}}
{{/affiches}}
{{#combobox}}
{{#obligatoire}}
          case '{{role}}Id':
            this.model.set{{Role}}IdError(fieldReason)
            break
{{/obligatoire}}
{{/combobox}}
{{#cartouches}}
{{#obligatoires}}
{{^booleen}}
          case '{{role}}.{{nom}}':
            this.model.set{{Role}}{{Nom}}Error(fieldReason)
            this.model.set{{Role}}Expanded(true)
            break
{{/booleen}}
{{/obligatoires}}
{{/cartouches}}
          default:
            reason = reason + ' ' + fieldReason
        }
      }
      this.model.setSaveError(reason)
      const failedMessage: SaveFailedEventMessage = {
        reason: reason,
        kind: failure.kind,
      }
      eventBus.publish(saveFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.saveBody(result)

    const message: SaveEventMessage = {
      {{entite}}: result,
    }
    eventBus.publish(saveOut, message, chain)
  }

  // Corps de save : modifier le modèle après le succès (result : la réponse du serveur).
  protected abstract saveBody(result: {{Entite}}): void

  // cancel (<<Out>>) : bouton « Annuler » ; la saisie est oubliée, puis cancelOut
  // { {{entite}}Id } est publié.
  /**@stereotype Out */
  cancel({{entite}}Id: string | null): void {
    const chain = eventBus.beginEventChain()
    console.log(`[controller] cancel : ${ {{entite}}Id }`)
    this.cancelBody({{entite}}Id)

    const message: CancelEventMessage = {
      {{entite}}Id: {{entite}}Id,
    }
    eventBus.publish(cancelOut, message, chain)
  }

  // Corps de cancel : modifier le modèle d'après les paramètres.
  protected abstract cancelBody({{entite}}Id: string | null): void
{{#referencesDistinctes}}

  // load{{Reference}}Options (sans stéréotype) : chargement des options des combobox de
  // référence {{Reference}}, appelé par la vue. Asynchrone : dépend de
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
{{#listesEditables}}

  // open{{Partie}}Draft (sans stéréotype) : « Ajouter » dans la liste éditable « {{libelle}} » ;
  // le corps ouvre la fenêtre modale, vide (la ligne s'ajoutera en fin de liste).
  open{{Partie}}Draft(): void {
    console.log('[controller] open{{Partie}}Draft')
    this.open{{Partie}}DraftBody()
  }

  // Corps de open{{Partie}}Draft : modifier le modèle.
  protected abstract open{{Partie}}DraftBody(): void
{{#affiches}}

{{#obligatoire}}
{{^booleen}}
  // change{{Partie}}{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} » de la
  // fenêtre modale. Le cadre efface l'erreur du champ obligatoire, puis le corps range la
  // valeur.
{{/booleen}}
{{#booleen}}
  // change{{Partie}}{{Nom}} (sans stéréotype) : un clic sur la case « {{libelle}} » de la
  // fenêtre modale. Le corps range la valeur.
{{/booleen}}
{{/obligatoire}}
{{#facultatif}}
  // change{{Partie}}{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} » de la
  // fenêtre modale, facultatif. Le corps range la valeur (null quand le champ est vide).
{{/facultatif}}
  change{{Partie}}{{Nom}}({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void {
    console.log(`[controller] change{{Partie}}{{Nom}} : ${ {{nom}} }`)
{{#obligatoire}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoire}}
    this.change{{Partie}}{{Nom}}Body({{nom}})
  }

  // Corps de change{{Partie}}{{Nom}} : modifier le modèle d'après les paramètres.
  protected abstract change{{Partie}}{{Nom}}Body({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void
{{/affiches}}

  // confirm{{Partie}}Draft (sans stéréotype) : « Valider » dans la fenêtre modale.
  // Validation générée d'abord : un champ obligatoire vide reçoit son erreur, et la
  // fenêtre reste ouverte. Sinon, le corps reçoit la ligne saisie ({{Partie}}).
  confirm{{Partie}}Draft(): void {
    const draft = this.model.get{{Role}}Draft()
    if (draft === null) {
      return
    }
{{#obligatoires}}
{{#dernier}}
    // Validation générée : les champs de multiplicité 1.
    let valid = true
{{/dernier}}
{{/obligatoires}}
{{#obligatoires}}
{{#texte}}
    if (draft.{{nom}}.trim() === '') {
      this.model.set{{Role}}{{Nom}}Error(requiredMessage)
      valid = false
    }
{{/texte}}
{{#nombre}}
    if (draft.{{nom}} === null) {
      this.model.set{{Role}}{{Nom}}Error(requiredMessage)
      valid = false
    }
{{/nombre}}
{{/obligatoires}}
{{#obligatoires}}
{{#dernier}}
    if (!valid) {
      console.log('[controller] confirm{{Partie}}Draft : champ obligatoire vide, refusé')
      return
    }
{{/dernier}}
{{/obligatoires}}
{{#obligatoires}}
{{#nombre}}
    const draft{{Nom}} = draft.{{nom}}
    // Jamais null ici (la validation l'a vérifié) : le test ne sert qu'au typage.
    if (draft{{Nom}} === null) {
      return
    }
{{/nombre}}
{{/obligatoires}}
    const {{partie}}: {{Partie}} = {
{{#attributs}}
{{#identite}}
      id: draft.id,
{{/identite}}
{{^identite}}
{{#obligatoire}}
{{#nombre}}
      {{nom}}: draft{{Nom}},
{{/nombre}}
{{^nombre}}
      {{nom}}: draft.{{nom}},
{{/nombre}}
{{/obligatoire}}
{{#facultatif}}
      {{nom}}: draft.{{nom}},
{{/facultatif}}
{{/identite}}
{{/attributs}}
    }
    console.log('[controller] confirm{{Partie}}Draft')
    this.confirm{{Partie}}DraftBody({{partie}})
  }

  // Corps de confirm{{Partie}}Draft : modifier le modèle d'après la ligne validée.
  protected abstract confirm{{Partie}}DraftBody({{partie}}: {{Partie}}): void

  // cancel{{Partie}}Draft (sans stéréotype) : « Annuler » (ou Échap) dans la fenêtre
  // modale ; la saisie est oubliée.
  cancel{{Partie}}Draft(): void {
    console.log('[controller] cancel{{Partie}}Draft')
    this.cancel{{Partie}}DraftBody()
  }

  // Corps de cancel{{Partie}}Draft : modifier le modèle.
  protected abstract cancel{{Partie}}DraftBody(): void

  // remove{{Partie}} (sans stéréotype) : « Supprimer » en fin de ligne de la liste éditable
  // « {{libelle}} » (index : la position de la ligne).
  remove{{Partie}}(index: number): void {
    console.log(`[controller] remove{{Partie}} : ${index}`)
    this.remove{{Partie}}Body(index)
  }

  // Corps de remove{{Partie}} : modifier le modèle d'après les paramètres.
  protected abstract remove{{Partie}}Body(index: number): void
{{/listesEditables}}
{{#cartouches}}

  // toggle{{Role}} (sans stéréotype) : un clic sur le titre du cartouche « {{libelle}} » ; le
  // corps le replie ou le déplie.
  toggle{{Role}}(): void {
    console.log('[controller] toggle{{Role}}')
    this.toggle{{Role}}Body()
  }

  // Corps de toggle{{Role}} : modifier le modèle.
  protected abstract toggle{{Role}}Body(): void
{{#affiches}}

{{#obligatoire}}
{{^booleen}}
  // change{{Role}}{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} » du
  // cartouche. Le cadre efface l'erreur du champ obligatoire, puis le corps range la
  // valeur.
{{/booleen}}
{{#booleen}}
  // change{{Role}}{{Nom}} (sans stéréotype) : un clic sur la case « {{libelle}} » du
  // cartouche. Le corps range la valeur.
{{/booleen}}
{{/obligatoire}}
{{#facultatif}}
  // change{{Role}}{{Nom}} (sans stéréotype) : une frappe dans le champ « {{libelle}} » du
  // cartouche, facultatif. Le corps range la valeur (null quand le champ est vide).
{{/facultatif}}
  change{{Role}}{{Nom}}({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void {
    console.log(`[controller] change{{Role}}{{Nom}} : ${ {{nom}} }`)
{{#obligatoire}}
{{^booleen}}
    this.model.set{{Role}}{{Nom}}Error(null)
{{/booleen}}
{{/obligatoire}}
    this.change{{Role}}{{Nom}}Body({{nom}})
  }

  // Corps de change{{Role}}{{Nom}} : modifier le modèle d'après les paramètres.
  protected abstract change{{Role}}{{Nom}}Body({{nom}}: {{#booleen}}boolean{{/booleen}}{{^booleen}}string{{/booleen}}): void
{{/affiches}}
{{/cartouches}}

  // « Pas commencé » : loaded à faux, l'erreur de chargement oubliée, une demande de plus.
  // L'attente (loadPending) n'est PAS touchée. La vue recharge quand loaded ou
  // loadPending change.
  protected markLoadNotStarted(): void {
    this.loadRequest = this.loadRequest + 1
    this.model.setLoadError(null)
    this.model.setLoaded(false)
  }
}
