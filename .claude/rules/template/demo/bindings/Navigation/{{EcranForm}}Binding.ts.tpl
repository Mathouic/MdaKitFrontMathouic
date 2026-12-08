// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}), domaine {{Domaine}} : démonstration du domaine.
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import { eventBus } from '@platform/core/bus/EventBus'
import type { EventChain } from '@platform/core/bus/EventChain'
import {
  cancelOut,
  saveOut,
  type CancelEventMessage,
  type SaveEventMessage,
} from '@{{domaine}}/features/{{EcranForm}}'
import type { Close{{Entite}}FormIn{{#aDetail}}, Open{{Entite}}In{{/aDetail}} } from '../../navigation'

{{#aDetail}}
// Binding : ce qui SORT du formulaire devient une navigation : une occurrence enregistrée
// ouvre sa fiche (son identité vient du serveur, portée par le message : R3) ; un
// abandon revient à la fiche (modification) ou à la liste (création).
export class {{EcranForm}}Binding {
  constructor(navigation: Close{{Entite}}FormIn & Open{{Entite}}In) {
    function catchSave(message: SaveEventMessage, chain: EventChain) {
      navigation.open{{Entite}}(message.{{entite}}.id, chain)
    }

    function catchCancel(message: CancelEventMessage, chain: EventChain) {
      if (message.{{entite}}Id === null) {
        navigation.close{{Entite}}Form(chain)
      } else {
        navigation.open{{Entite}}(message.{{entite}}Id, chain)
      }
    }
{{/aDetail}}
{{^aDetail}}
// Binding : ce qui SORT du formulaire devient une navigation : l'entité n'a pas de fiche ;
// un enregistrement comme un abandon ferme le formulaire (retour à la liste seule).
export class {{EcranForm}}Binding {
  constructor(navigation: Close{{Entite}}FormIn) {
    function catchSave(_message: SaveEventMessage, chain: EventChain) {
      navigation.close{{Entite}}Form(chain)
    }

    function catchCancel(_message: CancelEventMessage, chain: EventChain) {
      navigation.close{{Entite}}Form(chain)
    }
{{/aDetail}}

    eventBus.subscribe(saveOut, catchSave)
    eventBus.subscribe(cancelOut, catchCancel)
  }
}
