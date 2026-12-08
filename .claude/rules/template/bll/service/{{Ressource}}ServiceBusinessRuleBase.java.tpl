{{! La base générée des règles d'une ressource (09-architecture-api-bff, section 8) : pour chaque }}
{{! opération, le validateur de convention, puis le corps écrit à la main, puis UNE exception. `E` : }}
{{! le type de l'entité de la DAL. `importsRegleBase` : calculé (09, section 17). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par le skill refresh-bll :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetService}};

{{#importsRegleBase}}
import {{importe}};
{{/importsRegleBase}}

// Les règles de la ressource {{Ressource}}, opération par opération (09-architecture-api-bff.md,
// section 8) : les contrôles de convention ({{Ressource}}ConventionValidator), puis les règles métier
// (le corps valid<Opération>Body, écrit à la main dans {{Ressource}}ServiceBusinessRule), puis une seule
// InvalidServiceException qui réunit toutes les erreurs. Une demande acceptée ne lève rien. `E` est
// le type de l'entité de la DAL : l'objet persistant, tel qu'en base, non encore modifié.
public abstract class {{Ressource}}ServiceBusinessRuleBase<E> {
{{#aList}}
    public void validGet{{Ressource}}Page(final int page, final int size, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validGet{{Ressource}}Page(page, size, errors);
        validGet{{Ressource}}PageBody(page, size, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validGet{{Ressource}}PageBody(final int page, final int size, final ITransactionRepository transaction, final Map<String, String> errors);

{{/aList}}
{{#aSearch}}
    public void validSearch{{Ressource}}Page(final int page, final int size, final {{Ressource}}SearchDto search, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validSearch{{Ressource}}Page(page, size, search, errors);
        validSearch{{Ressource}}PageBody(page, size, search, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validSearch{{Ressource}}PageBody(final int page, final int size, final {{Ressource}}SearchDto search, final ITransactionRepository transaction, final Map<String, String> errors);

{{/aSearch}}
{{#aDetailOuForm}}
    public void validGet{{Ressource}}(final String id, final E entity, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        validGet{{Ressource}}Body(id, entity, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validGet{{Ressource}}Body(final String id, final E entity, final ITransactionRepository transaction, final Map<String, String> errors);

{{/aDetailOuForm}}
{{#aForm}}
    public void validCreate{{Ressource}}(final {{Ressource}}InputDto dto, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validCreate{{Ressource}}(dto, errors);
        validCreate{{Ressource}}Body(dto, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validCreate{{Ressource}}Body(final {{Ressource}}InputDto dto, final ITransactionRepository transaction, final Map<String, String> errors);

    public void validUpdate{{Ressource}}(final {{Ressource}}InputDto dto, final E entity, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        {{Ressource}}ConventionValidator.validUpdate{{Ressource}}(dto, errors);
        validUpdate{{Ressource}}Body(dto, entity, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validUpdate{{Ressource}}Body(final {{Ressource}}InputDto dto, final E entity, final ITransactionRepository transaction, final Map<String, String> errors);

{{/aForm}}
{{#aDetail}}
    public void validDelete{{Ressource}}(final String id, final E entity, final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        validDelete{{Ressource}}Body(id, entity, transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validDelete{{Ressource}}Body(final String id, final E entity, final ITransactionRepository transaction, final Map<String, String> errors);

{{/aDetail}}
{{#estReference}}
    public void validGet{{Ressource}}Options(final ITransactionRepository transaction) {
        Map<String, String> errors = new LinkedHashMap<String, String> ();
        validGet{{Ressource}}OptionsBody(transaction, errors);
        throwIfInvalid(errors);
    }

    protected abstract void validGet{{Ressource}}OptionsBody(final ITransactionRepository transaction, final Map<String, String> errors);

{{/estReference}}
    // Une seule exception réunit toutes les erreurs d'une demande (convention et métier).
    private void throwIfInvalid(final Map<String, String> errors) {
        if (!errors.isEmpty())
            throw new InvalidServiceException("La demande sur {{Ressource}} est refusée.", errors);
    }

}
