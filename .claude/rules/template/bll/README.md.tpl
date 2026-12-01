<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
     comment construire et lancer le serveur du domaine {{domaine}}. -->
# {{domaine}}-backend

Le serveur du domaine {{Domaine}} : l'API exposée et la BLL de type BFF
(`09-architecture-api-bff.md` du module MdaKitFrontMathouic).

| Module | Contenu | Régime |
|---|---|---|
| `service` | Le contrat : `I<X>Service`, DTO, exceptions, validateurs de convention | Généré (skills `refresh-bll` et `refresh-backend-mock`), sauf `pom.xml` |
| `service-mock` | Le mock, en mémoire, et son jeu de données (`data/`) | Généré (skill `refresh-backend-mock`), sauf `data/` et `pom.xml`, écrits à la main |
| `service-dal` | La production : `<X>Service`, règles, mappers, sur la DAL `{{domaine}}-dal` | Généré, sauf `<X>Service`, `<X>ServiceBusinessRule` et `pom.xml`, écrits à la main |
| `api` | Contrôleurs, `ApiErrors`, `ApiRequestLog`, application Spring Boot, configuration Spring IoC | Généré, sauf l'application, `config/`, `application.properties` et `pom.xml` |

Le profil Spring choisit l'implémentation de chaque `I<X>Service` : `mock` (le mock, par défaut) ou
`production` (le service sur la DAL).

Construire : `mvn install` dans `{{domaine}}-dal`, puis `mvn install` ici.

Lancer le mock (profil par défaut), sur le jeu de données `service-mock/data/` ; les écritures sont perdues
au redémarrage ; `MOCK_DELAY_MS` retarde chaque réponse, `MOCK_DATA_DIR` désigne un autre jeu :

```text
mvn -pl api spring-boot:run
```

Lancer en production, sur la base PostgreSQL de `hibernate.properties` (projet `{{domaine}}-dal`) :

```text
mvn -pl api spring-boot:run -Dspring-boot.run.profiles=production
```

Lancer sur une base H2 en mémoire, remplie par `api/src/test/resources/import.sql` (le pilote H2 est
une dépendance de test, d'où `useTestClasspath`) ; la connexion de la DAL est surchargée par des
propriétés système `-Dhibernate.*`, passées par `backend.jvmArguments` (`api/pom.xml`) :

```text
mvn -pl api spring-boot:run -Dspring-boot.run.profiles=production -Dspring-boot.run.useTestClasspath=true "-Dbackend.jvmArguments=-Dhibernate.connection.driver_class=org.h2.Driver -Dhibernate.connection.url=jdbc:h2:mem:{{paquetDomaine}};DB_CLOSE_DELAY=-1 -Dhibernate.connection.username=sa -Dhibernate.connection.password= -Dhibernate.hbm2ddl.auto=create-drop -Djakarta.persistence.sql-load-script-source=src/test/resources/import.sql"
```
