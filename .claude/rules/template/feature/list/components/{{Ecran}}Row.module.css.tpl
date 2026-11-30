/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : l'apparence d'une ligne de {{Ecran}}. */

{{#aDetail}}
/* Une ligne cliquable. */
.row {
  cursor: pointer;
}

{{/aDetail}}
.row td {
  padding: 8px 12px;
  border-bottom: 1px solid #eeeeee;
}

.row:hover {
  background: #eeeeee;
}

/* Ligne de l'occurrence ouverte : le style suit l'attribut aria-current. */
.row[aria-current='true'] {
  background: #e3f2fd;
  color: #1976d2;
}
