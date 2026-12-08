// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Outlet } from 'react-router'
{{#aList}}
import {
  {{EcranList}}View,
  {{ecranList}}Controller,
  {{ecranList}}Model,
} from '@{{domaine}}/features/{{EcranList}}/composition'
{{/aList}}
{{#aSearch}}
import {
  {{EcranSearch}}View,
  {{ecranSearch}}Controller,
  {{ecranSearch}}Model,
} from '@{{domaine}}/features/{{EcranSearch}}/composition'
{{/aSearch}}
import styles from './{{Entite}}Page.module.css'

{{#aList}}
// Page de {{Entite}} (/{{entites}}) : {{#aSearch}}la recherche au-dessus de {{/aSearch}}la liste, et à sa droite (<Outlet />) la fiche de la
// route enfant (le formulaire a sa propre page, qui prend tout l'espace de travail). Une
// page PLACE ses vues et leur INJECTE modèle et contrôleur ; elle ne relie rien (les
// bindings sont créés par App).
{{/aList}}
{{^aList}}
// Page de {{Entite}} (/{{entites}}) : l'entité n'a pas de liste ; seule la fiche de la route
// enfant (<Outlet />) est affichée. Une page PLACE ses vues et leur INJECTE modèle et
// contrôleur ; elle ne relie rien (les bindings sont créés par App).
{{/aList}}
export function {{Entite}}Page() {
  return (
    <div className={styles.page}>
{{#aList}}
      <div className={styles.list}>
{{#aSearch}}
        <{{EcranSearch}}View model={{{ecranSearch}}Model} controller={{{ecranSearch}}Controller} />
{{/aSearch}}
        <{{EcranList}}View model={{{ecranList}}Model} controller={{{ecranList}}Controller} />
      </div>
{{/aList}}
      <div className={styles.detail}>
        <Outlet />
      </div>
    </div>
  )
}
