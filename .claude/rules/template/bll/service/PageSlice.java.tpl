{{! Le découpage d'une liste en pages (09-architecture-api-bff, section 7.1) : un par domaine. }}
// GÉNÉRÉ par le skill refresh-bll (09-architecture-api-bff.md, section 7.1) :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetService}};

import java.util.ArrayList;
import java.util.List;

// La page demandée d'une liste lue en entier, en attendant une lecture paginée dans la DAL
// (09-architecture-api-bff.md, section 7.5).
public final class PageSlice {
    private PageSlice() {
    }

    // Les éléments de la page (à partir de 1) ; une page au-delà de la dernière rend une liste vide.
    public static <T> List<T> of(final List<T> all, final int page, final int size) {
        List<T> result = new ArrayList<T> ();
        long from = (long) (page - 1) * size;
        long to = Math.min(all.size(), from + size);
        for (long index = from; index < to; index++) {
            result.add(all.get((int) index));
        }
        return result;
    }

    // Le nombre de pages : au moins 1, même pour une liste vide.
    public static int totalPages(final int total, final int size) {
        return Math.max(1, Math.ceilDiv(total, size));
    }

}
