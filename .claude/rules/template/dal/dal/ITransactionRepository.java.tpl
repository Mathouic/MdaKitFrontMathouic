{{! Gabarit du contrat de transaction (12-architecture-dal, section 3.3) : commun au domaine. }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{racineDal}};

public interface ITransactionRepository {
    void begin();

    void rollback();

    void commit();

}
