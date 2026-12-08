// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
{{#listesEditables}}
import type { {{Partie}} } from './{{Partie}}'
{{/listesEditables}}
{{#cartouches}}
import type { {{Partie}} } from './{{Partie}}'
{{/cartouches}}

// Une occurrence de {{Entite}} telle que le serveur la renvoie au formulaire {{Ecran}}
// (07-vue-form, section 2) : l'identité, les attributs du niveau 1{{#combobox}}, `{{role}}Id`{{/combobox}}{{#listesEditables}}, `{{role}}`{{/listesEditables}}{{#cartouches}}, `{{role}}`{{/cartouches}}.
// Transportée par saveOut (R3).
// Type de données (attributs publics en lecture seule).
export type {{Entite}} = {
{{#attributs}}
{{#identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [1]` <<Identity>> : `id` dans les types, une chaîne,
  // quel que soit son nom UML (02-pim-vers-code, section 2).
  readonly id: string
{{/identite}}
{{^identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [{{#facultatif}}0..1{{/facultatif}}{{^facultatif}}1{{/facultatif}}]`.
  readonly {{nom}}: {{type}}
{{/identite}}
{{/attributs}}
{{#combobox}}
{{#facultatif}}
  // Agrégation UML `{{role}} : {{Reference}} [0..1]` : l'identité de l'occurrence choisie, ou
  // null.
{{/facultatif}}
{{#obligatoire}}
  // Agrégation UML `{{role}} : {{Reference}} [1]` : l'identité de l'occurrence choisie.
{{/obligatoire}}
  readonly {{role}}Id: string{{#facultatif}} | null{{/facultatif}}
{{/combobox}}
{{#listesEditables}}
  // Composition UML `{{role}} : {{Partie}} [*]` : les lignes de la liste éditable.
  readonly {{role}}: readonly {{Partie}}[]
{{/listesEditables}}
{{#cartouches}}
  // Composition UML `{{role}} : {{Partie}} [1]` : le contenu du cartouche.
  readonly {{role}}: {{Partie}}
{{/cartouches}}
}
