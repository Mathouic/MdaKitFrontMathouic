{{! La lecture du jeu de données du mock (09-architecture-api-bff, section 10), un par domaine : }}
{{! le module service-mock ne dépend que du JDK et du contrat ; la configuration Spring (module api) }}
{{! lit le JSON et donne ses lignes. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

import java.util.List;
import java.util.Map;

// Lit un fichier du jeu de données initial (<ressources>.json, <ressources>-filtres.json) : un tableau
// JSON d'objets, rendu comme une liste de lignes (nom du champ → valeur : String, Number, Boolean,
// Map, List ou null). Un fichier absent rend une liste vide. Réalisé par MockConfiguration (module
// api), qui connaît le JSON : le mock reste en Java pur (09-architecture-api-bff.md, section 13).
@FunctionalInterface
public interface MockDataReader {
    List<Map<String, Object>> read(final String file);

}
