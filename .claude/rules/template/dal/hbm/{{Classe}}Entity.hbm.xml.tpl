{{! Gabarit du mapping XML d'une entité (12-architecture-dal, section 6) : un par classe. }}
{{! Un seul des booléens manyToOne, oneToMany, manyToMany est vrai par association. }}
<?xml version="1.0" encoding="UTF-8"?>
<!-- GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
     NE PAS MODIFIER. Ce fichier est réécrit à chaque génération. -->
<!DOCTYPE hibernate-mapping PUBLIC "-//Hibernate/Hibernate Mapping DTD 3.0//EN"
    "http://www.hibernate.org/dtd/hibernate-mapping-3.0.dtd">
<hibernate-mapping package="{{paquetEntity}}">
    <class name="{{Classe}}Entity" table="{{table}}">
        <id name="id" type="string" column="id">
            <generator class="uuid2"/>
        </id>
{{#attributs}}
{{#monovalue}}
        <property name="{{nom}}" type="{{typeHibernate}}" column="{{nom}}"/>
{{/monovalue}}
{{#multivalue}}
        <bag name="{{nom}}" table="{{tableElements}}">
            <key column="{{cle}}"/>
            <element type="{{typeHibernate}}" column="{{nom}}"/>
        </bag>
{{/multivalue}}
{{/attributs}}
{{#associations}}
{{#manyToOne}}
        <many-to-one name="{{nom}}" class="{{classeCible}}" column="{{colonne}}" cascade="{{cascade}}"/>
{{/manyToOne}}
{{#oneToMany}}
        <bag name="{{nom}}"{{#inverse}} inverse="true"{{/inverse}} cascade="{{cascade}}">
            <key column="{{cle}}"/>
            <one-to-many class="{{classeCible}}"/>
        </bag>
{{/oneToMany}}
{{#manyToMany}}
        <bag name="{{nom}}" table="{{tableJointure}}"{{#inverse}} inverse="true"{{/inverse}} cascade="{{cascade}}">
            <key column="{{cle}}"/>
            <many-to-many class="{{classeCible}}" column="{{colonneCible}}"/>
        </bag>
{{/manyToMany}}
{{/associations}}
    </class>
</hibernate-mapping>
