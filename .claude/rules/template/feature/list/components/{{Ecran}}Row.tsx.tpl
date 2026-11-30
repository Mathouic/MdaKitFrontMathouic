{{! Une ligne du tableau. Elle n'est cliquable (ouverture de la fiche) que si l'entité }}
{{! a un écran <<Detail>> (02-pim-vers-code, section 3.1) ; sans fiche, elle ne fait }}
{{! que s'afficher, et se met en évidence quand un formulaire de modification est ouvert. }}
{{! Une case à cocher n'a pas de texte : un attribut booléen s'affiche « Oui » / « Non ». }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais
{{#aDetail}}
// réécrit : une ligne du tableau de {{Ecran}}, sans état ; elle signale le clic par sa
// prop de rappel. Une cellule par attribut, sauf l'identité.
import type { KeyboardEvent } from 'react'
{{/aDetail}}
{{^aDetail}}
// réécrit : une ligne du tableau de {{Ecran}}, sans état. Une cellule par attribut, sauf
// l'identité.
{{/aDetail}}
import type { {{Entite}}Item } from '../model/{{Entite}}Item'
import styles from './{{Ecran}}Row.module.css'

{{#aDetail}}
// Le type de la fonction de rappel : elle reçoit l'identité de la ligne cliquée.
type OpenHandler = ({{entite}}Id: string) => void

{{/aDetail}}
type {{Ecran}}RowProps = {
  readonly item: {{Entite}}Item
  readonly selected: boolean
{{#aDetail}}
  readonly onOpen: OpenHandler
{{/aDetail}}
}

{{#aDetail}}
export function {{Ecran}}Row({ item, selected, onOpen }: {{Ecran}}RowProps) {
  function handleClick() {
    onOpen(item.id)
  }

  // Au clavier : Entrée ou Espace ouvre la ligne, comme un clic.
  function handleKeyDown(event: KeyboardEvent<HTMLTableRowElement>) {
    if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      onOpen(item.id)
    }
  }

  // aria-current : indique la ligne de l'occurrence ouverte (lecteurs d'écran et CSS).
  return (
    <tr
      className={styles.row}
      tabIndex={0}
      aria-current={selected ? 'true' : undefined}
      onClick={handleClick}
      onKeyDown={handleKeyDown}
    >
{{/aDetail}}
{{^aDetail}}
export function {{Ecran}}Row({ item, selected }: {{Ecran}}RowProps) {
  // aria-current : indique la ligne de l'occurrence ouverte (lecteurs d'écran et CSS).
  return (
    <tr className={styles.row} aria-current={selected ? 'true' : undefined}>
{{/aDetail}}
{{#affiches}}
{{#booleen}}
      <td>{item.{{nom}} ? 'Oui' : 'Non'}</td>
{{/booleen}}
{{^booleen}}
      <td>{item.{{nom}}}</td>
{{/booleen}}
{{/affiches}}
    </tr>
  )
}
