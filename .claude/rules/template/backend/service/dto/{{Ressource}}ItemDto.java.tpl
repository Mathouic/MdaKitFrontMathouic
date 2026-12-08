{{! Une ligne de la liste (09-architecture-api-bff, section 5) : les attributs du <<List>>, dans }}
{{! l'ordre du XMI, l'identité en tête. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDto}};

// Une ligne de la liste {{EcranList}} (GET /api/{{ressources}}) : ses attributs, donnée calculée par
// le serveur comprise. Transient : il ne vit que le temps de la requête.
public record {{Ressource}}ItemDto(
{{#composantsItem}}
        {{typeJava}} {{nom}}{{^dernier}},{{/dernier}}{{#dernier}}) {{{/dernier}}
{{/composantsItem}}
}
