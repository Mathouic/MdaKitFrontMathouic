// ÉCRIT À LA MAIN. Créé une seule fois par le skill refresh-front, jamais réécrit.
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router'
import './index.css'
import App from './App.tsx'

// Point d'entrée : React affiche App dans l'élément `root` de index.html.
// StrictMode (développement seulement) affiche chaque composant deux fois et rejoue ses
// effets, pour vérifier qu'ils supportent d'être répétés.
//
// BrowserRouter (React Router, étape 16.1) lit l'adresse du navigateur et la donne aux
// routes déclarées dans App. C'est de l'infrastructure, comme StrictMode : il est posé
// ici, et App reste la racine de composition (bindings, pages, vues).
//
// Il n'y a plus de QueryClient (TanStack Query, étapes 13.5 à 13.7) : depuis le
// 2026-11-17, le contrôleur de chaque fonctionnalité charge ses données par le module
// d'accès de sa fonctionnalité (l'ApiProxy), et les range dans son modèle.
createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter>
      <App />
    </BrowserRouter>
  </StrictMode>,
)
