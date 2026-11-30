// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la fenêtre modale (<dialog>) de saisie d'une ligne de la liste éditable
// « {{role}} » de {{Ecran}} : un champ par attribut de {{Partie}} sauf l'identité,
// « Valider » et « Annuler ». Elle est ouverte tant que le modèle porte une saisie
// (`{{role}}Draft`) : son état est dans le modèle, pas dans la vue. Placée par la vue HORS
// du formulaire principal (un <form> ne s'emboîte pas dans un autre).
{{! Une accolade ouvrante suivie d'une balise en est séparée par une espace : collées, elles feraient une triple moustache. }}
import {
  useEffect,
  useId,
  useRef,
  type ChangeEvent,
  type FormEvent,
  type ReactNode,
  type SyntheticEvent,
} from 'react'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
import styles from './{{Ecran}}{{Role}}Dialog.module.css'

export type {{Ecran}}{{Role}}DialogProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

export function {{Ecran}}{{Role}}Dialog({ model, controller }: {{Ecran}}{{Role}}DialogProps) {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const titleId = useId()
{{#affiches}}
  const {{nom}}Id = useId()
{{#obligatoire}}
{{^booleen}}
  const {{nom}}ErrorId = useId()
{{/booleen}}
{{/obligatoire}}
{{/affiches}}

  // La saisie en cours, ou null : la fenêtre est fermée.
  const draft = model.get{{Role}}Draft()
  const open = draft !== null

  // La fenêtre suit le modèle : ouverte en modale (showModal) tant qu'une saisie est en
  // cours, fermée sinon.
  useEffect(
    function showOrCloseDialog() {
      const dialog = dialogRef.current
      if (dialog === null) {
        return
      }
      if (open && !dialog.open) {
        dialog.showModal()
      } else if (!open && dialog.open) {
        dialog.close()
      }
    },
    [open],
  )

  // Échap : le navigateur fermerait la fenêtre de lui-même ; c'est le contrôleur qui
  // oublie la saisie, et le modèle qui la ferme.
  function handleCancel(event: SyntheticEvent<HTMLDialogElement>) {
    event.preventDefault()
    controller.cancel{{Partie}}Draft()
  }

  function handleCancelClick() {
    controller.cancel{{Partie}}Draft()
  }

  // « Valider » (ou Entrée) : le contrôleur valide la saisie et ajoute la ligne.
  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    controller.confirm{{Partie}}Draft()
  }
{{#affiches}}

  function handle{{Nom}}Change(event: ChangeEvent<HTMLInputElement>) {
{{#booleen}}
    controller.change{{Partie}}{{Nom}}(event.target.checked)
{{/booleen}}
{{^booleen}}
    controller.change{{Partie}}{{Nom}}(event.target.value)
{{/booleen}}
  }
{{/affiches}}

  // Les champs, seulement pendant une saisie.
  let fields: ReactNode = null
  if (draft !== null) {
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
    fields = (
      <>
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
          checked={draft.{{nom}}}
{{/booleen}}
{{^booleen}}
          className={styles.input}
{{#texte}}
{{#obligatoire}}
          value={draft.{{nom}}}
{{/obligatoire}}
{{#facultatif}}
          value={draft.{{nom}} ?? ''}
{{/facultatif}}
{{/texte}}
{{#nombre}}
          value={draft.{{nom}} ?? ''}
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
      </>
    )
  }

  return (
    <dialog
      ref={dialogRef}
      className={styles.dialog}
      aria-labelledby={titleId}
      onCancel={handleCancel}
    >
      <form className={styles.form} onSubmit={handleSubmit} noValidate>
        <h3 id={titleId} className={styles.title}>
          Ajouter : {{libelle}}
        </h3>
        {fields}
        <div className={styles.actions}>
          <button type="submit">Valider</button>
          <button type="button" onClick={handleCancelClick}>
            Annuler
          </button>
        </div>
      </form>
    </dialog>
  )
}
