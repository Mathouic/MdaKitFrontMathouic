{{! Gabarit du point d'assemblage d'une fiche <<Detail>> : la vue protégée, le modèle et le }}
{{! contrôleur uniques. Seuls App et les pages de l'application l'importent. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { ViewErrorBoundary } from '@platform/ui/ViewErrorBoundary'
import {
  {{Ecran}}View as Bare{{Ecran}}View,
  type {{Ecran}}ViewProps,
} from './components/{{Ecran}}View'
import { {{Ecran}}Controller } from './controller/{{Ecran}}Controller'
import { {{Ecran}}Model } from './model/{{Ecran}}Model'

// Ce que l'APPLICATION assemble de {{Ecran}} : la vue, et les instances uniques de
// son modèle et de son contrôleur, créées ici une fois, au chargement du module
// (<<Global>>) : d'abord le modèle, puis le contrôleur (la classe écrite à la main), qui
// le reçoit. Seuls App et les pages ont le droit d'importer ce fichier (règle
// `composition`).

// La vue publiée est PROTÉGÉE par une limite d'erreur (ViewErrorBoundary de la
// plateforme) : un défaut pendant son affichage ne remplace qu'elle par un message, le
// reste de l'application continue. Pour l'application, rien ne change : même nom, mêmes
// props.
export function {{Ecran}}View(props: {{Ecran}}ViewProps) {
  return (
    <ViewErrorBoundary viewName="{{Ecran}}View">
      <Bare{{Ecran}}View {...props} />
    </ViewErrorBoundary>
  )
}

export const {{ecran}}Model: {{Ecran}}Model = new {{Ecran}}Model()
export const {{ecran}}Controller: {{Ecran}}Controller = new {{Ecran}}Controller(
  {{ecran}}Model,
)
