<?xml version="1.0" encoding="UTF-8"?>
<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-backend-mock), jamais réécrit :
     le module du mock du serveur {{domaine}} : un <X>ServiceMock par ressource, en mémoire, pour
     tester le front sans la base ; il ne dépend que du contrat, ni de Spring, ni de la DAL
     (09-architecture-api-bff.md, sections 3, 10 et 13). -->
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>{{groupIdBackend}}</groupId>
        <artifactId>{{domaine}}-backend</artifactId>
        <version>0.1.0-SNAPSHOT</version>
    </parent>

    <artifactId>{{domaine}}-service-mock</artifactId>
    <name>{{domaine}}-service-mock</name>
    <description>Mock du serveur {{domaine}} : I&lt;X&gt;Service en mémoire, pour tester le front (contrat seul)</description>

    <dependencies>
        <dependency>
            <groupId>{{groupIdBackend}}</groupId>
            <artifactId>{{domaine}}-service</artifactId>
        </dependency>
    </dependencies>
</project>
