{{! La demande refusée : 400 (09-architecture-api-bff, sections 5 et 8 ; 13-exceptions, section 4). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

import java.util.LinkedHashMap;
import java.util.Map;

// La demande est refusée (400) : `errors` associe un champ à sa raison, en français. Une seule
// exception réunit toutes les erreurs d'une demande (convention et métier), pour que le front
// les montre ensemble, chacune sous le champ de même nom (13-exceptions.md, section 5.3).
public class InvalidServiceException extends ServiceException {
    private final Map<String, String> errors;

    public InvalidServiceException(final String message, final Map<String, String> errors) {
        super(message);
        this.errors = new LinkedHashMap<String, String> (errors);
    }

    public Map<String, String> getErrors() {
        return this.errors;
    }

}
