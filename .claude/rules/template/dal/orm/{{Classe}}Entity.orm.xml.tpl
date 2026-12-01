{{! Gabarit du mapping XML d'une entité (12-architecture-dal, section 6) : un par classe. }}
{{! L'ordre des éléments de <attributes> est imposé par le schéma orm_3_2.xsd : id, basic, }}
{{! many-to-one, one-to-many, one-to-one, many-to-many, element-collection. D'où les quatre }}
{{! passages sur `associations`, chacun filtré par son booléen (un seul est vrai par association). }}
<?xml version="1.0" encoding="UTF-8"?>
<!-- GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
     NE PAS MODIFIER. Ce fichier est réécrit à chaque génération. -->
<entity-mappings xmlns="https://jakarta.ee/xml/ns/persistence/orm"
                 xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                 xsi:schemaLocation="https://jakarta.ee/xml/ns/persistence/orm https://jakarta.ee/xml/ns/persistence/orm/orm_3_2.xsd"
                 version="3.2">
    <package>{{paquetEntity}}</package>
    <entity class="{{Classe}}Entity" access="PROPERTY">
        <table name="{{table}}"/>
        <attributes>
            <id name="id">
                <column name="id"/>
                <generated-value strategy="UUID"/>
            </id>
{{#attributs}}
{{#monovalue}}
            <basic name="{{nom}}">
                <column name="{{nom}}"/>
            </basic>
{{/monovalue}}
{{/attributs}}
{{#associations}}
{{#manyToOne}}
            <many-to-one name="{{nom}}" target-entity="{{classeCible}}">
                <join-column name="{{colonne}}"/>
{{#composition}}
                <cascade>
                    <cascade-all/>
                </cascade>
{{/composition}}
            </many-to-one>
{{/manyToOne}}
{{/associations}}
{{#associations}}
{{#oneToMany}}
{{#inverse}}
            <one-to-many name="{{nom}}" target-entity="{{classeCible}}" mapped-by="{{mappedBy}}"{{#composition}} orphan-removal="true"{{/composition}}>
{{/inverse}}
{{^inverse}}
            <one-to-many name="{{nom}}" target-entity="{{classeCible}}"{{#composition}} orphan-removal="true"{{/composition}}>
                <join-column name="{{cle}}"/>
{{/inverse}}
{{#composition}}
                <cascade>
                    <cascade-all/>
                </cascade>
{{/composition}}
            </one-to-many>
{{/oneToMany}}
{{/associations}}
{{#associations}}
{{#oneToOne}}
            <one-to-one name="{{nom}}" target-entity="{{classeCible}}" orphan-removal="true">
                <join-column name="{{colonne}}"/>
                <cascade>
                    <cascade-all/>
                </cascade>
            </one-to-one>
{{/oneToOne}}
{{/associations}}
{{#associations}}
{{#manyToMany}}
{{#inverse}}
            <many-to-many name="{{nom}}" target-entity="{{classeCible}}" mapped-by="{{mappedBy}}">
{{/inverse}}
{{^inverse}}
            <many-to-many name="{{nom}}" target-entity="{{classeCible}}">
                <join-table name="{{tableJointure}}">
                    <join-column name="{{cle}}"/>
                    <inverse-join-column name="{{colonneCible}}"/>
                </join-table>
{{/inverse}}
{{#composition}}
                <cascade>
                    <cascade-all/>
                </cascade>
{{/composition}}
            </many-to-many>
{{/manyToMany}}
{{/associations}}
{{#attributs}}
{{#multivalue}}
            <element-collection name="{{nom}}">
                <column name="{{nom}}"/>
                <collection-table name="{{tableElements}}">
                    <join-column name="{{cle}}"/>
                </collection-table>
            </element-collection>
{{/multivalue}}
{{/attributs}}
        </attributes>
    </entity>
</entity-mappings>
