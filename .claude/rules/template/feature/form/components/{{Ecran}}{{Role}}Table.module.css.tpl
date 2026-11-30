/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence de la liste éditable « {{role}} » de {{Ecran}} (tableau et lignes). */

/* Le bloc de la liste, dans le formulaire : un cadre léger et son titre. */
.fieldset {
  margin: 8px 0 0;
  padding: 8px 12px 12px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
}

.legend {
  padding: 0 4px;
  font-weight: 500;
  font-size: 13px;
  color: #666666;
}

/* Le tableau : une colonne par attribut affiché, puis les actions. */
.table {
  width: 100%;
  border-collapse: collapse;
}

.table th {
  padding: 6px 8px;
  border-bottom: 1px solid #e0e0e0;
  font-weight: 500;
  font-size: 13px;
  color: #666666;
  text-align: left;
}

.row td {
  padding: 6px 8px;
  border-bottom: 1px solid #eeeeee;
}

/* Les actions de fin de ligne, à droite. */
.actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

/* La liste vide : le message, puis « Ajouter ». */
.empty {
  display: flex;
  align-items: center;
  gap: 12px;
}

.message {
  margin: 0;
  color: #757575;
}

/* Un texte pour les lecteurs d'écran seulement (titre de la colonne des actions). */
.hidden {
  position: absolute;
  width: 1px;
  height: 1px;
  overflow: hidden;
  clip-path: inset(50%);
  white-space: nowrap;
}
