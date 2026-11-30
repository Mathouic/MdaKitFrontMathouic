import type { Channel } from './Channel'
import { EventChain } from './EventChain'
import type { EventMessage } from './EventMessage'
import type { EventMessageListener } from './EventMessageListener'

// Le bus d'événements (UML EventBus) : la « poste » commune à toutes les fonctionnalités.
// Un contrôleur y PUBLIE ce qui lui est arrivé ; un binding s'y ABONNE pour le traduire
// vers une autre fonctionnalité. Le bus ne sait pas qui écoute quoi : il ne connaît que
// des canaux.
//
// Il fonctionne comme Observable (core/Observable) : il garde des écouteurs dans une
// liste, et les appelle un par un dans une boucle. La seule différence : une liste PAR
// CANAL. JavaScript pur, sans React.
//
// Seuls les contrôleurs et les bindings ont le droit d'importer ce fichier (règle
// `bus-reserve` de .dependency-cruiser.cjs) ; les contrats n'importent que les types
// (Channel, EventChain).
export class EventBus {
  // Les écouteurs de chaque canal, rangés sous le nom du canal.
  // Une Map est un dictionnaire : get(nom) rend la liste d'un canal, set(nom, liste) la
  // range.
  private readonly listenersByChannel = new Map<string, EventMessageListener<EventMessage>[]>()

  // Le numéro de la prochaine chaîne.
  private nextCorrelationId = 1

  // Ouvre une nouvelle chaîne, au chemin vide. Seule une commande de l'utilisateur
  // l'appelle ; ailleurs, on transmet celle qu'on a reçue.
  beginEventChain(): EventChain {
    const chain = new EventChain(this.nextCorrelationId, [])
    this.nextCorrelationId = this.nextCorrelationId + 1
    return chain
  }

  // Publie un message sur un canal, dans une chaîne d'événements. TypeScript refuse un
  // message qui ne respecte pas le contrat du canal, et une publication sans chaîne. Les
  // écouteurs sont appelés tout de suite (notification synchrone).
  // NoInfer : le type de message est pris du CANAL seulement, jamais déduit du message
  // lui-même ; sinon un message mal écrit serait accepté en inventant un autre type.
  publish<TMessage extends EventMessage>(
    channel: Channel<TMessage>,
    message: NoInfer<TMessage>,
    chain: EventChain,
  ): void {
    // 1. Une boucle ? La chaîne est déjà passée par ce canal : on ne publie pas.
    // La boucle est TRAITÉE ICI, là où elle est vue : journalisée, puis la publication
    // s'arrête et rend la main normalement. Aucune erreur ne remonte au contrôleur ni au
    // binding, même après une attente. Une boucle est un défaut de développement, à
    // corriger avant la mise en production (règle uml-to-react.md, garde-fou 1).
    // `new Error(...)` : console.error affiche alors la pile des appels, qui mène au
    // binding fautif.
    if (chain.hasPassedThrough(channel)) {
      const loop = new Error(
        `[bus] boucle dans la chaîne #${chain.correlationId} : ` +
          `${chain.describePath()} → ${channel.name} ; publication refusée`,
      )
      console.error(loop)
      return
    }

    // 2. La chaîne suivante : celle que recevront les écouteurs.
    const next = chain.follow(channel)
    console.log(`[bus] chaîne #${next.correlationId} ${next.describePath()}`, message)

    // 3. Chaque écouteur du canal, l'un après l'autre.
    // `slice()` : une COPIE de la liste ; un écouteur ajouté ou retiré pendant cette
    // publication ne change pas la boucle en cours.
    // Chaque écouteur est appelé dans un try / catch : si l'un échoue (un défaut dans son
    // code), l'erreur est journalisée et les suivants sont quand même appelés.
    const listeners = this.listenersByChannel.get(channel.name) ?? []
    for (const listener of listeners.slice()) {
      try {
        listener(message, next)
      } catch (error) {
        console.error(
          `[bus] un écouteur de ${channel.name} a échoué (chaîne #${next.correlationId})`,
          error,
        )
      }
    }
  }

  // Abonne un écouteur à un canal. L'écouteur reçoit directement le bon type de message,
  // et la chaîne à transmettre. Renvoie la fonction qui le désabonne.
  subscribe<TMessage extends EventMessage>(
    channel: Channel<TMessage>,
    listener: EventMessageListener<TMessage>,
  ) {
    console.log(`[bus] abonnement à ${channel.name}`)

    // La liste de ce canal, créée au premier abonnement.
    let listeners = this.listenersByChannel.get(channel.name)
    if (listeners === undefined) {
      listeners = []
      this.listenersByChannel.set(channel.name, listeners)
    }

    // La liste range les écouteurs de TOUS les canaux, sous un type commun
    // (EventMessage). Cet intermédiaire redonne à l'écouteur le type de SON canal : la
    // conversion `as` est sûre, car seul ce canal lui livre des messages, et publish a
    // vérifié le message contre le contrat du canal.
    function deliver(message: EventMessage, chain: EventChain) {
      listener(message as TMessage, chain)
    }
    listeners.push(deliver)

    // On désabonne en retirant ce même intermédiaire. `channelListeners` : la liste,
    // gardée dans une constante (la fonction s'en souvient après la fin de subscribe).
    const channelListeners = listeners
    function unsubscribe() {
      console.log(`[bus] désabonnement de ${channel.name}`)
      const index = channelListeners.indexOf(deliver)
      if (index !== -1) {
        channelListeners.splice(index, 1)
      }
    }
    return unsubscribe
  }
}

// L'instance unique du bus, créée au chargement du module (<<Global>>). Les contrôleurs
// et les bindings l'importent. (Point 6 de la critique, en attente : elle pourrait un
// jour être créée par l'application et injectée.)
export const eventBus: EventBus = new EventBus()
