/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence du formulaire {{Ecran}}. */

/* Le formulaire : une carte blanche, qui prend tout l'espace de travail. */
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

/* L'échec d'un enregistrement, sous les boutons. */
.failure {
  margin-top: 12px;
}

/* Message d'attente (« Chargement… »). */
.message {
  margin: 0;
  color: #757575;
}

/* Une case à cocher : à gauche, à sa taille (pas étirée comme un champ). */
.checkbox {
  align-self: flex-start;
}
