{{! Une page de la liste (09-architecture-api-bff, section 5). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

import java.util.List;

// Une page de la liste {{EcranList}} : ses lignes, la page (à partir de 1), sa taille, le nombre de
// lignes et le nombre de pages (au moins 1).
public record {{Ressource}}PageDto(
        List<{{Ressource}}ItemDto> items,
        int page,
        int size,
        int totalItems,
        int totalPages) {
}
