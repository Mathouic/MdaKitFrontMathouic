// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : une ligne de la liste éditable « {{role}} » de {{Ecran}}, sans état ; elle
// signale ses deux actions par ses props de rappel. Une cellule par attribut de la
// partie, sauf l'identité ; en fin de ligne, « Supprimer » et « Ajouter ».
import type { {{Partie}} } from '../model/{{Partie}}'
import styles from './{{Ecran}}{{Role}}Table.module.css'

// Les types des fonctions de rappel : la suppression reçoit la position de la ligne ;
// l'ajout ouvre la fenêtre modale.
type RemoveHandler = (index: number) => void
type AddHandler = () => void

type {{Ecran}}{{Role}}RowProps = {
  readonly row: {{Partie}}
  readonly index: number
  readonly disabled: boolean
  readonly onRemove: RemoveHandler
  readonly onAdd: AddHandler
}

export function {{Ecran}}{{Role}}Row({ row, index, disabled, onRemove, onAdd }: {{Ecran}}{{Role}}RowProps) {
  function handleRemoveClick() {
    onRemove(index)
  }

  function handleAddClick() {
    onAdd()
  }

  return (
    <tr className={styles.row}>
{{#affiches}}
{{#booleen}}
      <td>{row.{{nom}} ? 'Oui' : 'Non'}</td>
{{/booleen}}
{{^booleen}}
      <td>{row.{{nom}}}</td>
{{/booleen}}
{{/affiches}}
      <td className={styles.actions}>
        <button type="button" onClick={handleRemoveClick} disabled={disabled}>
          Supprimer
        </button>
        <button type="button" onClick={handleAddClick} disabled={disabled}>
          Ajouter
        </button>
      </td>
    </tr>
  )
}
