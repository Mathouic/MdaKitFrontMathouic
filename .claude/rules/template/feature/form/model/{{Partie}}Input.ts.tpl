// GÉNÉRÉ depuis la classe <<Form>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// La SAISIE d'une partie {{Partie}} (rôle `{{role}}` de {{Ecran}}), rangée dans le modèle du
// formulaire : comme {{Partie}}, mais un nombre obligatoire y est `number | null` (null : le
// champ est vide, refusé par la validation générée ; 02-pim-vers-code, section 2.1). Le
// cadre du contrôleur en tire une {{Partie}} après la validation.
// Type de données (attributs publics en lecture seule).
export type {{Partie}}Input = {
{{#attributs}}
{{#identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [1]` <<Identity>>, `id` dans les types (null : partie
  // pas encore enregistrée).
  readonly id: string | null
{{/identite}}
{{^identite}}
  // Attribut UML `{{nom}} : {{typeUml}} [{{#facultatif}}0..1{{/facultatif}}{{^facultatif}}1{{/facultatif}}]`.
  readonly {{nom}}: {{typeModele}}
{{/identite}}
{{/attributs}}
}

// La saisie vide : une partie nouvelle, chaque champ à sa valeur initiale.
export const empty{{Partie}}Input: {{Partie}}Input = {
{{#attributs}}
{{#identite}}
  id: null,
{{/identite}}
{{^identite}}
  {{nom}}: {{initial}},
{{/identite}}
{{/attributs}}
}
