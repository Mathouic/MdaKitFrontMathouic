import { useCallback, useSyncExternalStore } from 'react'
import type { ChangeListener, ObservableReader } from './Observable'

// Branche un objet observable (le modèle d'une fonctionnalité) sur React : la vue qui
// appelle ce hook est ré-affichée à chaque changement de l'objet. Elle lit ensuite l'objet
// directement (model.getContext(), model.getItems()…) : elle n'en garde aucune copie.
//
// useSyncExternalStore est l'outil de React fait pour cela : brancher un composant sur
// un objet qui vit HORS de React. Il lui faut deux fonctions :
// - subscribe : React lui donne SA fonction onChange, à abonner à l'objet ; elle renvoie
//   la fonction qui désabonne (React l'appelle à la disparition de la vue) ;
// - getVersion : React l'appelle à chaque affichage et compare le résultat avec le
//   précédent. Si le numéro a changé, il ré-affiche. Il l'appelle aussi au moment de
//   s'abonner : un changement survenu entre l'affichage et l'abonnement n'est pas perdu.
// Il reçoit un ObservableReader : la vue n'a besoin que de s'abonner et de lire la version.
export function useObservable(observable: ObservableReader): void {
  // useCallback garde LA MÊME fonction subscribe d'un affichage à l'autre, tant que
  // l'objet observé ne change pas ([observable]). Sans lui, une nouvelle fonction serait
  // créée à chaque affichage, et React se désabonnerait puis se réabonnerait à chaque fois.
  const subscribe = useCallback(
    function subscribe(onChange: ChangeListener) {
      observable.subscribe(onChange)

      function unsubscribe() {
        observable.unsubscribe(onChange)
      }
      return unsubscribe
    },
    [observable],
  )

  function getVersion() {
    return observable.getVersion()
  }

  useSyncExternalStore(subscribe, getVersion)
}
