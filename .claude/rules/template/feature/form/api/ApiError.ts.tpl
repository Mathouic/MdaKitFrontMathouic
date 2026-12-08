// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
//
// L'échec d'un appel au serveur et sa classification (13-exceptions, sections 2 et 5). Une
// COPIE par fonctionnalité, comme la fonction `send` de l'ApiProxy, qui l'appelle : `send`
// est écrit à la main, la classification est générée, pour qu'une catégorie ajoutée plus
// tard arrive par régénération.
import type { FailureKind } from '../model/FailureKind'

// L'échec d'un appel au serveur. Son `message` est déjà en français, prêt à afficher ;
// `kind` est sa catégorie ; `status`, le code HTTP (null : aucune réponse) ; `fieldErrors`,
// les erreurs par champ d'une demande refusée (vide sinon) ; `errorId`, la référence d'une
// panne du serveur, à retrouver dans son journal.
export class ApiError extends Error {
  readonly kind: FailureKind
  readonly status: number | null
  readonly fieldErrors: Readonly<Record<string, string>>
  readonly errorId: string | null

  constructor(
    kind: FailureKind,
    message: string,
    status: number | null,
    fieldErrors: Readonly<Record<string, string>>,
    errorId: string | null,
  ) {
    super(message)
    this.name = 'ApiError'
    this.kind = kind
    this.status = status
    this.fieldErrors = fieldErrors
    this.errorId = errorId
  }
}

// Aucune réponse n'est arrivée (serveur arrêté, réseau, CORS).
export function unreachableError(): ApiError {
  return new ApiError('unavailable', messageOf('unavailable', null, null), null, {}, null)
}

// Une réponse hors de 200 à 299 : son corps d'erreur { message, errors?, errorId? } est lu
// s'il est du JSON (13-exceptions, section 4.2), sinon ignoré ; la catégorie vient de la
// famille du statut. Le `message` du serveur va au journal, jamais à l'écran.
export async function errorOf(response: Response): Promise<ApiError> {
  const status = response.status
  const kind = kindOfStatus(status)
  let serverMessage: string | null = null
  let errorId: string | null = null
  const fieldErrors: Record<string, string> = {}
  let body: unknown = null
  try {
    body = await response.json()
  } catch {
    body = null
  }
  if (typeof body === 'object' && body !== null) {
    if ('message' in body && typeof body.message === 'string') {
      serverMessage = body.message
    }
    if ('errorId' in body && typeof body.errorId === 'string') {
      errorId = body.errorId
    }
    if (kind === 'invalid' && 'errors' in body && typeof body.errors === 'object' && body.errors !== null) {
      for (const [field, reason] of Object.entries(body.errors)) {
        if (typeof reason === 'string') {
          fieldErrors[field] = reason
        }
      }
    }
  }
  console.log(`[api] réponse : erreur ${status} (${kind})${serverMessage === null ? '' : ' : ' + serverMessage}${errorId === null ? '' : ', réf. ' + errorId}`)
  return new ApiError(kind, messageOf(kind, status, errorId), status, fieldErrors, errorId)
}

// L'échec attrapé par le cadre d'une opération du contrôleur. Une exception qui n'est pas
// un ApiError (défaut de développement, configuration absente, réponse illisible) devient
// une panne : « Erreur inattendue. », et elle est journalisée.
export function failureOf(caught: unknown): ApiError {
  if (caught instanceof ApiError) {
    return caught
  }
  console.error('[controller] échec inattendu', caught)
  return new ApiError('server', 'Erreur inattendue.', null, {}, null)
}

// La catégorie d'un statut, par famille : jamais une liste fermée, pour lire aussi les
// statuts que le serveur ne produit pas encore (13-exceptions, section 2).
function kindOfStatus(status: number): FailureKind {
  if (status === 400 || status === 422) {
    return 'invalid'
  }
  if (status === 401 || status === 403) {
    return 'forbidden'
  }
  if (status === 404) {
    return 'notFound'
  }
  if (status === 409) {
    return 'conflict'
  }
  if (status === 501) {
    return 'notImplemented'
  }
  if (status === 502 || status === 503 || status === 504) {
    return 'unavailable'
  }
  return 'server'
}

// Le message d'une catégorie, en français, celui que la vue affiche.
function messageOf(kind: FailureKind, status: number | null, errorId: string | null): string {
  switch (kind) {
    case 'invalid':
      return 'La demande a été refusée.'
    case 'forbidden':
      return "Vous n'avez pas le droit de faire cette opération."
    case 'notFound':
      return "Cette occurrence n'existe plus."
    case 'conflict':
      return "L'occurrence a été modifiée entre-temps."
    case 'notImplemented':
      return "Cette fonction n'est pas encore disponible."
    case 'unavailable':
      return 'Le serveur ne répond pas. Réessayez plus tard.'
    case 'server':
      if (errorId !== null) {
        return `Erreur interne (réf. ${errorId}).`
      }
      if (status !== null && status >= 400 && status < 500) {
        return `Le serveur a refusé la requête (${status}).`
      }
      return 'Erreur interne.'
  }
}
