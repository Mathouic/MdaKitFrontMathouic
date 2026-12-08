// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'
import type { {{Entite}}Route } from './{{Entite}}Route'

// Une demande de navigation en attente : un binding a demandé une route de {{Entite}},
// mais l'adresse n'a pas encore changé. La route demandée ENTIÈRE et sa chaîne : la
// vue ({{Entite}}RouteObserver) change l'adresse, puis le contrôleur publie avec cette
// chaîne (la chaîne traverse le changement d'adresse).
export type {{Entite}}NavigationRequest = {
  readonly route: {{Entite}}Route
  readonly chain: EventChain
}
