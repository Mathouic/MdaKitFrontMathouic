import type { ReactNode } from 'react'
import styles from './ErrorAlert.module.css'

// Les paramètres d'un message d'erreur : un titre facultatif (« Suppression
// impossible ») et le texte, donné comme contenu du composant (souvent la raison rangée
// dans le modèle par le contrôleur).
export type ErrorAlertProps = {
  readonly title?: string
  readonly children: ReactNode
}

// Un message d'erreur dans le cours d'une vue (étape 19.5, équipe plateforme).
// Composant PRÉSENTATIONNEL : il ne sait pas d'où vient l'erreur, il reçoit tout par ses
// props. La vue l'affiche quand son modèle porte un échec (`get<Opération>Error()`, R1),
// et ne l'affiche plus quand l'échec est effacé (l'opération est relancée).
// Pas de bouton « Fermer » : c'est la prochaine tentative qui efface l'échec.
//
// role="alert" : un lecteur d'écran l'annonce dès qu'il apparaît.
export function ErrorAlert({ title, children }: ErrorAlertProps) {
  // Le titre n'est affiché que s'il est donné.
  let titleElement: ReactNode = null
  if (title !== undefined) {
    titleElement = <p className={styles.title}>{title}</p>
  }

  return (
    <div className={styles.alert} role="alert">
      {titleElement}
      <p className={styles.text}>{children}</p>
    </div>
  )
}
