{{! Les données du mock (09-architecture-api-bff, section 10 ; refresh-backend-mock, section 4.2), une }}
{{! classe par domaine : une collection par ressource et par entité qui a une recherche, chargées depuis }}
{{! le jeu de données. `lecture` (l'expression qui lit un champ d'une ligne), `importsStore` : calculés. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

{{#importsStore}}
import {{importe}};
{{/importsStore}}

// Les données du mock : une collection par ressource, et une par entité qui a une recherche (ses
// filtres enregistrés), chargées à la création depuis le jeu de données initial (MockDataReader). Les
// écritures restent en mémoire : un redémarrage revient au jeu initial (09-architecture-api-bff.md,
// section 10). Une occurrence du fichier à qui il manque un champ le reçoit à null (une liste vide
// pour une composition multiple), avec un avertissement ; un champ en trop est ignoré, avec un
// avertissement ; une valeur du mauvais type arrête le démarrage.
public class MockStore {
    private final long delayMs;

{{#ressourcesMock}}
    private final MockCollection<{{Ressource}}Record> {{ressource}}Records = new MockCollection<{{Ressource}}Record> ({{Ressource}}Record::id);

{{#aSearch}}
    private final MockCollection<{{Ressource}}SavedFilterDto> {{ressource}}SavedFilters = new MockCollection<{{Ressource}}SavedFilterDto> ({{Ressource}}SavedFilterDto::id);

{{/aSearch}}
{{/ressourcesMock}}
    public MockStore(final MockDataReader reader, final long delayMs) {
        this.delayMs = delayMs;
{{#ressourcesMock}}
        for (Map<String, Object> row : reader.read("{{ressources}}.json")) {
            check("{{ressources}}.json", row, List.of({{#composantsRecord}}"{{nom}}"{{^dernier}}, {{/dernier}}{{/composantsRecord}}));
            this.{{ressource}}Records.put(new {{Ressource}}Record({{#composantsRecord}}{{lecture}}{{^dernier}}, {{/dernier}}{{/composantsRecord}}));
        }
        System.out.println("[mock] {{ressources}}.json : " + this.{{ressource}}Records.all().size() + " occurrences");
{{#aSearch}}
        for (Map<String, Object> row : reader.read("{{ressources}}-filtres.json")) {
            check("{{ressources}}-filtres.json", row, List.of("id", "name", "criteria"));
            this.{{ressource}}SavedFilters.put(new {{Ressource}}SavedFilterDto(text(row, "id"), text(row, "name"), {{ressource}}Criteria(row, "criteria")));
        }
        System.out.println("[mock] {{ressources}}-filtres.json : " + this.{{ressource}}SavedFilters.all().size() + " filtres");
{{/aSearch}}
{{/ressourcesMock}}
    }

{{#ressourcesMock}}
    // Les occurrences de /api/{{ressources}}.
    public MockCollection<{{Ressource}}Record> {{ressource}}Records() {
        return this.{{ressource}}Records;
    }

{{#aSearch}}
    // Les filtres enregistrés de /api/{{ressources}}/filtres.
    public MockCollection<{{Ressource}}SavedFilterDto> {{ressource}}SavedFilters() {
        return this.{{ressource}}SavedFilters;
    }

{{/aSearch}}
{{/ressourcesMock}}
    // Attend le délai de réponse (mock.delay-ms), pour voir les attentes du front.
    public void pause() {
        if (this.delayMs <= 0)
            return;
        try {
            Thread.sleep(this.delayMs);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }

{{#ressourcesMock}}
{{#aSearch}}
    // Les critères d'un filtre enregistré du jeu de données, gardés tels quels.
    private static List<{{Ressource}}CriterionDto> {{ressource}}Criteria(final Map<String, Object> row, final String field) {
        List<{{Ressource}}CriterionDto> criteria = new ArrayList<{{Ressource}}CriterionDto> ();
        for (Map<String, Object> criterion : rows(row, field)) {
            criteria.add(new {{Ressource}}CriterionDto(text(criterion, "attribute"), text(criterion, "operator"), values(criterion, "values")));
        }
        return criteria;
    }

{{/aSearch}}
{{/ressourcesMock}}
{{#parties}}
    // Une partie {{Partie}} ({{Ressource}}.{{role}}) du jeu de données, ou null.
    private static {{Partie}}Dto {{partie}}Dto(final Map<String, Object> row) {
        if (row == null)
            return null;
        return new {{Partie}}Dto({{#composants}}{{lecture}}{{^dernier}}, {{/dernier}}{{/composants}});
    }

{{#multiple}}
    // Les parties {{Partie}} ({{Ressource}}.{{role}}) du jeu de données ; absentes, une liste vide.
    private static List<{{Partie}}Dto> {{partie}}Dtos(final Map<String, Object> row, final String field) {
        List<{{Partie}}Dto> parts = new ArrayList<{{Partie}}Dto> ();
        for (Map<String, Object> part : rows(row, field)) {
            parts.add({{partie}}Dto(part));
        }
        return parts;
    }

{{/multiple}}
{{/parties}}
    // Signale un champ du PIM absent de la ligne (il vaudra null, ou une liste vide) et un champ inconnu
    // du PIM (ignoré).
    private static void check(final String file, final Map<String, Object> row, final List<String> fields) {
        for (String field : fields) {
            if (!row.containsKey(field))
                System.out.println("[mock] avertissement : " + file + ", occurrence " + row.get("id") + " sans le champ « " + field + " » (vide)");
        }
        for (String key : row.keySet()) {
            if (!fields.contains(key))
                System.out.println("[mock] avertissement : " + file + ", occurrence " + row.get("id") + " : champ « " + key + " » inconnu du PIM, ignoré");
        }
    }

    // Un texte, ou une identité.
    private static String text(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        return value == null ? null : value.toString();
    }

    // Un entier (Integer du PIM).
    private static Long integer(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        if (value == null)
            return null;
        if (value instanceof Number number)
            return number.longValue();
        throw invalidValue(row, field);
    }

    // Un réel (Real du PIM).
    private static Double real(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        if (value == null)
            return null;
        if (value instanceof Number number)
            return number.doubleValue();
        throw invalidValue(row, field);
    }

    // Un booléen.
    private static Boolean bool(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        if (value == null)
            return null;
        if (value instanceof Boolean flag)
            return flag;
        throw invalidValue(row, field);
    }

    // Un objet JSON (une partie d'un cartouche), ou null.
    @SuppressWarnings("unchecked")
    private static Map<String, Object> object(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        if (value == null)
            return null;
        if (value instanceof Map)
            return (Map<String, Object>) value;
        throw invalidValue(row, field);
    }

    // Un tableau JSON d'objets (parties d'une liste éditable, critères) ; absent, une liste vide.
    @SuppressWarnings("unchecked")
    private static List<Map<String, Object>> rows(final Map<String, Object> row, final String field) {
        List<Map<String, Object>> result = new ArrayList<Map<String, Object>> ();
        Object value = row.get(field);
        if (value == null)
            return result;
        if (!(value instanceof List))
            throw invalidValue(row, field);
        for (Object item : (List<Object>) value) {
            if (!(item instanceof Map))
                throw invalidValue(row, field);
            result.add((Map<String, Object>) item);
        }
        return result;
    }

    // Un tableau JSON de valeurs (les valeurs d'un critère) ; absent, une liste vide.
    @SuppressWarnings("unchecked")
    private static List<Object> values(final Map<String, Object> row, final String field) {
        Object value = row.get(field);
        if (value == null)
            return new ArrayList<Object> ();
        if (!(value instanceof List))
            throw invalidValue(row, field);
        return new ArrayList<Object> ((List<Object>) value);
    }

    private static IllegalStateException invalidValue(final Map<String, Object> row, final String field) {
        return new IllegalStateException("[mock] occurrence " + row.get("id") + " : valeur du mauvais type pour le champ « " + field + " »");
    }

}
