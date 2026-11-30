// ÉCRIT À LA MAIN. Créé une seule fois par le skill refresh-front, jamais réécrit.
import type { ReactNode } from 'react'
import styles from './AppLayout.module.css'

// Les « props » sont les paramètres d'un composant. On les passe comme des attributs
// HTML : <AppLayout toolbar={...}>. React les regroupe dans un seul objet.
// `ReactNode` : « quelque chose qu'on peut afficher » (du texte, du JSX, un composant…).
type AppLayoutProps = {
  // Contenu de l'entête.
  toolbar: ReactNode
  // Contenu de la colonne de gauche : le menu (étape 16.2). Le layout le place sans le
  // connaître : il n'importe ni le menu, ni React Router.
  menu: ReactNode
  // `children` est une prop spéciale : c'est ce qu'on écrit ENTRE <AppLayout> et
  // </AppLayout>. Ici, le contenu de l'espace de travail.
  children: ReactNode
}

// Un composant React est une fonction dont le nom commence par une majuscule
// et qui renvoie ce qu'il faut afficher.
// Ce qui ressemble à du HTML s'appelle du JSX : React le transforme en éléments de la page.
// Différence avec le HTML : on écrit `className` au lieu de `class`.
//
// `{ toolbar, menu, children }` sort les trois props de l'objet reçu, pour les utiliser
// directement par leur nom. Entre accolades dans le JSX, `{toolbar}` affiche leur valeur.
// Le layout place ce qu'on lui donne sans savoir ce que c'est : il ne connaît aucune vue.
export function AppLayout({ toolbar, menu, children }: AppLayoutProps) {
  return (
    <div className={styles.layout}>
      <header className={styles.header}>{toolbar}</header>
      <aside className={styles.menu}>{menu}</aside>
      <main className={styles.workspace}>{children}</main>
    </div>
  )
}
