{{! Gabarit de l'exception de la DAL (12-architecture-dal, section 3.2) : commune au domaine. }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{racineDal}};

public class RepositoryException extends java.lang.RuntimeException {
    public RepositoryException(final String message) {
        super(message);
    }

    public RepositoryException(final String message, final Throwable cause) {
        super(message, cause);
    }

}
