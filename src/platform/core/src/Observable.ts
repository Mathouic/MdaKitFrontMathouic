// Un objet observable : il garde une liste d'abonnés et les prévient quand il change.
// C'est la classe Observable du modèle UML. Les modèles des fonctionnalités en héritent
// (`extends`) : chacun a ainsi UNE seule paire subscribe / unsubscribe, quelle que soit la
// donnée modifiée.
// JavaScript pur, sans React : c'est le hook useObservable qui le branche sur React.

// Un abonné : une fonction appelée à chaque changement. Elle ne reçoit rien : l'abonné
// relit lui-même ce qui l'intéresse (ex. la vue relit model.getSelectedItemId()).
export type ChangeListener = () => void

// Ce qu'un abonné voit d'un objet observable : s'abonner, se désabonner, lire la version.
// Pas notify() : seul l'objet observé prévient ses abonnés. useObservable n'a besoin que
// de cela ; la vue reçoit donc son modèle par une interface de lecture qui hérite de
// celle-ci (<Fonctionnalité>ModelReader), jamais par la classe du modèle.
// (Une interface, et non la classe Observable : une classe qui a des attributs privés ne
// peut pas être remplacée par une interface dans un type.)
export interface ObservableReader {
  subscribe(listener: ChangeListener): void
  unsubscribe(listener: ChangeListener): void
  getVersion(): number
}

// `abstract` : on ne crée jamais d'Observable seule, seulement des classes qui en héritent
// (les modèles des fonctionnalités). Classe abstraite dans le modèle UML (nom en italique).
export abstract class Observable implements ObservableReader {
  // Les abonnés.
  private listeners: ChangeListener[] = []

  // Numéro de version : augmenté à chaque changement. Il permet à React de savoir, en
  // comparant deux nombres, que quelque chose a changé depuis le dernier affichage.
  private version = 0

  // Ajoute un abonné.
  subscribe(listener: ChangeListener): void {
    this.listeners.push(listener)
  }

  // Retire un abonné (on désabonne en redonnant le même abonné, comme
  // addEventListener / removeEventListener du navigateur).
  unsubscribe(listener: ChangeListener): void {
    const index = this.listeners.indexOf(listener)
    if (index !== -1) {
      this.listeners.splice(index, 1)
    }
  }

  getVersion(): number {
    return this.version
  }

  // Prévient les abonnés que l'objet a changé. `protected` : seule la classe qui hérite
  // (le modèle) peut l'appeler, dans chacun de ses modificateurs.
  // Chaque abonné est appelé dans un try / catch : si l'un échoue, l'erreur est affichée
  // dans la console et les suivants sont quand même prévenus ; surtout, le contrôleur
  // qui a modifié le modèle continue, et publie sur le bus ce qui a changé. (Le bus fait de même pour ses
  // écouteurs : voir EventBus.publish dans core/bus.)
  protected notify(): void {
    this.version = this.version + 1
    // `slice()` : une COPIE de la liste ; un abonné qui se désabonne pendant la boucle ne
    // fait pas sauter le suivant.
    for (const listener of this.listeners.slice()) {
      try {
        listener()
      } catch (error) {
        console.error('[observable] un abonné a échoué', error)
      }
    }
  }
}
