{{! Une partie d'un formulaire (composition), à l'entrée comme à la sortie (09-architecture-api-bff, }}
{{! section 5) : id si la partie a une identité, puis ses attributs. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

// Une partie {{Partie}} du formulaire {{EcranForm}} ({{Ressource}}.{{role}}), saisie et enregistrée avec lui.
public record {{Partie}}Dto(
{{#composants}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composants}}
}
