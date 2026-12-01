{{! La configuration Spring IoC du profil mock (09-architecture-api-bff, section 11). Tant que le }}
{{! module service-mock n'existe pas (étape 4 bis), ses beans sont écrits en commentaire. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
// les objets du profil mock (un <X>ServiceMock par ressource, comme I<X>Service). Étape 4 bis :
// décommenter avec le module service-mock (sa dépendance dans api/pom.xml, son module dans pom.xml).
package {{paquetApi}}.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

// Profil mock : chaque I<X>Service est réalisé en mémoire, pour tester le front sans la base
// (09-architecture-api-bff.md, section 10). Les classes du mock ne portent aucune annotation
// Spring : elles sont déclarées ici, par des méthodes @Bean.
@Configuration
@Profile("mock")
public class MockConfiguration {
{{#ressources}}
    // @Bean
    // public I{{Ressource}}Service {{ressource}}ServiceMock() {
    //     return new {{Ressource}}ServiceMock();
    // }

{{/ressources}}
}
