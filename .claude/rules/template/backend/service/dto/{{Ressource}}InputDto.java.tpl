{{! Le corps du POST d'enregistrement (09-architecture-api-bff, section 5 ; 02-pim-vers-code, section 8). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

{{#inputImporteList}}
import java.util.List;

{{/inputImporteList}}
// Le corps du POST /api/{{ressources}} envoyé par le formulaire {{EcranForm}} : id (null pour une
// création), ses attributs, <rôle>Id par agrégation, <rôle> par composition.
public record {{Ressource}}InputDto(
{{#composantsInput}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composantsInput}}
}
