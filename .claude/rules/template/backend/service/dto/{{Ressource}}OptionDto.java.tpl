{{! Une option de combobox (09-architecture-api-bff, section 5) : id et les attributs de la référence. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

// Une option d'une combobox (GET /api/{{ressources}}) : la référence {{Ressource}}, identité et attributs.
public record {{Ressource}}OptionDto(
{{#composantsOption}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composantsOption}}
}
