// GÉNÉRÉ depuis le PIM (XMI/front/PIM.xmi), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
{{#aEntites}}
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
{{/aEntites}}
{{#entitesDuDomaine}}
{{#aForm}}
import type { Close{{Entite}}FormIn } from '../contracts/in/Close{{Entite}}FormIn'
{{/aForm}}
{{#aDetail}}
import type { Close{{Entite}}In } from '../contracts/in/Close{{Entite}}In'
{{/aDetail}}
{{#aForm}}
import type { Open{{Entite}}FormIn } from '../contracts/in/Open{{Entite}}FormIn'
{{/aForm}}
{{#aDetail}}
import type { Open{{Entite}}In } from '../contracts/in/Open{{Entite}}In'
{{/aDetail}}
{{#aList}}
import type { Open{{Entite}}ListPageIn } from '../contracts/in/Open{{Entite}}ListPageIn'
{{/aList}}
{{#aSearch}}
import * as {{entite}}FilterApi from '../api/{{entite}}FilterApi'
import type { Add{{Entite}}SavedFilterIn } from '../contracts/in/Add{{Entite}}SavedFilterIn'
import type { Open{{Entite}}ListFilterIn } from '../contracts/in/Open{{Entite}}ListFilterIn'
import {
  load{{Entite}}SavedFiltersFailedOut,
  type Load{{Entite}}SavedFiltersFailedEventMessage,
} from '../contracts/out/load{{Entite}}SavedFiltersFailedOut'
{{/aSearch}}
{{/entitesDuDomaine}}
{{#entitesDuDomaine}}
{{#aForm}}
import {
  show{{Entite}}FormOut,
  type Show{{Entite}}FormEventMessage,
} from '../contracts/out/show{{Entite}}FormOut'
{{/aForm}}
{{#aList}}
import {
  show{{Entite}}ListOut,
  type Show{{Entite}}ListEventMessage,
} from '../contracts/out/show{{Entite}}ListOut'
{{/aList}}
{{#aDetail}}
import { show{{Entite}}Out, type Show{{Entite}}EventMessage } from '../contracts/out/show{{Entite}}Out'
{{/aDetail}}
{{/entitesDuDomaine}}
import type { NavigationModel } from '../model/NavigationModel'
{{#entitesDuDomaine}}
import type { {{Entite}}FormRoute } from '../model/{{Entite}}FormRoute'
import type { {{Entite}}NavigationRequest } from '../model/{{Entite}}NavigationRequest'
import type { {{Entite}}Route } from '../model/{{Entite}}Route'
{{#aSearch}}
import type { {{Entite}}SavedFilterEntry } from '../model/{{Entite}}SavedFilterEntry'
{{/aSearch}}
{{/entitesDuDomaine}}

{{^entitesDuDomaine}}
// Contrôleur de la navigation de la démonstration, même forme que la navigation de
// référence de CatalogFront, répétée par entité. Le domaine n'a encore aucune entité :
// le contrôleur n'a que son modèle.
export class NavigationController {
  // `protected` (et non `private`) : sans entité, aucune opération ne lit encore le
  // modèle, et `noUnusedLocals` refuserait un attribut privé jamais lu.
  protected readonly model: NavigationModel

  constructor(model: NavigationModel) {
    this.model = model
  }
}
{{/entitesDuDomaine}}
{{#aEntites}}
// Contrôleur de la navigation de la démonstration, même forme que la navigation de
// référence de CatalogFront, répétée par entité : la vue de l'entité (<Entité>RouteObserver)
// lui SIGNALE l'adresse, il la range dans le modèle et la publie ; en sens inverse, il
// réalise des contrats d'entrée (ouvrir ou fermer une fiche, un formulaire, une page de la
// liste), range la demande et sa chaîne dans le modèle, et publie avec cette chaîne quand
// l'adresse a changé.
export class NavigationController
  implements
{{#entitesDuDomaine}}
{{#aList}}
    Open{{Entite}}ListPageIn{{#aSearch}},{{/aSearch}}{{^aSearch}}{{#aDetailOuForm}},{{/aDetailOuForm}}{{^aDetailOuForm}}{{^dernier}},{{/dernier}}{{/aDetailOuForm}}{{/aSearch}}
{{/aList}}
{{#aSearch}}
    Open{{Entite}}ListFilterIn,
    Add{{Entite}}SavedFilterIn{{#aDetailOuForm}},{{/aDetailOuForm}}{{^aDetailOuForm}}{{^dernier}},{{/dernier}}{{/aDetailOuForm}}
{{/aSearch}}
{{#aDetail}}
    Open{{Entite}}In,
    Close{{Entite}}In{{#aForm}},{{/aForm}}{{^aForm}}{{^dernier}},{{/dernier}}{{/aForm}}
{{/aDetail}}
{{#aForm}}
    Open{{Entite}}FormIn,
    Close{{Entite}}FormIn{{^dernier}},{{/dernier}}
{{/aForm}}
{{/entitesDuDomaine}}
{
  // `protected` (et non `private`) : sans entité, aucune opération ne lit le modèle, et
  // `noUnusedLocals` refuserait un attribut privé jamais lu ; la même déclaration sert
  // donc avec ou sans entité.
  protected readonly model: NavigationModel

  constructor(model: NavigationModel) {
    this.model = model
  }
{{#entitesDuDomaine}}

  // {{Entite}} ===========================================================================

  // La page de {{Entite}} est affichée. Sans stéréotype : rien n'est publié.
  show{{Entite}}Page(): void {
    if (this.model.get{{Entite}}Route() === null) {
      this.model.set{{Entite}}Route(initial{{Entite}}Route)
    }
  }

  // Une autre page est affichée : la route et la demande de {{Entite}} sont oubliées.
  leave{{Entite}}Page(): void {
    this.model.set{{Entite}}Route(null)
    this.model.set{{Entite}}Request(null)
  }
{{#aList}}

  // La page de la liste affichée a changé. Chaîne ouverte (action de l'utilisateur sur
  // l'adresse) ou poursuivie (demande d'un binding, portée dans l'adresse).
  /**@stereotype Out */
  show{{Entite}}List(page: number{{#aSearch}}, filterId: string | null{{/aSearch}}): void {
    const request = this.model.get{{Entite}}Request()
    const requested = request !== null && request.route.page === page{{#aSearch}} && request.route.filterId === filterId{{/aSearch}}
    let chain: EventChain
    if (request !== null && requested) {
      chain = request.chain
    } else {
      chain = eventBus.beginEventChain()
    }
    this.model.set{{Entite}}Route({ ...this.current{{Entite}}Route(), page: page{{#aSearch}}, filterId: filterId{{/aSearch}} })
    this.settle{{Entite}}Request(requested)

    const message: Show{{Entite}}ListEventMessage = {
      page: page,
{{#aSearch}}
      filterId: filterId,
{{/aSearch}}
    }
    eventBus.publish(show{{Entite}}ListOut, message, chain)
  }
{{/aList}}
{{#aDetail}}

{{#aList}}
  // La fiche affichée a changé (null : aucune). Même forme que show{{Entite}}List.
{{/aList}}
{{^aList}}
  // La fiche affichée a changé (null : aucune). Chaîne ouverte (action de l'utilisateur
  // sur l'adresse) ou poursuivie (demande d'un binding, portée dans l'adresse).
{{/aList}}
  /**@stereotype Out */
  show{{Entite}}({{entite}}Id: string | null): void {
    const request = this.model.get{{Entite}}Request()
    const requested = request !== null && request.route.{{entite}}Id === {{entite}}Id
    let chain: EventChain
    if (request !== null && requested) {
      chain = request.chain
    } else {
      chain = eventBus.beginEventChain()
    }
    this.model.set{{Entite}}Route({ ...this.current{{Entite}}Route(), {{entite}}Id: {{entite}}Id })
    this.settle{{Entite}}Request(requested)

    const message: Show{{Entite}}EventMessage = {
      {{entite}}Id: {{entite}}Id,
    }
    eventBus.publish(show{{Entite}}Out, message, chain)
  }
{{/aDetail}}
{{#aForm}}

{{#aList}}
  // Le formulaire affiché a changé (null : aucun). Même forme que show{{Entite}}List.
{{/aList}}
{{^aList}}
{{#aDetail}}
  // Le formulaire affiché a changé (null : aucun). Même forme que show{{Entite}}.
{{/aDetail}}
{{^aDetail}}
  // Le formulaire affiché a changé (null : aucun). Chaîne ouverte (action de
  // l'utilisateur sur l'adresse) ou poursuivie (demande d'un binding, portée dans
  // l'adresse).
{{/aDetail}}
{{/aList}}
  /**@stereotype Out */
  show{{Entite}}Form({{entite}}Form: {{Entite}}FormRoute | null): void {
    const request = this.model.get{{Entite}}Request()
    const requested = request !== null && isSame{{Entite}}Form(request.route.{{entite}}Form, {{entite}}Form)
    let chain: EventChain
    if (request !== null && requested) {
      chain = request.chain
    } else {
      chain = eventBus.beginEventChain()
    }
    this.model.set{{Entite}}Route({ ...this.current{{Entite}}Route(), {{entite}}Form: {{entite}}Form })
    this.settle{{Entite}}Request(requested)

    const message: Show{{Entite}}FormEventMessage = {
      {{entite}}Form: {{entite}}Form,
    }
    eventBus.publish(show{{Entite}}FormOut, message, chain)
  }
{{/aForm}}
{{#aList}}

  // Open{{Entite}}ListPageIn : afficher une page de la liste (fiche et formulaire gardés).
  // Déjà affichée : publier tout de suite ; sinon, ranger la demande.
  /**@stereotype InOut */
  open{{Entite}}ListPage(page: number, chain: EventChain): void {
    console.log(`[controller] open{{Entite}}ListPage : ${page}`)
    const current = this.current{{Entite}}Route()
    if (this.model.get{{Entite}}Route() !== null && current.page === page) {
      const message: Show{{Entite}}ListEventMessage = {
        page: page,
{{#aSearch}}
        filterId: current.filterId,
{{/aSearch}}
      }
      eventBus.publish(show{{Entite}}ListOut, message, chain)
      return
    }
    this.request{{Entite}}({ ...current, page: page }, chain)
  }
{{/aList}}
{{#aSearch}}

  // Open{{Entite}}ListFilterIn : appliquer un filtre enregistré à la liste (null : aucun),
  // à la première page (fiche et formulaire gardés). Déjà affiché : publier tout de suite ;
  // sinon, ranger la demande.
  /**@stereotype InOut */
  open{{Entite}}ListFilter(filterId: string | null, chain: EventChain): void {
    console.log(`[controller] open{{Entite}}ListFilter : ${filterId}`)
    const current = this.current{{Entite}}Route()
    if (
      this.model.get{{Entite}}Route() !== null &&
      current.page === 1 &&
      current.filterId === filterId
    ) {
      const message: Show{{Entite}}ListEventMessage = {
        page: 1,
        filterId: filterId,
      }
      eventBus.publish(show{{Entite}}ListOut, message, chain)
      return
    }
    this.request{{Entite}}({ ...current, page: 1, filterId: filterId }, chain)
  }

  // Add{{Entite}}SavedFilterIn : un filtre vient d'être enregistré ; il s'ajoute aux entrées du
  // menu. Ne publie pas.
  /**@stereotype In */
  add{{Entite}}SavedFilter({{entite}}SavedFilter: {{Entite}}SavedFilterEntry, _chain: EventChain): void {
    console.log(`[controller] add{{Entite}}SavedFilter : ${ {{entite}}SavedFilter.id }`)
    this.model.set{{Entite}}SavedFilters([...this.model.get{{Entite}}SavedFilters(), {{entite}}SavedFilter])
  }

  // load{{Entite}}SavedFilters (sans stéréotype) : chargement des filtres enregistrés de
  // {{Entite}}, appelé par le menu. Asynchrone : dépend de {{entite}}FilterApi.get{{Entite}}SavedFilters()
  // (GET /api/{{entites}}/filtres). Garde de convention : une seule fois, et pas de nouveau
  // après un échec. Échec publié sur load{{Entite}}SavedFiltersFailedOut { reason }.
  async load{{Entite}}SavedFilters(): Promise<void> {
    if (
      this.model.isLoad{{Entite}}SavedFiltersPending() ||
      this.model.is{{Entite}}SavedFiltersLoaded() ||
      this.model.getLoad{{Entite}}SavedFiltersError() !== null
    ) {
      return
    }
    const chain = eventBus.beginEventChain()
    console.log('[controller] load{{Entite}}SavedFilters')
    this.model.setLoad{{Entite}}SavedFiltersPending(true)
    this.model.setLoad{{Entite}}SavedFiltersError(null)
    let result: readonly {{Entite}}SavedFilterEntry[] | null = null
    let failure: string | null = null
    try {
      result = await {{entite}}FilterApi.get{{Entite}}SavedFilters()
    } catch (caught) {
      failure = reasonOf(caught)
    } finally {
      this.model.setLoad{{Entite}}SavedFiltersPending(false)
    }

    if (failure !== null) {
      this.model.setLoad{{Entite}}SavedFiltersError(failure)
      const failedMessage: Load{{Entite}}SavedFiltersFailedEventMessage = {
        reason: failure,
      }
      eventBus.publish(load{{Entite}}SavedFiltersFailedOut, failedMessage, chain)
      return
    }
    if (result === null) {
      return
    }

    this.model.set{{Entite}}SavedFilters(result)
    this.model.set{{Entite}}SavedFiltersLoaded(true)
  }
{{/aSearch}}
{{#aDetail}}

  // Open{{Entite}}In : ouvrir une fiche (le formulaire se ferme). Déjà ouverte : publier
  // tout de suite ; sinon, ranger la demande.
  /**@stereotype InOut */
  open{{Entite}}({{entite}}Id: string, chain: EventChain): void {
    console.log(`[controller] open{{Entite}} : ${{{entite}}Id}`)
    const current = this.current{{Entite}}Route()
    if (
      this.model.get{{Entite}}Route() !== null &&
      current.{{entite}}Id === {{entite}}Id &&
      current.{{entite}}Form === null
    ) {
      const message: Show{{Entite}}EventMessage = {
        {{entite}}Id: {{entite}}Id,
      }
      eventBus.publish(show{{Entite}}Out, message, chain)
      return
    }
    this.request{{Entite}}({ ...current, {{entite}}Id: {{entite}}Id, {{entite}}Form: null }, chain)
  }

  // Close{{Entite}}In : fermer la fiche de cette occurrence, si c'est elle qui est ouverte
  // (retour à la liste seule, page gardée).
  /**@stereotype InOut */
  close{{Entite}}({{entite}}Id: string, chain: EventChain): void {
    const current = this.current{{Entite}}Route()
    if (current.{{entite}}Id !== {{entite}}Id) {
      return
    }
    console.log(`[controller] close{{Entite}} : ${{{entite}}Id}`)
    this.request{{Entite}}({ ...current, {{entite}}Id: null, {{entite}}Form: null }, chain)
  }
{{/aDetail}}
{{#aForm}}

  // Open{{Entite}}FormIn : ouvrir le formulaire (null : création), à la place de la fiche.
  // Déjà ouvert : publier tout de suite ; sinon, ranger la demande.
  /**@stereotype InOut */
  open{{Entite}}Form({{entite}}Id: string | null, chain: EventChain): void {
    console.log(`[controller] open{{Entite}}Form : ${{{entite}}Id ?? '(création)'}`)
    const current = this.current{{Entite}}Route()
    const {{entite}}Form: {{Entite}}FormRoute = { {{entite}}Id: {{entite}}Id }
    if (
      this.model.get{{Entite}}Route() !== null &&
      isSame{{Entite}}Form(current.{{entite}}Form, {{entite}}Form)
    ) {
      const message: Show{{Entite}}FormEventMessage = {
        {{entite}}Form: {{entite}}Form,
      }
      eventBus.publish(show{{Entite}}FormOut, message, chain)
      return
    }
    this.request{{Entite}}({ ...current, {{entite}}Id: null, {{entite}}Form: {{entite}}Form }, chain)
  }

  // Close{{Entite}}FormIn : fermer le formulaire (retour à la liste seule, page gardée),
  // s'il est ouvert.
  /**@stereotype InOut */
  close{{Entite}}Form(chain: EventChain): void {
    const current = this.current{{Entite}}Route()
    if (current.{{entite}}Form === null) {
      return
    }
    console.log('[controller] close{{Entite}}Form')
    this.request{{Entite}}({ ...current, {{entite}}Id: null, {{entite}}Form: null }, chain)
  }
{{/aForm}}

  // La route courante de {{Entite}}, ou la route initiale hors de sa page.
  private current{{Entite}}Route(): {{Entite}}Route {
    return this.model.get{{Entite}}Route() ?? initial{{Entite}}Route
  }

  // Range une demande : la route demandée entière, et la chaîne.
  private request{{Entite}}(route: {{Entite}}Route, chain: EventChain): void {
    const request: {{Entite}}NavigationRequest = {
      route: route,
      chain: chain,
    }
    this.model.set{{Entite}}Request(request)
  }

  // Après qu'une part de l'adresse a changé : la demande est effacée si l'utilisateur a
  // navigué autrement (part non demandée), ou si l'adresse la montre entière.
  private settle{{Entite}}Request(requested: boolean): void {
    const request = this.model.get{{Entite}}Request()
    if (request === null) {
      return
    }
    if (!requested) {
      this.model.set{{Entite}}Request(null)
      return
    }
    if (isSame{{Entite}}Route(request.route, this.model.get{{Entite}}Route())) {
      this.model.set{{Entite}}Request(null)
    }
  }
{{/entitesDuDomaine}}
}
{{#entitesDuDomaine}}

// La route de {{Entite}} à l'arrivée sur sa page : première page, rien d'ouvert à côté.
const initial{{Entite}}Route: {{Entite}}Route = { page: 1, {{entite}}Id: null, {{entite}}Form: null{{#aSearch}}, filterId: null{{/aSearch}} }

// Vrai si deux formulaires (ou deux absences de formulaire) sont le même.
function isSame{{Entite}}Form(first: {{Entite}}FormRoute | null, second: {{Entite}}FormRoute | null): boolean {
  if (first === null || second === null) {
    return first === second
  }
  return first.{{entite}}Id === second.{{entite}}Id
}

// Vrai si la route affichée (null : hors de la page) est la route demandée.
function isSame{{Entite}}Route(requested: {{Entite}}Route, shown: {{Entite}}Route | null): boolean {
  if (shown === null) {
    return false
  }
  return (
    requested.page === shown.page &&
{{#aSearch}}
    requested.filterId === shown.filterId &&
{{/aSearch}}
    requested.{{entite}}Id === shown.{{entite}}Id &&
    isSame{{Entite}}Form(requested.{{entite}}Form, shown.{{entite}}Form)
  )
}
{{/entitesDuDomaine}}
{{#aRecherches}}

// La raison d'un échec, lisible par l'utilisateur. `caught` est de type `unknown`
// (JavaScript permet de lancer n'importe quoi).
function reasonOf(caught: unknown): string {
  if (caught instanceof Error) {
    return caught.message
  }
  return String(caught)
}
{{/aRecherches}}
{{/aEntites}}
