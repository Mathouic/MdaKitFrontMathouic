{{! Les contrôles de convention d'une ressource (09-architecture-api-bff, section 8) : déduits du PIM }}
{{! front, sur les DTO seuls, sans base ; partagés par le mock et la production. Une méthode publique }}
{{! par opération qui a des contrôles ; elle AJOUTE ses erreurs à la Map reçue. Listes calculées : }}
{{! obligatoiresInput, cartouchesInput, listesInput, criteres, importsValidateur (09, section 17). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

{{#importsValidateur}}
import {{importe}};
{{/importsValidateur}}

// Les contrôles de convention de la ressource {{Ressource}}, déduits du PIM front : les mêmes textes
// que la validation générée du front (« Ce champ est obligatoire. »), pour qu'une erreur qui lui
// aurait échappé s'affiche de la même façon (13-exceptions.md, section 4.2). Les règles métier sont
// dans {{Ressource}}ServiceBusinessRule (production) ; le mock vérifie lui-même les références.
public final class {{Ressource}}ConventionValidator {
{{#aForm}}
    private static final String OBLIGATOIRE = "Ce champ est obligatoire.";

{{/aForm}}
{{^aForm}}
{{#aSearch}}
    private static final String OBLIGATOIRE = "Ce champ est obligatoire.";

{{/aSearch}}
{{/aForm}}
{{#aPage}}
    private static final String ENTIER_POSITIF = "Un entier supérieur ou égal à 1 est attendu.";

{{/aPage}}
    private {{Ressource}}ConventionValidator() {
    }

{{#aList}}
    // get{{Ressource}}Page : page et taille sont des entiers ≥ 1 (clés : les noms de l'adresse).
    public static void validGet{{Ressource}}Page(final int page, final int size, final Map<String, String> errors) {
        validPage(page, size, errors);
    }

{{/aList}}
{{#aSearch}}
    // search{{Ressource}}Page : la page, puis chaque critère (clé criteria[<rang>]).
    public static void validSearch{{Ressource}}Page(final int page, final int size, final {{Ressource}}SearchDto search, final Map<String, String> errors) {
        validPage(page, size, errors);
        if (search != null)
            validCriteria(search.criteria(), errors);
    }

    // save{{Ressource}}Filter : le nom du filtre est obligatoire, ses critères valides.
    public static void validSave{{Ressource}}Filter(final {{Ressource}}FilterInputDto input, final Map<String, String> errors) {
        if (input.name() == null || input.name().trim().isEmpty())
            errors.put("name", OBLIGATOIRE);
        validCriteria(input.criteria(), errors);
    }

{{/aSearch}}
{{#aForm}}
    // create{{Ressource}} : les champs obligatoires du formulaire {{EcranForm}}.
    public static void validCreate{{Ressource}}(final {{Ressource}}InputDto input, final Map<String, String> errors) {
        validInput(input, errors);
    }

    // update{{Ressource}} : les mêmes contrôles que la création.
    public static void validUpdate{{Ressource}}(final {{Ressource}}InputDto input, final Map<String, String> errors) {
        validInput(input, errors);
    }

    // Un champ de multiplicité 1 est obligatoire : une chaîne non vide après trim(), une valeur non
    // null. Un booléen n'est jamais contrôlé (une case à cocher n'est jamais vide).
    private static void validInput(final {{Ressource}}InputDto input, final Map<String, String> errors) {
{{#obligatoiresInput}}
{{#chaine}}
        if (input.{{champ}}() == null || input.{{champ}}().trim().isEmpty())
            errors.put("{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{^chaine}}
        if (input.{{champ}}() == null)
            errors.put("{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{/obligatoiresInput}}
{{#cartouchesInput}}
        if (input.{{role}}() == null)
            errors.put("{{role}}", OBLIGATOIRE);
        else {
{{#obligatoires}}
{{#chaine}}
            if (input.{{role}}().{{champ}}() == null || input.{{role}}().{{champ}}().trim().isEmpty())
                errors.put("{{role}}.{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{^chaine}}
            if (input.{{role}}().{{champ}}() == null)
                errors.put("{{role}}.{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{/obligatoires}}
        }
{{/cartouchesInput}}
{{#listesInput}}
        if (input.{{role}}() != null) {
            for (int rank = 0; rank < input.{{role}}().size(); rank++) {
                {{Partie}}Dto part = input.{{role}}().get(rank);
{{#obligatoires}}
{{#chaine}}
                if (part.{{champ}}() == null || part.{{champ}}().trim().isEmpty())
                    errors.put("{{role}}[" + rank + "].{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{^chaine}}
                if (part.{{champ}}() == null)
                    errors.put("{{role}}[" + rank + "].{{champ}}", OBLIGATOIRE);
{{/chaine}}
{{/obligatoires}}
            }
        }
{{/listesInput}}
    }

{{/aForm}}
{{#aPage}}
    private static void validPage(final int page, final int size, final Map<String, String> errors) {
        if (page < 1)
            errors.put("page", ENTIER_POSITIF);
        if (size < 1)
            errors.put("taille", ENTIER_POSITIF);
    }

{{/aPage}}
{{#aSearch}}
    private static void validCriteria(final List<{{Ressource}}CriterionDto> criteria, final Map<String, String> errors) {
        if (criteria == null)
            return;
        for (int rank = 0; rank < criteria.size(); rank++) {
            String error = criterionError(criteria.get(rank));
            if (error != null)
                errors.put("criteria[" + rank + "]", error);
        }
    }

    // La raison du refus d'un critère, ou null s'il est valide (08-vue-search.md, section 2) :
    // attribut connu, opérateur permis pour son genre, une valeur (deux pour between) du bon type.
    private static String criterionError(final {{Ressource}}CriterionDto criterion) {
        if (criterion == null || criterion.attribute() == null)
            return "Un critère doit nommer son attribut.";
        String kind = kindOf(criterion.attribute());
        if (kind == null)
            return "Attribut inconnu : " + criterion.attribute() + ".";
        if (!operatorsOf(kind).contains(criterion.operator()))
            return "Opérateur interdit pour " + criterion.attribute() + " : " + criterion.operator() + ".";
        int expected = "between".equals(criterion.operator()) ? 2 : 1;
        if (criterion.values() == null || criterion.values().size() != expected)
            return expected == 2 ? "Deux valeurs sont attendues." : "Une valeur est attendue.";
        for (Object value : criterion.values()) {
            if (!hasKind(value, kind))
                return "Valeur du mauvais type pour " + criterion.attribute() + ".";
        }
        return null;
    }

    // Le genre de chaque critère de la recherche {{EcranSearch}} : texte, nombre, date, booleen, ou
    // identite (combobox, <rôle>Id) ; null pour un attribut inconnu.
    private static String kindOf(final String attribute) {
        switch (attribute) {
{{#criteres}}
            case "{{nom}}":
                return "{{genre}}";
{{/criteres}}
            default:
                return null;
        }
    }

    private static List<String> operatorsOf(final String kind) {
        switch (kind) {
            case "texte":
                return List.of("contains", "startsWith", "endsWith", "equals");
            case "nombre":
            case "date":
                return List.of("equals", "notEquals", "lessThan", "lessOrEqual", "greaterThan", "greaterOrEqual", "between");
            default:
                return List.of("equals");
        }
    }

    private static boolean hasKind(final Object value, final String kind) {
        switch (kind) {
            case "nombre":
                return value instanceof Number;
            case "booleen":
                return value instanceof Boolean;
            default:
                return value instanceof String;
        }
    }

{{/aSearch}}
}
