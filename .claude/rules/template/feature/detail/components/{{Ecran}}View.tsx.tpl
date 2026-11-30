{{! Gabarit de la vue d'une fiche <<Detail>> (06-vue-detail, section 4, « Vue ») : un champ }}
{{! en lecture par attribut affiché (liste affiches : jamais l'identité), « Modifier » }}
{{! seulement si l'entité a un <<Form>> (02, section 3.1), « Supprimer » toujours. }}
{{! Une accolade ouvrante d'expression JSX collée à une balise en est séparée par une }}
{{! espace : trois accolades de suite seraient lues comme une balise. }}
{{! Un booléen s'affiche « Oui » / « Non » : React n'affiche pas true ni false. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la mise en page de la fiche {{Ecran}} (un champ en lecture par attribut
// sauf l'identité, {{#aForm}}« Modifier » et {{/aForm}}« Supprimer »).
import { useEffect, type ReactNode } from 'react'
import { useObservable } from '@platform/core/useObservable'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
import styles from './{{Ecran}}View.module.css'

export type {{Ecran}}ViewProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

// La fiche de {{Entite}}{{#aList}}, affichée à côté de la liste{{/aList}}. Elle affiche elle-même ses échecs
// (chargement, suppression), d'après son modèle (R1).
export function {{Ecran}}View({ model, controller }: {{Ecran}}ViewProps) {
  useObservable(model)

  const {{entite}}Id = model.get{{Entite}}Id()
  const loaded = model.isLoaded()
  const loadPending = model.isLoadPending()

  // Charger la fiche après l'affichage, puis quand elle redevient « pas commencée »
  // (set{{Entite}}Id) ou quand une attente se termine. load() a ses gardes.
  useEffect(
    function load{{Entite}}() {
      controller.load()
    },
    [controller, loaded, loadPending],
  )

  const {{entite}} = model.get{{Entite}}()

  // Les commandes de la fiche : la vue donne l'identité de l'occurrence affichée, pour
  // que le message publié la porte.
{{#aForm}}
  function edit{{Entite}}() {
    if ({{entite}} !== null) {
      controller.edit{{Entite}}({{entite}}.id)
    }
  }

{{/aForm}}
  function delete{{Entite}}() {
    if ({{entite}} !== null) {
      controller.delete{{Entite}}({{entite}}.id)
    }
  }

  // L'échec de la dernière suppression (R1), sous les boutons.
  const deleteError = model.getDelete{{Entite}}Error()
  let deleteErrorMessage: ReactNode = null
  if (deleteError !== null) {
    deleteErrorMessage = (
      <div className={styles.failure}>
        <ErrorAlert title="Suppression impossible">{deleteError}</ErrorAlert>
      </div>
    )
  }
  const deletePending = model.isDelete{{Entite}}Pending()

  let content: ReactNode
  if (model.getLoadError() !== null) {
    content = <ErrorAlert title="Fiche indisponible">{model.getLoadError()}</ErrorAlert>
  } else if ({{entite}}Id === null) {
    content = <p className={styles.message}>Aucun élément.</p>
  } else if (!loaded) {
    content = <p className={styles.message}>Chargement…</p>
  } else if ({{entite}} === null) {
    content = <p className={styles.message}>Élément supprimé.</p>
  } else {
    // Un champ en lecture par attribut, sauf l'identité (jamais affichée).
    content = (
      <>
        <div className={styles.actions}>
{{#aForm}}
          <button type="button" onClick={edit{{Entite}}} disabled={deletePending}>
            Modifier
          </button>
{{/aForm}}
          <button type="button" onClick={delete{{Entite}}} disabled={deletePending}>
            Supprimer
          </button>
        </div>
        {deleteErrorMessage}
        <dl className={styles.fields}>
{{#affiches}}
          <dt>{{libelle}}</dt>
{{#booleen}}
          <dd>{ {{entite}}.{{nom}} ? 'Oui' : 'Non' }</dd>
{{/booleen}}
{{^booleen}}
          <dd>{ {{entite}}.{{nom}} }</dd>
{{/booleen}}
{{/affiches}}
        </dl>
      </>
    )
  }

  return (
    <aside className={styles.view} aria-label="Fiche" aria-busy={loadPending || deletePending}>
      <h2 className={styles.title}>{{Libelle}}</h2>
      {content}
    </aside>
  )
}
