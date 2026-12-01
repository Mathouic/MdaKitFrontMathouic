{{! Gabarit de la configuration Hibernate (12-architecture-dal, section 6.4) : la liste des }}
{{! mappings seulement ; la connexion est dans hibernate.properties (écrit à la main). }}
<?xml version="1.0" encoding="UTF-8"?>
<!-- GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
     NE PAS MODIFIER. Ce fichier est réécrit à chaque génération. La connexion (driver, URL,
     utilisateur, hbm2ddl) est dans hibernate.properties, écrit à la main ; une propriété
     système -Dhibernate.* la surcharge. -->
<!DOCTYPE hibernate-configuration PUBLIC
        "-//Hibernate/Hibernate Configuration DTD 3.0//EN"
        "http://www.hibernate.org/dtd/hibernate-configuration-3.0.dtd">
<hibernate-configuration>
    <session-factory>
{{#packages}}
        <!-- {{chemin}} -->
{{#classes}}
        <mapping resource="{{dossierEntity}}/{{dossier}}/{{Classe}}Entity.hbm.xml"/>
{{/classes}}
{{/packages}}
    </session-factory>
</hibernate-configuration>
