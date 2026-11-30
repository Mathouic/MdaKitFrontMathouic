// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la mise en page du formulaire {{Ecran}} (un champ par attribut sauf
// l'identité, {{#combobox}}la combobox « {{role}} », {{/combobox}}{{#listesEditables}}la liste éditable « {{role}} », {{/listesEditables}}{{#cartouches}}le cartouche « {{role}} », {{/cartouches}}« Enregistrer » et « Annuler »).
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import { useEffect, useId, type ChangeEvent, type FormEvent, type ReactNode } from 'react'
import { useObservable } from '@platform/core/useObservable'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
{{#combobox}}
import { {{Ecran}}{{Role}}Field } from './{{Ecran}}{{Role}}Field'
{{/combobox}}
{{#listesEditables}}
import { {{Ecran}}{{Role}}Dialog } from './{{Ecran}}{{Role}}Dialog'
import { {{Ecran}}{{Role}}Table } from './{{Ecran}}{{Role}}Table'
{{/listesEditables}}
{{#cartouches}}
import { {{Ecran}}{{Role}}Panel } from './{{Ecran}}{{Role}}Panel'
{{/cartouches}}
import styles from './{{Ecran}}View.module.css'

export type {{Ecran}}ViewProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

// Le formulaire de création ou de modification de {{Entite}}. Formulaire contrôlé : chaque
// champ affiche la valeur du modèle, chaque frappe est signalée au contrôleur. Il affiche
// lui-même ses échecs, d'après son modèle (R1).
export function {{Ecran}}View({ model, controller }: {{Ecran}}ViewProps) {
  useObservable(model)

{{#affiches}}
  const {{nom}}Id = useId()
{{#obligatoire}}
{{^booleen}}
  const {{nom}}ErrorId = useId()
{{/booleen}}
{{/obligatoire}}
{{/affiches}}

  // L'occurrence modifiée, ou null : une création.
  const {{entite}}Id = model.get{{Entite}}Id()
  const loaded = model.isLoaded()
  const loadPending = model.isLoadPending()

  // Charger l'occurrence à modifier (sans effet pour une création), puis de nouveau quand
  // le formulaire redevient « pas commencé » ou qu'une attente se termine.
  useEffect(
    function load{{Entite}}() {
      controller.load()
    },
    [controller, loaded, loadPending],
  )
{{#referencesDistinctes}}

  // Les options de la combobox, lues à chaque ouverture du formulaire.
  const {{reference}}OptionsLoaded = model.is{{Reference}}OptionsLoaded()
  const load{{Reference}}OptionsPending = model.isLoad{{Reference}}OptionsPending()
  useEffect(
    function load{{Reference}}Options() {
      controller.load{{Reference}}Options()
    },
    [controller, {{reference}}OptionsLoaded, load{{Reference}}OptionsPending],
  )
{{/referencesDistinctes}}
{{#affiches}}

  function handle{{Nom}}Change(event: ChangeEvent<HTMLInputElement>) {
{{#booleen}}
    controller.change{{Nom}}(event.target.checked)
{{/booleen}}
{{^booleen}}
    controller.change{{Nom}}(event.target.value)
{{/booleen}}
  }
{{/affiches}}
{{#combobox}}

  function change{{Role}}Id({{role}}Id: string | null) {
    controller.change{{Role}}Id({{role}}Id)
  }
{{/combobox}}

  // La soumission : `event.preventDefault()` empêche le navigateur d'envoyer le
  // formulaire ; c'est le contrôleur qui valide et enregistre.
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    controller.save()
  }

  // « Annuler » : la vue donne l'occurrence du formulaire, pour que le message la porte.
  function cancel() {
    controller.cancel({{entite}}Id)
  }

  let title = 'Nouveau : {{Libelle}}'
  if ({{entite}}Id !== null) {
    title = 'Modifier : {{Libelle}}'
  }

{{#obligatoires}}
{{^booleen}}
  const {{nom}}Error = model.get{{Nom}}Error()
{{/booleen}}
{{/obligatoires}}
  const savePending = model.isSavePending()
{{#obligatoires}}
{{^booleen}}

  let {{nom}}ErrorMessage: ReactNode = null
  let {{nom}}DescribedBy: string | undefined = undefined
  if ({{nom}}Error !== null) {
    {{nom}}ErrorMessage = (
      <p id={ {{nom}}ErrorId } className={styles.error} role="alert">
        { {{nom}}Error }
      </p>
    )
    {{nom}}DescribedBy = {{nom}}ErrorId
  }
{{/booleen}}
{{/obligatoires}}

  // L'échec du dernier enregistrement (R1), sous les boutons.
  const saveError = model.getSaveError()
  let saveErrorMessage: ReactNode = null
  if (saveError !== null) {
    saveErrorMessage = (
      <div className={styles.failure}>
        <ErrorAlert title="Enregistrement impossible">{saveError}</ErrorAlert>
      </div>
    )
  }

  let content: ReactNode
  if (model.getLoadError() !== null) {
    content = <ErrorAlert title="Élément indisponible">{model.getLoadError()}</ErrorAlert>
  } else if ({{entite}}Id !== null && !loaded) {
    content = <p className={styles.message}>Chargement…</p>
  } else {
    content = (
      <form className={styles.form} onSubmit={handleSubmit} noValidate>
{{#affiches}}
        <label htmlFor={ {{nom}}Id }>{{libelle}}</label>
        <input
          id={ {{nom}}Id }
          type="{{saisie}}"
{{#reel}}
          step="any"
{{/reel}}
{{#booleen}}
          className={styles.checkbox}
          checked={model.is{{Nom}}()}
{{/booleen}}
{{^booleen}}
          className={styles.input}
{{#texte}}
{{#obligatoire}}
          value={model.get{{Nom}}()}
{{/obligatoire}}
{{#facultatif}}
          value={model.get{{Nom}}() ?? ''}
{{/facultatif}}
{{/texte}}
{{#nombre}}
          value={model.get{{Nom}}() ?? ''}
{{/nombre}}
{{/booleen}}
          onChange={handle{{Nom}}Change}
{{#obligatoire}}
{{^booleen}}
          required
          aria-invalid={ {{nom}}Error !== null }
          aria-describedby={ {{nom}}DescribedBy }
{{/booleen}}
{{/obligatoire}}
        />
{{#obligatoire}}
{{^booleen}}
        { {{nom}}ErrorMessage }
{{/booleen}}
{{/obligatoire}}

{{/affiches}}
{{#combobox}}
        <{{Ecran}}{{Role}}Field
          {{role}}Id={model.get{{Role}}Id()}
          options={model.get{{Reference}}Options()}
          optionsError={model.getLoad{{Reference}}OptionsError()}
{{#obligatoire}}
          error={model.get{{Role}}IdError()}
{{/obligatoire}}
          onChange={change{{Role}}Id}
        />

{{/combobox}}
{{#listesEditables}}
        <{{Ecran}}{{Role}}Table model={model} controller={controller} />

{{/listesEditables}}
{{#cartouches}}
        <{{Ecran}}{{Role}}Panel model={model} controller={controller} />

{{/cartouches}}
        <div className={styles.actions}>
          <button type="submit" disabled={savePending}>
            Enregistrer
          </button>
          <button type="button" onClick={cancel} disabled={savePending}>
            Annuler
          </button>
        </div>
        {saveErrorMessage}
      </form>
    )
  }

  return (
    <section className={styles.view} aria-label={title} aria-busy={loadPending || savePending}>
      <h2 className={styles.title}>{title}</h2>
      {content}
{{#listesEditables}}
      <{{Ecran}}{{Role}}Dialog model={model} controller={controller} />
{{/listesEditables}}
    </section>
  )
}
