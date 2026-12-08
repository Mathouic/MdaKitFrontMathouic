{{! L'occurrence demandée n'existe pas : 404 (09-architecture-api-bff, section 5). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

// L'occurrence demandée n'existe pas (404) : jamais null en réponse (09-architecture-api-bff.md,
// section 5).
public class NotFoundServiceException extends ServiceException {
    public NotFoundServiceException(final String message) {
        super(message);
    }

}
