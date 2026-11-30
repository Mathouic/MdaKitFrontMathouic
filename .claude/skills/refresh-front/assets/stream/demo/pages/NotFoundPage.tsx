// ÉCRIT À LA MAIN. Créé une seule fois par le skill refresh-front, jamais réécrit.
// Page affichée quand aucune autre route ne correspond à l'adresse (route « * » dans App) :
// une adresse mal tapée affiche un message plutôt qu'un espace de travail vide.
export function NotFoundPage() {
  return (
    <section>
      <h1>Page introuvable</h1>
      <p>Cette adresse ne correspond à aucune page.</p>
    </section>
  )
}
