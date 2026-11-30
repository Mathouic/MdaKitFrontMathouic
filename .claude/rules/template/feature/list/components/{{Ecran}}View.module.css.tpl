/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence de la liste {{Ecran}}. */

{{#aForm}}
/* Le titre, et le bouton « Nouveau » à sa droite. */
{{/aForm}}
{{^aForm}}
/* Le titre. */
{{/aForm}}
.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

/* Le tableau : une colonne par attribut affiché. */
.table {
  width: 100%;
  border-collapse: collapse;
}

.table th {
  padding: 8px 12px;
  border-bottom: 1px solid #e0e0e0;
  font-weight: 500;
  font-size: 13px;
  color: #666666;
  text-align: left;
}

/* Message d'attente ou de liste vide (un échec est un ErrorAlert de la plateforme). */
.message {
  margin: 0;
  color: #757575;
}
