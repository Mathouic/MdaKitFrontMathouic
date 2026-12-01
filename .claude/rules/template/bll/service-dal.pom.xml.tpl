<?xml version="1.0" encoding="UTF-8"?>
<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
     le module du service de production du serveur {{domaine}} : services, règles, mappers ; sur le
     contrat (service) et la DAL du domaine, sans Spring ni HTTP (09-architecture-api-bff.md,
     sections 3 et 13). -->
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>{{groupIdBackend}}</groupId>
        <artifactId>{{domaine}}-backend</artifactId>
        <version>0.1.0-SNAPSHOT</version>
    </parent>

    <artifactId>{{domaine}}-service-dal</artifactId>
    <name>{{domaine}}-service-dal</name>
    <description>Service de production du serveur {{domaine}} : services, règles, mappers, sur la DAL {{domaine}}-dal</description>

    <dependencies>
        <dependency>
            <groupId>{{groupIdBackend}}</groupId>
            <artifactId>{{domaine}}-service</artifactId>
        </dependency>
        <dependency>
            <groupId>{{groupIdDal}}</groupId>
            <artifactId>{{domaine}}-dal</artifactId>
        </dependency>
    </dependencies>
</project>
