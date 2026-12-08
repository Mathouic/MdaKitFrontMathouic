{{! Un critère de recherche (08-vue-search, section 3). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

import java.util.List;

// Un critère de la recherche {{EcranSearch}} : l'attribut filtré, l'opérateur (08-vue-search.md,
// section 2) et ses valeurs (deux pour between). L'opérateur et le type des valeurs sont contrôlés
// par {{Ressource}}ConventionValidator, pas par Jackson.
public record {{Ressource}}CriterionDto(
        String attribute,
        String operator,
        List<Object> values) {
}
