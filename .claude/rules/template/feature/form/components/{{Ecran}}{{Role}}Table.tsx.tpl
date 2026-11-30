// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
// réécrit : la liste éditable du rôle « {{role}} » (composition vers {{Partie}}, 1 → *).
// Un tableau, une colonne par attribut de la partie sauf l'identité ; en fin de ligne,
// « Supprimer » et « Ajouter » ; sous la liste vide, « Ajouter ». L'ajout ouvre la fenêtre
// modale ({{Ecran}}{{Role}}Dialog, placée par la vue hors du formulaire). Sans état : elle
// lit le modèle et signale tout au contrôleur.
import type { ReactNode } from 'react'
import type { {{Ecran}}Controller } from '../controller/{{Ecran}}Controller'
import type { {{Ecran}}ModelReader } from '../model/{{Ecran}}ModelReader'
import { {{Ecran}}{{Role}}Row } from './{{Ecran}}{{Role}}Row'
import styles from './{{Ecran}}{{Role}}Table.module.css'

export type {{Ecran}}{{Role}}TableProps = {
  readonly model: {{Ecran}}ModelReader
  readonly controller: {{Ecran}}Controller
}

export function {{Ecran}}{{Role}}Table({ model, controller }: {{Ecran}}{{Role}}TableProps) {
  // « Ajouter » (en fin de ligne, ou sous la liste vide) : la fenêtre modale s'ouvre ; la
  // ligne saisie s'ajoutera en fin de liste.
  function open{{Partie}}Draft() {
    controller.open{{Partie}}Draft()
  }

  // « Supprimer » en fin de ligne : la ligne à cette position est retirée.
  function remove{{Partie}}(index: number) {
    controller.remove{{Partie}}(index)
  }

  const rows = model.get{{Role}}()
  // Pendant l'enregistrement, la liste ne change pas.
  const disabled = model.isSavePending()

  let content: ReactNode
  if (rows.length === 0) {
    content = (
      <div className={styles.empty}>
        <p className={styles.message}>Aucun élément.</p>
        <button type="button" onClick={open{{Partie}}Draft} disabled={disabled}>
          Ajouter
        </button>
      </div>
    )
  } else {
    // Une colonne par attribut de la partie, sauf l'identité (jamais affichée). Une ligne
    // ajoutée n'a pas encore d'identité : la clé d'une ligne est sa position.
    content = (
      <table className={styles.table}>
        <thead>
          <tr>
{{#affiches}}
            <th scope="col">{{libelle}}</th>
{{/affiches}}
            <th scope="col">
              <span className={styles.hidden}>Actions</span>
            </th>
          </tr>
        </thead>
        <tbody>
          {rows.map((row, index) => (
            <{{Ecran}}{{Role}}Row
              key={index}
              row={row}
              index={index}
              disabled={disabled}
              onRemove={remove{{Partie}}}
              onAdd={open{{Partie}}Draft}
            />
          ))}
        </tbody>
      </table>
    )
  }

  return (
    <fieldset className={styles.fieldset}>
      <legend className={styles.legend}>{{libelle}}</legend>
      {content}
    </fieldset>
  )
}
