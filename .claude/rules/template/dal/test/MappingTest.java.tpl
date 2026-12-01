{{! Gabarit du test des mappings (12-architecture-dal, section 7) : commun au domaine. }}
{{! `importsTest` : SessionFactory, Configuration, AfterAll, BeforeAll, Test, ITransactionRepository, }}
{{! chaque <C>Entity et <C>RepositoryHibernateImpl d'un autre paquet, triés (section 9). }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{racineDalimpl}};

{{#importsTest}}
import {{importe}};
{{/importsTest}}

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

// Prouve que la DAL produite fonctionne, sur une base H2 en mémoire : la SessionFactory se
// construit avec tous les mappings (un .hbm.xml refusé, une propriété sans accesseur la font
// échouer), chaque repository fait un aller-retour create / get / getAll / drop, et chaque
// association n-n range une même cible dans deux sources.
class MappingTest {
    private static SessionFactory sessionFactory;

    @BeforeAll
    static void buildSessionFactory() {
        Configuration configuration = new Configuration().configure();
        configuration.setProperty("hibernate.connection.driver_class", "org.h2.Driver");
        configuration.setProperty("hibernate.connection.url", "jdbc:h2:mem:{{paquetDomaine}};DB_CLOSE_DELAY=-1");
        configuration.setProperty("hibernate.connection.username", "sa");
        configuration.setProperty("hibernate.connection.password", "");
        configuration.setProperty("hibernate.hbm2ddl.auto", "create-drop");
        sessionFactory = configuration.buildSessionFactory();
    }

    @AfterAll
    static void closeSessionFactory() {
        if (sessionFactory != null)
            sessionFactory.close();
    }

    private static ITransactionRepository begin() {
        TransactionRepositoryHibernateImpl transaction = new TransactionRepositoryHibernateImpl(sessionFactory);
        transaction.begin();
        return transaction;
    }

{{#classes}}
    @Test
    void allerRetour{{Classe}}() {
        {{Classe}}RepositoryHibernateImpl repository = new {{Classe}}RepositoryHibernateImpl();
        ITransactionRepository transaction = begin();
        String id = repository.create(new {{Classe}}Entity(), transaction);
        transaction.commit();
        assertNotNull(id);

        transaction = begin();
        assertNotNull(repository.get(id, transaction));
        assertTrue(repository.getAll(transaction).stream().anyMatch(item -> id.equals(item.getId())));
        repository.drop(id, transaction);
        transaction.commit();

        transaction = begin();
        assertNull(repository.get(id, transaction));
        transaction.commit();
    }

{{/classes}}
{{#associationsNN}}
    @Test
    void nn{{Source}}{{Role}}() {
        {{Source}}RepositoryHibernateImpl sources = new {{Source}}RepositoryHibernateImpl();
        {{Cible}}RepositoryHibernateImpl cibles = new {{Cible}}RepositoryHibernateImpl();
        ITransactionRepository transaction = begin();
        {{Cible}}Entity cible = new {{Cible}}Entity();
        String cibleId = cibles.create(cible, transaction);
        {{Source}}Entity premier = new {{Source}}Entity();
        premier.get{{Role}}().add(cible);
        {{Source}}Entity second = new {{Source}}Entity();
        second.get{{Role}}().add(cible);
        String premierId = sources.create(premier, transaction);
        String secondId = sources.create(second, transaction);
        transaction.commit();

        transaction = begin();
        assertEquals(cibleId, sources.get(premierId, transaction).get{{Role}}().get(0).getId());
        assertEquals(cibleId, sources.get(secondId, transaction).get{{Role}}().get(0).getId());
        transaction.commit();
    }

{{/associationsNN}}
}
