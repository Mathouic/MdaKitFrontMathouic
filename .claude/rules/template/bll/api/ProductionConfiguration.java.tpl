{{! La configuration Spring IoC du profil production (09-architecture-api-bff, section 11), ÉCRITE À LA }}
{{! MAIN : produite complète à sa première création, jamais réécrite. `repositoriesConfig` (les classes }}
{{! de la DAL lues, triées), `ressourcesMappees` (avec `repositories`, `repositoriesRegle`, }}
{{! `repositoriesService`) et `importsConfigProduction` : calculés (09, section 17). }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
// les objets du profil production, donnés par leur constructeur ; une ressource ajoutée au PIM
// demande ici ses beans (le skill le signale à la régénération).
package {{paquetApi}}.config;

{{#importsConfigProduction}}
import {{importe}};
{{/importsConfigProduction}}

// Profil production : chaque I<X>Service est réalisé sur la DAL du domaine (09-architecture-api-bff.md,
// section 11). Les services, règles, mappers et repositories sont des singletons sans état ; la
// transaction est un prototype (une instance, donc une session, par demande), que chaque service
// demande à chaque opération par un Supplier construit sur l'ObjectProvider de Spring.
@Configuration
@Profile("production")
public class ProductionConfiguration {
    // La SessionFactory : hibernate.cfg.xml et hibernate.properties de la DAL, surchargés par les
    // propriétés système -Dhibernate.* ; fermée à l'arrêt.
    @Bean(destroyMethod = "close")
    public SessionFactory sessionFactory() {
        return new org.hibernate.cfg.Configuration().configure().buildSessionFactory();
    }

    @Bean
    @Scope("prototype")
    public ITransactionRepository transactionRepository(final SessionFactory sessionFactory) {
        return new TransactionRepositoryHibernateImpl(sessionFactory);
    }

{{#repositoriesConfig}}
    @Bean
    public I{{Classe}}Repository {{classe}}Repository() {
        return new {{Classe}}RepositoryHibernateImpl();
    }

{{/repositoriesConfig}}
{{#ressourcesMappees}}
    @Bean
    public {{Ressource}}Mapper {{ressource}}Mapper({{#repositories}}final I{{Cible}}Repository {{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositories}}) {
        return new {{Ressource}}Mapper({{#repositories}}{{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositories}});
    }

    @Bean
    public {{Ressource}}ServiceBusinessRule {{ressource}}ServiceBusinessRule({{#repositoriesRegle}}final I{{Cible}}Repository {{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositoriesRegle}}) {
        return new {{Ressource}}ServiceBusinessRule({{#repositoriesRegle}}{{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositoriesRegle}});
    }

    @Bean
    public I{{Ressource}}Service {{ressource}}Service(final ObjectProvider<ITransactionRepository> transactions, final {{Ressource}}ServiceBusinessRule rules, final {{Ressource}}Mapper mapper{{#repositoriesService}}, final I{{Cible}}Repository {{cible}}Repository{{/repositoriesService}}) {
        return new {{Ressource}}Service(transactions::getObject, rules, mapper{{#repositoriesService}}, {{cible}}Repository{{/repositoriesService}});
    }

{{/ressourcesMappees}}
}
