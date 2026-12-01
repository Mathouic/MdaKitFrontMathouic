<?xml version="1.0" encoding="UTF-8"?>
<!-- ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll ou refresh-backend-mock), jamais réécrit :
     le module du contrat du serveur {{domaine}} : I<X>Service, DTO, exceptions, validateurs de
     convention ; JDK seul (09-architecture-api-bff.md, sections 3 et 13). -->
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>{{groupIdBackend}}</groupId>
        <artifactId>{{domaine}}-backend</artifactId>
        <version>0.1.0-SNAPSHOT</version>
    </parent>

    <artifactId>{{domaine}}-service</artifactId>
    <name>{{domaine}}-service</name>
    <description>Contrat du serveur {{domaine}} : I&lt;X&gt;Service, DTO, exceptions, validateurs de convention (JDK seul)</description>
</project>
