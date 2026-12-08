// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import {
  {{EcranForm}}View,
  {{ecranForm}}Controller,
  {{ecranForm}}Model,
} from '@{{domaine}}/features/{{EcranForm}}/composition'

// Page du formulaire de {{Entite}} (/{{entites}}/nouveau, /{{entites}}/:{{entite}}Id/modifier) : il
// prend tout l'espace de travail, à la place de la liste (route de premier niveau, pas une
// route enfant de la liste). Enregistrer ou annuler ramène à la liste et à la fiche.
export function {{Entite}}FormPage() {
  return <{{EcranForm}}View model={{{ecranForm}}Model} controller={{{ecranForm}}Controller} />
}
