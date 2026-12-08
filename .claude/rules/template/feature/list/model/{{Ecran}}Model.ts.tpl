// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Observable } from '@platform/core/Observable'
{{#aSearch}}
import type { {{Entite}}Criterion } from './{{Entite}}Criterion'
{{/aSearch}}
import type { {{Entite}}Item } from './{{Entite}}Item'
import type { {{Ecran}}ModelReader } from './{{Ecran}}ModelReader'

// Modèle de la liste {{Ecran}} (convention <<List>>, 05-vue-list, section 2) : il
// PORTE les données de la fonctionnalité, et rien d'autre. C'est le contrôleur
// (controller/{{Ecran}}Controller) qui le modifie. Il hérite d'Observable (core) : la
// vue s'y abonne (useObservable). Chaque modificateur (set…) prévient les abonnés : une
// modification, un notify().
// Les attributs « déduits » viennent des opérations asynchrones (attente et échec, R1).
export class {{Ecran}}Model extends Observable implements {{Ecran}}ModelReader {
  // Les lignes de la page affichée.
  private items: readonly {{Entite}}Item[] = []
  // Identité de la ligne mise en évidence (l'occurrence ouverte à côté de la liste), ou
  // null.
  private selectedId: string | null = null
  // La page affichée, à partir de 1.
  private page: number = 1
  // Le nombre de lignes par page : 5 par défaut, 10 ou 20 (gardé par preferenceStorage).
  private pageSize: number = 5
  // Le nombre de lignes, toutes pages confondues (réponse du serveur).
  private totalItems: number = 0
  // Le nombre de pages, au moins 1 (réponse du serveur).
  private totalPages: number = 1
{{#aSearch}}
  // Les critères de la dernière recherche ({{EcranSearch}}, 08-vue-search), copie propre à
  // la liste ; vide : aucun. Lus par load (R2).
  private criteria: readonly {{Entite}}Criterion[] = []
  // Le filtre enregistré appliqué (venu de l'adresse), ou null. Lu par load (R2).
  private filterId: string | null = null
{{/aSearch}}
  // Vrai quand la page est arrivée du serveur ; faux : « pas commencé » (la vue charge).
  private loaded: boolean = false
  // Attribut déduit `loadPending : Boolean`.
  // Attente de load (déduite : load dépend de {{entite}}Api.get{{Entite}}Page, R1).
  private loadPending: boolean = false
  // Attribut déduit `loadError : String [0..1]`.
  // Raison du dernier échec de load, ou null (déduite, R1).
  private loadError: string | null = null

  getItems(): readonly {{Entite}}Item[] {
    return this.items
  }

  setItems(items: readonly {{Entite}}Item[]): void {
    this.items = items
    this.notify()
  }

  getSelectedId(): string | null {
    return this.selectedId
  }

  setSelectedId(selectedId: string | null): void {
    this.selectedId = selectedId
    this.notify()
  }

  getPage(): number {
    return this.page
  }

  setPage(page: number): void {
    this.page = page
    this.notify()
  }

  getPageSize(): number {
    return this.pageSize
  }

  setPageSize(pageSize: number): void {
    this.pageSize = pageSize
    this.notify()
  }

  getTotalItems(): number {
    return this.totalItems
  }

  setTotalItems(totalItems: number): void {
    this.totalItems = totalItems
    this.notify()
  }

  getTotalPages(): number {
    return this.totalPages
  }

  setTotalPages(totalPages: number): void {
    this.totalPages = totalPages
    this.notify()
  }

{{#aSearch}}
  getCriteria(): readonly {{Entite}}Criterion[] {
    return this.criteria
  }

  setCriteria(criteria: readonly {{Entite}}Criterion[]): void {
    this.criteria = criteria
    this.notify()
  }

  getFilterId(): string | null {
    return this.filterId
  }

  setFilterId(filterId: string | null): void {
    this.filterId = filterId
    this.notify()
  }

{{/aSearch}}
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
}
