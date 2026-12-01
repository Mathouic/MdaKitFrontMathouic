{{! La configuration Spring IoC du profil mock (09-architecture-api-bff, section 11), ÉCRITE À LA MAIN : }}
{{! produite complète à sa première création, jamais réécrite. Le jeu de données lu en JSON (le mock }}
{{! ne connaît pas le JSON), un MockStore, un <X>ServiceMock par ressource. `importsConfigMock` : }}
{{! calculé (09, section 17). }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
// les objets du profil mock : les données du mock et un <X>ServiceMock par ressource, comme
// I<X>Service ; une ressource ajoutée au PIM demande ici son bean (le skill le signale à la
// régénération).
package {{paquetApi}}.config;

{{#importsConfigMock}}
import {{importe}};
{{/importsConfigMock}}

// Profil mock : chaque I<X>Service est réalisé en mémoire, pour tester le front sans la base
// (09-architecture-api-bff.md, section 10). Les classes du mock ne portent aucune annotation
// Spring : elles sont déclarées ici, par des méthodes @Bean.
@Configuration
@Profile("mock")
public class MockConfiguration {
    // Les données du mock, lues au démarrage dans mock.data-dir (application.properties) ; le mock
    // reste en Java pur : c'est ici que le JSON est lu. mock.delay-ms retarde chaque réponse, pour
    // voir les attentes du front.
    @Bean
    public MockStore mockStore(final ObjectMapper mapper, @Value("${mock.data-dir}") final String dataDir, @Value("${mock.delay-ms}") final long delayMs) {
        Path directory = Path.of(dataDir).toAbsolutePath().normalize();
        System.out.println("[mock] jeu de données : " + directory);
        return new MockStore(file -> read(mapper, directory.resolve(file)), delayMs);
    }

{{#ressources}}
    @Bean
    public I{{Ressource}}Service {{ressource}}ServiceMock(final MockStore store) {
        return new {{Ressource}}ServiceMock(store);
    }

{{/ressources}}
    // Un fichier du jeu de données : un tableau JSON d'objets ; absent, une liste vide.
    private static List<Map<String, Object>> read(final ObjectMapper mapper, final Path file) {
        if (!Files.exists(file)) {
            System.out.println("[mock] avertissement : " + file + " est absent, collection vide");
            return new ArrayList<Map<String, Object>> ();
        }
        try {
            return mapper.readValue(Files.readString(file), new TypeReference<List<Map<String, Object>>> () {
            });
        } catch (IOException failure) {
            throw new IllegalStateException("[mock] lecture impossible de " + file, failure);
        }
    }

}
