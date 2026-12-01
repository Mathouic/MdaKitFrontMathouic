# ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
# les réglages du serveur du domaine {{Domaine}} (09-architecture-api-bff.md, section 11).

# Port d'écoute : celui de code.api (generation.conf), cible du relais /api de la démonstration.
server.port=${PORT:{{port}}}

# Choix de l'implémentation de chaque I<X>Service par profil Spring : mock (tester le front) ou
# production (le service sur la DAL) ; le déploiement active production
# (--spring.profiles.active=production). Le profil par défaut est le mock ; tant que le module
# service-mock n'existe pas (étape 4 bis), c'est production.
# spring.profiles.default=mock
spring.profiles.default=production
