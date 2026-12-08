// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
// L'ApiProxy de la navigation pour {{Entite}} (08-vue-search, section 7) : il lit les filtres
// enregistrés, entrées du menu. Seul point d'accès au back-end de la navigation, appelé par
// son contrôleur seul. La lecture de l'adresse et la fonction `send` sont une COPIE.
// Module de fonctions, importé par espace de noms (`import * as {{entite}}FilterApi`).
{{! VITE_CATALOG_API_URL : nom fixé par src/env.d.ts du projet (refresh-front), le même pour tous les domaines ; ce n'est pas le nom du domaine. }}
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import type { {{Entite}}SavedFilterEntry } from '../model/{{Entite}}SavedFilterEntry'
import { errorOf, unreachableError } from './ApiError'

// Adresse de l'API : lue dans la configuration de Vite (.env de l'application), jamais
// écrite ici.
const apiUrl = import.meta.env.VITE_CATALOG_API_URL

// Chemin des filtres enregistrés de « {{entites}} ».
const filtersPath = '/api/{{entites}}/filtres'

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
async function send(url: string, method: string): Promise<Response> {
  console.log(`[api] ${method} ${url}`)

  let response: Response
  try {
    response = await fetch(url, { method: method })
  } catch {
    console.log('[api] réponse : aucune')
    throw unreachableError()
  }

  if (!response.ok) {
    throw await errorOf(response)
  }
  return response
}

// Les filtres enregistrés de {{Entite}} : GET /api/{{entites}}/filtres ; réponse
// [{ id, name, criteria }]. Copie anti-corruption : seuls l'identité et le nom sont gardés.
export async function get{{Entite}}SavedFilters(): Promise<readonly {{Entite}}SavedFilterEntry[]> {
  const response = await send(apiEndpoint(filtersPath), 'GET')
  const savedFilters: { readonly id: string; readonly name: string }[] = await response.json()
  const entries: {{Entite}}SavedFilterEntry[] = []
  for (const savedFilter of savedFilters) {
    entries.push({ id: savedFilter.id, name: savedFilter.name })
  }
  console.log(`[api] réponse : ${entries.length} filtres enregistrés`)
  return entries
}
