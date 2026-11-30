import react from '@vitejs/plugin-react'
import { defineConfig, type ProxyOptions } from 'vite'

// Créé par le skill refresh-front (ÉCRIT À LA MAIN : créé une seule fois, jamais réécrit).

// Le relais vers l'API. Le navigateur joint à un POST ou un PUT l'en-tête `Origin`
// (l'adresse de la page), même vers sa propre adresse ; transmis tel quel, l'API le
// refuserait (403 : origine non autorisée par CORS). Le relais est un appel de serveur à
// serveur, sans CORS : il retire l'en-tête.
const apiProxy: ProxyOptions = {
  target: '__API__',
  configure(proxy) {
    proxy.on('proxyReq', function removeOrigin(proxyRequest) {
      proxyRequest.removeHeader('origin')
    })
  },
}

// La démonstration de l'équipe __Domaine__ : une petite application, dans demo/, qui
// assemble les fonctionnalités du projet sans application d'assemblage.
// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  // L'application est dans demo/ (index.html, demo/.env) ; src/ ne contient que les
  // fonctionnalités, livrées aux applications qui les assemblent.
  root: 'demo',
  build: { outDir: '../dist', emptyOutDir: true },
  resolve: {
    // Une seule copie de React et du socle : un seul bus.
    dedupe: ['react', 'react-dom', '@platform/core', '@platform/ui'],
  },
  // Port propre à la démonstration. L'API n'autorise que les appels venus de l'adresse de
  // l'application d'assemblage (CORS) : la démonstration lui parle donc par un RELAIS
  // (proxy) de son propre serveur. Le navigateur appelle http://localhost:__PORT__/api/…
  // (même adresse que la page : pas de CORS), et le serveur de Vite fait suivre à l'API.
  server: {
    port: __PORT__,
    strictPort: true,
    proxy: { '/api': apiProxy },
  },
  preview: {
    port: __PORT__,
    strictPort: true,
    proxy: { '/api': apiProxy },
  },
})
