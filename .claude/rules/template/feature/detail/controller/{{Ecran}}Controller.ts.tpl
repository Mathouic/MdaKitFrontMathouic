{{! Gabarit du contrôleur écrit à la main d'une fiche <<Detail>>, produit COMPLET à sa }}
{{! première création (skill refresh-front, section 6) : garde « déjà chargée » (R4) }}
{{! et corps des opérations ; le corps de edit<Entité> seulement si aForm. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : les corps des opérations et la garde « déjà chargée » (R4). La partie
// générée est {{Ecran}}BaseController.ts, dont cette classe hérite.
import type { {{Entite}} } from '../model/{{Entite}}'
import { {{Ecran}}BaseController } from './{{Ecran}}BaseController'

// Contrôleur de la fiche {{Ecran}} : les corps des opérations, et une garde que le
// cadre ne porte pas (R4).
export class {{Ecran}}Controller extends {{Ecran}}BaseController {
  // R4 : la garde « déjà chargée » (et « pas de nouvel essai après un échec » : c'est
  // set{{Entite}}Id qui efface l'échec).
  override async load(): Promise<void> {
    if (this.model.isLoaded() || this.model.getLoadError() !== null) {
      return
    }
    await super.load()
  }

  // L'occurrence à afficher (null : aucune). TOUJOURS « pas commencé », même pour
  // l'occurrence déjà affichée : la fiche est relue après un enregistrement.
  protected set{{Entite}}IdBody({{entite}}Id: string | null): void {
    this.model.set{{Entite}}Id({{entite}}Id)
    this.model.set{{Entite}}(null)
    this.model.setDelete{{Entite}}Error(null)
    this.markLoadNotStarted()
  }

{{#aForm}}
  // « Modifier » : rien à changer dans la fiche ; la demande est publiée.
  protected edit{{Entite}}Body(_{{entite}}Id: string): void {}

{{/aForm}}
  // L'occurrence est supprimée côté serveur : la fiche n'a plus rien à montrer. Un binding
  // la fermera ; posée seule, la vue dit « supprimé ».
  protected delete{{Entite}}Body(_{{entite}}Id: string): void {
    this.model.set{{Entite}}(null)
    this.model.setLoaded(true)
  }

  // La fiche est arrivée du serveur (une réponse périmée a déjà été écartée par le cadre).
  protected loadBody(result: {{Entite}}): void {
    this.model.set{{Entite}}(result)
    this.model.setLoaded(true)
  }
}
