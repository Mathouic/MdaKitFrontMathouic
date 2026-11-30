{{! Corps complets des opérations de la liste (05-vue-list, section 3), produits à }}
{{! la première création puis jamais réécrits. Mêmes conditions que le cadre généré. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : les corps des opérations, la lecture de la taille de page gardée et la garde
// « déjà chargée » (R4). La partie générée est {{Ecran}}BaseController.ts, dont cette
// classe hérite.
import * as preferenceStorage from '../api/preferenceStorage'
import type { {{Entite}}PageDto } from '../api/{{Entite}}PageDto'
{{#aSearch}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
{{/aSearch}}
import type { {{Ecran}}Model } from '../model/{{Ecran}}Model'
import { {{Ecran}}BaseController } from './{{Ecran}}BaseController'

// Contrôleur de la liste {{Ecran}} : les corps des opérations, et une garde que le
// cadre ne porte pas (R4).
export class {{Ecran}}Controller extends {{Ecran}}BaseController {
  // Le contrôleur reçoit son modèle (injection, composition.tsx). Il y range aussitôt la
  // taille de page gardée par l'utilisateur, si le stockage du navigateur en a une : elle
  // est connue avant le premier chargement. Sinon, le modèle garde sa valeur par défaut.
  constructor(model: {{Ecran}}Model) {
    super(model)
    const storedPageSize = preferenceStorage.getPageSize()
    if (storedPageSize !== null) {
      this.model.setPageSize(storedPageSize)
    }
  }

  // R4 : la garde « déjà chargée ». La page n'est demandée au serveur qu'une fois
  // (StrictMode affiche la vue deux fois en développement), et pas de nouveau après un
  // échec (sinon la vue, qui recharge quand l'attente se termine, recommencerait sans
  // fin) : c'est une remise à « pas commencé » (page, taille{{#aDetailOuForm}}, refresh{{/aDetailOuForm}}) qui efface l'échec.
  override async load(): Promise<void> {
    if (this.model.isLoaded() || this.model.getLoadError() !== null) {
      return
    }
    await super.load()
  }

{{#aDetail}}
  // Un clic sur une ligne : elle est mise en évidence tout de suite (la liste marche
  // seule, sans binding) ; l'ouverture de la fiche revient à l'application.
  protected open{{Entite}}Body({{entite}}Id: string): void {
    this.model.setSelectedId({{entite}}Id)
  }

{{/aDetail}}
{{#aForm}}
  // « Nouveau » : rien à changer dans la liste ; la demande est publiée.
  protected new{{Entite}}Body(): void {}

{{/aForm}}
  // Une autre page : elle est rangée tout de suite et la liste recharge (vue
  // embarquable). La même page ne change rien.
  protected goToPageBody(page: number): void {
    if (page === this.model.getPage()) {
      return
    }
    this.model.setPage(page)
    this.markLoadNotStarted()
  }

  // Une autre taille (le cadre a écarté la même) : elle est gardée dans le stockage du
  // navigateur, et la liste revient à la première page (la page 3 de 5 lignes n'existe
  // pas forcément en 20).
  protected changePageSizeBody(pageSize: number): void {
    preferenceStorage.savePageSize(pageSize)
    this.model.setPageSize(pageSize)
    this.model.setPage(1)
    this.markLoadNotStarted()
  }

{{#aDetailOuForm}}
  // Un binding signale l'occurrence ouverte (ou aucune). L'identité est gardée même si
  // elle n'est pas (encore) dans la page : la ligne sera mise en évidence à son arrivée.
  protected select{{Entite}}Body({{entite}}Id: string | null): void {
    this.model.setSelectedId({{entite}}Id)
  }

{{/aDetailOuForm}}
  // L'adresse donne la page. La même page ne change rien : c'est le retour, par
  // l'adresse, d'une page demandée par la liste elle-même (goToPage).
  protected setPageBody(page: number): void {
    if (page === this.model.getPage()) {
      return
    }
    this.model.setPage(page)
    this.markLoadNotStarted()
  }

{{#aDetailOuForm}}
  // La liste est périmée : la vue la rechargera (page, taille et sélection gardées).
  protected refreshBody(): void {
    this.markLoadNotStarted()
  }

{{/aDetailOuForm}}
{{#aSearch}}
  // Les critères d'une recherche : ils remplacent le filtre enregistré, et la liste
  // revient à la première page, puis recharge.
  protected setCriteriaBody(criteria: readonly {{Entite}}Criterion[]): void {
    this.model.setCriteria(criteria)
    this.model.setFilterId(null)
    this.model.setPage(1)
    this.markLoadNotStarted()
  }

  // Un autre filtre enregistré (le cadre a écarté le même) : il remplace les critères en
  // cours, et la liste recharge (la page vient de l'adresse).
  protected setFilterIdBody(filterId: string | null): void {
    this.model.setFilterId(filterId)
    this.model.setCriteria([])
    this.markLoadNotStarted()
  }

{{/aSearch}}
  // La page est arrivée du serveur.
  protected loadBody(result: {{Entite}}PageDto): void {
    this.model.setItems(result.items)
    this.model.setTotalItems(result.totalItems)
    this.model.setTotalPages(Math.max(1, result.totalPages))
    this.model.setLoaded(true)
  }
}
