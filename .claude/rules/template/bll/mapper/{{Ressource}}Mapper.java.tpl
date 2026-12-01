{{! Gabarit du mapper d'une ressource (10-mapper, sections 4, 5 et 9.1) : un par fichier de }}
{{! correspondance. Le générateur calcule les imports et les expressions (`valeur`, `ajout`, }}
{{! 10-mapper, section 11) ; le gabarit ne fait que les placer. `Classe` : la classe de la DAL }}
{{! de la ressource ; dans une ligne, `Cible` est la classe de l'extrémité. }}
// GÉNÉRÉ depuis le fichier de correspondance (XMI/correspondances/{{fichierCorrespondance}}) par le skill refresh-bll :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetMapper}};

{{#imports}}
import {{importe}};
{{/imports}}

// Le mapper de la ressource {{Ressource}} et de {{Classe}}Entity (10-mapper.md) : DTO → Entity
// après la règle, Entity → DTO avant le commit (09-architecture-api-bff.md, section 9). Sans état.
public class {{Ressource}}Mapper {
{{#repositories}}
    private final I{{Cible}}Repository {{cible}}Repository;

{{/repositories}}
{{#aRepositories}}
    public {{Ressource}}Mapper({{#repositories}}final I{{Cible}}Repository {{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositories}}) {
{{#repositories}}
        this.{{cible}}Repository = {{cible}}Repository;
{{/repositories}}
    }

{{/aRepositories}}
{{#entree}}
    // Création : une entité neuve, à laquelle le DTO est appliqué.
    public {{Classe}}Entity mapDto2Entity(final {{Dto}} dto, final ITransactionRepository transaction) {
        {{Classe}}Entity entity = new {{Classe}}Entity();
        mapDto2Entity(dto, entity, transaction);
        return entity;
    }

    // Modification : le DTO (transient) appliqué à l'objet persistant, après la règle ; son id
    // n'est jamais recopié.
    public void mapDto2Entity(final {{Dto}} dto, final {{Classe}}Entity entity, final ITransactionRepository transaction) {
{{#lignes}}
{{#attribut}}
        entity.set{{Membre}}({{valeur}});
{{/attribut}}
{{#reference}}
        if (dto.{{champ}}() == null) {
{{#obligatoire}}
            throw new IllegalStateException("mapDto2Entity : {{champ}} est obligatoire ({{Classe}}Entity.{{membre}})");
{{/obligatoire}}
{{^obligatoire}}
            entity.set{{Membre}}(null);
{{/obligatoire}}
        } else {
            {{Cible}}Entity {{membre}} = this.{{cible}}Repository.get(dto.{{champ}}(), transaction);
            if ({{membre}} == null)
                throw new IllegalStateException("mapDto2Entity : {{Cible}}Entity d'identifiant " + dto.{{champ}}() + " introuvable ({{champ}})");
            entity.set{{Membre}}({{membre}});
        }
{{/reference}}
{{#references}}
        List<{{Cible}}Entity> {{membre}} = new ArrayList<{{Cible}}Entity> ();
        if (dto.{{champ}}() != null) {
            for (String id : dto.{{champ}}()) {
                {{Cible}}Entity item = this.{{cible}}Repository.get(id, transaction);
                if (item == null)
                    throw new IllegalStateException("mapDto2Entity : {{Cible}}Entity d'identifiant " + id + " introuvable ({{champ}})");
                {{membre}}.add(item);
            }
        }
        entity.get{{Membre}}().clear();
        entity.get{{Membre}}().addAll({{membre}});
{{/references}}
{{#partie}}
        if (dto.{{champ}}() == null) {
{{#obligatoire}}
            throw new IllegalStateException("mapDto2Entity : {{champ}} est obligatoire ({{Classe}}Entity.{{membre}})");
{{/obligatoire}}
{{^obligatoire}}
            entity.set{{Membre}}(null);
{{/obligatoire}}
        } else {
            {{Cible}}Entity {{membre}} = entity.get{{Membre}}();
            if ({{membre}} == null)
                {{membre}} = new {{Cible}}Entity();
            map{{DtoPartie}}2Entity(dto.{{champ}}(), {{membre}}, transaction);
            entity.set{{Membre}}({{membre}});
        }
{{/partie}}
{{#parties}}
        List<{{Cible}}Entity> {{membre}} = new ArrayList<{{Cible}}Entity> ();
        if (dto.{{champ}}() != null) {
            for ({{DtoPartie}} partDto : dto.{{champ}}()) {
                {{Cible}}Entity part = null;
{{#partieAIdentite}}
                for ({{Cible}}Entity existing : entity.get{{Membre}}()) {
                    if (partDto.id() != null && partDto.id().equals(existing.getId()))
                        part = existing;
                }
{{/partieAIdentite}}
                if (part == null)
                    part = new {{Cible}}Entity();
                map{{DtoPartie}}2Entity(partDto, part, transaction);
                {{membre}}.add(part);
            }
        }
        entity.get{{Membre}}().clear();
        entity.get{{Membre}}().addAll({{membre}});
{{/parties}}
{{/lignes}}
    }

{{/entree}}
{{#sorties}}
    // L'entité (persistante) vers {{Dto}}, avant le commit : la session est encore ouverte.
    public {{Dto}} {{methode}}(final {{Classe}}Entity entity, final ITransactionRepository transaction) {
{{#remontees}}
        {{Conteneur}}Entity {{variable}} = find{{Conteneur}}By{{Role}}(entity, transaction);
{{/remontees}}
{{#listes}}
        List<{{typeElement}}> {{variable}} = new ArrayList<{{typeElement}}> ();
        for ({{Cible}}Entity item : entity.get{{Membre}}()) {
            {{variable}}.add({{ajout}});
        }
{{/listes}}
        return new {{Dto}}(
{{#composants}}
                {{valeur}}{{^dernier}},{{/dernier}}{{#dernier}});{{/dernier}}
{{/composants}}
    }

{{/sorties}}
{{#partiesEntree}}
    // Partie : le DTO appliqué à la partie existante, ou neuve ; son id n'est jamais recopié.
    private void map{{DtoPartie}}2Entity(final {{DtoPartie}} dto, final {{Cible}}Entity entity, final ITransactionRepository transaction) {
{{#lignes}}
        entity.set{{Membre}}({{valeur}});
{{/lignes}}
    }

{{/partiesEntree}}
{{#partiesSortie}}
    // Partie : l'entité partie vers {{DtoPartie}}.
    private {{DtoPartie}} mapEntity2{{DtoPartie}}(final {{Cible}}Entity entity, final ITransactionRepository transaction) {
        return new {{DtoPartie}}(
{{#composants}}
                {{valeur}}{{^dernier}},{{/dernier}}{{#dernier}});{{/dernier}}
{{/composants}}
    }

{{/partiesSortie}}
{{#finders}}
    // Remontée : la {{Conteneur}}Entity dont {{role}} contient l'entité, ou null. Lit toutes les
    // {{Conteneur}}Entity, en attendant une lecture dédiée dans la DAL (10-mapper.md, section 5).
    private {{Conteneur}}Entity find{{Conteneur}}By{{Role}}(final {{Classe}}Entity entity, final ITransactionRepository transaction) {
        for ({{Conteneur}}Entity candidate : this.{{conteneur}}Repository.getAll(transaction)) {
{{#multivalue}}
            if (candidate.get{{Role}}().contains(entity))
{{/multivalue}}
{{^multivalue}}
            if (candidate.get{{Role}}() == entity)
{{/multivalue}}
                return candidate;
        }
        return null;
    }

{{/finders}}
}
