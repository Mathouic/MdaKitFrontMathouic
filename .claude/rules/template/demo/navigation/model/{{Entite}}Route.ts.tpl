// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { {{Entite}}FormRoute } from './{{Entite}}FormRoute'

// La route de la page de {{Entite}}, telle que la navigation la comprend : la page de la
// liste (1 quand l'adresse n'en dit rien), et ce qui est ouvert à côté : la fiche
// (`{{entite}}Id`), le formulaire (`{{entite}}Form`), ou rien (les deux à null).
{{#aSearch}}
// Avec une recherche : le filtre enregistré appliqué à la liste (`filterId`, paramètre
// `filtre` de l'adresse), ou null.
{{/aSearch}}
// Forme identique pour toute entité : un champ sans écran reste à sa valeur initiale.
export type {{Entite}}Route = {
  readonly page: number
  readonly {{entite}}Id: string | null
  readonly {{entite}}Form: {{Entite}}FormRoute | null
{{#aSearch}}
  readonly filterId: string | null
{{/aSearch}}
}
