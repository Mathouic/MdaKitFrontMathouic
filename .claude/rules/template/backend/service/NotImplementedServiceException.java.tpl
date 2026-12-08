{{! Une opération du contrat que la production ne sait pas encore réaliser : 501. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetRacine}};

// Le service de production ne sait pas encore réaliser cette opération du contrat (501), ex. les
// filtres enregistrés tant que la DAL n'a pas d'entité pour eux (09-architecture-api-bff.md,
// section 16, question 2). Le mock, qui réalise tout le contrat, ne la lève jamais.
public class NotImplementedServiceException extends ServiceException {
    public NotImplementedServiceException(final String message) {
        super(message);
    }

}
