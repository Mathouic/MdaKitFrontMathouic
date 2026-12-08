// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).

// Une option d'une combobox de recherche {{Reference}} : une COPIE anti-corruption de la
// classe de référence {{Reference}} (agrégée par {{Ecran}}). La recherche la lit elle-même sur
// le serveur et n'en garde que ce qu'elle affiche : l'identité et le libellé
// (`{{libelleReference}}`, premier attribut qui n'est pas <<Identity>>, 07-vue-form, section 8, question 2).
// Type de données (attributs publics en lecture seule).
export type {{Reference}}Option = {
  // Attribut <<Identity>> de {{Reference}} : la valeur choisie.
  readonly id: string
  // Attribut UML `{{Reference}}.{{libelleReference}}` : le libellé de l'option.
  readonly {{libelleReference}}: string
}
