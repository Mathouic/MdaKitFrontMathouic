{{! Le seul traducteur exception → statut HTTP (09-architecture-api-bff, section 12 ; 13-exceptions, }}
{{! section 4.2) : un seul corps d'erreur. `importsApiErrors` : calculé (09, section 17). }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetApi}};

{{#importsApiErrors}}
import {{importe}};
{{/importsApiErrors}}

// Le seul endroit où une exception devient un statut HTTP (09-architecture-api-bff.md, section 12),
// pour le mock comme pour la production. Un seul corps d'erreur : { message, errors?, errorId? }
// (13-exceptions.md, section 4.2). Le front lit le statut (sa catégorie), errors (sous les champs)
// et errorId ; le message sert au journal.
@RestControllerAdvice
public class ApiErrors {
    // InvalidServiceException : la demande est refusée (contrôle de convention ou règle métier).
    @ExceptionHandler(InvalidServiceException.class)
    public ResponseEntity<Map<String, Object>> invalid(final InvalidServiceException failure) {
        Map<String, Object> body = new LinkedHashMap<String, Object> ();
        body.put("message", failure.getMessage());
        body.put("errors", failure.getErrors());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body);
    }

    // NotFoundServiceException : l'occurrence demandée n'existe pas.
    @ExceptionHandler(NotFoundServiceException.class)
    public ResponseEntity<Map<String, Object>> notFound(final NotFoundServiceException failure) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", failure.getMessage()));
    }

    // NotImplementedServiceException : la production ne sait pas encore réaliser l'opération.
    @ExceptionHandler(NotImplementedServiceException.class)
    public ResponseEntity<Map<String, Object>> notImplemented(final NotImplementedServiceException failure) {
        return ResponseEntity.status(HttpStatus.NOT_IMPLEMENTED).body(Map.of("message", failure.getMessage()));
    }

    // Corps illisible : pas du JSON, pas un objet de la forme attendue, ou d'un autre type que
    // application/json.
    @ExceptionHandler({HttpMessageNotReadableException.class, HttpMediaTypeNotSupportedException.class})
    public ResponseEntity<Map<String, Object>> unreadableBody() {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "Le corps de la requête est illisible : un objet JSON est attendu."));
    }

    // Paramètre illisible (page qui n'est pas un entier) ou absent.
    @ExceptionHandler({MethodArgumentTypeMismatchException.class, MissingServletRequestParameterException.class})
    public ResponseEntity<Map<String, Object>> unreadableParameter() {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "Un paramètre de la requête est illisible ou absent."));
    }

    // Chemin inconnu, ou méthode non servie sur un chemin connu.
    @ExceptionHandler({NoResourceFoundException.class, NoHandlerFoundException.class, HttpRequestMethodNotSupportedException.class})
    public ResponseEntity<Map<String, Object>> unknownRoute(final HttpServletRequest request) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("message", "Route inconnue : " + request.getMethod() + " " + request.getRequestURI()));
    }

    // Toute autre exception (RepositoryException, garde-fou du mapper, défaut) : une panne. La cause
    // n'est jamais envoyée au client ; elle est journalisée avec sa pile, sous la référence rendue
    // (errorId : 8 caractères d'un UUID aléatoire), que le front affiche (« Erreur interne (réf. …). »).
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> internalError(final Exception failure, final HttpServletRequest request) {
        String errorId = UUID.randomUUID().toString().substring(0, 8);
        System.err.println("[api] erreur interne " + errorId + " : " + request.getMethod() + " " + request.getRequestURI());
        failure.printStackTrace();
        Map<String, Object> body = new LinkedHashMap<String, Object> ();
        body.put("message", "Erreur interne.");
        body.put("errorId", errorId);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(body);
    }

}
