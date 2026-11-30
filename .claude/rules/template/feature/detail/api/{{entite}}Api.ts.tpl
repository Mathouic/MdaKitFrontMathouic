{{! Gabarit de l'ApiProxy d'une fiche <<Detail>> (06-vue-detail ; 02-pim-vers-code, section 8). }}
{{! Une accolade ouvrante d'expression collée à une balise en est séparée par une espace : }}
{{! trois accolades de suite seraient lues comme une balise. }}
{{! VITE_CATALOG_API_URL est le nom FIXE de la variable d'adresse, déclaré par }}
{{! refresh-front (src/env.d.ts, demo/.env) pour tous les domaines : ce n'est pas un }}
{{! nom de domaine, il ne se substitue pas. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : l'ApiProxy de la fiche {{Ecran}}, chemins de la convention REST
// (02-pim-vers-code, section 8). Seul point d'accès au back-end de la fonctionnalité,
// appelé par son contrôleur seul. La lecture de l'adresse et la fonction `send` sont une
// COPIE par fonctionnalité.
// Module de fonctions, importé par espace de noms (`import * as {{entite}}Api`).
import type { {{Entite}} } from '../model/{{Entite}}'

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

// L'adresse d'une occurrence : /api/{{entites}}/{id}. `encodeURIComponent` protège l'URL
// (l'identité vient de l'adresse de la page).
function {{entite}}Endpoint({{entite}}Id: string) {
  return apiEndpoint({{entites}}Path + '/' + encodeURIComponent({{entite}}Id))
}

// Envoie une requête HTTP à l'API et renvoie sa réponse, ou lance une erreur :
// « Le serveur ne répond pas. » quand aucune réponse n'arrive (serveur arrêté, CORS),
// « Le serveur a répondu par une erreur (code). » pour un code hors de 200 à 299.
async function send(url: string, method: string): Promise<Response> {
  console.log(`[api] ${method} ${url}`)

  let response: Response
  try {
    response = await fetch(url, { method: method })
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

// La fiche d'une occurrence : GET /api/{{entites}}/{id} ; réponse { {{#attributs}}{{#identite}}id{{/identite}}{{^identite}}{{nom}}{{/identite}}{{^dernier}}, {{/dernier}}{{/attributs}} } ;
// 404 si elle est inconnue.
export async function get{{Entite}}({{entite}}Id: string): Promise<{{Entite}}> {
  const response = await send({{entite}}Endpoint({{entite}}Id), 'GET')
  const {{entite}}: {{Entite}} = await response.json()
  console.log(`[api] réponse : occurrence ${ {{entite}}.id }`)
  return {{entite}}
}

// Supprime une occurrence : DELETE /api/{{entites}}/{id} ; 204, ou 404 si elle est inconnue.
export async function delete{{Entite}}({{entite}}Id: string): Promise<void> {
  await send({{entite}}Endpoint({{entite}}Id), 'DELETE')
  console.log(`[api] réponse : occurrence ${ {{entite}}Id } supprimée`)
}
