/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence de la recherche {{Ecran}}. */

/* La recherche : une carte blanche, au-dessus de la liste. */
.view {
  padding: 16px;
  background: white;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
}

.title {
  margin: 0 0 12px;
  font-size: 17px;
  font-weight: 700;
}

.form {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

/* Les critères côte à côte, et à la ligne quand la place manque. */
.criteria {
  display: flex;
  flex-wrap: wrap;
  gap: 12px 24px;
}

/* Un critère : son libellé, son opérateur, sa ou ses valeurs, sur une ligne. */
.criterion {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
}

.criterion label,
.save label {
  font-weight: 500;
  font-size: 13px;
  color: #666666;
}

.operator,
.input {
  font: inherit;
  padding: 6px 8px;
  border: 1px solid #bdbdbd;
  border-radius: 4px;
}

/* Un critère refusé : bordure rouge (attribut posé par la vue). */
.input[aria-invalid='true'] {
  border-color: #c62828;
}

/* « et » entre les deux bornes de « entre ». */
.and {
  font-size: 13px;
  color: #666666;
}

/* Le message d'erreur de validation, sous son critère. */
.error {
  flex-basis: 100%;
  margin: 0;
  font-size: 13px;
  color: #c62828;
}

.actions {
  display: flex;
  gap: 8px;
}

/* L'enregistrement du filtre : son nom et le bouton, sur une ligne, séparés des critères. */
.save {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  padding-top: 8px;
  border-top: 1px solid #eeeeee;
}

/* L'échec d'un enregistrement, sous le bouton. */
.failure {
  margin-top: 4px;
}

/* Message d'attente (« Chargement… »). */
.message {
  margin: 0;
  color: #757575;
}
