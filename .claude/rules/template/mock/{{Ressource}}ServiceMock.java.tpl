{{! Le mock d'une ressource (09-architecture-api-bff, section 10 ; refresh-backend-mock, section 3) : }}
{{! I<X>Service réalisé en mémoire, opération par opération, dans l'ordre du contrat. Calculés (09, }}
{{! section 17) : `composantsRecord` (`creation`, `modification`), `valeurMock` des composants des DTO, }}
{{! `calculs`, `referencesMock`, `aValidation`, `importsServiceMock`. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

{{#importsServiceMock}}
import {{importe}};
{{/importsServiceMock}}

// Le mock de la ressource {{Ressource}} (/api/{{ressources}}) : I{{Ressource}}Service réalisé en mémoire, uniquement
// pour tester le front (09-architecture-api-bff.md, section 10). Les mêmes contrôles de convention
// que la production ({{Ressource}}ConventionValidator) et les mêmes exceptions, donc les mêmes réponses
// d'erreur ; les références désignées et l'occurrence à modifier sont cherchées dans les données du
// mock. Ni transaction, ni règle métier, ni mapper ; aucune annotation Spring (MockConfiguration le
// déclare).
public class {{Ressource}}ServiceMock implements I{{Ressource}}Service {
    private final MockStore store;

    public {{Ressource}}ServiceMock(final MockStore store) {
        this.store = store;
    }

{{#aList}}
    // get{{Ressource}}Page : la page demandée de toutes les occurrences, dans l'ordre du jeu de données.
    @Override
    public {{Ressource}}PageDto get{{Ressource}}Page(final int page, final int size) {
        System.out.println("[mock] get{{Ressource}}Page : " + page + ", " + size);
        this.store.pause();
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validGet{{Ressource}}Page(page, size, errors);
        throwIfInvalid(errors);
        return page(items(), page, size);
    }

{{/aList}}
{{#aSearch}}
    // search{{Ressource}}Page : les lignes de la liste, données calculées comprises, qui satisfont tous les
    // critères (ceux du filtre enregistré si filterId n'est pas null), puis la page.
    @Override
    public {{Ressource}}PageDto search{{Ressource}}Page(final int page, final int size, final {{Ressource}}SearchDto search) {
        System.out.println("[mock] search{{Ressource}}Page : " + page + ", " + size + ", " + search);
        this.store.pause();
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validSearch{{Ressource}}Page(page, size, search, errors);
        throwIfInvalid(errors);
        List<{{Ressource}}CriterionDto> criteria = search == null ? null : search.criteria();
        if (search != null && search.filterId() != null)
            criteria = findFilter(search.filterId()).criteria();
        return page({{Ressource}}MockSearchFilter.filter(items(), criteria), page, size);
    }

{{/aSearch}}
{{#aDetailOuForm}}
    // get{{Ressource}} : l'occurrence ; 404 si elle n'existe pas.
    @Override
    public {{Ressource}}Dto get{{Ressource}}(final String id) {
        System.out.println("[mock] get{{Ressource}} : " + id);
        this.store.pause();
        return toDto(find(id));
    }

{{/aDetailOuForm}}
{{#aForm}}
    // create{{Ressource}} : les contrôles de convention et les références, puis une occurrence neuve,
    // d'identifiant donné par le mock.
    @Override
    public {{Ressource}}Dto create{{Ressource}}(final {{Ressource}}InputDto input) {
        System.out.println("[mock] create{{Ressource}} : " + input);
        this.store.pause();
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validCreate{{Ressource}}(input, errors);
        validReferences(input, errors);
        throwIfInvalid(errors);
        {{Ressource}}Record record = new {{Ressource}}Record({{#composantsRecord}}{{creation}}{{^dernier}}, {{/dernier}}{{/composantsRecord}});
        this.store.{{ressource}}Records().put(record);
        return toDto(record);
    }

    // update{{Ressource}} : l'occurrence à modifier (404), les contrôles, puis l'occurrence remplacée ; un
    // champ que le formulaire ne porte pas garde sa valeur.
    @Override
    public {{Ressource}}Dto update{{Ressource}}(final {{Ressource}}InputDto input) {
        System.out.println("[mock] update{{Ressource}} : " + input);
        this.store.pause();
        {{Ressource}}Record existing = find(input.id());
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validUpdate{{Ressource}}(input, errors);
        validReferences(input, errors);
        throwIfInvalid(errors);
        {{Ressource}}Record record = new {{Ressource}}Record({{#composantsRecord}}{{modification}}{{^dernier}}, {{/dernier}}{{/composantsRecord}});
        this.store.{{ressource}}Records().put(record);
        return toDto(record);
    }

{{/aForm}}
{{#aDetail}}
    // delete{{Ressource}} : 404 si l'occurrence n'existe pas. Sans contrôle d'intégrité : une occurrence
    // encore désignée par une autre peut être supprimée (son libellé calculé devient null).
    @Override
    public void delete{{Ressource}}(final String id) {
        System.out.println("[mock] delete{{Ressource}} : " + id);
        this.store.pause();
        if (!this.store.{{ressource}}Records().remove(id))
            throw new NotFoundServiceException("{{Ressource}} " + id + " introuvable.");
    }

{{/aDetail}}
{{#estReference}}
    // get{{Ressource}}Options : toutes les occurrences, en options, triées par libellé ({{libelleOption}}).
    @Override
    public List<{{Ressource}}OptionDto> get{{Ressource}}Options() {
        System.out.println("[mock] get{{Ressource}}Options");
        this.store.pause();
        List<{{Ressource}}OptionDto> result = new ArrayList<{{Ressource}}OptionDto> ();
        for ({{Ressource}}Record record : this.store.{{ressource}}Records().all()) {
            result.add(new {{Ressource}}OptionDto({{#composantsOption}}{{valeurMock}}{{^dernier}}, {{/dernier}}{{/composantsOption}}));
        }
        result.sort(Comparator.comparing({{Ressource}}OptionDto::{{libelleOption}}, Comparator.nullsLast(Comparator.naturalOrder())));
        return result;
    }

{{/estReference}}
{{#aSearch}}
    // get{{Ressource}}SavedFilters : les filtres enregistrés, triés par nom.
    @Override
    public List<{{Ressource}}SavedFilterDto> get{{Ressource}}SavedFilters() {
        System.out.println("[mock] get{{Ressource}}SavedFilters");
        this.store.pause();
        List<{{Ressource}}SavedFilterDto> result = this.store.{{ressource}}SavedFilters().all();
        result.sort(Comparator.comparing({{Ressource}}SavedFilterDto::name, Comparator.nullsLast(Comparator.naturalOrder())));
        return result;
    }

    // get{{Ressource}}Filter : un filtre enregistré ; 404 s'il n'existe pas.
    @Override
    public {{Ressource}}SavedFilterDto get{{Ressource}}Filter(final String id) {
        System.out.println("[mock] get{{Ressource}}Filter : " + id);
        this.store.pause();
        return findFilter(id);
    }

    // save{{Ressource}}Filter : le nom et les critères contrôlés, puis un filtre neuf, ses critères gardés
    // tels que reçus.
    @Override
    public {{Ressource}}SavedFilterDto save{{Ressource}}Filter(final {{Ressource}}FilterInputDto input) {
        System.out.println("[mock] save{{Ressource}}Filter : " + input);
        this.store.pause();
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validSave{{Ressource}}Filter(input, errors);
        throwIfInvalid(errors);
        List<{{Ressource}}CriterionDto> criteria = input.criteria() == null ? new ArrayList<{{Ressource}}CriterionDto> () : input.criteria();
        {{Ressource}}SavedFilterDto filter = new {{Ressource}}SavedFilterDto(this.store.{{ressource}}SavedFilters().nextId(), input.name().trim(), criteria);
        this.store.{{ressource}}SavedFilters().put(filter);
        return filter;
    }

{{/aSearch}}
{{#aDetailOuForm}}
    // L'occurrence d'identifiant `id` ; NotFoundServiceException (404) si elle n'existe pas.
    private {{Ressource}}Record find(final String id) {
        {{Ressource}}Record record = this.store.{{ressource}}Records().get(id);
        if (record == null)
            throw new NotFoundServiceException("{{Ressource}} " + id + " introuvable.");
        return record;
    }

    // L'occurrence lue ou enregistrée : ses champs gardés, et les données calculées.
    private {{Ressource}}Dto toDto(final {{Ressource}}Record record) {
        return new {{Ressource}}Dto({{#composantsDto}}{{valeurMock}}{{^dernier}}, {{/dernier}}{{/composantsDto}});
    }

{{/aDetailOuForm}}
{{#aList}}
    // Toutes les lignes de la liste {{EcranList}}, dans l'ordre du jeu de données, données calculées comprises.
    private List<{{Ressource}}ItemDto> items() {
        List<{{Ressource}}ItemDto> items = new ArrayList<{{Ressource}}ItemDto> ();
        for ({{Ressource}}Record record : this.store.{{ressource}}Records().all()) {
            items.add(new {{Ressource}}ItemDto({{#composantsItem}}{{valeurMock}}{{^dernier}}, {{/dernier}}{{/composantsItem}}));
        }
        return items;
    }

    // La page demandée (à partir de 1) ; une page au-delà de la dernière rend une liste vide ; au moins
    // une page, même sans ligne.
    private static {{Ressource}}PageDto page(final List<{{Ressource}}ItemDto> all, final int page, final int size) {
        List<{{Ressource}}ItemDto> items = new ArrayList<{{Ressource}}ItemDto> ();
        long from = (long) (page - 1) * size;
        long to = Math.min(all.size(), from + size);
        for (long index = from; index < to; index++) {
            items.add(all.get((int) index));
        }
        return new {{Ressource}}PageDto(items, page, size, all.size(), Math.max(1, Math.ceilDiv(all.size(), size)));
    }

{{/aList}}
{{#aSearch}}
    // Le filtre enregistré d'identifiant `id` ; NotFoundServiceException (404) s'il n'existe pas.
    private {{Ressource}}SavedFilterDto findFilter(final String id) {
        {{Ressource}}SavedFilterDto filter = this.store.{{ressource}}SavedFilters().get(id);
        if (filter == null)
            throw new NotFoundServiceException("Filtre de {{Ressource}} " + id + " introuvable.");
        return filter;
    }

{{/aSearch}}
{{#calculs}}
    // Donnée calculée `{{nom}}` : le libellé ({{libelleRef}}) de l'occurrence de {{RessourceRef}} désignée par
    // {{champ}}, ou null si elle n'existe pas.
    private String {{nom}}Of(final {{Ressource}}Record record) {
        if (record.{{champ}}() == null)
            return null;
        {{RessourceRef}}Record reference = this.store.{{ressourceRef}}Records().get(record.{{champ}}());
        return reference == null ? null : reference.{{libelleRef}}();
    }

{{/calculs}}
{{#aForm}}
    // Chaque référence désignée existe dans les données du mock (la production le vérifie dans sa
    // règle métier) : sinon une erreur sous son champ.
    private void validReferences(final {{Ressource}}InputDto input, final Map<String, String> errors) {
{{#referencesMock}}
        if (input.{{champ}}() != null && this.store.{{ressourceRef}}Records().get(input.{{champ}}()) == null)
            errors.put("{{champ}}", "{{Reference}} " + input.{{champ}}() + " introuvable.");
{{/referencesMock}}
    }

{{/aForm}}
{{#aValidation}}
    // Une seule exception réunit toutes les erreurs d'une demande, comme en production.
    private void throwIfInvalid(final Map<String, String> errors) {
        if (!errors.isEmpty())
            throw new InvalidServiceException("La demande sur {{Ressource}} est refusée.", errors);
    }

{{/aValidation}}
}
