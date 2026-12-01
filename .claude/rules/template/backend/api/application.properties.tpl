# ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
# les réglages du serveur du domaine {{Domaine}} (09-architecture-api-bff.md, section 11).

# Port d'écoute : celui de code.api (generation.conf), cible du relais /api de la démonstration.
server.port=${PORT:{{port}}}

# Choix de l'implémentation de chaque I<X>Service par profil Spring : mock par défaut (tester le
# front), ou production (le service sur la DAL), que le déploiement active
# (--spring.profiles.active=production).
spring.profiles.default=mock

# Profil mock : le dossier du jeu de données initial, relatif au dossier de lancement (le module api
# pour mvn -pl api spring-boot:run), et le délai ajouté à chaque réponse, en millisecondes (pour
# voir les attentes du front).
mock.data-dir=${MOCK_DATA_DIR:../service-mock/data}
mock.delay-ms=${MOCK_DELAY_MS:0}
