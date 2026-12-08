{{! Gabarit du modèle d'une fiche <<Detail>> (06-vue-detail, section 2, « Données ») : }}
{{! <entité>Id, <entité>, loaded, et les attributs déduits (R1) de load et de delete<Entité>. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Observable } from '@platform/core/Observable'
import type { {{Entite}} } from './{{Entite}}'
import type { {{Ecran}}ModelReader } from './{{Ecran}}ModelReader'

// Modèle de la fiche {{Ecran}} (convention <<Detail>>, 06-vue-detail, section 2) :
// il PORTE les données de la fonctionnalité, et rien d'autre. C'est le contrôleur
// (controller/{{Ecran}}Controller) qui le modifie. Il hérite d'Observable (core) : la
// vue s'y abonne (useObservable). Chaque modificateur (set…) prévient les abonnés.
// Les attributs « déduits » viennent des opérations asynchrones (attente et échec, R1).
export class {{Ecran}}Model extends Observable implements {{Ecran}}ModelReader {
  // L'occurrence demandée par set{{Entite}}Id, ou null. Lue par le cadre de load comme
  // paramètre de get{{Entite}} (R2).
  private {{entite}}Id: string | null = null
  // L'occurrence affichée, ou null (pas encore chargée, ou supprimée).
  private {{entite}}: {{Entite}} | null = null
  // Vrai quand la fiche est arrivée du serveur ; faux : « pas commencé » (la vue charge).
  private loaded: boolean = false
  // Attribut déduit `loadPending : Boolean`.
  // Attente de load (déduite : load dépend de {{entite}}Api.get{{Entite}}, R1).
  private loadPending: boolean = false
  // Attribut déduit `loadError : String [0..1]`.
  // Raison du dernier échec de load, ou null (déduite, R1).
  private loadError: string | null = null
  // Attribut déduit `delete{{Entite}}Pending : Boolean`.
  // Attente de delete{{Entite}} (déduite : delete{{Entite}} dépend de {{entite}}Api.delete{{Entite}},
  // R1).
  private delete{{Entite}}Pending: boolean = false
  // Attribut déduit `delete{{Entite}}Error : String [0..1]`.
  // Raison du dernier échec de delete{{Entite}}, ou null (déduite, R1).
  private delete{{Entite}}Error: string | null = null

  get{{Entite}}Id(): string | null {
    return this.{{entite}}Id
  }

  set{{Entite}}Id({{entite}}Id: string | null): void {
    this.{{entite}}Id = {{entite}}Id
    this.notify()
  }

  get{{Entite}}(): {{Entite}} | null {
    return this.{{entite}}
  }

  set{{Entite}}({{entite}}: {{Entite}} | null): void {
    this.{{entite}} = {{entite}}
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

  isDelete{{Entite}}Pending(): boolean {
    return this.delete{{Entite}}Pending
  }

  setDelete{{Entite}}Pending(delete{{Entite}}Pending: boolean): void {
    this.delete{{Entite}}Pending = delete{{Entite}}Pending
    this.notify()
  }

  getDelete{{Entite}}Error(): string | null {
    return this.delete{{Entite}}Error
  }

  setDelete{{Entite}}Error(delete{{Entite}}Error: string | null): void {
    this.delete{{Entite}}Error = delete{{Entite}}Error
    this.notify()
  }
}
