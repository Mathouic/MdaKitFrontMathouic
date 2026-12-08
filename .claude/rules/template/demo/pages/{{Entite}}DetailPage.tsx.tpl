// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import {
  {{EcranDetail}}View,
  {{ecranDetail}}Controller,
  {{ecranDetail}}Model,
} from '@{{domaine}}/features/{{EcranDetail}}/composition'

// Page de la fiche de {{Entite}} (/{{entites}}/:{{entite}}Id), route enfant de la liste.
export function {{Entite}}DetailPage() {
  return <{{EcranDetail}}View model={{{ecranDetail}}Model} controller={{{ecranDetail}}Controller} />
}
