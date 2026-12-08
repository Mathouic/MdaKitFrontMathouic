// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// Une partie de {{Entite}} : une occurrence de la classe {{Partie}}, composée par {{Ecran}}
// (rôle `{{role}}`, 07-vue-form, sections 4 et 5). Saisie avec le formulaire, envoyée et
// enregistrée avec lui (aucun appel au serveur pour elle seule).
// Type de données (attributs publics en lecture seule).
export type {{Partie}} = {
{{#attributs}}
{{#identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [1]` <<Identity>> : `id` dans les types, une chaîne
  // (02-pim-vers-code, section 2) ; null pour une partie ajoutée, que le serveur n'a pas
  // encore enregistrée.
  readonly id: string | null
{{/identite}}
{{^identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [{{#facultatif}}0..1{{/facultatif}}{{^facultatif}}1{{/facultatif}}]`.
  readonly {{nom}}: {{type}}
{{/identite}}
{{/attributs}}
}
