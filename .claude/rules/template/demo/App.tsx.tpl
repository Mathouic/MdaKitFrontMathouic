// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { Route, Routes } from 'react-router'
{{#entitesDuDomaine}}
{{#aDetail}}
import { {{ecranDetail}}Controller } from '@{{domaine}}/features/{{EcranDetail}}/composition'
{{/aDetail}}
{{#aForm}}
import { {{ecranForm}}Controller } from '@{{domaine}}/features/{{EcranForm}}/composition'
{{/aForm}}
{{#aList}}
import { {{ecranList}}Controller } from '@{{domaine}}/features/{{EcranList}}/composition'
{{/aList}}
{{#aSearch}}
import { {{ecranSearch}}Controller } from '@{{domaine}}/features/{{EcranSearch}}/composition'
{{/aSearch}}
{{/entitesDuDomaine}}
{{#entitesDuDomaine}}
{{#aDetail}}
import { {{EcranDetail}}Binding as Navigation{{EcranDetail}}Binding } from './bindings/Navigation/{{EcranDetail}}Binding'
{{/aDetail}}
{{#aForm}}
import { {{EcranForm}}Binding as Navigation{{EcranForm}}Binding } from './bindings/Navigation/{{EcranForm}}Binding'
{{/aForm}}
{{#aList}}
import { {{EcranList}}Binding as Navigation{{EcranList}}Binding } from './bindings/Navigation/{{EcranList}}Binding'
{{/aList}}
{{#aSearch}}
import { {{EcranSearch}}Binding as Navigation{{EcranSearch}}Binding } from './bindings/Navigation/{{EcranSearch}}Binding'
{{/aSearch}}
{{/entitesDuDomaine}}
{{#entitesDuDomaine}}
{{#aDetail}}
import { NavigationBinding as {{EcranDetail}}NavigationBinding } from './bindings/{{EcranDetail}}/NavigationBinding'
{{/aDetail}}
{{#aForm}}
import { NavigationBinding as {{EcranForm}}NavigationBinding } from './bindings/{{EcranForm}}/NavigationBinding'
{{/aForm}}
{{#aList}}
import { NavigationBinding as {{EcranList}}NavigationBinding } from './bindings/{{EcranList}}/NavigationBinding'
{{/aList}}
{{#aListEtDetail}}
import { {{EcranDetail}}Binding as {{EcranList}}{{EcranDetail}}Binding } from './bindings/{{EcranList}}/{{EcranDetail}}Binding'
{{/aListEtDetail}}
{{#aListEtForm}}
import { {{EcranForm}}Binding as {{EcranList}}{{EcranForm}}Binding } from './bindings/{{EcranList}}/{{EcranForm}}Binding'
{{/aListEtForm}}
{{#aSearch}}
import { {{EcranSearch}}Binding as {{EcranList}}{{EcranSearch}}Binding } from './bindings/{{EcranList}}/{{EcranSearch}}Binding'
import { NavigationBinding as {{EcranSearch}}NavigationBinding } from './bindings/{{EcranSearch}}/NavigationBinding'
{{/aSearch}}
{{/entitesDuDomaine}}
import { AppLayout } from './layout/AppLayout'
{{^entitesDuDomaine}}
import { AppMenu, navigationController, navigationModel } from './navigation/composition'
import { homePath } from './navigation/menu'
{{/entitesDuDomaine}}
{{#aEntites}}
import {
  AppMenu,
{{#entitesDuDomaine}}
  {{Entite}}RouteObserver,
{{/entitesDuDomaine}}
  navigationController,
  navigationModel,
} from './navigation/composition'
import {
  homePath,
{{#entitesDuDomaine}}
{{#aForm}}
  {{entite}}EditPattern,
{{/aForm}}
  {{entite}}ListPath,
{{#aForm}}
  {{entite}}NewPath,
{{/aForm}}
{{#aDetail}}
  {{entite}}Pattern,
{{/aDetail}}
{{/entitesDuDomaine}}
} from './navigation/menu'
{{/aEntites}}
import { HomePage } from './pages/HomePage'
import { NotFoundPage } from './pages/NotFoundPage'
{{#entitesDuDomaine}}
{{#aDetail}}
import { {{Entite}}DetailPage } from './pages/{{Entite}}DetailPage'
{{/aDetail}}
{{#aForm}}
import { {{Entite}}FormPage } from './pages/{{Entite}}FormPage'
{{/aForm}}
import { {{Entite}}Page } from './pages/{{Entite}}Page'
{{/entitesDuDomaine}}

// La démonstration de l'équipe {{Domaine}} : ses fonctionnalités, générées depuis le PIM,
// assemblées par une petite application générée elle aussi (navigation, pages, routes,
{{^entitesDuDomaine}}
// bindings). Le domaine n'a encore aucune entité : seuls l'accueil et la page introuvable
// existent. Le skill refresh-front réécrit ce fichier d'après le PIM.
export default function App() {
  return (
    <AppLayout
      toolbar={<strong>Équipe {{Domaine}} · démonstration</strong>}
      menu={<AppMenu model={navigationModel} controller={navigationController} />}
    >
      <Routes>
        <Route path={homePath} element={<HomePage />} />
        <Route path="*" element={<NotFoundPage />} />
      </Routes>
    </AppLayout>
  )
}
{{/entitesDuDomaine}}
{{#aEntites}}
// bindings). Les fonctionnalités affichent elles-mêmes leurs échecs (R1).
//
// Les bindings (02-pim-vers-code, section 7.2) : les vues alimentent la navigation, la
// navigation alimente les vues ; un enregistrement ou une suppression rend la liste
// périmée{{#aRecherches}} ; une recherche filtre la liste, un filtre enregistré entre au menu{{/aRecherches}}.
{{#entitesDuDomaine}}
{{#aList}}
new Navigation{{EcranList}}Binding(navigationController)
{{/aList}}
{{#aDetail}}
new Navigation{{EcranDetail}}Binding(navigationController)
{{/aDetail}}
{{#aForm}}
new Navigation{{EcranForm}}Binding(navigationController)
{{/aForm}}
{{#aList}}
new {{EcranList}}NavigationBinding({{ecranList}}Controller)
{{/aList}}
{{#aListEtForm}}
new {{EcranList}}{{EcranForm}}Binding({{ecranList}}Controller)
{{/aListEtForm}}
{{#aListEtDetail}}
new {{EcranList}}{{EcranDetail}}Binding({{ecranList}}Controller)
{{/aListEtDetail}}
{{#aDetail}}
new {{EcranDetail}}NavigationBinding({{ecranDetail}}Controller)
{{/aDetail}}
{{#aForm}}
new {{EcranForm}}NavigationBinding({{ecranForm}}Controller)
{{/aForm}}
{{#aSearch}}
new Navigation{{EcranSearch}}Binding(navigationController)
new {{EcranList}}{{EcranSearch}}Binding({{ecranList}}Controller)
new {{EcranSearch}}NavigationBinding({{ecranSearch}}Controller)
{{/aSearch}}
{{/entitesDuDomaine}}

export default function App() {
  return (
    <>
{{#entitesDuDomaine}}
      <{{Entite}}RouteObserver model={navigationModel} controller={navigationController} />
{{/entitesDuDomaine}}
      <AppLayout
        toolbar={<strong>Équipe {{Domaine}} · démonstration</strong>}
        menu={<AppMenu model={navigationModel} controller={navigationController} />}
      >
        <Routes>
          <Route path={homePath} element={<HomePage />} />
{{#entitesDuDomaine}}
          {/* {{Entite}} : la liste, et la fiche à côté d'elle (route enfant). */}
          <Route path={{{entite}}ListPath} element={<{{Entite}}Page />}>
{{#aDetail}}
            <Route path={{{entite}}Pattern} element={<{{Entite}}DetailPage />} />
{{/aDetail}}
          </Route>
{{#aForm}}
          {/* {{Entite}} : le formulaire prend tout l'espace de travail, à la place de la liste. */}
          <Route path={{{entite}}NewPath} element={<{{Entite}}FormPage />} />
          <Route path={{{entite}}EditPattern} element={<{{Entite}}FormPage />} />
{{/aForm}}
{{/entitesDuDomaine}}
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </AppLayout>
    </>
  )
}
{{/aEntites}}
