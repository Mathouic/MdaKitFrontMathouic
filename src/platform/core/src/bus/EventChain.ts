import type { Channel } from './Channel'
import type { EventMessage } from './EventMessage'

// Une chaîne d'événements (UML EventChain) : tout ce qu'une même action de l'utilisateur
// (un clic, par exemple) déclenche sur le bus, y compris APRÈS une attente (`await` d'une
// réponse du back-end). Ce n'est PAS une transaction : rien ne se valide ni ne s'annule.
//
// Elle fait deux choses :
// - elle RELIE : un numéro commun, correlationId (pattern « Correlation Identifier »),
//   que porte chaque ligne [bus] de la console ;
// - elle RETRACE : le chemin parcouru, les canaux traversés de cause en conséquence
//   depuis l'action de l'utilisateur. Repasser par un canal déjà dans le chemin, c'est
//   une boucle (deux bindings qui se répondent sans fin) : le bus la voit grâce à
//   hasPassedThrough(), et refuse la publication. Comme le chemin voyage avec la chaîne,
//   la boucle est vue même quand elle passe par une attente.
//
// Elle est EXPLICITE : personne ne la devine, chacun la reçoit et la transmet.
// - Une commande de l'utilisateur (une méthode de contrôleur appelée par la vue) l'ouvre
//   par eventBus.beginEventChain(), AVANT toute attente, et la donne à chacun de ses
//   publish.
// - Un écouteur la reçoit avec le message ; un binding la transmet au contrat d'entrée
//   qu'il appelle (le paramètre y est obligatoire) ; le contrôleur qui la reçoit la
//   redonnera à ses propres publish.
//
// Une chaîne ne change jamais : follow() en crée une NOUVELLE, avec le même numéro et un
// canal de plus. Deux publications faites l'une après l'autre (et non l'une à cause de
// l'autre) ont donc chacune leur propre chemin.
export class EventChain {
  readonly correlationId: number

  // Les noms des canaux traversés, du premier au plus récent.
  private readonly channelNames: readonly string[]

  // Seul le bus crée une chaîne neuve (EventBus.beginEventChain) ; follow() crée les
  // suivantes.
  constructor(correlationId: number, channelNames: readonly string[]) {
    this.correlationId = correlationId
    this.channelNames = channelNames
  }

  // Vrai si la chaîne est déjà passée par ce canal : le publier de nouveau ferait une
  // boucle. Le bus pose la question avant chaque publication.
  hasPassedThrough(channel: Channel<EventMessage>): boolean {
    return this.channelNames.includes(channel.name)
  }

  // La chaîne qui suit le passage par un canal : même numéro, un canal de plus. Elle ne
  // vérifie rien : c'est le bus qui a demandé hasPassedThrough() juste avant.
  follow(channel: Channel<EventMessage>): EventChain {
    const path: string[] = []
    for (const channelName of this.channelNames) {
      path.push(channelName)
    }
    path.push(channel.name)
    const next = new EventChain(this.correlationId, path)
    return next
  }

  // Le chemin, pour la console : « selectProductItem → … ».
  describePath(): string {
    return this.channelNames.join(' → ')
  }
}
