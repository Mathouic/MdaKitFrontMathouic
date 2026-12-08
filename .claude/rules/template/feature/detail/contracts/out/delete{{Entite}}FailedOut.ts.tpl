{{! Gabarit du contrat d'échec de delete<Entité> d'une fiche <<Detail>> (06-vue-detail, }}
{{! section 3) : toujours produit. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { Channel } from '@platform/core/bus/Channel'
import type { FailureKind } from '../../model/FailureKind'

// Contrat de SORTIE de {{Ecran}} pour l'échec de delete{{Entite}} (opération asynchrone,
// R1) : les paramètres de l'opération et la raison, lisible par l'utilisateur.

// Le message : ses champs.
export type Delete{{Entite}}FailedEventMessage = {
  readonly {{entite}}Id: string
  readonly reason: string
  // La catégorie de l'échec (13-exceptions, section 2) : une application peut en faire
  // une politique (journal, retour à la liste après notFound).
  readonly kind: FailureKind
}

// Le canal de l'événement : son nom, et le type de son message.
export const delete{{Entite}}FailedOut: Channel<Delete{{Entite}}FailedEventMessage> = {
  name: '{{Ecran}}.delete{{Entite}}Failed',
}
