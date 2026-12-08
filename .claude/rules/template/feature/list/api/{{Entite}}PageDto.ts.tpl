// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { {{Entite}}Item } from '../model/{{Entite}}Item'

// Une page de la liste, telle que le serveur la renvoie :
// GET /api/{{entites}}?page={n}&taille={t} (02-pim-vers-code, section 8).
// Un objet de TRANSPORT (suffixe Dto), pas une donnée du modèle : {{entite}}Api le renvoie,
// le contrôleur en range les morceaux dans le modèle (items, totalItems, totalPages) ;
// aucun contrat ne le transporte. Les pages sont numérotées à partir de 1.
export type {{Entite}}PageDto = {
  // Les lignes de la page (vide pour une page au-delà de la dernière).
  readonly items: readonly {{Entite}}Item[]
  // Le numéro de la page, à partir de 1.
  readonly page: number
  // Le nombre maximal de lignes par page.
  readonly size: number
  // Le nombre de lignes, toutes pages confondues.
  readonly totalItems: number
  // Le nombre de pages, au moins 1 (une liste vide a une page, vide).
  readonly totalPages: number
}
