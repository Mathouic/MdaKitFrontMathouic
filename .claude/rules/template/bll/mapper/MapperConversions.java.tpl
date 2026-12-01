{{! Gabarit des conversions du domaine (10-mapper, sections 6 et 9.2) : un par domaine. }}
// GÉNÉRÉ par le skill refresh-bll (10-mapper.md, section 6) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMapper}};

import java.time.LocalDate;

// Les conversions entre les types des DTO (le langage du front) et ceux des entités de la DAL
// (10-mapper.md, section 6). Un DTO accepte null ; un type primitif de l'entité ne l'accepte
// pas : null y devient la valeur par défaut.
public final class MapperConversions {
    private MapperConversions() {
    }

    // Integer du front (Long) → Integer de la DAL (int) ; ArithmeticException au-delà d'un int.
    public static int toInt(final Long value) {
        if (value == null)
            return 0;
        return Math.toIntExact(value);
    }

    public static Long toLong(final int value) {
        return Long.valueOf(value);
    }

    // Real du front (Double) → EFloat de la DAL (float).
    public static float toFloat(final Double value) {
        if (value == null)
            return 0f;
        return value.floatValue();
    }

    // Par l'écriture décimale du float : 0.1f donne 0.1, et non 0.10000000149011612.
    public static Double toDouble(final float value) {
        return Double.valueOf(Float.toString(value));
    }

    public static boolean toBoolean(final Boolean value) {
        if (value == null)
            return false;
        return value.booleanValue();
    }

    public static Boolean toBooleanObject(final boolean value) {
        return Boolean.valueOf(value);
    }

    // Date du front (AAAA-MM-JJ) → EDate de la DAL (LocalDate) ; DateTimeParseException si illisible.
    public static LocalDate toLocalDate(final String value) {
        if (value == null)
            return null;
        return LocalDate.parse(value);
    }

    public static String toIsoDate(final LocalDate value) {
        if (value == null)
            return null;
        return value.toString();
    }

}
