// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la combobox de recherche « {{role}} » (agrégation vers {{Reference}}), sans état,
// pilotée par ses props. Toujours facultative : l'option « (indifférent) » n'applique pas
// le critère.
import { useId, type ChangeEvent, type ReactNode } from 'react'
import { ErrorAlert } from '@platform/ui/ErrorAlert'
import type { {{Reference}}Option } from '../model/{{Reference}}Option'
import styles from './{{Ecran}}View.module.css'

// Le type de la fonction de rappel : elle reçoit l'identité choisie, ou null
// (indifférent).
type ChangeHandler = ({{role}}Id: string | null) => void

type {{Ecran}}{{Role}}FieldProps = {
  readonly {{role}}Id: string | null
  readonly options: readonly {{Reference}}Option[]
  readonly optionsError: string | null
  readonly onChange: ChangeHandler
}

export function {{Ecran}}{{Role}}Field({
  {{role}}Id,
  options,
  optionsError,
  onChange,
}: {{Ecran}}{{Role}}FieldProps) {
  const fieldId = useId()

  // La valeur d'une option est toujours une chaîne : « (indifférent) » s'écrit '' et
  // redevient null pour le contrôleur.
  function handleChange(event: ChangeEvent<HTMLSelectElement>) {
    const value = event.target.value
    if (value === '') {
      onChange(null)
    } else {
      onChange(value)
    }
  }

  // L'occurrence choisie est ajoutée si elle n'est pas proposée (options pas encore
  // arrivées, ou en échec) : le choix ne la perd pas.
  const shownOptions = [...options]
  if ({{role}}Id !== null && !options.some((option) => option.id === {{role}}Id)) {
    shownOptions.push({ id: {{role}}Id, {{libelleReference}}: {{role}}Id })
  }

  let optionsFailure: ReactNode = null
  if (optionsError !== null) {
    optionsFailure = <ErrorAlert title="Options indisponibles">{optionsError}</ErrorAlert>
  }

  return (
    <div className={styles.criterion}>
      <label htmlFor={fieldId}>{{libelle}}</label>
      <select
        id={fieldId}
        className={styles.input}
        value={ {{role}}Id ?? '' }
        onChange={handleChange}
      >
        <option value="">(indifférent)</option>
        {shownOptions.map((option) => (
          <option key={option.id} value={option.id}>
            {option.{{libelleReference}}}
          </option>
        ))}
      </select>
      {optionsFailure}
    </div>
  )
}
