import type { EventMessage } from './EventMessage'

// Un canal (un événement), et le type des messages qu'il transporte (UML Channel).
// `<TMessage extends EventMessage>` est un paramètre de type (un « générique ») : chaque
// canal choisit son type de message, comme useState<string> choisit le type de sa valeur.
// Un type, et non une classe : un canal n'est qu'un nom, déclaré par un objet littéral
// dans le contrat de sortie qui le publie (`{ name: 'ProductList.selectProductItem' }`).
export type Channel<TMessage extends EventMessage> = {
  // Le nom du canal : `'<Fonctionnalité>.<événement>'` (étape 18.0). Le bus range ses
  // écouteurs par NOM, et la chaîne d'événements compare des noms : deux canaux de même
  // nom seraient un seul canal pour lui. Or deux fonctionnalités peuvent avoir une
  // opération de même nom (load) et donc un canal d'échec de même nom (loadFailed) :
  // le préfixe, le nom de la fonctionnalité qui publie, les distingue. Il dit aussi,
  // dans chaque ligne [bus] du journal, d'où vient l'événement.
  readonly name: string
  // Marqueur de type, jamais rempli : il sert seulement à ce que TypeScript retienne
  // quel type de message va avec ce canal. Sans lui, deux canaux de messages différents
  // seraient interchangeables, et un message hors contrat passerait le build.
  readonly messageType?: TMessage
}
