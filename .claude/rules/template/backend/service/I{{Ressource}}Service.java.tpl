{{! Le contrat du BFF pour une ressource (09-architecture-api-bff, section 5) : une opération par }}
{{! besoin d'API, dans l'ordre du tableau de la section 5 ; une opération n'existe que si l'écran }}
{{! qui l'utilise existe. `importsContrat` : calculé (java.* puis le reste, triés). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

{{#importsContrat}}
import {{importe}};
{{/importsContrat}}

// Le contrat de la ressource {{Ressource}} (/api/{{ressources}}) : réalisé par le mock (tester le front) et
// par le service de production, choisis par la configuration Spring (09-architecture-api-bff.md,
// section 11). Une absence est une NotFoundServiceException, jamais null ; un refus une
// InvalidServiceException.
public interface I{{Ressource}}Service {
{{#aList}}
    // GET /api/{{ressources}}?page={n}&taille={t} : une page de la liste {{EcranList}}.
    {{Ressource}}PageDto get{{Ressource}}Page(final int page, final int size);

{{/aList}}
{{#aSearch}}
    // POST /api/{{ressources}}/recherche?page={n}&taille={t} : une page de la liste, filtrée par la
    // recherche {{EcranSearch}} (critères, ou filtre enregistré).
    {{Ressource}}PageDto search{{Ressource}}Page(final int page, final int size, final {{Ressource}}SearchDto search);

{{/aSearch}}
{{#aDetailOuForm}}
    // GET /api/{{ressources}}/{id} : une occurrence (fiche, formulaire en modification).
    {{Ressource}}Dto get{{Ressource}}(final String id);

{{/aDetailOuForm}}
{{#aForm}}
    // POST /api/{{ressources}}, id du corps null : création.
    {{Ressource}}Dto create{{Ressource}}(final {{Ressource}}InputDto input);

    // POST /api/{{ressources}}, id du corps renseigné : modification.
    {{Ressource}}Dto update{{Ressource}}(final {{Ressource}}InputDto input);

{{/aForm}}
{{#aDetail}}
    // DELETE /api/{{ressources}}/{id} : suppression, depuis la fiche.
    void delete{{Ressource}}(final String id);

{{/aDetail}}
{{#estReference}}
    // GET /api/{{ressources}} : les options d'une combobox, triées par libellé.
    List<{{Ressource}}OptionDto> get{{Ressource}}Options();

{{/estReference}}
{{#aSearch}}
    // GET /api/{{ressources}}/filtres : les filtres enregistrés, triés par nom.
    List<{{Ressource}}SavedFilterDto> get{{Ressource}}SavedFilters();

    // GET /api/{{ressources}}/filtres/{id} : un filtre enregistré.
    {{Ressource}}SavedFilterDto get{{Ressource}}Filter(final String id);

    // POST /api/{{ressources}}/filtres : enregistre un filtre.
    {{Ressource}}SavedFilterDto save{{Ressource}}Filter(final {{Ressource}}FilterInputDto input);

{{/aSearch}}
}
