{{! Gabarit d'une entité (12-architecture-dal, section 3.1) : une par classe PimClassType. }}
{{! `proprietes` : id, puis les attributs, puis les extrémités navigables, dans l'ordre du XMI. }}
{{! `aImportsEntity` : la liste des imports n'est pas vide (une entité sans date ni collection, }}
{{! dont les cibles sont dans son paquet, n'en a aucun). }}
// GÉNÉRÉ depuis le PIM de la DAL (XMI/dal/{{fichierPim}}) par le skill refresh-dal :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetEntity}};

{{#importsEntity}}
import {{importe}};
{{/importsEntity}}
{{#aImportsEntity}}

{{/aImportsEntity}}
public class {{Classe}}Entity {
{{#proprietes}}
    private {{typeJava}} {{nom}}{{initialisation}};

    public {{typeJava}} {{prefixeGetter}}{{Nom}}() {
        // Automatically generated method. Please do not modify this code.
        return this.{{nom}};
    }

    public void set{{Nom}}(final {{typeJava}} value) {
        // Automatically generated method. Please do not modify this code.
        this.{{nom}} = value;
    }

{{/proprietes}}
}
