{{! Le corps de la recherche (08-vue-search, section 8). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

import java.util.List;

// Le corps du POST /api/{{ressources}}/recherche envoyé par la liste {{EcranList}} : un filtre enregistré
// (filterId) ou des critères.
public record {{Ressource}}SearchDto(
        String filterId,
        List<{{Ressource}}CriterionDto> criteria) {
}
