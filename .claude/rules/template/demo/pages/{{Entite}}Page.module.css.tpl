/* ÉCRIT À LA MAIN. Créé une seule fois par le générateur (skill refresh-front), jamais réécrit : la mise en page de la page de {{Entite}}. */
/* La page : la liste, puis la fiche à sa droite quand une fiche est ouverte (mode
   « Liste + fiche »). Sans fiche, l'Outlet n'affiche rien et la liste prend toute la
   largeur. */
.page {
  display: flex;
  align-items: flex-start;
  gap: 16px;
}

/* La liste : elle prend la place qui reste (flex: 1), et peut rétrécir (min-width: 0).
   Une recherche, s'il y en a une, est au-dessus d'elle, dans la même colonne. */
.list {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* La fiche : une colonne de largeur fixe, à droite de la liste. */
.detail {
  flex: 0 0 42%;
  min-width: 0;
}

/* Une colonne vide (sans fiche) ne doit pas réserver de place. */
.detail:empty {
  display: none;
}
