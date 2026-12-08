{{! Une occurrence gardée par le mock (refresh-backend-mock, section 3.1) : id, puis les champs que le }}
{{! mock garde, sans les données calculées. `composantsRecord`, `calculs`, `importsRecord` : calculés }}
{{! (09-architecture-api-bff, section 17). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

{{#importsRecord}}
import {{importe}};
{{/importsRecord}}
{{#aImportsRecord}}

{{/aImportsRecord}}
// Une occurrence de la ressource {{Ressource}} (/api/{{ressources}}) gardée par le mock : l'identité, puis
// l'union des champs des classes d'écran et de référence (refresh-backend-mock, section 3.1).
{{#calculs}}
// `{{nom}}` n'est pas gardé : calculé à chaque réponse, le libellé ({{libelleRef}}) de l'occurrence de
// {{RessourceRef}} désignée par {{champ}}.
{{/calculs}}
public record {{Ressource}}Record(
{{#composantsRecord}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composantsRecord}}
}
