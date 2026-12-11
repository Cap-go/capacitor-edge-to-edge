import type { CapacitorConfig } from '@capacitor/cli';

import pkg from './package.json';

const config: CapacitorConfig = {
  appId: 'app.capgo.edgetoedge',
  appName: '@capgo/capacitor-edge-to-edge',
  webDir: 'dist',
  plugins: {
    CapacitorUpdater: {
      appId: 'app.capgo.edgetoedge',
      autoUpdate: true,
      autoSplashscreen: true,
      directUpdate: 'always',
      defaultChannel: 'production',
      version: pkg.version,
    },
    EdgeToEdge: {
      backgroundColor: '#0F172A',
      injectCssVariables: true,
      applyMargins: true,
    },
  },
};

export default config;
