/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence du cartouche « {{role}} » de {{Ecran}}. */

/* Le cartouche : un bloc encadré, dans le formulaire. */
.panel {
  margin-top: 8px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
}

/* Son titre : cliquable, il replie ou déplie le bloc. */
.summary {
  padding: 8px 12px;
  font-weight: 500;
  font-size: 13px;
  color: #666666;
  cursor: pointer;
}

/* Les champs l'un sous l'autre, chaque étiquette au-dessus de son champ. */
.fields {
  display: flex;
  flex-direction: column;
  gap: 4px;
  padding: 0 12px 12px;
}

.fields label {
  font-weight: 500;
  font-size: 13px;
  color: #666666;
  margin-top: 8px;
}

.input {
  font: inherit;
  padding: 6px 8px;
  border: 1px solid #bdbdbd;
  border-radius: 4px;
}

/* Un champ refusé : bordure rouge (attribut posé par la vue). */
.input[aria-invalid='true'] {
  border-color: #c62828;
}

/* Une case à cocher : à gauche, à sa taille. */
.checkbox {
  align-self: flex-start;
}

/* Le message d'erreur de validation, sous le champ. */
.error {
  margin: 0;
  font-size: 13px;
  color: #c62828;
}
