/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence de la fenêtre modale de la liste éditable « {{role}} » de {{Ecran}}. */

/* La fenêtre : une carte blanche au centre, le reste de la page voilé. */
.dialog {
  min-width: 320px;
  padding: 16px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
}

.dialog::backdrop {
  background: rgba(0, 0, 0, 0.3);
}

.title {
  margin: 0 0 8px;
  font-size: 15px;
  font-weight: 700;
}

/* Les champs l'un sous l'autre, chaque étiquette au-dessus de son champ. */
.form {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.form label {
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

.actions {
  display: flex;
  gap: 8px;
  margin-top: 16px;
}
