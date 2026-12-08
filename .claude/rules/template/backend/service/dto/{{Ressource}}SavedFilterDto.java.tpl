{{! Un filtre enregistré (08-vue-search, section 3). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

import java.util.List;

// Un filtre enregistré de la recherche {{EcranSearch}} : son identité, son nom et ses critères.
public record {{Ressource}}SavedFilterDto(
        String id,
        String name,
        List<{{Ressource}}CriterionDto> criteria) {
}
