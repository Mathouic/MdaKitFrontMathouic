// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : l'ApiProxy de la recherche {{Ecran}}, chemins de la convention REST
// (02-pim-vers-code, section 8 ; 08-vue-search, section 8). Seul point d'accès au back-end
// de la fonctionnalité, appelé par son contrôleur seul : il enregistre et lit les filtres
// de {{Entite}}{{#referencesDistinctes}}{{#dernier}}, et lit les options des combobox de recherche{{/dernier}}{{/referencesDistinctes}}. Le domaine ne dépend
// d'aucun autre domaine. La lecture de l'adresse et la fonction `send` sont une COPIE par
// fonctionnalité.
// Module de fonctions, importé par espace de noms (`import * as {{entite}}Api`).
{{! VITE_CATALOG_API_URL : nom fixé par src/env.d.ts du projet (refresh-front), le même pour tous les domaines ; ce n'est pas le nom du domaine. }}
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
import type { {{Entite}}SavedFilter } from '../model/{{Entite}}SavedFilter'
import { errorOf, unreachableError } from './ApiError'

// Adresse de l'API : lue dans la configuration de Vite (.env de l'APPLICATION qui
// assemble la fonctionnalité, ou .env.local), jamais écrite ici.
const apiUrl = import.meta.env.VITE_CATALOG_API_URL

// Chemin des filtres enregistrés de « {{entites}} ».
const filtersPath = '/api/{{entites}}/filtres'

{{#referencesDistinctes}}
// Chemin de la ressource « {{references}} » (options de la combobox).
const {{references}}Path = '/api/{{references}}'

{{/referencesDistinctes}}
// Ce que la recherche envoie pour enregistrer un filtre : son nom et ses critères. Sans
// identité : le serveur la donne.
type {{Entite}}FilterInputDto = {
  readonly name: string
  readonly criteria: readonly {{Entite}}Criterion[]
}

// Construit l'URL complète d'un chemin de l'API (un « / » final de l'adresse est retiré ;
// un chemin dans l'adresse est gardé).
function apiEndpoint(path: string) {
  if (!apiUrl) {
    throw new Error(
      "VITE_CATALOG_API_URL est absente de la configuration (fichier .env de l'application).",
    )
  }
  let baseUrl = apiUrl
  if (baseUrl.endsWith('/')) {
    baseUrl = baseUrl.slice(0, -1)
  }
  return baseUrl + path
}

// Envoie une requête HTTP à l'API et renvoie sa réponse, ou lance un ApiError
// (13-exceptions, section 5) : unreachableError() quand aucune réponse n'arrive (serveur
// arrêté, CORS) ; errorOf(response) pour un code hors de 200 à 299 (catégorie par famille
// de statut, erreurs par champ, référence d'une panne), lu dans le corps d'erreur.
// `body` (facultatif) : un objet, envoyé en JSON.
async function send(url: string, method: string, body?: object): Promise<Response> {
  console.log(`[api] ${method} ${url}`)

  const init: RequestInit = { method: method }
  if (body !== undefined) {
    init.headers = { 'Content-Type': 'application/json' }
    init.body = JSON.stringify(body)
  }

  let response: Response
  try {
    response = await fetch(url, init)
  } catch {
    console.log('[api] réponse : aucune')
    throw unreachableError()
  }

  if (!response.ok) {
    throw await errorOf(response)
  }
  return response
}

// Enregistre un filtre : POST /api/{{entites}}/filtres, corps { name, criteria } ; réponse 201
// et { id, name, criteria } ; 400 si un critère est refusé.
export async function save{{Entite}}Filter(
  filterName: string,
  criteria: readonly {{Entite}}Criterion[],
): Promise<{{Entite}}SavedFilter> {
  const input: {{Entite}}FilterInputDto = {
    name: filterName,
    criteria: criteria,
  }
  const response = await send(apiEndpoint(filtersPath), 'POST', input)
  const savedFilter: {{Entite}}SavedFilter = await response.json()
  console.log(`[api] réponse : filtre ${savedFilter.id} enregistré`)
  return savedFilter
}

// Un filtre enregistré : GET /api/{{entites}}/filtres/{id} ; réponse { id, name, criteria } ;
// 404 s'il est inconnu. `encodeURIComponent` protège l'URL (l'identité vient de l'adresse
// de la page).
export async function get{{Entite}}Filter(filterId: string): Promise<{{Entite}}SavedFilter> {
  const url = apiEndpoint(filtersPath + '/' + encodeURIComponent(filterId))
  const response = await send(url, 'GET')
  const savedFilter: {{Entite}}SavedFilter = await response.json()
  console.log(`[api] réponse : filtre ${savedFilter.id}, ${savedFilter.criteria.length} critères`)
  return savedFilter
}
{{#referencesDistinctes}}

// Les options des combobox de recherche {{Reference}} : GET /api/{{references}} (liste
// complète, non paginée). Copie anti-corruption : seuls l'identité et le libellé sont
// gardés.
export async function get{{Reference}}Options(): Promise<readonly {{Reference}}Option[]> {
  const response = await send(apiEndpoint({{references}}Path), 'GET')
  const {{references}}: { readonly id: string; readonly {{libelleReference}}: string }[] = await response.json()
  const {{reference}}Options: {{Reference}}Option[] = []
  for (const {{reference}} of {{references}}) {
    {{reference}}Options.push({ id: {{reference}}.id, {{libelleReference}}: {{reference}}.{{libelleReference}} })
  }
  console.log(`[api] réponse : ${ {{reference}}Options.length } options de {{Reference}}`)
  return {{reference}}Options
}
{{/referencesDistinctes}}
