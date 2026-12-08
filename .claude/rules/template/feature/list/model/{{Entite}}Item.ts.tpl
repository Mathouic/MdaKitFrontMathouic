{{! Le type d'une ligne : un champ par attribut de la classe <<List>>, identité comprise }}
{{! (02-pim-vers-code, section 2 ; 05-vue-list, section 2). L'identité s'appelle toujours `id` dans les types }}
{{! et vaut une chaîne (selectedId et les contrats la portent en `string`), quel que soit }}
{{! son nom UML. Le commentaire de chaque champ rappelle l'attribut UML : nom, type et }}
{{! multiplicité. }}
// GÉNÉRÉ depuis la classe <<{{Stereotype}}>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// Une ligne de la liste {{Ecran}} : un champ par attribut de la classe <<List>>
// (05-vue-list, section 2). `id` est l'identité (<<Identity>>) : elle désigne la
// ligne (sélection{{#aDetail}}, ouverture de la fiche{{/aDetail}}) et n'est jamais affichée. Une donnée
// d'une autre entité est calculée par le serveur (le front ne fait aucune jointure).
// Type de données (attributs publics en lecture seule), transporté par aucun contrat.
export type {{Entite}}Item = {
{{#attributs}}
  // Attribut UML `{{nom}} : {{#texte}}String{{/texte}}{{#entier}}Integer{{/entier}}{{#reel}}Real{{/reel}}{{#booleen}}Boolean{{/booleen}} [{{#facultatif}}0..1{{/facultatif}}{{^facultatif}}1{{/facultatif}}]`{{#identite}} <<Identity>>{{/identite}}.
{{#identite}}
  readonly id: string
{{/identite}}
{{^identite}}
  readonly {{nom}}: {{type}}
{{/identite}}
{{/attributs}}
}
