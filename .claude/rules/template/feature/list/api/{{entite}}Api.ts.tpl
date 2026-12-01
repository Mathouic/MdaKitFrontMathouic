{{! ApiProxy de la liste : une seule requête, la page (02-pim-vers-code, section 8). }}
{{! VITE_CATALOG_API_URL est le nom FIXE de la variable d'adresse : il est déclaré par }}
{{! src/env.d.ts et demo/.env du projet (skill refresh-front), pour tous les domaines. }}
{{! Ce n'est pas le nom du domaine : il ne se paramètre pas. Les noms locaux (apiUrl, }}
{{! apiEndpoint, pageDto) sont génériques : un nom tiré du domaine ou de l'entité ne }}
{{! dirait rien de plus, et pageDto évite la suite d'accolades de ${…} devant une balise. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : l'ApiProxy de la liste {{Ecran}}, chemins de la convention REST
// (02-pim-vers-code, section 8). Seul point d'accès au back-end de la fonctionnalité,
// appelé par son contrôleur seul. La lecture de l'adresse et la fonction `send` sont une
// COPIE par fonctionnalité.
// Module de fonctions, importé par espace de noms (`import * as {{entite}}Api`).
{{#aSearch}}
import type { {{Entite}}Criterion } from '../model/{{Entite}}Criterion'
{{/aSearch}}
import { errorOf, unreachableError } from './ApiError'
import type { {{Entite}}PageDto } from './{{Entite}}PageDto'

// Adresse de l'API : lue dans la configuration de Vite (.env de l'APPLICATION qui
// assemble la fonctionnalité, ou .env.local), jamais écrite ici.
const apiUrl = import.meta.env.VITE_CATALOG_API_URL

// Chemin de la ressource « {{entites}} ».
const {{entites}}Path = '/api/{{entites}}'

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
{{#aSearch}}
// `body` (facultatif) : un objet, envoyé en JSON.
{{/aSearch}}
async function send(url: string, method: string{{#aSearch}}, body?: object{{/aSearch}}): Promise<Response> {
  console.log(`[api] ${method} ${url}`)

{{^aSearch}}
  let response: Response
  try {
    response = await fetch(url, { method: method })
{{/aSearch}}
{{#aSearch}}
  const init: RequestInit = { method: method }
  if (body !== undefined) {
    init.headers = { 'Content-Type': 'application/json' }
    init.body = JSON.stringify(body)
  }

  let response: Response
  try {
    response = await fetch(url, init)
{{/aSearch}}
  } catch {
    console.log('[api] réponse : aucune')
    throw unreachableError()
  }

  if (!response.ok) {
    throw await errorOf(response)
  }
  return response
}

{{#aSearch}}
// Ce que la liste envoie pour une page filtrée : le filtre enregistré appliqué (null :
// aucun) et les critères d'une recherche (vide : aucun).
type {{Entite}}SearchDto = {
  readonly filterId: string | null
  readonly criteria: readonly {{Entite}}Criterion[]
}

// Une page de la liste, filtrée (08-vue-search, section 8) :
// POST /api/{{entites}}/recherche?page={n}&taille={t}, corps { filterId, criteria } (page à
// partir de 1). Réponse : { items: [{ {{#attributs}}{{#identite}}id{{/identite}}{{^identite}}{{nom}}{{/identite}}{{^dernier}}, {{/dernier}}{{/attributs}} }], page, size, totalItems, totalPages } ;
// une donnée d'une autre entité est calculée par le serveur. 400 si la page, la taille ou
// un critère est refusé ; 404 si le filtre enregistré est inconnu.
export async function get{{Entite}}Page(
  page: number,
  pageSize: number,
  filterId: string | null,
  criteria: readonly {{Entite}}Criterion[],
): Promise<{{Entite}}PageDto> {
  const searchParams = new URLSearchParams()
  searchParams.set('page', String(page))
  searchParams.set('taille', String(pageSize))
  const url = apiEndpoint({{entites}}Path + '/recherche?' + searchParams.toString())
  const search: {{Entite}}SearchDto = {
    filterId: filterId,
    criteria: criteria,
  }
  const response = await send(url, 'POST', search)
  const pageDto: {{Entite}}PageDto = await response.json()
  console.log(
    `[api] réponse : page ${pageDto.page} sur ${pageDto.totalPages}, ` +
      `${pageDto.items.length} lignes sur ${pageDto.totalItems}`,
  )
  return pageDto
}
{{/aSearch}}
{{^aSearch}}
// Une page de la liste : GET /api/{{entites}}?page={n}&taille={t} (page à partir de 1).
// Réponse : { items: [{ {{#attributs}}{{#identite}}id{{/identite}}{{^identite}}{{nom}}{{/identite}}{{^dernier}}, {{/dernier}}{{/attributs}} }], page, size, totalItems, totalPages } ;
// une donnée d'une autre entité est calculée par le serveur. 400 si la page ou la taille
// est inférieure à 1.
export async function get{{Entite}}Page(page: number, pageSize: number): Promise<{{Entite}}PageDto> {
  const searchParams = new URLSearchParams()
  searchParams.set('page', String(page))
  searchParams.set('taille', String(pageSize))
  const url = apiEndpoint({{entites}}Path + '?' + searchParams.toString())
  const response = await send(url, 'GET')
  const pageDto: {{Entite}}PageDto = await response.json()
  console.log(
    `[api] réponse : page ${pageDto.page} sur ${pageDto.totalPages}, ` +
      `${pageDto.items.length} lignes sur ${pageDto.totalItems}`,
  )
  return pageDto
}
{{/aSearch}}
