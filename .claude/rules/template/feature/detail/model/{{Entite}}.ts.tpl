{{! Gabarit du type d'une occurrence d'une fiche <<Detail>> (02-pim-vers-code, section 2 ; }}
{{! 06-vue-detail, section 2) : un champ readonly par attribut, dans l'ordre du XMI. L'identité s'appelle toujours }}
{{! id, de type string, dans les types (02, section 2) ; son nom UML reste dans le }}
{{! commentaire. Type UML et multiplicité du commentaire : d'après les booléens de l'attribut. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// Une occurrence de {{Entite}} telle que la fiche {{Ecran}} la comprend : un champ par
// attribut de la classe <<Detail>> (06-vue-detail, section 2). `id` est l'identité
// (<<Identity>>), jamais affichée.
// Type de données (attributs publics en lecture seule).
export type {{Entite}} = {
{{#attributs}}
  // Attribut UML `{{nom}} : {{#texte}}String{{/texte}}{{#entier}}Integer{{/entier}}{{#reel}}Real{{/reel}}{{#booleen}}Boolean{{/booleen}} {{#facultatif}}[0..1]{{/facultatif}}{{^facultatif}}[1]{{/facultatif}}`{{#identite}} <<Identity>>{{/identite}}.
{{#identite}}
  readonly id: string
{{/identite}}
{{^identite}}
  readonly {{nom}}: {{type}}
{{/identite}}
{{/attributs}}
}
