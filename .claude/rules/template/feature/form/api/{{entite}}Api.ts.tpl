// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : l'ApiProxy du formulaire {{Ecran}}, chemins de la convention REST
// (02-pim-vers-code, section 8). Seul point d'accès au back-end de la fonctionnalité,
// appelé par son contrôleur seul.{{#referencesDistinctes}} Il lit aussi les options de la référence {{Reference}}
// (combobox).{{/referencesDistinctes}} Le domaine ne dépend d'aucun autre domaine. La lecture de l'adresse et
// la fonction `send` sont une COPIE par fonctionnalité.
// Module de fonctions, importé par espace de noms (`import * as {{entite}}Api`).
{{! VITE_CATALOG_API_URL : nom fixé par src/env.d.ts du projet (refresh-front), le même pour tous les domaines ; ce n'est pas le nom du domaine. }}
{{#referencesDistinctes}}
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
{{/referencesDistinctes}}
import type { {{Entite}} } from '../model/{{Entite}}'
{{#listesEditables}}
import type { {{Partie}} } from '../model/{{Partie}}'
{{/listesEditables}}
{{#cartouches}}
import type { {{Partie}} } from '../model/{{Partie}}'
{{/cartouches}}

// Adresse de l'API : lue dans la configuration de Vite (.env de l'APPLICATION qui
// assemble la fonctionnalité, ou .env.local), jamais écrite ici.
const apiUrl = import.meta.env.VITE_CATALOG_API_URL

// Chemin de la ressource « {{entites}} ».
const {{entites}}Path = '/api/{{entites}}'

{{#referencesDistinctes}}
// Chemin de la ressource « {{references}} » (options de la combobox).
const {{references}}Path = '/api/{{references}}'

{{/referencesDistinctes}}
// Ce que le formulaire envoie pour créer ou modifier une occurrence : un champ par
// attribut du niveau 1, `<rôle>Id` par agrégation, `<rôle>` par composition. Sans
// identité : à la création, le serveur la donne ; à la modification, elle est dans
// l'adresse de la requête.
type {{Entite}}InputDto = {
{{#affiches}}
  readonly {{nom}}: {{type}}
{{/affiches}}
{{#combobox}}
  readonly {{role}}Id: string{{#facultatif}} | null{{/facultatif}}
{{/combobox}}
{{#listesEditables}}
  readonly {{role}}: readonly {{Partie}}[]
{{/listesEditables}}
{{#cartouches}}
  readonly {{role}}: {{Partie}}
{{/cartouches}}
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

// L'adresse d'une occurrence : /api/{{entites}}/{id}. `encodeURIComponent` protège l'URL
// (l'identité vient de l'adresse de la page).
function {{entite}}Endpoint({{entite}}Id: string) {
  return apiEndpoint({{entites}}Path + '/' + encodeURIComponent({{entite}}Id))
}

// Envoie une requête HTTP à l'API et renvoie sa réponse, ou lance une erreur :
// « Le serveur ne répond pas. » quand aucune réponse n'arrive (serveur arrêté, CORS),
// « Le serveur a répondu par une erreur (code). » pour un code hors de 200 à 299.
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
    throw new Error('Le serveur ne répond pas.')
  }

  if (!response.ok) {
    console.log(`[api] réponse : erreur ${response.status}`)
    throw new Error(`Le serveur a répondu par une erreur (${response.status}).`)
  }
  return response
}

// L'occurrence à modifier : GET /api/{{entites}}/{id} ; réponse { {{#attributs}}{{#identite}}id{{/identite}}{{^identite}}{{nom}}{{/identite}}{{^dernier}}, {{/dernier}}{{/attributs}}{{#combobox}}, {{role}}Id{{/combobox}}{{#listesEditables}}, {{role}}{{/listesEditables}}{{#cartouches}}, {{role}}{{/cartouches}} } ;
// 404 si elle est inconnue.
export async function get{{Entite}}({{entite}}Id: string): Promise<{{Entite}}> {
  const response = await send({{entite}}Endpoint({{entite}}Id), 'GET')
  const {{entite}}: {{Entite}} = await response.json()
  console.log(`[api] réponse : occurrence ${ {{entite}}.id }`)
  return {{entite}}
}

// Enregistre une occurrence (une seule opération du proxy pour save, R4) :
// - {{entite}}Id null : POST /api/{{entites}} (création, 201 et l'occurrence) ;
// - sinon : PUT /api/{{entites}}/{id} (modification, 200 et l'occurrence ; 404 si inconnue).
// Corps : { {{#affiches}}{{nom}}{{^dernier}}, {{/dernier}}{{/affiches}}{{#combobox}}, {{role}}Id{{/combobox}}{{#listesEditables}}, {{role}}{{/listesEditables}}{{#cartouches}}, {{role}}{{/cartouches}} } ; 400 si une valeur est refusée.
export async function save{{Entite}}(
  {{entite}}Id: string | null,
{{#affiches}}
  {{nom}}: {{type}},
{{/affiches}}
{{#combobox}}
  {{role}}Id: string{{#facultatif}} | null{{/facultatif}},
{{/combobox}}
{{#listesEditables}}
  {{role}}: readonly {{Partie}}[],
{{/listesEditables}}
{{#cartouches}}
  {{role}}: {{Partie}},
{{/cartouches}}
): Promise<{{Entite}}> {
  const input: {{Entite}}InputDto = {
{{#affiches}}
    {{nom}}: {{nom}},
{{/affiches}}
{{#combobox}}
    {{role}}Id: {{role}}Id,
{{/combobox}}
{{#listesEditables}}
    {{role}}: {{role}},
{{/listesEditables}}
{{#cartouches}}
    {{role}}: {{role}},
{{/cartouches}}
  }
  let response: Response
  if ({{entite}}Id === null) {
    response = await send(apiEndpoint({{entites}}Path), 'POST', input)
  } else {
    response = await send({{entite}}Endpoint({{entite}}Id), 'PUT', input)
  }
  const {{entite}}: {{Entite}} = await response.json()
  console.log(`[api] réponse : occurrence ${ {{entite}}.id } enregistrée`)
  return {{entite}}
}
{{#referencesDistinctes}}

// Les options des combobox de référence {{Reference}} : GET /api/{{references}} (liste complète,
// non paginée). Copie anti-corruption : seuls l'identité et le libellé sont gardés.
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
