// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// Les adresses (chemins) des pages de la démonstration, et les entrées du menu. Chaque
// chemin n'est écrit qu'ici : App les donne à ses routes, la navigation à ses liens.
{{^entitesDuDomaine}}
// Le domaine n'a encore aucune entité : seul l'accueil existe.
{{/entitesDuDomaine}}
{{#entitesDuDomaine}}
import type { {{Entite}}Route } from './model/{{Entite}}Route'
{{/entitesDuDomaine}}

// Page d'accueil : la racine du site.
export const homePath = '/'

{{#aRecherches}}
// Paramètre de recherche du filtre enregistré appliqué à une liste (?filtre=42), avec une
// recherche (08-vue-search, section 7). Absent : aucun filtre.
export const filterParam = 'filtre'

// Le filtre enregistré lu dans l'adresse : absent ou vide, aucun.
export function filterFromParam(value: string | null): string | null {
  if (value === null || value === '') {
    return null
  }
  return value
}

{{/aRecherches}}
// Paramètre de recherche de la page d'une liste, à partir de 1 (?page=2 dans l'adresse).
// Absent pour la première page : l'adresse reste courte.
export const pageParam = 'page'

// La page lue dans l'adresse. La navigation VALIDE son adresse : un paramètre absent, qui
// n'est pas un entier, ou inférieur à 1 donne la première page.
export function pageFromParam(value: string | null): number {
  if (value === null) {
    return 1
  }
  const page = Number(value)
  if (!Number.isSafeInteger(page) || page < 1) {
    return 1
  }
  return page
}

{{#entitesDuDomaine}}
// {{Entite}} : la liste (/{{entites}}), la fiche (/{{entites}}/:{{entite}}Id), le formulaire d'une
// nouvelle occurrence (/{{entites}}/nouveau, segment fixe préféré par React Router au
// paramètre de la fiche) et celui d'une modification (/{{entites}}/:{{entite}}Id/modifier).
export const {{entite}}ListPath = '/{{entites}}'
export const {{entite}}IdParam = '{{entite}}Id'
export const {{entite}}Pattern = {{entite}}ListPath + '/:' + {{entite}}IdParam
export const {{entite}}NewPath = {{entite}}ListPath + '/nouveau'
export const {{entite}}EditPattern = {{entite}}Pattern + '/modifier'

// Le chemin d'une route de {{Entite}} : le formulaire, sinon la fiche, sinon la liste
// seule ; la page de la liste en paramètre de recherche, sauf la première{{#aSearch}} ; le filtre
// enregistré appliqué, s'il y en a un{{/aSearch}}.
// `encodeURIComponent` protège l'identifiant ; `URLSearchParams` la partie après « ? ».
export function {{entite}}RoutePath(route: {{Entite}}Route): string {
  let path = {{entite}}ListPath
  const form = route.{{entite}}Form
  if (form !== null && form.{{entite}}Id === null) {
    path = {{entite}}NewPath
  } else if (form !== null && form.{{entite}}Id !== null) {
    path = path + '/' + encodeURIComponent(form.{{entite}}Id) + '/modifier'
  } else if (route.{{entite}}Id !== null) {
    path = path + '/' + encodeURIComponent(route.{{entite}}Id)
  }
{{^aSearch}}
  if (route.page !== 1) {
    const searchParams = new URLSearchParams()
    searchParams.set(pageParam, String(route.page))
    path = path + '?' + searchParams.toString()
  }
{{/aSearch}}
{{#aSearch}}
  const searchParams = new URLSearchParams()
  if (route.page !== 1) {
    searchParams.set(pageParam, String(route.page))
  }
  if (route.filterId !== null) {
    searchParams.set(filterParam, route.filterId)
  }
  if (searchParams.toString() !== '') {
    path = path + '?' + searchParams.toString()
  }
{{/aSearch}}
  return path
}
{{#aSearch}}

// Le chemin de la liste de {{Entite}} filtrée par un filtre enregistré (première page) :
// une entrée du menu.
export function {{entite}}FilterPath(filterId: string): string {
  const searchParams = new URLSearchParams()
  searchParams.set(filterParam, filterId)
  return {{entite}}ListPath + '?' + searchParams.toString()
}
{{/aSearch}}

{{/entitesDuDomaine}}
// Une entrée du menu : son libellé et le chemin de sa page{{#aRecherches}} ; `entity` : l'entité dont
// les filtres enregistrés s'affichent sous l'entrée (une entité qui a une recherche), ou
// null{{/aRecherches}}.
export type MenuEntry = {
  readonly label: string
  readonly path: string
{{#aRecherches}}
  readonly entity: string | null
{{/aRecherches}}
}

// Un groupe d'entrées, sous un titre (`null` : sans titre).
export type MenuGroup = {
  readonly title: string | null
  readonly entries: readonly MenuEntry[]
}

// Le menu de la démonstration : l'accueil, puis une entrée par entité du domaine. Le
// menu est de la DONNÉE : AppMenu l'affiche sans le connaître.
{{! Libelle est écrit entre apostrophes : le générateur y échappe chaque apostrophe (\'). }}
export const menuGroups: readonly MenuGroup[] = [
  {
    title: null,
    entries: [{ label: 'Accueil', path: homePath{{#aRecherches}}, entity: null{{/aRecherches}} }],
  },
{{#aEntites}}
  {
    title: 'Équipe {{Domaine}}',
    entries: [
{{#entitesDuDomaine}}
      { label: '{{Libelle}}', path: {{entite}}ListPath{{#aRecherches}}, entity: {{#aSearch}}'{{entite}}'{{/aSearch}}{{^aSearch}}null{{/aSearch}}{{/aRecherches}} },
{{/entitesDuDomaine}}
    ],
  },
{{/aEntites}}
]
