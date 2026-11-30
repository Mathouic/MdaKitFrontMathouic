// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : le cartouche repliable du rôle « {{role}} » de {{Ecran}} (composition vers
// {{Partie}}, 1 → 1) : un <details> dont le titre est le libellé du rôle, et un champ par
// attribut de la partie sauf l'identité. Replié ou déplié d'après le modèle
// (`{{role}}Expanded`) : son état est dans le modèle, pas dans la vue.
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import { useId, type ChangeEvent, type MouseEvent, type ReactNode } from 'react'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
import styles from './{{Ecran}}{{Role}}Panel.module.css'

export type {{Ecran}}{{Role}}PanelProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

export function {{Ecran}}{{Role}}Panel({ model, controller }: {{Ecran}}{{Role}}PanelProps) {
{{#affiches}}
  const {{nom}}Id = useId()
{{#obligatoire}}
{{^booleen}}
  const {{nom}}ErrorId = useId()
{{/booleen}}
{{/obligatoire}}
{{/affiches}}

  // La saisie du cartouche.
  const part = model.get{{Role}}()
  const expanded = model.is{{Role}}Expanded()

  // Un clic sur le titre (ou Entrée, Espace) : le navigateur replierait le bloc de
  // lui-même ; c'est le contrôleur qui décide, et le modèle qui le replie.
  function handleSummaryClick(event: MouseEvent<HTMLElement>) {
    event.preventDefault()
    controller.toggle{{Role}}()
  }
{{#affiches}}

  function handle{{Nom}}Change(event: ChangeEvent<HTMLInputElement>) {
{{#booleen}}
    controller.change{{Role}}{{Nom}}(event.target.checked)
{{/booleen}}
{{^booleen}}
    controller.change{{Role}}{{Nom}}(event.target.value)
{{/booleen}}
  }
{{/affiches}}
{{#obligatoires}}
{{^booleen}}

  const {{nom}}Error = model.get{{Role}}{{Nom}}Error()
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

  let fields: ReactNode = (
    <div className={styles.fields}>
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
        checked={part.{{nom}}}
{{/booleen}}
{{^booleen}}
        className={styles.input}
{{#texte}}
{{#obligatoire}}
        value={part.{{nom}}}
{{/obligatoire}}
{{#facultatif}}
        value={part.{{nom}} ?? ''}
{{/facultatif}}
{{/texte}}
{{#nombre}}
        value={part.{{nom}} ?? ''}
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
    </div>
  )
  // Replié : les champs ne sont pas rendus (ils gardent leur valeur dans le modèle).
  if (!expanded) {
    fields = null
  }

  return (
    <details className={styles.panel} open={expanded}>
      <summary className={styles.summary} onClick={handleSummaryClick}>
        {{libelle}}
      </summary>
      {fields}
    </details>
  )
}
