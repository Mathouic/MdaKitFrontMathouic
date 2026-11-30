// Types des variables de configuration que les fonctionnalités de ce projet lisent.
// Elles ne sont PAS fournies par ce projet : c'est l'application qui assemble les
// fonctionnalités (la démonstration demo/, ou une application d'assemblage) qui les
// donne, dans son fichier .env. Sans cette déclaration, TypeScript ne connaît pas
// `import.meta.env.VITE_CATALOG_API_URL` et ne signale pas une faute de frappe dans son nom.
interface ImportMetaEnv {
  // Adresse de l'API, sans « / » final (ex. http://localhost:8080).
  readonly VITE_CATALOG_API_URL: string
}
