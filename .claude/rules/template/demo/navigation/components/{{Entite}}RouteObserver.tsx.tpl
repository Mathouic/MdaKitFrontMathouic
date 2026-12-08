// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { useEffect } from 'react'
import { useMatch, useNavigate{{#aList}}, useSearchParams{{/aList}} } from 'react-router'
import { useObservable } from '@platform/core/useObservable'
import type { NavigationController } from '../controller/NavigationController'
import {
{{#aSearch}}
  filterFromParam,
  filterParam,
{{/aSearch}}
{{#aList}}
  pageFromParam,
  pageParam,
{{/aList}}
{{#aForm}}
  {{entite}}EditPattern,
{{/aForm}}
{{#aDetailOuForm}}
  {{entite}}IdParam,
{{/aDetailOuForm}}
  {{entite}}ListPath,
{{#aForm}}
  {{entite}}NewPath,
{{/aForm}}
{{#aDetail}}
  {{entite}}Pattern,
{{/aDetail}}
  {{entite}}RoutePath,
} from '../menu'
import type { NavigationModelReader } from '../model/NavigationModelReader'

type {{Entite}}RouteObserverProps = {
  readonly model: NavigationModelReader
  readonly controller: NavigationController
}

// La vue de la navigation pour {{Entite}} : elle n'affiche rien ; elle LIT l'adresse et la
// signale au contrôleur, et PORTE dans l'adresse les demandes que le contrôleur range dans
// le modèle. Placée par App hors des routes : elle observe l'adresse sur toutes les pages.
export function {{Entite}}RouteObserver({ model, controller }: {{Entite}}RouteObserverProps) {
  useObservable(model)
  const navigate = useNavigate()
{{#aList}}
  const [searchParams] = useSearchParams()
{{/aList}}

  const listMatch = useMatch({{entite}}ListPath)
{{#aDetail}}
  const detailMatch = useMatch({{entite}}Pattern)
{{/aDetail}}
{{#aForm}}
  const newMatch = useMatch({{entite}}NewPath)
  const editMatch = useMatch({{entite}}EditPattern)
{{/aForm}}

  // Vrai sur la page de {{Entite}}, avec ou sans fiche ou formulaire.
  const onPage = listMatch !== null{{#aDetail}} || detailMatch !== null{{/aDetail}}{{#aForm}} || newMatch !== null || editMatch !== null{{/aForm}}
{{#aList}}
  // La page de la liste, validée.
  const page = pageFromParam(searchParams.get(pageParam))
{{/aList}}
{{#aSearch}}
  // Le filtre enregistré appliqué à la liste, ou null.
  const filterId = filterFromParam(searchParams.get(filterParam))
{{/aSearch}}
{{^aList}}
  // Sans liste, la route reste à la première page.
  const page = 1
{{/aList}}
{{#aDetail}}
{{#aForm}}
  // La fiche. « /{{entites}}/nouveau » correspond aussi au modèle de la fiche : ce n'en est
  // pas une (condition `newMatch === null`).
  let {{entite}}Id: string | null = null
  if (detailMatch !== null && newMatch === null) {
{{/aForm}}
{{^aForm}}
  // La fiche.
  let {{entite}}Id: string | null = null
  if (detailMatch !== null) {
{{/aForm}}
    {{entite}}Id = detailMatch.params[{{entite}}IdParam] ?? null
  }
{{/aDetail}}
{{#aForm}}
  // Le formulaire : ouvert ou non, et pour quelle occurrence (null : création).
  const formOpen = newMatch !== null || editMatch !== null
  let form{{Entite}}Id: string | null = null
  if (editMatch !== null) {
    form{{Entite}}Id = editMatch.params[{{entite}}IdParam] ?? null
  }
{{/aForm}}

{{! Effets dans cet ordre : page, liste, fiche, formulaire, demande. React les exécute dans l'ordre ; show-Page doit précéder les autres. }}
  useEffect(
    function signal{{Entite}}Page() {
      if (onPage) {
        controller.show{{Entite}}Page()
      } else {
        controller.leave{{Entite}}Page()
      }
    },
    [controller, onPage],
  )
{{#aList}}

  useEffect(
    function signal{{Entite}}ListRoute() {
      if (onPage) {
        controller.show{{Entite}}List(page{{#aSearch}}, filterId{{/aSearch}})
      }
    },
    [controller, onPage, page{{#aSearch}}, filterId{{/aSearch}}],
  )
{{/aList}}
{{#aDetail}}

  useEffect(
    function signal{{Entite}}Route() {
      if (onPage) {
        controller.show{{Entite}}({{entite}}Id)
      }
    },
    [controller, onPage, {{entite}}Id],
  )
{{/aDetail}}
{{#aForm}}

  useEffect(
    function signal{{Entite}}FormRoute() {
      if (!onPage) {
        return
      }
      if (formOpen) {
        controller.show{{Entite}}Form({ {{entite}}Id: form{{Entite}}Id })
      } else {
        controller.show{{Entite}}Form(null)
      }
    },
    [controller, onPage, formOpen, form{{Entite}}Id],
  )
{{/aForm}}

  const request = model.get{{Entite}}Request()

  // Porter la demande dans l'adresse, sauf si l'adresse la montre déjà (`navigate`
  // change d'identité à chaque changement d'adresse).
  useEffect(
    function follow{{Entite}}Request() {
      if (request === null) {
        return
      }
      const route = request.route
{{#aDetailOuForm}}
      let shown = onPage && route.page === page{{#aSearch}} && route.filterId === filterId{{/aSearch}}
{{/aDetailOuForm}}
{{^aDetailOuForm}}
      const shown = onPage && route.page === page{{#aSearch}} && route.filterId === filterId{{/aSearch}}
{{/aDetailOuForm}}
{{#aDetail}}
      shown = shown && route.{{entite}}Id === {{entite}}Id
{{/aDetail}}
{{#aForm}}
      if (route.{{entite}}Form === null) {
        shown = shown && !formOpen
      } else {
        shown = shown && formOpen && route.{{entite}}Form.{{entite}}Id === form{{Entite}}Id
      }
{{/aForm}}
      if (shown) {
        return
      }
      navigate({{entite}}RoutePath(route))
    },
    [navigate, request, onPage, page{{#aSearch}}, filterId{{/aSearch}}{{#aDetail}}, {{entite}}Id{{/aDetail}}{{#aForm}}, formOpen, form{{Entite}}Id{{/aForm}}],
  )

  return null
}
