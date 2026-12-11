import './style.css';

import { Capacitor } from '@capacitor/core';
import { EdgeToEdge } from '@capgo/capacitor-edge-to-edge';

// @capgo/capacitor-updater has no Capacitor 9 release yet. No-op stand-in until it does.
const CapacitorUpdater = {
  notifyAppReady: async () => undefined,
};

const output = document.getElementById('plugin-output');
const bgColorInput = document.getElementById('bg-color');

const setOutput = (label, value) => {
  const formatted = typeof value === 'string' ? value : JSON.stringify(value, null, 2);
  output.textContent = `${label}\n${formatted}`;
};

if (Capacitor.isNativePlatform()) {
  void CapacitorUpdater.notifyAppReady().catch((error) => {
    console.error('CapacitorUpdater.notifyAppReady failed', error);
  });
}

void EdgeToEdge.addListener('insetsChanged', (insets) => {
  setOutput('insetsChanged event', insets);
});

const bindAction = (id, label, action) => {
  const button = document.getElementById(id);
  if (!button) return;
  button.addEventListener('click', async () => {
    try {
      const result = await action();
      setOutput(label, result ?? 'OK');
    } catch (error) {
      setOutput(`${label} error`, error?.message ?? String(error));
    }
  });
};

bindAction('enable-btn', 'enable()', () => EdgeToEdge.enable());
bindAction('disable-btn', 'disable()', () => EdgeToEdge.disable());
bindAction('get-insets-btn', 'getInsets()', () => EdgeToEdge.getInsets());
bindAction('set-bg-btn', 'setBackgroundColor()', () => EdgeToEdge.setBackgroundColor({ color: bgColorInput.value }));
bindAction('status-light-btn', 'setStatusBarStyle(light)', () => EdgeToEdge.setStatusBarStyle({ style: 'light' }));
bindAction('status-dark-btn', 'setStatusBarStyle(dark)', () => EdgeToEdge.setStatusBarStyle({ style: 'dark' }));
bindAction('nav-light-btn', 'setNavigationBarStyle(light)', () =>
  EdgeToEdge.setNavigationBarStyle({ style: 'light' }),
);
bindAction('nav-dark-btn', 'setNavigationBarStyle(dark)', () => EdgeToEdge.setNavigationBarStyle({ style: 'dark' }));
bindAction('get-version-btn', 'getPluginVersion()', () => EdgeToEdge.getPluginVersion());
