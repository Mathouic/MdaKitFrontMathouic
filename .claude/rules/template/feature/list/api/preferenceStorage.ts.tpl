// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : le StorageProxy de la liste {{Ecran}} (05-vue-list, section 2), seul
// point d'accès au STOCKAGE DU NAVIGATEUR de la fonctionnalité. Il garde le nombre de
// lignes par page, d'une session à l'autre. Seul {{Ecran}}Controller l'appelle.
//
// Il diffère de l'ApiProxy en deux points :
// - il est SYNCHRONE : `localStorage` répond tout de suite, sans Promise ;
// - il n'échoue jamais de façon visible : une valeur illisible donne `null` (le
//   contrôleur garde alors la taille par défaut) ; une écriture refusée est journalisée.
// `localStorage` peut LEVER une exception (stockage bloqué, navigation privée, quota
// plein) : chaque accès est dans un `try` / `catch`.
// Module de fonctions, importé par espace de noms (`import * as preferenceStorage`).

// La clé, préfixée par la fonctionnalité et versionnée (« .v1 »).
const pageSizeKey = '{{Ecran}}.pageSize.v1'

// Les tailles permises : celles du pager (5, 10, 20). Une autre valeur lue est ignorée.
const allowedPageSizes: readonly number[] = [5, 10, 20]

// La taille de page gardée, ou `null` : rien de gardé, valeur non permise, ou stockage
// inaccessible.
export function getPageSize(): number | null {
  let storedValue: string | null
  try {
    storedValue = localStorage.getItem(pageSizeKey)
  } catch {
    console.warn('[storage] lecture impossible : la taille de page par défaut est prise')
    return null
  }
  if (storedValue === null) {
    return null
  }
  const pageSize = Number(storedValue)
  if (!allowedPageSizes.includes(pageSize)) {
    console.warn(`[storage] taille de page non permise (« ${storedValue} ») : ignorée`)
    return null
  }
  console.log(`[storage] taille de page lue : ${pageSize}`)
  return pageSize
}

// Garde la taille de page choisie. Une écriture refusée est journalisée, sans plus.
export function savePageSize(pageSize: number): void {
  try {
    localStorage.setItem(pageSizeKey, String(pageSize))
    console.log(`[storage] taille de page gardée : ${pageSize}`)
  } catch {
    console.warn('[storage] écriture impossible : la taille vaut pour cette session seulement')
  }
}
