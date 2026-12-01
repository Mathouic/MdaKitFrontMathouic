{{! Gabarit de l'implémentation Hibernate d'un repository (12-architecture-dal, section 5.2) : }}
{{! un par classe. Corps recopiés de HibernateRepositoryCode.java (MdaKitMathouic). }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetDalimpl}};

{{#importsImpl}}
import {{importe}};
{{/importsImpl}}

public class {{Classe}}RepositoryHibernateImpl implements I{{Classe}}Repository {
    public {{Classe}}Entity get(final String id, final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        {{Classe}}Entity result;
        try {
            result = hibernateTransaction.getHibernateSession().get({{Classe}}Entity.class, id);
        } catch (HibernateException e) {
            throw new RepositoryException("get : échec de la lecture de {{Classe}}Entity d'identifiant " + id, e);
        }
        return result;
    }

    public List<{{Classe}}Entity> getAll(final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        List<{{Classe}}Entity> result;
        try {
            result = hibernateTransaction.getHibernateSession().createQuery("from " + {{Classe}}Entity.class.getName(), {{Classe}}Entity.class).getResultList();
        } catch (HibernateException e) {
            throw new RepositoryException("getAll : échec de la lecture des {{Classe}}Entity", e);
        }
        return result;
    }

    public String create(final {{Classe}}Entity item, final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        try {
            hibernateTransaction.getHibernateSession().persist(item);
        } catch (HibernateException e) {
            throw new RepositoryException("create : échec de la création d'un {{Classe}}Entity", e);
        }
        return item.getId();
    }

    public String update(final {{Classe}}Entity item, final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        {{Classe}}Entity result;
        try {
            result = hibernateTransaction.getHibernateSession().merge(item);
        } catch (HibernateException e) {
            throw new RepositoryException("update : échec de la mise à jour d'un {{Classe}}Entity", e);
        }
        return result.getId();
    }

    public void drop(final String id, final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        try {
            Session session = hibernateTransaction.getHibernateSession();
            {{Classe}}Entity item = session.get({{Classe}}Entity.class, id);
            if (item != null)
                session.remove(item);
        } catch (HibernateException e) {
            throw new RepositoryException("drop : échec de la suppression de {{Classe}}Entity d'identifiant " + id, e);
        }
    }

    public void drop(final {{Classe}}Entity item, final ITransactionRepository transaction) {
        TransactionRepositoryHibernateImpl hibernateTransaction = (TransactionRepositoryHibernateImpl) transaction;
        try {
            Session session = hibernateTransaction.getHibernateSession();
            session.remove(session.contains(item) ? item : session.merge(item));
        } catch (HibernateException e) {
            throw new RepositoryException("drop : échec de la suppression d'un {{Classe}}Entity", e);
        }
    }

}
