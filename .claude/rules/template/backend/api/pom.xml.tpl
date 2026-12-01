<?xml version="1.0" encoding="UTF-8"?>
<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
     le module de l'API exposée du serveur {{domaine}} : contrôleurs, ApiErrors, application Spring
     Boot et configuration Spring IoC ; la seule à connaître les implémentations
     (09-architecture-api-bff.md, sections 3, 11 et 13). -->
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>{{groupIdBackend}}</groupId>
        <artifactId>{{domaine}}-backend</artifactId>
        <version>0.1.0-SNAPSHOT</version>
    </parent>

    <artifactId>{{domaine}}-api</artifactId>
    <name>{{domaine}}-api</name>
    <description>API exposée du serveur {{domaine}} (Spring Boot) : profils mock et production</description>

    <properties>
        <!-- Propriétés système ajoutées au lancement par spring-boot:run, ex. la connexion
             -Dhibernate.connection.url=… qui surcharge celle de la DAL (09-architecture-api-bff.md,
             section 11) : mvn spring-boot:run "-Dbackend.jvmArguments=-Dhibernate.connection.url=…" -->
        <backend.jvmArguments></backend.jvmArguments>
    </properties>

    <dependencies>
        <dependency>
            <groupId>{{groupIdBackend}}</groupId>
            <artifactId>{{domaine}}-service</artifactId>
        </dependency>
        <!-- Profil mock (étape 4 bis : décommenter avec le module service-mock)
        <dependency>
            <groupId>{{groupIdBackend}}</groupId>
            <artifactId>{{domaine}}-service-mock</artifactId>
        </dependency>
        -->
        <!-- Profil production : le service, ses règles, ses mappers, et la DAL du domaine -->
        <dependency>
            <groupId>{{groupIdBackend}}</groupId>
            <artifactId>{{domaine}}-service-dal</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc</artifactId>
        </dependency>

        <!-- Vérification sur une base H2 en mémoire (profil production, classpath de test) -->
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
                <configuration>
                    <!-- Sous Windows, chaque sélecteur NIO de Tomcat ouvre un socket Unix local dans le
                         dossier temporaire ; un dossier temporaire qui les refuse empêche le serveur de
                         démarrer (« Unable to establish loopback connection »). -->
                    <jvmArguments>-Djdk.net.unixdomain.tmpdir=${project.build.directory} ${backend.jvmArguments}</jvmArguments>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
