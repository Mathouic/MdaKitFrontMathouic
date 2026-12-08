{{! Les critères d'une recherche appliqués aux lignes de la liste par le mock (refresh-backend-mock, }}
{{! section 3.2 ; 08-vue-search, section 2) : la copie, propre au mock, de <X>SearchFilter de la }}
{{! production (le mock ne dépend que du contrat). `criteresFiltrables` : les critères qui sont un }}
{{! champ de <X>ItemDto ; `importsFiltreMock` : calculé (09, section 17). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

{{#importsFiltreMock}}
import {{importe}};
{{/importsFiltreMock}}

// Les critères de la recherche {{EcranSearch}} appliqués aux lignes de la liste {{EcranList}} par le mock,
// données calculées comprises, comme la production ({{Ressource}}SearchFilter) : un texte sans tenir
// compte de la casse, un nombre par sa valeur, une date AAAA-MM-JJ par l'ordre des chaînes, bornes
// de between incluses ; une valeur null ne satisfait aucun critère, sauf notEquals. Les critères
// ont été contrôlés par {{Ressource}}ConventionValidator.
public final class {{Ressource}}MockSearchFilter {
    private {{Ressource}}MockSearchFilter() {
    }

    // Les lignes qui satisfont tous les critères, dans leur ordre ; sans critère, toutes.
    public static List<{{Ressource}}ItemDto> filter(final List<{{Ressource}}ItemDto> items, final List<{{Ressource}}CriterionDto> criteria) {
        List<{{Ressource}}ItemDto> kept = new ArrayList<{{Ressource}}ItemDto> ();
        for ({{Ressource}}ItemDto item : items) {
            if (matchesAll(item, criteria))
                kept.add(item);
        }
        return kept;
    }

    private static boolean matchesAll(final {{Ressource}}ItemDto item, final List<{{Ressource}}CriterionDto> criteria) {
        if (criteria == null)
            return true;
        for ({{Ressource}}CriterionDto criterion : criteria) {
            if (!matches(valueOf(item, criterion.attribute()), criterion))
                return false;
        }
        return true;
    }

    // La valeur de l'attribut filtré dans une ligne ; null pour un critère qui n'est pas un champ
    // de la ligne (avertissement V16).
    private static Object valueOf(final {{Ressource}}ItemDto item, final String attribute) {
        switch (attribute) {
{{#criteresFiltrables}}
            case "{{nom}}":
                return item.{{nom}}();
{{/criteresFiltrables}}
            default:
                return null;
        }
    }

    private static boolean matches(final Object value, final {{Ressource}}CriterionDto criterion) {
        String operator = criterion.operator();
        if (value == null)
            return "notEquals".equals(operator);
        Object first = criterion.values().get(0);
        switch (operator) {
            case "contains":
                return lower(value).contains(lower(first));
            case "startsWith":
                return lower(value).startsWith(lower(first));
            case "endsWith":
                return lower(value).endsWith(lower(first));
            case "equals":
                return compare(value, first) == 0;
            case "notEquals":
                return compare(value, first) != 0;
            case "lessThan":
                return compare(value, first) < 0;
            case "lessOrEqual":
                return compare(value, first) <= 0;
            case "greaterThan":
                return compare(value, first) > 0;
            case "greaterOrEqual":
                return compare(value, first) >= 0;
            case "between":
                return compare(value, first) >= 0 && compare(value, criterion.values().get(1)) <= 0;
            default:
                return false;
        }
    }

    private static String lower(final Object value) {
        return value.toString().toLowerCase(Locale.ROOT);
    }

    // Un nombre par sa valeur ; un booléen par égalité ; un texte, une date et une identité par
    // l'ordre des chaînes, sans tenir compte de la casse.
    private static int compare(final Object value, final Object bound) {
        if (value instanceof Number number && bound instanceof Number other)
            return Double.compare(number.doubleValue(), other.doubleValue());
        if (value instanceof Boolean flag && bound instanceof Boolean other)
            return flag.equals(other) ? 0 : 1;
        return lower(value).compareTo(lower(bound));
    }

}
