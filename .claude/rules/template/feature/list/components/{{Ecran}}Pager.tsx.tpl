// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : le pager de {{Ecran}}, sous le tableau. Sans état, piloté par ses props.
import { useId, type ChangeEvent } from 'react'
import styles from './{{Ecran}}Pager.module.css'

// Types des fonctions de rappel : elles reçoivent un numéro de page, ou une taille.
type GoToPageHandler = (page: number) => void
type ChangePageSizeHandler = (pageSize: number) => void

// Les tailles de page proposées (convention : 5, 10, 20 ; les mêmes que preferenceStorage).
const pageSizeOptions: readonly number[] = [5, 10, 20]

type {{Ecran}}PagerProps = {
  readonly page: number
  readonly pageSize: number
  readonly totalPages: number
  readonly totalItems: number
  readonly onGoToPage: GoToPageHandler
  readonly onChangePageSize: ChangePageSizeHandler
}

export function {{Ecran}}Pager({
  page,
  pageSize,
  totalPages,
  totalItems,
  onGoToPage,
  onChangePageSize,
}: {{Ecran}}PagerProps) {
  const pageSizeId = useId()

  // Au-delà de la dernière page (?page=99 tapé à la main), « Précédente » ramène à la
  // dernière.
  function handlePreviousClick() {
    onGoToPage(Math.min(page - 1, totalPages))
  }

  function handleNextClick() {
    onGoToPage(page + 1)
  }

  // La valeur d'un <select> est toujours une chaîne : `Number` la convertit.
  function handlePageSizeChange(event: ChangeEvent<HTMLSelectElement>) {
    onChangePageSize(Number(event.target.value))
  }

  const isFirst = page <= 1
  const isLast = page >= totalPages

  let itemsText = `${totalItems} éléments`
  if (totalItems <= 1) {
    itemsText = `${totalItems} élément`
  }

  // Le <select> est contrôlé : sa valeur vient du modèle (lu par la vue).
  return (
    <nav className={styles.pager} aria-label="Pages de la liste">
      <button type="button" className={styles.button} disabled={isFirst} onClick={handlePreviousClick}>
        Précédente
      </button>
      <span className={styles.status}>
        Page {page} / {totalPages} · {itemsText}
      </span>
      <button type="button" className={styles.button} disabled={isLast} onClick={handleNextClick}>
        Suivante
      </button>
      <label className={styles.sizeLabel} htmlFor={pageSizeId}>
        Par page
      </label>
      <select
        id={pageSizeId}
        className={styles.sizeSelect}
        value={pageSize}
        onChange={handlePageSizeChange}
      >
        {pageSizeOptions.map((option) => (
          <option key={option} value={option}>
            {option}
          </option>
        ))}
      </select>
    </nav>
  )
}
