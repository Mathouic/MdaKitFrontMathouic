// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
// le point d'entrée Spring Boot du serveur du domaine {{Domaine}} ; le balayage des composants
// couvre {{paquetApi}} (contrôleurs, ApiErrors, ApiRequestLog, config).
package {{paquetApi}};

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

// Le serveur du domaine {{Domaine}} : l'API exposée, et l'implémentation de chaque I<X>Service
// choisie par le profil Spring (config/MockConfiguration, config/ProductionConfiguration).
@SpringBootApplication
public class BackendApplication {
    public static void main(final String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }

}
