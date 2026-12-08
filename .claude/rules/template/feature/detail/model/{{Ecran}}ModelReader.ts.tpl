{{! Gabarit de l'interface de lecture du modèle d'une fiche <<Detail>> : un accesseur par }}
{{! attribut du modèle, aucun modificateur. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { ObservableReader } from '@platform/core/Observable'
import type { {{Entite}} } from './{{Entite}}'

// Ce que la VUE voit de son modèle : un accesseur par attribut, et l'abonnement
// (ObservableReader). Aucun modificateur : la vue ne peut que lire le modèle.
export interface {{Ecran}}ModelReader extends ObservableReader {
  get{{Entite}}Id(): string | null
  get{{Entite}}(): {{Entite}} | null
  isLoaded(): boolean
  isLoadPending(): boolean
  getLoadError(): string | null
  isDelete{{Entite}}Pending(): boolean
  getDelete{{Entite}}Error(): string | null
}
