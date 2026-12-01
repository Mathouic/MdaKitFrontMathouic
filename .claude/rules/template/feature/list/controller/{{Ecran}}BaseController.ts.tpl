{{! Cadre généré de la liste (05-vue-list, section 3) : un cadre par opération, }}
{{! les corps abstraits. open<Entité> n'existe qu'avec une fiche (aDetail), new<Entité> }}
{{! qu'avec un formulaire (aForm), select<Entité> et refresh qu'avec l'un des deux }}
{{! (aDetailOuForm) : section 3.1. goToPage, changePageSize, setPage et load existent }}
{{! toujours (toute liste est paginée). }}
{{! Un journal qui montre un nom tiré du PIM concatène (« '… : ' + <entité>Id ») au lieu }}
{{! d'un gabarit de chaîne : le dollar et l'accolade suivis d'une balise feraient trois }}
{{! accolades de suite, illisibles pour la syntaxe des gabarits. }}
{{! Avec une recherche (aSearch, 08-vue-search, section 6) : setCriteria, setFilterId, et }}
{{! load qui lit aussi filterId et criteria (R2) et les compare au retour. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/front/PIM.xmi) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération ; le code écrit à la main
// va dans {{Ecran}}Controller.ts, qui en hérite (Generation Gap, skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import type { {{Entite}}PageDto } from '../api/{{Entite}}PageDto'
import * as {{entite}}Api from '../api/{{entite}}Api'
{{#aDetailOuForm}}
import type { RefreshIn } from '../contracts/in/RefreshIn'
import type { Select{{Entite}}In } from '../contracts/in/Select{{Entite}}In'
{{/aDetailOuForm}}
{{#aSearch}}
import type { SetCriteriaIn } from '../contracts/in/SetCriteriaIn'
import type { SetFilterIdIn } from '../contracts/in/SetFilterIdIn'
{{/aSearch}}
import type { SetPageIn } from '../contracts/in/SetPageIn'
import {
  changePageSizeOut,
  type ChangePageSizeEventMessage,
} from '../contracts/out/changePageSizeOut'
import { goToPageOut, type GoToPageEventMessage } from '../contracts/out/goToPageOut'
import { loadFailedOut, type LoadFailedEventMessage } from '../contracts/out/loadFailedOut'
{{#aForm}}
import { new{{Entite}}Out, type New{{Entite}}EventMessage } from '../contracts/out/new{{Entite}}Out'
{{/aForm}}
{{#aDetail}}
import { open{{Entite}}Out, type Open{{Entite}}EventMessage } from '../contracts/out/open{{Entite}}Out'
{{/aDetail}}
{{#aSearch}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
{{/aSearch}}
import type { {{Ecran}}Model } from '../model/{{Ecran}}Model'

// Partie générée du contrôleur de la liste {{Ecran}} (convention <<List>>,
// 05-vue-list, section 3) : le modèle contrôlé, reçu à la création (injecté par
// composition.tsx), et le CADRE de chaque opération, toujours le même selon son
// stéréotype et selon qu'elle appelle le serveur (opération asynchrone, R1 à R4). Le
// cadre porte aussi ce que la convention fixe : la garde de changePageSize, la remise à
// « pas commencé » (markLoadNotStarted) et l'abandon d'une réponse périmée. Le CORPS de
// chaque opération est une méthode abstraite, `<opération>Body`, écrite dans
// {{Ecran}}Controller.ts.
{{#aDetailOuForm}}
export abstract class {{Ecran}}BaseController implements Select{{Entite}}In, SetPageIn, RefreshIn{{#aSearch}}, SetCriteriaIn, SetFilterIdIn{{/aSearch}} {
{{/aDetailOuForm}}
{{^aDetailOuForm}}
export abstract class {{Ecran}}BaseController implements SetPageIn{{#aSearch}}, SetCriteriaIn, SetFilterIdIn{{/aSearch}} {
{{/aDetailOuForm}}
  // Le modèle contrôlé. `protected` : la classe écrite à la main le modifie dans ses
  // corps ; `readonly` : le contrôleur ne change jamais de modèle.
  protected readonly model: {{Ecran}}Model

  // Compteur des demandes de chargement (non dessiné) : markLoadNotStarted l'incrémente,
  // le cadre de load le lit avant l'appel et ignore la réponse s'il a changé au retour.
{{#aDetailOuForm}}
  // Un refresh arrivé pendant un chargement, sans changement de page ni de taille, fait
  // ainsi relire la liste.
{{/aDetailOuForm}}
  private loadRequest: number = 0

  constructor(model: {{Ecran}}Model) {
    this.model = model
  }

{{#aDetail}}
  // open{{Entite}} (<<Out>>) : clic sur une ligne ; la ligne est mise en évidence et la
  // fiche est demandée (open{{Entite}}Out { {{entite}}Id }).
  /**@stereotype Out */
  open{{Entite}}({{entite}}Id: string): void {
    const chain = eventBus.beginEventChain()
    console.log('[controller] open{{Entite}} : ' + {{entite}}Id)
    this.open{{Entite}}Body({{entite}}Id)

    const message: Open{{Entite}}EventMessage = {
      {{entite}}Id: {{entite}}Id,
    }
    eventBus.publish(open{{Entite}}Out, message, chain)
  }

  // Corps de open{{Entite}} : modifier le modèle d'après les paramètres.
  protected abstract open{{Entite}}Body({{entite}}Id: string): void

{{/aDetail}}
{{#aForm}}
  // new{{Entite}} (<<Out>>) : bouton « Nouveau » ; le formulaire de création est demandé
  // (new{{Entite}}Out {}).
  /**@stereotype Out */
  new{{Entite}}(): void {
    const chain = eventBus.beginEventChain()
    console.log('[controller] new{{Entite}}')
    this.new{{Entite}}Body()

    const message: New{{Entite}}EventMessage = {}
    eventBus.publish(new{{Entite}}Out, message, chain)
  }

  // Corps de new{{Entite}} : modifier le modèle d'après les paramètres.
  protected abstract new{{Entite}}Body(): void

{{/aForm}}
  // goToPage (<<Out>>) : « Précédente » / « Suivante » ; le corps change la page (la vue
  // recharge), puis goToPageOut { page } est publié. Sans binding, la liste se pagine
  // seule.
  /**@stereotype Out */
  goToPage(page: number): void {
    const chain = eventBus.beginEventChain()
    console.log(`[controller] goToPage : ${page}`)
    this.goToPageBody(page)

    const message: GoToPageEventMessage = {
      page: page,
    }
    eventBus.publish(goToPageOut, message, chain)
  }

  // Corps de goToPage : modifier le modèle d'après les paramètres.
  protected abstract goToPageBody(page: number): void

  // changePageSize (<<Out>>) : choix d'une taille de page ; le corps la garde, revient à
  // la page 1, puis changePageSizeOut { pageSize } est publié. Garde générée : sans effet
  // (ni corps, ni chaîne, ni publication) pour la taille déjà affichée.
  /**@stereotype Out */
  changePageSize(pageSize: number): void {
    if (pageSize === this.model.getPageSize()) {
      return
    }
    const chain = eventBus.beginEventChain()
    console.log(`[controller] changePageSize : ${pageSize}`)
    this.changePageSizeBody(pageSize)

    const message: ChangePageSizeEventMessage = {
      pageSize: pageSize,
    }
    eventBus.publish(changePageSizeOut, message, chain)
  }

  // Corps de changePageSize : modifier le modèle d'après les paramètres.
  protected abstract changePageSizeBody(pageSize: number): void

{{#aDetailOuForm}}
  // select{{Entite}} (<<In>>) : un binding signale l'occurrence ouverte (fiche ou
  // formulaire) ; null : aucune. Ne publie pas.
  /**@stereotype In */
  select{{Entite}}({{entite}}Id: string | null, _chain: EventChain): void {
    console.log('[controller] select{{Entite}} : ' + {{entite}}Id)
    this.select{{Entite}}Body({{entite}}Id)
  }

  // Corps de select{{Entite}} : modifier le modèle d'après les paramètres.
  protected abstract select{{Entite}}Body({{entite}}Id: string | null): void

{{/aDetailOuForm}}
  // setPage (<<In>>) : l'adresse donne la page ; sans effet si c'est la même, sinon le
  // chargement repasse à « pas commencé ». Ne publie pas.
  /**@stereotype In */
  setPage(page: number, _chain: EventChain): void {
    console.log(`[controller] setPage : ${page}`)
    this.setPageBody(page)
  }

  // Corps de setPage : modifier le modèle d'après les paramètres.
  protected abstract setPageBody(page: number): void

{{#aDetailOuForm}}
  // refresh (<<In>>) : un binding signale que la liste est périmée ; le chargement
  // repasse à « pas commencé », la vue recharge. Ne publie pas.
  /**@stereotype In */
  refresh(_chain: EventChain): void {
    console.log('[controller] refresh')
    this.refreshBody()
  }

  // Corps de refresh : modifier le modèle d'après les paramètres.
  protected abstract refreshBody(): void

{{/aDetailOuForm}}
{{#aSearch}}
  // setCriteria (<<In>>) : un binding donne les critères d'une recherche ({{EcranSearch}}) ;
  // la liste revient à la première page et recharge, filtrée. Ne publie pas.
  /**@stereotype In */
  setCriteria(criteria: readonly {{Entite}}Criterion[], _chain: EventChain): void {
    console.log('[controller] setCriteria', criteria)
    this.setCriteriaBody(criteria)
  }

  // Corps de setCriteria : modifier le modèle d'après les paramètres.
  protected abstract setCriteriaBody(criteria: readonly {{Entite}}Criterion[]): void

  // setFilterId (<<In>>) : l'adresse donne le filtre enregistré appliqué (null : aucun).
  // Garde générée : sans effet pour le filtre déjà appliqué. Ne publie pas.
  /**@stereotype In */
  setFilterId(filterId: string | null, _chain: EventChain): void {
    if (filterId === this.model.getFilterId()) {
      return
    }
    console.log(`[controller] setFilterId : ${filterId}`)
    this.setFilterIdBody(filterId)
  }

  // Corps de setFilterId : modifier le modèle d'après les paramètres.
  protected abstract setFilterIdBody(filterId: string | null): void

{{/aSearch}}
  // load (sans stéréotype) : chargement de la page courante, appelé par la vue. Un succès
  // ne publie rien ; son échec est publié sur loadFailedOut { reason }.
{{^aSearch}}
  // Asynchrone : dépend de {{entite}}Api.get{{Entite}}Page(page, pageSize), les deux valeurs
  // étant lues dans le modèle (R2). Réponse périmée (page, taille ou demande changée
  // pendant l'attente) : ignorée. La garde « déjà chargée » est écrite à la main (R4).
{{/aSearch}}
{{#aSearch}}
  // Asynchrone : dépend de {{entite}}Api.get{{Entite}}Page(page, pageSize, filterId, criteria),
  // les quatre valeurs étant lues dans le modèle (R2). Réponse périmée (page, taille,
  // filtre, critères ou demande changés pendant l'attente) : ignorée. La garde « déjà
  // chargée » est écrite à la main (R4).
{{/aSearch}}
  async load(): Promise<void> {
    if (this.model.isLoadPending()) {
      return
    }
    // R2 : `page` du proxy est lu dans l'attribut de même nom du modèle.
    const page = this.model.getPage()
    // R2 : `pageSize` du proxy est lu dans l'attribut de même nom du modèle.
    const pageSize = this.model.getPageSize()
{{#aSearch}}
    // R2 : `filterId` du proxy est lu dans l'attribut de même nom du modèle.
    const filterId = this.model.getFilterId()
    // R2 : `criteria` du proxy est lu dans l'attribut de même nom du modèle.
    const criteria = this.model.getCriteria()
{{/aSearch}}
    const loadRequest = this.loadRequest
    const chain = eventBus.beginEventChain()
    console.log('[controller] load')
    this.model.setLoadPending(true)
    this.model.setLoadError(null)
    let result: {{Entite}}PageDto | null = null
    let failure: string | null = null
    try {
{{^aSearch}}
      result = await {{entite}}Api.get{{Entite}}Page(page, pageSize)
{{/aSearch}}
{{#aSearch}}
      result = await {{entite}}Api.get{{Entite}}Page(page, pageSize, filterId, criteria)
{{/aSearch}}
    } catch (caught) {
      failure = reasonOf(caught)
    } finally {
      this.model.setLoadPending(false)
    }

    // Réponse périmée : un attribut lu par R2, ou la demande, a changé pendant l'attente.
    // Ni corps, ni erreur, ni publication ; la vue, qui observe loaded et loadPending,
    // redemande le chargement.
    if (
      page !== this.model.getPage() ||
      pageSize !== this.model.getPageSize() ||
{{#aSearch}}
      filterId !== this.model.getFilterId() ||
      criteria !== this.model.getCriteria() ||
{{/aSearch}}
      loadRequest !== this.loadRequest
    ) {
      console.log(
        `[controller] load : réponse ignorée (page ${page}, taille ${pageSize} périmées)`,
      )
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
  protected abstract loadBody(result: {{Entite}}PageDto): void

  // « Pas commencé » : loaded à faux, l'erreur de chargement oubliée, une demande de plus.
  // L'attente (loadPending) n'est PAS touchée : la lever laisserait partir un second load
  // pendant le premier. La vue recharge quand loaded ou loadPending change.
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
