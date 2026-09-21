import { defineConfig } from 'vitest/config';

export default defineConfig({
  // Le serveur écoute sur toutes les adresses du réseau local :
  // c'est ce qui permet d'ouvrir le jeu sur le téléphone (même Wi-Fi).
  server: {
    host: true,
    port: 5173,
  },
  test: {
    // Les tests ne concernent que la simulation (règle d'architecture du projet).
    include: ['src/**/*.test.ts'],
    environment: 'node',
  },
});
