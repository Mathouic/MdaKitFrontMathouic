/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence du pager de {{Ecran}}. */

/* Le pager : boutons aux extrémités, texte au centre. */
.pager {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-top: 12px;
  padding-top: 8px;
  border-top: 1px solid #e0e0e0;
}

.status {
  flex: 1;
  text-align: center;
  color: #616161;
  font-size: 0.875em;
}

.button {
  padding: 4px 12px;
  border: 1px solid #bdbdbd;
  border-radius: 4px;
  background: none;
  font: inherit;
  font-size: 0.875em;
  color: #1976d2;
  cursor: pointer;
}

.button:hover:not(:disabled) {
  background: #e3f2fd;
}

/* Bouton inactif (première ou dernière page). */
.button:disabled {
  color: #bdbdbd;
  cursor: default;
}

/* La taille de page, à droite. */
.sizeLabel {
  margin-left: 12px;
  color: #616161;
  font-size: 0.875em;
}

.sizeSelect {
  padding: 2px 4px;
  border: 1px solid #bdbdbd;
  border-radius: 4px;
  font: inherit;
  font-size: 0.875em;
}
