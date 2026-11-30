// Un message d'événement : il annonce un fait. C'est le pattern « Event Message » de
// l'intégration par messages ; il se distingue d'un ordre (« Command Message »).
// Un canal par événement : c'est le CANAL qui porte le nom de l'événement (eventName
// UML, ex. 'ProductList.selectProductItem'), le message ne porte que ses données. N'importe quel
// objet convient donc ; chaque contrat de sortie, rangé chez la fonctionnalité qui
// publie (ex. features/ProductList/contracts/out/selectProductItemOut.ts), en précise
// la forme.
export type EventMessage = object
