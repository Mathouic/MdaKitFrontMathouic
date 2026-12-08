{{! L'API exposée d'une ressource (09-architecture-api-bff, section 6) : une route de 02-pim-vers-code, }}
{{! section 8, appelle UNE opération de I<X>Service. Un seul @PostMapping (création, modification), }}
{{! un seul @GetMapping sur la racine (liste, options, ou les deux). `importsControleur` : calculé. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetApi}};

{{#importsControleur}}
import {{importe}};
{{/importsControleur}}

// Les routes de /api/{{ressources}} (02-pim-vers-code.md, section 8). Ne fait que de l'HTTP : lire la
// requête, appeler une opération de I{{Ressource}}Service, rendre son résultat avec le statut de succès.
// Il ne sait pas s'il parle au mock ou à la production : la configuration Spring en décide
// (09-architecture-api-bff.md, section 11). Les erreurs sont traduites par ApiErrors.
@RestController
@RequestMapping("/api/{{ressources}}")
public class {{Ressource}}Controller {
{{#aPage}}
    // Taille de page quand la requête n'en donne pas : la plus petite du pager du front.
    private static final int DEFAULT_SIZE = 5;

{{/aPage}}
    private final I{{Ressource}}Service service;

    public {{Ressource}}Controller(final I{{Ressource}}Service service) {
        this.service = service;
    }

{{#aListEtReference}}
    // GET /api/{{ressources}} : avec page ou taille, une page de la liste {{EcranList}} ; sans les deux,
    // les options d'une combobox (un seul handler : deux sur le même chemin seraient refusés).
    @GetMapping
    public Object get{{Ressource}}PageOrOptions(@RequestParam(name = "page", required = false) final Integer page, @RequestParam(name = "taille", required = false) final Integer size) {
        if (page == null && size == null)
            return this.service.get{{Ressource}}Options();
        return this.service.get{{Ressource}}Page(page == null ? 1 : page, size == null ? DEFAULT_SIZE : size);
    }

{{/aListEtReference}}
{{#aListSeule}}
    // GET /api/{{ressources}}?page={n}&taille={t} : une page de la liste {{EcranList}} ; sans paramètre,
    // la page 1 de taille 5.
    @GetMapping
    public {{Ressource}}PageDto get{{Ressource}}Page(@RequestParam(name = "page", defaultValue = "1") final int page, @RequestParam(name = "taille", required = false) final Integer size) {
        return this.service.get{{Ressource}}Page(page, size == null ? DEFAULT_SIZE : size);
    }

{{/aListSeule}}
{{#aReferenceSeule}}
    // GET /api/{{ressources}} : les options d'une combobox, triées par libellé.
    @GetMapping
    public List<{{Ressource}}OptionDto> get{{Ressource}}Options() {
        return this.service.get{{Ressource}}Options();
    }

{{/aReferenceSeule}}
{{#aSearch}}
    // POST /api/{{ressources}}/recherche?page={n}&taille={t} : la liste filtrée par la recherche.
    @PostMapping("/recherche")
    public {{Ressource}}PageDto search{{Ressource}}Page(@RequestParam(name = "page", defaultValue = "1") final int page, @RequestParam(name = "taille", required = false) final Integer size, @RequestBody final {{Ressource}}SearchDto search) {
        return this.service.search{{Ressource}}Page(page, size == null ? DEFAULT_SIZE : size, search);
    }

    // GET /api/{{ressources}}/filtres : les filtres enregistrés.
    @GetMapping("/filtres")
    public List<{{Ressource}}SavedFilterDto> get{{Ressource}}SavedFilters() {
        return this.service.get{{Ressource}}SavedFilters();
    }

    // GET /api/{{ressources}}/filtres/{id} : un filtre enregistré ; 404.
    @GetMapping("/filtres/{id}")
    public {{Ressource}}SavedFilterDto get{{Ressource}}Filter(@PathVariable("id") final String id) {
        return this.service.get{{Ressource}}Filter(id);
    }

    // POST /api/{{ressources}}/filtres : enregistre un filtre ; 201.
    @PostMapping("/filtres")
    public ResponseEntity<{{Ressource}}SavedFilterDto> save{{Ressource}}Filter(@RequestBody final {{Ressource}}FilterInputDto input) {
        return ResponseEntity.status(HttpStatus.CREATED).body(this.service.save{{Ressource}}Filter(input));
    }

{{/aSearch}}
{{#aDetailOuForm}}
    // GET /api/{{ressources}}/{id} : une occurrence ; 404.
    @GetMapping("/{id}")
    public {{Ressource}}Dto get{{Ressource}}(@PathVariable("id") final String id) {
        return this.service.get{{Ressource}}(id);
    }

{{/aDetailOuForm}}
{{#aForm}}
    // POST /api/{{ressources}} : id du corps null, création (201) ; renseigné, modification (200). Une
    // traduction HTTP, pas une décision : le service ne reçoit que l'intention.
    @PostMapping
    public ResponseEntity<{{Ressource}}Dto> save{{Ressource}}(@RequestBody final {{Ressource}}InputDto input) {
        if (input.id() == null)
            return ResponseEntity.status(HttpStatus.CREATED).body(this.service.create{{Ressource}}(input));
        return ResponseEntity.ok(this.service.update{{Ressource}}(input));
    }

{{/aForm}}
{{#aDetail}}
    // DELETE /api/{{ressources}}/{id} : 204 ; 404.
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete{{Ressource}}(@PathVariable("id") final String id) {
        this.service.delete{{Ressource}}(id);
        return ResponseEntity.noContent().build();
    }

{{/aDetail}}
}
