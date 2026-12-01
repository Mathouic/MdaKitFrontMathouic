{{! Le service de production d'une ressource (09-architecture-api-bff, section 7), ÉCRIT À LA MAIN : }}
{{! produit complet à sa première création, jamais réécrit. Chaque opération suit la séquence de la }}
{{! section 7.1, transaction explicite ; l'étape 2 (`etapes2`) est déduite du fichier de }}
{{! correspondance (section 7.6). `repositoriesService`, `finders2`, `importsServiceProduction` : }}
{{! calculés (09, section 17). }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
// le service de production de la ressource {{Ressource}} : une opération du contrat par méthode, dans
// l'ordre de la séquence (09-architecture-api-bff.md, section 7.1), la transaction écrite en clair.
package {{paquetService}};

{{#importsServiceProduction}}
import {{importe}};
{{/importsServiceProduction}}

// Le service de production de la ressource {{Ressource}}, sur la DAL ({{Classe}}Entity). Sans état : une
// transaction neuve par opération (portée prototype), demandée au Supplier que la configuration
// Spring construit (09-architecture-api-bff.md, section 11). Aucune entité ne sort du service.
public class {{Ressource}}Service implements I{{Ressource}}Service {
    private final Supplier<ITransactionRepository> transactions;

    private final {{Ressource}}ServiceBusinessRule rules;

    private final {{Ressource}}Mapper mapper;

{{#repositoriesService}}
    private final I{{Cible}}Repository {{cible}}Repository;

{{/repositoriesService}}
    public {{Ressource}}Service(final Supplier<ITransactionRepository> transactions, final {{Ressource}}ServiceBusinessRule rules, final {{Ressource}}Mapper mapper{{#repositoriesService}}, final I{{Cible}}Repository {{cible}}Repository{{/repositoriesService}}) {
        this.transactions = transactions;
        this.rules = rules;
        this.mapper = mapper;
{{#repositoriesService}}
        this.{{cible}}Repository = {{cible}}Repository;
{{/repositoriesService}}
    }

{{#aList}}
    // get{{Ressource}}Page : la DAL n'offre que getAll ; la page est découpée en mémoire, et seule la
    // page est transformée (09-architecture-api-bff.md, section 7.5).
    @Override
    public {{Ressource}}PageDto get{{Ressource}}Page(final int page, final int size) {
        System.out.println("[service] get{{Ressource}}Page : " + page + ", " + size);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            this.rules.validGet{{Ressource}}Page(page, size, transaction);
            List<{{Classe}}Entity> all = this.{{classe}}Repository.getAll(transaction);
            List<{{Ressource}}ItemDto> items = new ArrayList<{{Ressource}}ItemDto> ();
            for ({{Classe}}Entity entity : PageSlice.of(all, page, size)) {
                items.add(this.mapper.mapEntity2Item(entity, transaction));
            }
            {{Ressource}}PageDto result = new {{Ressource}}PageDto(items, page, size, all.size(), PageSlice.totalPages(all.size(), size));
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/aList}}
{{#aSearch}}
    // search{{Ressource}}Page : toutes les lignes, données calculées comprises, puis les critères, puis
    // la page (09-architecture-api-bff.md, section 7.5). Un filtre enregistré : pas encore réalisé.
    @Override
    public {{Ressource}}PageDto search{{Ressource}}Page(final int page, final int size, final {{Ressource}}SearchDto search) {
        System.out.println("[service] search{{Ressource}}Page : " + page + ", " + size + ", " + search);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            this.rules.validSearch{{Ressource}}Page(page, size, search, transaction);
            if (search != null && search.filterId() != null)
                throw new NotImplementedServiceException("Les filtres enregistrés de {{Ressource}} ne sont pas encore réalisés en production.");
            List<{{Ressource}}ItemDto> all = new ArrayList<{{Ressource}}ItemDto> ();
            for ({{Classe}}Entity entity : this.{{classe}}Repository.getAll(transaction)) {
                all.add(this.mapper.mapEntity2Item(entity, transaction));
            }
            List<{{Ressource}}ItemDto> kept = {{Ressource}}SearchFilter.filter(all, search == null ? null : search.criteria());
            {{Ressource}}PageDto result = new {{Ressource}}PageDto(PageSlice.of(kept, page, size), page, size, kept.size(), PageSlice.totalPages(kept.size(), size));
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/aSearch}}
{{#aDetailOuForm}}
    // get{{Ressource}} : l'objet persistant, vérifié (404), puis la règle, puis le DTO, avant le commit.
    @Override
    public {{Ressource}}Dto get{{Ressource}}(final String id) {
        System.out.println("[service] get{{Ressource}} : " + id);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            {{Classe}}Entity entity = this.{{classe}}Repository.get(id, transaction);
            if (entity == null)
                throw new NotFoundServiceException("{{Ressource}} " + id + " introuvable.");
            this.rules.validGet{{Ressource}}(id, entity, transaction);
            {{Ressource}}Dto result = this.mapper.mapEntity2Dto(entity, transaction);
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/aDetailOuForm}}
{{#aForm}}
    // create{{Ressource}} : la règle sur le DTO, le mapper crée l'entité, la DAL la crée ; puis l'étape 2,
    // une fois l'entité persistante (09-architecture-api-bff.md, section 7.6).
    @Override
    public {{Ressource}}Dto create{{Ressource}}(final {{Ressource}}InputDto input) {
        System.out.println("[service] create{{Ressource}} : " + input);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            this.rules.validCreate{{Ressource}}(input, transaction);
            {{Classe}}Entity entity = this.mapper.mapDto2Entity(input, transaction);
            this.{{classe}}Repository.create(entity, transaction);
{{#etapes2}}
            // Étape 2 : {{champ}} est porté par {{Conteneur}}.{{role}} ; l'entité est rangée dans le {{Conteneur}} désigné.
            if (input.{{champ}}() != null) {
                {{Conteneur}}Entity next{{Conteneur}} = this.{{conteneur}}Repository.get(input.{{champ}}(), transaction);
                if (next{{Conteneur}} == null)
                    throw new IllegalStateException("create{{Ressource}} : {{Conteneur}}Entity d'identifiant " + input.{{champ}}() + " introuvable ({{champ}})");
{{#multivalue}}
                next{{Conteneur}}.get{{Role}}().add(entity);
{{/multivalue}}
{{^multivalue}}
                next{{Conteneur}}.set{{Role}}(entity);
{{/multivalue}}
                this.{{conteneur}}Repository.update(next{{Conteneur}}, transaction);
            }
{{/etapes2}}
            {{Ressource}}Dto result = this.mapper.mapEntity2Dto(entity, transaction);
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

    // update{{Ressource}} : l'objet persistant (404), la règle sur le DTO et l'entité, l'étape 2, puis le
    // DTO appliqué à l'entité et la mise à jour (09-architecture-api-bff.md, sections 7.1 et 7.3).
    @Override
    public {{Ressource}}Dto update{{Ressource}}(final {{Ressource}}InputDto input) {
        System.out.println("[service] update{{Ressource}} : " + input);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            {{Classe}}Entity entity = this.{{classe}}Repository.get(input.id(), transaction);
            if (entity == null)
                throw new NotFoundServiceException("{{Ressource}} " + input.id() + " introuvable.");
            this.rules.validUpdate{{Ressource}}(input, entity, transaction);
{{#etapes2}}
            // Étape 2 : {{champ}} est porté par {{Conteneur}}.{{role}} ; l'entité quitte l'ancien {{Conteneur}} et
            // rejoint le nouveau, dans la même transaction.
            {{Conteneur}}Entity previous{{Conteneur}} = find{{Conteneur}}By{{Role}}(entity, transaction);
            {{Conteneur}}Entity next{{Conteneur}} = input.{{champ}}() == null ? null : this.{{conteneur}}Repository.get(input.{{champ}}(), transaction);
            if (input.{{champ}}() != null && next{{Conteneur}} == null)
                throw new IllegalStateException("update{{Ressource}} : {{Conteneur}}Entity d'identifiant " + input.{{champ}}() + " introuvable ({{champ}})");
            if (previous{{Conteneur}} != next{{Conteneur}}) {
                if (previous{{Conteneur}} != null) {
{{#multivalue}}
                    previous{{Conteneur}}.get{{Role}}().remove(entity);
{{/multivalue}}
{{^multivalue}}
                    previous{{Conteneur}}.set{{Role}}(null);
{{/multivalue}}
                    this.{{conteneur}}Repository.update(previous{{Conteneur}}, transaction);
                }
                if (next{{Conteneur}} != null) {
{{#multivalue}}
                    next{{Conteneur}}.get{{Role}}().add(entity);
{{/multivalue}}
{{^multivalue}}
                    next{{Conteneur}}.set{{Role}}(entity);
{{/multivalue}}
                    this.{{conteneur}}Repository.update(next{{Conteneur}}, transaction);
                }
            }
{{/etapes2}}
            this.mapper.mapDto2Entity(input, entity, transaction);
            this.{{classe}}Repository.update(entity, transaction);
            {{Ressource}}Dto result = this.mapper.mapEntity2Dto(entity, transaction);
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/aForm}}
{{#aDetail}}
    // delete{{Ressource}} : l'objet persistant (404), la règle, l'étape 2 (l'entité quitte son
    // conteneur), puis la suppression.
    @Override
    public void delete{{Ressource}}(final String id) {
        System.out.println("[service] delete{{Ressource}} : " + id);
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            {{Classe}}Entity entity = this.{{classe}}Repository.get(id, transaction);
            if (entity == null)
                throw new NotFoundServiceException("{{Ressource}} " + id + " introuvable.");
            this.rules.validDelete{{Ressource}}(id, entity, transaction);
{{#etapes2}}
            // Étape 2 : l'entité quitte le {{Conteneur}} qui la porte ({{Conteneur}}.{{role}}).
            {{Conteneur}}Entity previous{{Conteneur}} = find{{Conteneur}}By{{Role}}(entity, transaction);
            if (previous{{Conteneur}} != null) {
{{#multivalue}}
                previous{{Conteneur}}.get{{Role}}().remove(entity);
{{/multivalue}}
{{^multivalue}}
                previous{{Conteneur}}.set{{Role}}(null);
{{/multivalue}}
                this.{{conteneur}}Repository.update(previous{{Conteneur}}, transaction);
            }
{{/etapes2}}
            this.{{classe}}Repository.drop(entity, transaction);
            transaction.commit();
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/aDetail}}
{{#estReference}}
    // get{{Ressource}}Options : toutes les occurrences, en options, triées par libellé ({{libelleOption}}).
    @Override
    public List<{{Ressource}}OptionDto> get{{Ressource}}Options() {
        System.out.println("[service] get{{Ressource}}Options");
        ITransactionRepository transaction = this.transactions.get();
        transaction.begin();
        try {
            this.rules.validGet{{Ressource}}Options(transaction);
            List<{{Ressource}}OptionDto> result = new ArrayList<{{Ressource}}OptionDto> ();
            for ({{Classe}}Entity entity : this.{{classe}}Repository.getAll(transaction)) {
                result.add(this.mapper.mapEntity2Option(entity, transaction));
            }
            result.sort(Comparator.comparing({{Ressource}}OptionDto::{{libelleOption}}, Comparator.nullsLast(Comparator.naturalOrder())));
            transaction.commit();
            return result;
        } catch (RuntimeException | Error failure) {
            try {
                transaction.rollback();
            } catch (RuntimeException rollbackFailure) {
                failure.addSuppressed(rollbackFailure);
            }
            throw failure;
        }
    }

{{/estReference}}
{{#aSearch}}
    // Les filtres enregistrés n'ont pas encore d'entité dans la DAL (09-architecture-api-bff.md,
    // section 16, question 2) : 501.
    @Override
    public List<{{Ressource}}SavedFilterDto> get{{Ressource}}SavedFilters() {
        throw new NotImplementedServiceException("Les filtres enregistrés de {{Ressource}} ne sont pas encore réalisés en production.");
    }

    @Override
    public {{Ressource}}SavedFilterDto get{{Ressource}}Filter(final String id) {
        throw new NotImplementedServiceException("Les filtres enregistrés de {{Ressource}} ne sont pas encore réalisés en production.");
    }

    @Override
    public {{Ressource}}SavedFilterDto save{{Ressource}}Filter(final {{Ressource}}FilterInputDto input) {
        throw new NotImplementedServiceException("Les filtres enregistrés de {{Ressource}} ne sont pas encore réalisés en production.");
    }

{{/aSearch}}
{{#finders2}}
    // Le {{Conteneur}}Entity dont {{role}} contient l'entité, ou null. Lit tous les {{Conteneur}}Entity, en
    // attendant une lecture dédiée dans la DAL (09-architecture-api-bff.md, section 16, question 8).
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

{{/finders2}}
}
