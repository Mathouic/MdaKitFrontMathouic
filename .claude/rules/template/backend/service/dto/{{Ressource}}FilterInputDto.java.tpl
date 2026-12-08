{{! Le corps de l'enregistrement d'un filtre (08-vue-search, section 8). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

import java.util.List;

// Le corps du POST /api/{{ressources}}/filtres envoyé par la recherche {{EcranSearch}} : le nom du filtre
// et ses critères.
public record {{Ressource}}FilterInputDto(
        String name,
        List<{{Ressource}}CriterionDto> criteria) {
}
