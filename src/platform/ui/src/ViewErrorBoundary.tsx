import { Component, type ErrorInfo, type ReactNode } from 'react'
import { ErrorAlert } from './ErrorAlert'
import styles from './ViewErrorBoundary.module.css'

// Les paramètres de la limite d'erreur : le nom de la vue qu'elle protège (pour le message
// et le journal), et la vue elle-même, donnée comme contenu (`children`).
export type ViewErrorBoundaryProps = {
  readonly viewName: string
  readonly children: ReactNode
}

// Son état : la vue protégée a-t-elle échoué pendant son affichage ?
type ViewErrorBoundaryState = {
  readonly failed: boolean
}

// La limite d'erreur d'une vue (étape 19.5.3, équipe plateforme ; « error boundary » de
// React). Quand une exception est levée PENDANT L'AFFICHAGE de la vue protégée (un défaut
// de développement : `item.name.length` sur un nom absent), React remonte l'arbre des
// composants jusqu'à la limite la plus proche, qui affiche un message À LA PLACE de la vue.
// Sans limite, React démonte toute l'application : page blanche.
//
// C'est le seul composant qui s'écrit encore en CLASSE : React n'offre pas de hook pour
// cela. Une classe qui hérite de `Component`, avec :
// - `state`, son état (comme un useState), changé par `setState` ;
// - `static getDerivedStateFromError`, appelée par React quand la vue protégée lève une
//   exception : elle renvoie le nouvel état (« en panne ») ;
// - `componentDidCatch`, appelée ensuite : elle journalise l'erreur et la pile des
//   composants ;
// - `render`, l'équivalent du corps d'un composant fonction : ce qui est affiché.
//
// Ce qu'elle n'attrape PAS, et pourquoi ce n'est pas un manque :
// - une erreur dans un gestionnaire d'événement (onClick) ou une Promise : le contrôleur
//   attrape les échecs du serveur et les range dans le modèle (règle 15.2, R1) ;
// - une erreur d'un écouteur du bus : le bus l'isole et la journalise (garde-fou 3).
// Il ne reste donc qu'un défaut pendant l'affichage, à corriger.
//
// Elle ne publie rien (la plateforme ne connaît pas le bus) : elle journalise seulement.
export class ViewErrorBoundary extends Component<ViewErrorBoundaryProps, ViewErrorBoundaryState> {
  state: ViewErrorBoundaryState = { failed: false }

  constructor(props: ViewErrorBoundaryProps) {
    super(props)
    // `retry` est donnée au bouton (onClick={this.retry}) : le bouton l'appellera SEULE,
    // sans l'instance qui la porte (en JavaScript, une fonction circule sans son objet).
    // `bind` en fait une fonction attachée pour toujours à CETTE limite, pour que
    // `this` y désigne bien la limite.
    this.retry = this.retry.bind(this)
  }

  static getDerivedStateFromError(): ViewErrorBoundaryState {
    return { failed: true }
  }

  componentDidCatch(error: Error, info: ErrorInfo): void {
    console.error(`[ui] la vue « ${this.props.viewName} » a échoué :`, error, info.componentStack)
  }

  // « Réessayer » : la limite revient à « pas en panne », et React affiche de nouveau la
  // vue. Si le défaut est toujours là, elle échoue de nouveau, et le message revient.
  retry(): void {
    this.setState({ failed: false })
  }

  render(): ReactNode {
    if (!this.state.failed) {
      return this.props.children
    }
    return (
      <div className={styles.fallback}>
        <ErrorAlert title={`La vue « ${this.props.viewName} » a rencontré un problème`}>
          Le reste de l'application reste utilisable. Le détail est dans la console.
        </ErrorAlert>
        <button type="button" onClick={this.retry}>
          Réessayer
        </button>
      </div>
    )
  }
}
