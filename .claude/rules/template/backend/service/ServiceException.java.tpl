{{! L'exception mère du service (09-architecture-api-bff, section 5 ; 13-exceptions, section 4.1). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

// Une demande que le service refuse, non contrôlée : ApiErrors (module api) la traduit en statut
// HTTP, et nulle part ailleurs (09-architecture-api-bff.md, section 12).
public abstract class ServiceException extends RuntimeException {
    protected ServiceException(final String message) {
        super(message);
    }

}
