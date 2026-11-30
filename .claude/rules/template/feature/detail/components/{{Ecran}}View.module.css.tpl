{{! Gabarit de l'apparence d'une fiche <<Detail>> (06-vue-detail, section 4, « Vue »). }}
/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence de la fiche {{Ecran}}. */

/* La fiche : une carte blanche{{#aList}}, à droite de la liste{{/aList}}. */
.view {
  padding: 16px;
  background: white;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
}

.title {
  margin: 0 0 16px;
  font-size: 17px;
  font-weight: 700;
}

/* Les boutons de la fiche, sous le titre. */
.actions {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
}

/* Les champs : l'intitulé au-dessus de sa valeur. */
.fields {
  margin: 0;
}

.fields dt {
  font-weight: 500;
  font-size: 13px;
  color: #666666;
}

.fields dd {
  margin: 4px 0 16px;
}

/* Message d'attente ou d'absence d'occurrence. */
.message {
  margin: 0;
  color: #757575;
}

/* L'échec d'une suppression, sous les boutons. */
.failure {
  margin-bottom: 16px;
}
