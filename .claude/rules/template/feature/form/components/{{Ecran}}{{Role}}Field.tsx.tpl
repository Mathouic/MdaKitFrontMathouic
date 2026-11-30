// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la combobox du rôle « {{role}} » (agrégation vers {{Reference}}, {{#facultatif}}0..1{{/facultatif}}{{#obligatoire}}1{{/obligatoire}}), sans état,
// pilotée par ses props.
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import { useId, type ChangeEvent, type ReactNode } from 'react'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
import styles from './{{Ecran}}View.module.css'

// Le type de la fonction de rappel : elle reçoit l'identité choisie, ou null (option
// vide).
type ChangeHandler = ({{role}}Id: string | null) => void

type {{Ecran}}{{Role}}FieldProps = {
  readonly {{role}}Id: string | null
  readonly options: readonly {{Reference}}Option[]
  readonly optionsError: string | null
{{#obligatoire}}
  readonly error: string | null
{{/obligatoire}}
  readonly onChange: ChangeHandler
}

export function {{Ecran}}{{Role}}Field({
  {{role}}Id,
  options,
  optionsError,
{{#obligatoire}}
  error,
{{/obligatoire}}
  onChange,
}: {{Ecran}}{{Role}}FieldProps) {
  const fieldId = useId()
{{#obligatoire}}
  const errorId = useId()
{{/obligatoire}}

  // La valeur d'une option est toujours une chaîne : l'option vide s'écrit '' et
  // redevient null pour le contrôleur.
  function handleChange(event: ChangeEvent<HTMLSelectElement>) {
    const value = event.target.value
    if (value === '') {
      onChange(null)
    } else {
      onChange(value)
    }
  }

  // L'occurrence actuelle est ajoutée si elle n'est pas proposée (options pas encore
  // arrivées, ou en échec) : le choix ne la perd pas.
  const shownOptions = [...options]
  if ({{role}}Id !== null && !options.some((option) => option.id === {{role}}Id)) {
    shownOptions.push({ id: {{role}}Id, {{libelleReference}}: {{role}}Id })
  }

  let optionsFailure: ReactNode = null
  if (optionsError !== null) {
    optionsFailure = <ErrorAlert title="Options indisponibles">{optionsError}</ErrorAlert>
  }
{{#obligatoire}}

  // Le choix est obligatoire (multiplicité 1) : son erreur de validation, sous le champ.
  let errorMessage: ReactNode = null
  let describedBy: string | undefined = undefined
  if (error !== null) {
    errorMessage = (
      <p id={errorId} className={styles.error} role="alert">
        {error}
      </p>
    )
    describedBy = errorId
  }
{{/obligatoire}}

{{#facultatif}}
  // Un <select> contrôlé ; l'option vide « (aucune) » vient de la multiplicité 0..1.
{{/facultatif}}
{{#obligatoire}}
  // Un <select> contrôlé ; multiplicité 1 : pas d'option vide, mais « (à choisir) »,
  // inactive, montrée tant que rien n'est choisi.
{{/obligatoire}}
  return (
    <>
      <label htmlFor={fieldId}>{{libelle}}</label>
      <select
        id={fieldId}
        className={styles.input}
        value={ {{role}}Id ?? '' }
        onChange={handleChange}
{{#obligatoire}}
        required
        aria-invalid={error !== null}
        aria-describedby={describedBy}
{{/obligatoire}}
      >
{{#facultatif}}
        <option value="">(aucune)</option>
{{/facultatif}}
{{#obligatoire}}
        <option value="" disabled>
          (à choisir)
        </option>
{{/obligatoire}}
        {shownOptions.map((option) => (
          <option key={option.id} value={option.id}>
            {option.{{libelleReference}}}
          </option>
        ))}
      </select>
{{#obligatoire}}
      {errorMessage}
{{/obligatoire}}
      {optionsFailure}
    </>
  )
}
