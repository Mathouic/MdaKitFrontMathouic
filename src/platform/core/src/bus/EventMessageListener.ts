import type { EventChain } from './EventChain'

// Un écouteur de messages d'événement (UML EventMessageListenerFctl) : une fonction qui
// reçoit un message du canal et sa chaîne, et ne renvoie rien. (Pas « EventListener »
// tout court : ce nom est déjà celui de l'écouteur du DOM.)
export type EventMessageListener<TMessage> = (message: TMessage, chain: EventChain) => void
