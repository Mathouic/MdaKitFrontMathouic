{{! Le journal de l'API (09-architecture-api-bff, section 15) : une ligne par requête. }}
// GÉNÉRÉ depuis le PIM (XMI/{{fichierModele}}) par les skills refresh-bll et refresh-backend-mock :
// NE PAS MODIFIER. Ce fichier est réécrit à chaque génération.
package {{paquetApi}};

import java.io.IOException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

// Le journal de l'API : une ligne par requête, `[api] GET /api/<xs>?page=1&taille=5 → 200`
// (09-architecture-api-bff.md, section 15).
@Component
public class ApiRequestLog extends OncePerRequestFilter {
    @Override
    protected void doFilterInternal(final HttpServletRequest request, final HttpServletResponse response, final FilterChain chain) throws ServletException, IOException {
        try {
            chain.doFilter(request, response);
        } finally {
            String query = request.getQueryString();
            String target = query == null ? request.getRequestURI() : request.getRequestURI() + "?" + query;
            System.out.println("[api] " + request.getMethod() + " " + target + " → " + response.getStatus());
        }
    }

}
