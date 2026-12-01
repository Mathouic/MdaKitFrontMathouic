{{! Gabarit du contrat d'un repository (12-architecture-dal, section 3.4) : un par classe. }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDal}};

{{#importsInterface}}
import {{importe}};
{{/importsInterface}}

public interface I{{Classe}}Repository {
    {{Classe}}Entity get(final String id, final ITransactionRepository transaction);

    List<{{Classe}}Entity> getAll(final ITransactionRepository transaction);

    String create(final {{Classe}}Entity item, final ITransactionRepository transaction);

    String update(final {{Classe}}Entity item, final ITransactionRepository transaction);

    void drop(final String id, final ITransactionRepository transaction);

    void drop(final {{Classe}}Entity item, final ITransactionRepository transaction);

}
