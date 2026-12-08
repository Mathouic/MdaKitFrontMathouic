// GÉNÉRÉ depuis la classe <<Search>> {{Ecran}} du domaine {{Domaine}} (XMI/{{fichierModele}}) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération (skill refresh-front).
import type { {{Entite}}Operator } from './{{Entite}}Operator'

// Une valeur d'un critère : une chaîne (texte, date AAAA-MM-JJ, identité d'une référence),
// un nombre ou un booléen.
export type {{Entite}}CriterionValue = string | number | boolean

// Un critère d'une recherche sur {{Entite}} (08-vue-search, section 3) : l'attribut filtré
// (nom de l'attribut du PIM, ou `<rôle>Id` pour une référence), l'opérateur et ses valeurs
// (une seule ; deux pour `between`, bornes incluses). Transporté par searchOut et par un
// filtre enregistré.
// Type de données (attributs publics en lecture seule).
export type {{Entite}}Criterion = {
  readonly attribute: string
  readonly operator: {{Entite}}Operator
  readonly values: readonly {{Entite}}CriterionValue[]
}
