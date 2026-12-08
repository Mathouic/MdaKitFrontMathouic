{{! Gabarit du contrat d'entrée set<Entité>Id d'une fiche <<Detail>> (06-vue-detail, }}
{{! section 3) : toujours produit. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { EventChain } from '@platform/core/bus/EventChain'

// Contrat d'ENTRÉE de {{Ecran}} : opération <<In>> set{{Entite}}Id, appelée par un
// binding. Un binding donne l'occurrence à afficher (null : aucune). Le chargement
// repasse TOUJOURS à « pas commencé », même pour l'occurrence déjà affichée : la fiche
// est relue après un enregistrement. Ne publie pas.
export interface Set{{Entite}}IdIn {
  // `chain` : la chaîne reçue par le binding, OBLIGATOIRE (garde-fou 1).
  set{{Entite}}Id({{entite}}Id: string | null, chain: EventChain): void
}
