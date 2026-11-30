// Le type d'un CSS Module importé par un composant (`import styles from
// './ErrorAlert.module.css'`) : un objet qui donne, pour chaque classe écrite dans le
// fichier, le nom unique que le bundler (Vite) lui donne.
// Les applications reçoivent ce type de Vite (`vite/client`) ; la plateforme ne dépend pas
// de Vite, elle le déclare donc elle-même.
declare module '*.module.css' {
  const classes: { readonly [className: string]: string }
  export default classes
}
