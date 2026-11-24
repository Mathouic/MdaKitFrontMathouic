package org.mathouic.mdakit.front;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

import org.junit.jupiter.api.Test;
import org.mathouic.mdakit.front.i18n.I18nMessageService;

class I18nMessageServiceTest {

    @Test
    void knownKeyIsResolved() {
        // la valeur dépend de la locale (en / fr) : on vérifie seulement que la clé est trouvée
        assertFalse(I18nMessageService.getString("ui.parameter.DisplayParameter.Label").startsWith("!"));
    }

    @Test
    void unknownKeyIsFlagged() {
        assertEquals("!does.not.exist!", I18nMessageService.getString("does.not.exist"));
    }
}
