{{! La vue de la liste (05-vue-list, section 4, « Vue ») : un tableau, une colonne }}
{{! par attribut affiché (jamais l'identité), le pager, un ErrorAlert. Le clic sur une }}
{{! ligne n'existe qu'avec une fiche (aDetail), le bouton « Nouveau » qu'avec un }}
{{! formulaire (aForm) : section 3.1. Titre : le libellé de l'entité. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la mise en page de la liste {{Ecran}} (un tableau, une colonne par attribut
// sauf l'identité, et le pager).
import { useEffect, type ReactNode } from 'react'
import { useObservable } from '@platform/core/useObservable'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
import { {{Ecran}}Pager } from './{{Ecran}}Pager'
import { {{Ecran}}Row } from './{{Ecran}}Row'
import styles from './{{Ecran}}View.module.css'

// Les paramètres de la vue, injectés par la page : son modèle (par son interface de
// lecture) et son contrôleur.
export type {{Ecran}}ViewProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

// La liste paginée de {{Entite}}. Elle lit son modèle, et demande tout à son contrôleur.
export function {{Ecran}}View({ model, controller }: {{Ecran}}ViewProps) {
  useObservable(model)

  const loaded = model.isLoaded()
  // L'attente du chargement (R1).
  const loadPending = model.isLoadPending()

  // Charger la page après l'affichage, puis quand elle redevient « pas commencée » (page,
  // taille{{#aDetailOuForm}}, refresh{{/aDetailOuForm}}) ou quand une attente se termine (une réponse périmée laisse la liste
  // « pas chargée »). load() a ses gardes : l'effet peut être refait sans risque.
  useEffect(
    function load{{Ecran}}() {
      controller.load()
    },
    [controller, loaded, loadPending],
  )

{{#aDetail}}
  // Opération open{{Entite}} de la vue : un clic sur une ligne.
  function open{{Entite}}({{entite}}Id: string) {
    controller.open{{Entite}}({{entite}}Id)
  }

{{/aDetail}}
{{#aForm}}
  // Opération new{{Entite}} de la vue : le bouton « Nouveau ».
  function new{{Entite}}() {
    controller.new{{Entite}}()
  }

{{/aForm}}
  // Opérations goToPage et changePageSize de la vue : le pager.
  function goToPage(page: number) {
    controller.goToPage(page)
  }

  function changePageSize(pageSize: number) {
    controller.changePageSize(pageSize)
  }

  const items = model.getItems()
  const page = model.getPage()
  const loadError = model.getLoadError()

  let content: ReactNode
  if (loadError !== null) {
    // La vue affiche elle-même l'échec, d'après son modèle (R1).
    content = <ErrorAlert title="Liste indisponible">{loadError}</ErrorAlert>
  } else if (!loaded) {
    content = <p className={styles.message}>Chargement…</p>
  } else if (items.length === 0 && page > 1) {
    // Une page au-delà de la dernière (adresse tapée à la main) : le pager permet d'en
    // revenir.
    content = <p className={styles.message}>Cette page est vide.</p>
  } else if (items.length === 0) {
    content = <p className={styles.message}>Aucun élément.</p>
  } else {
    // Une colonne par attribut, sauf l'identité (jamais affichée).
    content = (
      <table className={styles.table}>
        <thead>
          <tr>
{{#affiches}}
            <th scope="col">{{libelle}}</th>
{{/affiches}}
          </tr>
        </thead>
        <tbody>
          {items.map((item) => (
            <{{Ecran}}Row
              key={item.id}
              item={item}
              selected={item.id === model.getSelectedId()}
{{#aDetail}}
              onOpen={open{{Entite}}}
{{/aDetail}}
            />
          ))}
        </tbody>
      </table>
    )
  }

  // Le pager, dès que la page est chargée.
  let pager: ReactNode = null
  if (loadError === null && loaded) {
    pager = (
      <{{Ecran}}Pager
        page={page}
        pageSize={model.getPageSize()}
        totalPages={model.getTotalPages()}
        totalItems={model.getTotalItems()}
        onGoToPage={goToPage}
        onChangePageSize={changePageSize}
      />
    )
  }

  return (
    <section aria-busy={loadPending}>
      <div className={styles.header}>
        <h1>{{Libelle}}</h1>
{{#aForm}}
        <button type="button" onClick={new{{Entite}}}>
          Nouveau
        </button>
{{/aForm}}
      </div>
      {content}
      {pager}
    </section>
  )
}
