{{! Une collection en mémoire du mock (09-architecture-api-bff, section 10), une classe par domaine. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMock}};

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;

// Une collection en mémoire, dans l'ordre d'insertion, protégée par synchronized (Tomcat sert les
// requêtes en parallèle). Un nouvel identifiant est le plus grand identifiant numérique + 1, en
// chaîne ; un UUID si un identifiant n'est pas numérique.
public final class MockCollection<T> {
    private final Function<T, String> idOf;

    private final Map<String, T> items = new LinkedHashMap<String, T> ();

    public MockCollection(final Function<T, String> idOf) {
        this.idOf = idOf;
    }

    // Toutes les occurrences, dans l'ordre d'insertion : une copie.
    public synchronized List<T> all() {
        return new ArrayList<T> (this.items.values());
    }

    // L'occurrence d'identifiant `id`, ou null.
    public synchronized T get(final String id) {
        return this.items.get(id);
    }

    // Ajoute, ou remplace l'occurrence de même identifiant (une modification garde sa place).
    public synchronized void put(final T item) {
        this.items.put(this.idOf.apply(item), item);
    }

    // Retire l'occurrence d'identifiant `id` ; faux si elle n'existait pas.
    public synchronized boolean remove(final String id) {
        return this.items.remove(id) != null;
    }

    // Un identifiant neuf : le plus grand identifiant numérique + 1, ou un UUID.
    public synchronized String nextId() {
        long max = 0;
        for (String id : this.items.keySet()) {
            try {
                max = Math.max(max, Long.parseLong(id));
            } catch (NumberFormatException notNumeric) {
                return UUID.randomUUID().toString();
            }
        }
        return String.valueOf(max + 1);
    }

}
