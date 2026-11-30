// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la mise en page de la recherche {{Ecran}} (une ligne par critère,
// {{#combobox}}la combobox « {{role}} », {{/combobox}}« Rechercher », le nom du filtre et « Enregistrer »).
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import { useEffect, useId, type ChangeEvent, type FormEvent, type ReactNode } from 'react'
import { useObservable } from '@platform/core/useObservable'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
{{#aOperateurs}}
import type { {{Entite}}Operator } from '../model/{{Entite}}Operator'
{{/aOperateurs}}
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
{{#combobox}}
import { {{Ecran}}{{Role}}Field } from './{{Ecran}}{{Role}}Field'
{{/combobox}}
import styles from './{{Ecran}}View.module.css'

export type {{Ecran}}ViewProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

// La recherche sur {{Entite}} : les critères d'un filtre de la liste. Formulaire contrôlé :
// chaque champ affiche la valeur du modèle, chaque frappe est signalée au contrôleur. Elle
// affiche elle-même ses échecs, d'après son modèle (R1).
export function {{Ecran}}View({ model, controller }: {{Ecran}}ViewProps) {
  useObservable(model)

{{#affiches}}
  const {{nom}}Id = useId()
{{#intervalle}}
  const {{nom}}ErrorId = useId()
{{/intervalle}}
{{/affiches}}
  const filterNameId = useId()
  const filterNameErrorId = useId()

  const loaded = model.isLoaded()
  const loadPending = model.isLoadPending()

  // Charger le filtre enregistré montré (sans effet sans filtre), puis de nouveau quand la
  // recherche redevient « pas commencée » ou qu'une attente se termine.
  useEffect(
    function loadSavedFilter() {
      controller.load()
    },
    [controller, loaded, loadPending],
  )
{{#referencesDistinctes}}

  // Les options de la combobox, lues une fois.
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
{{^booleen}}

  // La valeur d'une option est l'un des codes d'opérateur écrits ci-dessous.
  function handle{{Nom}}OperatorChange(event: ChangeEvent<HTMLSelectElement>) {
    controller.change{{Nom}}Operator(event.target.value as {{Entite}}Operator)
  }

  function handle{{Nom}}ValueChange(event: ChangeEvent<HTMLInputElement>) {
    controller.change{{Nom}}Value(event.target.value)
  }
{{/booleen}}
{{#intervalle}}

  function handle{{Nom}}Value2Change(event: ChangeEvent<HTMLInputElement>) {
    controller.change{{Nom}}Value2(event.target.value)
  }
{{/intervalle}}
{{#booleen}}

  // La valeur d'une option est une chaîne : '' (indifférent) redevient null.
  function handle{{Nom}}ValueChange(event: ChangeEvent<HTMLSelectElement>) {
    const value = event.target.value
    if (value === '') {
      controller.change{{Nom}}Value(null)
    } else {
      controller.change{{Nom}}Value(value === 'true')
    }
  }
{{/booleen}}
{{/affiches}}
{{#combobox}}

  function change{{Role}}Id({{role}}Id: string | null) {
    controller.change{{Role}}Id({{role}}Id)
  }
{{/combobox}}

  function handleFilterNameChange(event: ChangeEvent<HTMLInputElement>) {
    controller.changeFilterName(event.target.value)
  }

  // La soumission (bouton « Rechercher », ou Entrée) : `event.preventDefault()` empêche le
  // navigateur d'envoyer le formulaire ; c'est le contrôleur qui valide et publie.
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    controller.search()
  }

  // « Enregistrer » : le contrôleur valide le nom et les critères, puis enregistre.
  function saveFilter() {
    controller.saveFilter()
  }
{{#affiches}}
{{#intervalle}}

  // Critère « {{libelle}} » : son erreur sous lui, et la borne haute pour « entre ».
  const {{nom}}Error = model.get{{Nom}}Error()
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
  let {{nom}}Value2Input: ReactNode = null
  if (model.get{{Nom}}Operator() === 'between') {
    {{nom}}Value2Input = (
      <>
        <span className={styles.and}>et</span>
        <input
          type="{{saisie}}"
{{#reel}}
          step="any"
{{/reel}}
          className={styles.input}
          aria-label="{{libelle}} : borne haute"
          value={model.get{{Nom}}Value2()}
          onChange={handle{{Nom}}Value2Change}
          aria-invalid={ {{nom}}Error !== null }
          aria-describedby={ {{nom}}DescribedBy }
        />
      </>
    )
  }
{{/intervalle}}
{{/affiches}}

  // Le nom du filtre est obligatoire pour l'enregistrer : son erreur, sous le champ.
  const filterNameError = model.getFilterNameError()
  let filterNameErrorMessage: ReactNode = null
  let filterNameDescribedBy: string | undefined = undefined
  if (filterNameError !== null) {
    filterNameErrorMessage = (
      <p id={filterNameErrorId} className={styles.error} role="alert">
        {filterNameError}
      </p>
    )
    filterNameDescribedBy = filterNameErrorId
  }

  // L'échec du dernier enregistrement (R1), près du bouton.
  const saveFilterPending = model.isSaveFilterPending()
  const saveFilterError = model.getSaveFilterError()
  let saveFilterErrorMessage: ReactNode = null
  if (saveFilterError !== null) {
    saveFilterErrorMessage = (
      <div className={styles.failure}>
        <ErrorAlert title="Enregistrement impossible">{saveFilterError}</ErrorAlert>
      </div>
    )
  }

  let content: ReactNode
  if (model.getLoadError() !== null) {
    content = <ErrorAlert title="Filtre indisponible">{model.getLoadError()}</ErrorAlert>
  } else if (!loaded) {
    content = <p className={styles.message}>Chargement…</p>
  } else {
    content = (
      <form className={styles.form} onSubmit={handleSubmit} noValidate>
        <div className={styles.criteria}>
{{#affiches}}
          <div className={styles.criterion}>
            <label htmlFor={ {{nom}}Id }>{{libelle}}</label>
{{#texte}}
            <select
              className={styles.operator}
              aria-label="{{libelle}} : opérateur"
              value={model.get{{Nom}}Operator()}
              onChange={handle{{Nom}}OperatorChange}
            >
              <option value="contains">contient</option>
              <option value="startsWith">commence par</option>
              <option value="endsWith">finit par</option>
              <option value="equals">est égal à</option>
            </select>
            <input
              id={ {{nom}}Id }
              type="text"
              className={styles.input}
              value={model.get{{Nom}}Value()}
              onChange={handle{{Nom}}ValueChange}
            />
{{/texte}}
{{#intervalle}}
            <select
              className={styles.operator}
              aria-label="{{libelle}} : opérateur"
              value={model.get{{Nom}}Operator()}
              onChange={handle{{Nom}}OperatorChange}
            >
{{#nombre}}
              <option value="equals">=</option>
              <option value="notEquals">≠</option>
              <option value="lessThan">&lt;</option>
              <option value="lessOrEqual">≤</option>
              <option value="greaterThan">&gt;</option>
              <option value="greaterOrEqual">≥</option>
              <option value="between">entre</option>
{{/nombre}}
{{#date}}
              <option value="equals">le</option>
              <option value="notEquals">sauf le</option>
              <option value="lessThan">avant le</option>
              <option value="lessOrEqual">jusqu'au</option>
              <option value="greaterThan">après le</option>
              <option value="greaterOrEqual">depuis le</option>
              <option value="between">du … au</option>
{{/date}}
            </select>
            <input
              id={ {{nom}}Id }
              type="{{saisie}}"
{{#reel}}
              step="any"
{{/reel}}
              className={styles.input}
              value={model.get{{Nom}}Value()}
              onChange={handle{{Nom}}ValueChange}
              aria-invalid={ {{nom}}Error !== null }
              aria-describedby={ {{nom}}DescribedBy }
            />
            { {{nom}}Value2Input }
            { {{nom}}ErrorMessage }
{{/intervalle}}
{{#booleen}}
            <select
              id={ {{nom}}Id }
              className={styles.input}
              value={String(model.get{{Nom}}Value() ?? '')}
              onChange={handle{{Nom}}ValueChange}
            >
              <option value="">(indifférent)</option>
              <option value="true">Oui</option>
              <option value="false">Non</option>
            </select>
{{/booleen}}
          </div>
{{/affiches}}
{{#combobox}}
          <{{Ecran}}{{Role}}Field
            {{role}}Id={model.get{{Role}}Id()}
            options={model.get{{Reference}}Options()}
            optionsError={model.getLoad{{Reference}}OptionsError()}
            onChange={change{{Role}}Id}
          />
{{/combobox}}
        </div>
        <div className={styles.actions}>
          <button type="submit">Rechercher</button>
        </div>
        <div className={styles.save}>
          <label htmlFor={filterNameId}>Nom du filtre</label>
          <input
            id={filterNameId}
            type="text"
            className={styles.input}
            value={model.getFilterName()}
            onChange={handleFilterNameChange}
            aria-invalid={filterNameError !== null}
            aria-describedby={filterNameDescribedBy}
          />
          <button type="button" onClick={saveFilter} disabled={saveFilterPending}>
            Enregistrer
          </button>
        </div>
        {filterNameErrorMessage}
        {saveFilterErrorMessage}
      </form>
    )
  }

  return (
    <section
      className={styles.view}
      aria-label="Recherche : {{Libelle}}"
      aria-busy={loadPending || saveFilterPending}
    >
      <h2 className={styles.title}>Recherche : {{Libelle}}</h2>
      {content}
    </section>
  )
}
