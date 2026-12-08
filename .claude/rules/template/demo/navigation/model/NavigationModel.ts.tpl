// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Observable } from '@platform/core/Observable'
import type { NavigationModelReader } from './NavigationModelReader'
{{#entitesDuDomaine}}
import type { {{Entite}}NavigationRequest } from './{{Entite}}NavigationRequest'
import type { {{Entite}}Route } from './{{Entite}}Route'
{{#aSearch}}
import type { {{Entite}}SavedFilterEntry } from './{{Entite}}SavedFilterEntry'
{{/aSearch}}
{{/entitesDuDomaine}}

// Modèle de la navigation de la démonstration : il PORTE la route affichée de chaque
{{^entitesDuDomaine}}
// entité et la demande en attente ; le contrôleur le modifie. Le domaine n'a encore aucune
// entité : le modèle est vide.
export class NavigationModel extends Observable implements NavigationModelReader {}
{{/entitesDuDomaine}}
{{#aEntites}}
// entité et la demande en attente ; le contrôleur le modifie.
export class NavigationModel extends Observable implements NavigationModelReader {
{{#entitesDuDomaine}}
  // La route de la page de {{Entite}}, ou null hors de cette page.
  private {{entite}}Route: {{Entite}}Route | null = null
  // La demande de navigation en attente pour {{Entite}}, ou null.
  private {{entite}}Request: {{Entite}}NavigationRequest | null = null
{{#aSearch}}
  // Les filtres enregistrés de {{Entite}} (entrées du menu).
  private {{entite}}SavedFilters: readonly {{Entite}}SavedFilterEntry[] = []
  // Vrai quand les filtres enregistrés de {{Entite}} sont arrivés du serveur.
  private {{entite}}SavedFiltersLoaded: boolean = false
  // Attribut déduit : attente de load{{Entite}}SavedFilters (R1).
  private load{{Entite}}SavedFiltersPending: boolean = false
  // Attribut déduit : raison du dernier échec de load{{Entite}}SavedFilters, ou null (R1).
  private load{{Entite}}SavedFiltersError: string | null = null
{{/aSearch}}
{{/entitesDuDomaine}}
{{#entitesDuDomaine}}

  get{{Entite}}Route(): {{Entite}}Route | null {
    return this.{{entite}}Route
  }

  set{{Entite}}Route({{entite}}Route: {{Entite}}Route | null): void {
    this.{{entite}}Route = {{entite}}Route
    this.notify()
  }

  get{{Entite}}Request(): {{Entite}}NavigationRequest | null {
    return this.{{entite}}Request
  }

  set{{Entite}}Request({{entite}}Request: {{Entite}}NavigationRequest | null): void {
    this.{{entite}}Request = {{entite}}Request
    this.notify()
  }
{{#aSearch}}

  get{{Entite}}SavedFilters(): readonly {{Entite}}SavedFilterEntry[] {
    return this.{{entite}}SavedFilters
  }

  set{{Entite}}SavedFilters({{entite}}SavedFilters: readonly {{Entite}}SavedFilterEntry[]): void {
    this.{{entite}}SavedFilters = {{entite}}SavedFilters
    this.notify()
  }

  is{{Entite}}SavedFiltersLoaded(): boolean {
    return this.{{entite}}SavedFiltersLoaded
  }

  set{{Entite}}SavedFiltersLoaded({{entite}}SavedFiltersLoaded: boolean): void {
    this.{{entite}}SavedFiltersLoaded = {{entite}}SavedFiltersLoaded
    this.notify()
  }

  isLoad{{Entite}}SavedFiltersPending(): boolean {
    return this.load{{Entite}}SavedFiltersPending
  }

  setLoad{{Entite}}SavedFiltersPending(load{{Entite}}SavedFiltersPending: boolean): void {
    this.load{{Entite}}SavedFiltersPending = load{{Entite}}SavedFiltersPending
    this.notify()
  }

  getLoad{{Entite}}SavedFiltersError(): string | null {
    return this.load{{Entite}}SavedFiltersError
  }

  setLoad{{Entite}}SavedFiltersError(load{{Entite}}SavedFiltersError: string | null): void {
    this.load{{Entite}}SavedFiltersError = load{{Entite}}SavedFiltersError
    this.notify()
  }
{{/aSearch}}
{{/entitesDuDomaine}}
}
{{/aEntites}}
