// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// La catégorie d'un échec d'appel au serveur (13-exceptions, section 2), la même pour toute
// fonctionnalité. Un type du modèle : il est transporté par les canaux d'échec, et un
// contrat n'importe pas api/ (04-architecture-front, section 12).
// - invalid : demande refusée (400, 422) ;
// - forbidden : accès refusé (401, 403) ;
// - notFound : introuvable (404) ;
// - conflict : modifiée entre-temps (409) ;
// - notImplemented : pas encore réalisée par le serveur (501) ;
// - unavailable : serveur injoignable (aucune réponse, 502, 503, 504) ;
// - server : panne (500, tout autre code).
export type FailureKind =
  | 'invalid'
  | 'forbidden'
  | 'notFound'
  | 'conflict'
  | 'notImplemented'
  | 'unavailable'
  | 'server'
