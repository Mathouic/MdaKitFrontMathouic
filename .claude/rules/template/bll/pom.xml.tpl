<?xml version="1.0" encoding="UTF-8"?>
<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
     le projet Maven multi-module du serveur du domaine {{domaine}} (09-architecture-api-bff.md,
     section 3) : service (le contrat), service-mock (le mock, étape 4 bis), service-dal (la
     production, sur la DAL {{domaine}}-dal) et api (l'API exposée, Spring Boot). -->
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.1.2</version>
        <relativePath/>
    </parent>

    <groupId>{{groupIdBackend}}</groupId>
    <artifactId>{{domaine}}-backend</artifactId>
    <version>0.1.0-SNAPSHOT</version>
    <packaging>pom</packaging>

    <name>{{domaine}}-backend</name>
    <description>Serveur du domaine {{domaine}} : API exposée, BLL de type BFF, mock et production</description>

    <modules>
        <module>service</module>
        <!-- Étape 4 bis : décommenter avec le module service-mock
        <module>service-mock</module>
        -->
        <module>service-dal</module>
        <module>api</module>
    </modules>

    <properties>
        <java.version>21</java.version>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <!-- La version d'Hibernate de la DAL {{domaine}}-dal (12-architecture-dal.md, section 4.2),
             à la place de celle que gère Spring Boot. -->
        <hibernate.version>7.4.14.Final</hibernate.version>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>{{groupIdBackend}}</groupId>
                <artifactId>{{domaine}}-service</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>{{groupIdBackend}}</groupId>
                <artifactId>{{domaine}}-service-mock</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>{{groupIdBackend}}</groupId>
                <artifactId>{{domaine}}-service-dal</artifactId>
                <version>${project.version}</version>
            </dependency>
            <!-- La DAL du domaine, installée par `mvn install` dans {{domaine}}-dal (skill refresh-dal) -->
            <dependency>
                <groupId>{{groupIdDal}}</groupId>
                <artifactId>{{domaine}}-dal</artifactId>
                <version>0.1.0-SNAPSHOT</version>
            </dependency>
        </dependencies>
    </dependencyManagement>
</project>
