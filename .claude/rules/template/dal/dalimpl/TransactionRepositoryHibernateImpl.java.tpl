{{! Gabarit de la transaction Hibernate (12-architecture-dal, section 5.1) : commune au domaine. }}
{{! Corps recopiés de HibernateRepositoryCode.java (MdaKitMathouic). }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{racineDalimpl}};

import org.hibernate.HibernateException;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import {{racineDal}}.ITransactionRepository;
import {{racineDal}}.RepositoryException;

public class TransactionRepositoryHibernateImpl implements ITransactionRepository {
    private SessionFactory sessionFactory;

    private Session session;

    public TransactionRepositoryHibernateImpl(final SessionFactory sessionFactory) {
        this.sessionFactory = sessionFactory;
    }

    public void begin() {
        if (this.session != null)
            throw new RepositoryException("begin : une transaction est déjà ouverte");
        try {
            this.session = this.sessionFactory.openSession();
            this.session.beginTransaction();
        } catch (HibernateException e) {
            if (this.session != null) {
                this.session.close();
                this.session = null;
            }
            throw new RepositoryException("begin : échec de l'ouverture de la transaction", e);
        }
    }

    public void rollback() {
        if (this.session == null)
            return;
        try {
            if (this.session.getTransaction().isActive())
                this.session.getTransaction().rollback();
        } catch (HibernateException e) {
            throw new RepositoryException("rollback : échec de l'annulation de la transaction", e);
        } finally {
            this.session.close();
            this.session = null;
        }
    }

    public void commit() {
        if (this.session == null)
            throw new RepositoryException("commit : aucune transaction ouverte, appeler begin");
        try {
            this.session.flush();
            this.session.getTransaction().commit();
        } catch (HibernateException e) {
            if (this.session.getTransaction().isActive())
                this.session.getTransaction().rollback();
            throw new RepositoryException("commit : échec de la validation de la transaction", e);
        } finally {
            this.session.close();
            this.session = null;
        }
    }

    public Session getHibernateSession() {
        if (this.session == null)
            throw new RepositoryException("getHibernateSession : aucune transaction ouverte, appeler begin");
        return this.session;
    }

}
