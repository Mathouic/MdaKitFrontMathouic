{{! Les règles métier d'une ressource (09-architecture-api-bff, section 8), ÉCRITES À LA MAIN : produites }}
{{! complètes à leur première création (corps vides, sauf l'existence des références désignées par }}
{{! le formulaire), jamais réécrites. `referencesRegle`, `repositoriesRegle`, `importsRegle` : calculés. }}
// ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-bll), jamais réécrit :
// les règles métier de la ressource {{Ressource}} (unicité, cohérence entre champs, droits,
// traitements), dans les corps valid<Opération>Body ; une erreur s'ajoute à `errors`, sous la clé
// du champ du DTO (13-exceptions.md, section 6).
package {{paquetService}};

{{#importsRegle}}
import {{importe}};
{{/importsRegle}}

// Les règles métier de la ressource {{Ressource}}, sur l'objet transient (le DTO) et l'objet persistant
// ({{Classe}}Entity, tel qu'en base). Une règle peut lire la base par les repositories, dans la
// transaction reçue ; elle ne l'ouvre, ne la valide ni ne l'annule jamais.
public class {{Ressource}}ServiceBusinessRule extends {{Ressource}}ServiceBusinessRuleBase<{{Classe}}Entity> {
{{#repositoriesRegle}}
    private final I{{Cible}}Repository {{cible}}Repository;

{{/repositoriesRegle}}
{{#aRepositoriesRegle}}
    public {{Ressource}}ServiceBusinessRule({{#repositoriesRegle}}final I{{Cible}}Repository {{cible}}Repository{{^dernier}}, {{/dernier}}{{/repositoriesRegle}}) {
{{#repositoriesRegle}}
        this.{{cible}}Repository = {{cible}}Repository;
{{/repositoriesRegle}}
    }

{{/aRepositoriesRegle}}
{{#aList}}
    @Override
    protected void validGet{{Ressource}}PageBody(final int page, final int size, final ITransactionRepository transaction, final Map<String, String> errors) {
        // Aucune règle métier : la demande est acceptée.
    }

{{/aList}}
{{#aSearch}}
    @Override
    protected void validSearch{{Ressource}}PageBody(final int page, final int size, final {{Ressource}}SearchDto search, final ITransactionRepository transaction, final Map<String, String> errors) {
        // Aucune règle métier : la demande est acceptée.
    }

{{/aSearch}}
{{#aDetailOuForm}}
    @Override
    protected void validGet{{Ressource}}Body(final String id, final {{Classe}}Entity entity, final ITransactionRepository transaction, final Map<String, String> errors) {
        // Aucune règle métier : la demande est acceptée.
    }

{{/aDetailOuForm}}
{{#aForm}}
    @Override
    protected void validCreate{{Ressource}}Body(final {{Ressource}}InputDto dto, final ITransactionRepository transaction, final Map<String, String> errors) {
{{#aReferencesRegle}}
        validReferences(dto, transaction, errors);
{{/aReferencesRegle}}
{{^aReferencesRegle}}
        // Aucune règle métier : la demande est acceptée.
{{/aReferencesRegle}}
    }

    @Override
    protected void validUpdate{{Ressource}}Body(final {{Ressource}}InputDto dto, final {{Classe}}Entity entity, final ITransactionRepository transaction, final Map<String, String> errors) {
{{#aReferencesRegle}}
        validReferences(dto, transaction, errors);
{{/aReferencesRegle}}
{{^aReferencesRegle}}
        // Aucune règle métier : la demande est acceptée.
{{/aReferencesRegle}}
    }

{{/aForm}}
{{#aDetail}}
    @Override
    protected void validDelete{{Ressource}}Body(final String id, final {{Classe}}Entity entity, final ITransactionRepository transaction, final Map<String, String> errors) {
        // Aucune règle métier : la demande est acceptée.
    }

{{/aDetail}}
{{#estReference}}
    @Override
    protected void validGet{{Ressource}}OptionsBody(final ITransactionRepository transaction, final Map<String, String> errors) {
        // Aucune règle métier : la demande est acceptée.
    }

{{/estReference}}
{{#aReferencesRegle}}
    // Chaque référence désignée existe (09-architecture-api-bff.md, section 8) : sinon une erreur
    // sous son champ ; le mapper, appelé ensuite, ne rencontre ainsi aucune référence absente.
    private void validReferences(final {{Ressource}}InputDto dto, final ITransactionRepository transaction, final Map<String, String> errors) {
{{#referencesRegle}}
        if (dto.{{champ}}() != null && this.{{cible}}Repository.get(dto.{{champ}}(), transaction) == null)
            errors.put("{{champ}}", "{{Reference}} " + dto.{{champ}}() + " introuvable.");
{{/referencesRegle}}
    }

{{/aReferencesRegle}}
}
