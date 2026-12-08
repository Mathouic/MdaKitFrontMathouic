{{! Une occurrence lue ou enregistrée (09-architecture-api-bff, section 5) : attributs du }}
{{! <<Detail>>, puis ceux du <<Form>> qui manquent, puis <rôle>Id et compositions. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

{{#dtoImporteList}}
import java.util.List;

{{/dtoImporteList}}
// Une occurrence de {{Ressource}} lue (GET /api/{{ressources}}/{id}) ou enregistrée (POST) : l'union des
// attributs de la fiche et du formulaire, données calculées par le serveur comprises.
public record {{Ressource}}Dto(
{{#composantsDto}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composantsDto}}
}
