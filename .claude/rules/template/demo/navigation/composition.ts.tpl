// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { NavigationController } from './controller/NavigationController'
import { NavigationModel } from './model/NavigationModel'

// Ce que App assemble de la navigation : ses vues, et les instances uniques de son modèle
// et de son contrôleur (<<Global>>).
export { AppMenu } from './components/AppMenu'
{{#entitesDuDomaine}}
export { {{Entite}}RouteObserver } from './components/{{Entite}}RouteObserver'
{{/entitesDuDomaine}}

export const navigationModel: NavigationModel = new NavigationModel()
export const navigationController: NavigationController = new NavigationController(
  navigationModel,
)
