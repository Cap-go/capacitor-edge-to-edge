import { WebPlugin } from '@capacitor/core';

import type {
  BackgroundColorOptions,
  EdgeToEdgePlugin,
  NavigationBarStyleOptions,
  PluginVersionResult,
  SafeAreaInsets,
  StatusBarStyleOptions,
} from './definitions';

const HEX_COLOR_REGEX = /^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/;

const CSS_VARS = [
  '--safe-area-inset-top',
  '--safe-area-inset-right',
  '--safe-area-inset-bottom',
  '--safe-area-inset-left',
] as const;

function parseColorToCss(color: string): string {
  const trimmed = color.trim();
  if (!HEX_COLOR_REGEX.test(trimmed)) {
    throw new Error(`Invalid hex color "${color}". Expected #RRGGBB or #AARRGGBB.`);
  }
  if (trimmed.length === 7) {
    return trimmed;
  }
  // Convert #AARRGGBB to CSS rgba(r, g, b, a)
  const alpha = parseInt(trimmed.slice(1, 3), 16) / 255;
  const red = parseInt(trimmed.slice(3, 5), 16);
  const green = parseInt(trimmed.slice(5, 7), 16);
  const blue = parseInt(trimmed.slice(7, 9), 16);
  return `rgba(${red}, ${green}, ${blue}, ${Number(alpha.toFixed(4))})`;
}

function validateBarStyle(style: string): void {
  if (style !== 'light' && style !== 'dark') {
    throw new Error(`Invalid bar style "${style}". Expected "light" or "dark".`);
  }
}

function roundInset(value: number): number {
  if (!Number.isFinite(value) || value < 0) {
    return 0;
  }
  return Math.round(value * 100) / 100;
}

export class EdgeToEdgeWeb extends WebPlugin implements EdgeToEdgePlugin {
  private enabled = true;
  private backgroundColor: string | null = null;
  private previousBackgroundColor: string | null = null;
  private hasStoredPreviousBackground = false;
  private lastInsets: SafeAreaInsets | null = null;
  private resizeListenerAttached = false;

  private readonly handleViewportChange = (): void => {
    if (!this.enabled) {
      return;
    }
    const insets = this.measureEnvInsets();
    this.applyCssVariables(insets);
    if (this.hasInsetsChanged(insets)) {
      this.lastInsets = insets;
      this.notifyListeners('insetsChanged', insets);
    }
  };

  async enable(): Promise<void> {
    this.enabled = true;
    this.attachViewportListeners();
    if (this.backgroundColor !== null) {
      this.applyBackgroundColor(this.backgroundColor);
    }
    const insets = this.measureEnvInsets();
    this.applyCssVariables(insets);
    if (this.hasInsetsChanged(insets)) {
      this.lastInsets = insets;
      this.notifyListeners('insetsChanged', insets);
    }
  }

  async disable(): Promise<void> {
    this.enabled = false;
    this.detachViewportListeners();
    this.clearCssVariables();
    this.restoreBackgroundColor();
  }

  async getInsets(): Promise<SafeAreaInsets> {
    const insets = this.measureEnvInsets();
    if (this.enabled) {
      this.applyCssVariables(insets);
    }
    this.lastInsets = insets;
    return insets;
  }

  async setBackgroundColor(options: BackgroundColorOptions): Promise<void> {
    const cssColor = parseColorToCss(options.color);
    this.backgroundColor = cssColor;
    if (this.enabled) {
      this.applyBackgroundColor(cssColor);
    }
  }

  async setStatusBarStyle(options: StatusBarStyleOptions): Promise<void> {
    validateBarStyle(options.style);
  }

  async setNavigationBarStyle(options: NavigationBarStyleOptions): Promise<void> {
    validateBarStyle(options.style);
  }

  override async removeAllListeners(): Promise<void> {
    await super.removeAllListeners();
    this.detachViewportListeners();
  }

  async getPluginVersion(): Promise<PluginVersionResult> {
    return {
      version: 'web',
    };
  }

  private measureEnvInsets(): SafeAreaInsets {
    if (typeof document === 'undefined' || typeof window === 'undefined' || !document.body) {
      return { top: 0, right: 0, bottom: 0, left: 0 };
    }

    const probe = document.createElement('div');
    probe.style.position = 'fixed';
    probe.style.top = '0';
    probe.style.left = '0';
    probe.style.width = '0';
    probe.style.height = '0';
    probe.style.visibility = 'hidden';
    probe.style.pointerEvents = 'none';
    probe.style.paddingTop = 'env(safe-area-inset-top, 0px)';
    probe.style.paddingRight = 'env(safe-area-inset-right, 0px)';
    probe.style.paddingBottom = 'env(safe-area-inset-bottom, 0px)';
    probe.style.paddingLeft = 'env(safe-area-inset-left, 0px)';

    document.body.appendChild(probe);
    const computed = window.getComputedStyle(probe);
    const insets: SafeAreaInsets = {
      top: roundInset(parseFloat(computed.paddingTop)),
      right: roundInset(parseFloat(computed.paddingRight)),
      bottom: roundInset(parseFloat(computed.paddingBottom)),
      left: roundInset(parseFloat(computed.paddingLeft)),
    };
    probe.remove();

    return insets;
  }

  private applyCssVariables(insets: SafeAreaInsets): void {
    if (typeof document === 'undefined' || !document.documentElement) {
      return;
    }
    const rootStyle = document.documentElement.style;
    rootStyle.setProperty('--safe-area-inset-top', `${insets.top}px`);
    rootStyle.setProperty('--safe-area-inset-right', `${insets.right}px`);
    rootStyle.setProperty('--safe-area-inset-bottom', `${insets.bottom}px`);
    rootStyle.setProperty('--safe-area-inset-left', `${insets.left}px`);
  }

  private clearCssVariables(): void {
    if (typeof document === 'undefined' || !document.documentElement) {
      return;
    }
    const rootStyle = document.documentElement.style;
    for (const variable of CSS_VARS) {
      rootStyle.removeProperty(variable);
    }
  }

  private applyBackgroundColor(cssColor: string): void {
    if (typeof document === 'undefined' || !document.documentElement) {
      return;
    }
    if (!this.hasStoredPreviousBackground) {
      this.previousBackgroundColor = document.documentElement.style.backgroundColor;
      this.hasStoredPreviousBackground = true;
    }
    document.documentElement.style.backgroundColor = cssColor;
  }

  private restoreBackgroundColor(): void {
    if (typeof document === 'undefined' || !document.documentElement || !this.hasStoredPreviousBackground) {
      return;
    }
    document.documentElement.style.backgroundColor = this.previousBackgroundColor ?? '';
    this.hasStoredPreviousBackground = false;
    this.previousBackgroundColor = null;
  }

  private hasInsetsChanged(insets: SafeAreaInsets): boolean {
    if (!this.lastInsets) {
      return true;
    }
    return (
      this.lastInsets.top !== insets.top ||
      this.lastInsets.right !== insets.right ||
      this.lastInsets.bottom !== insets.bottom ||
      this.lastInsets.left !== insets.left
    );
  }

  private attachViewportListeners(): void {
    if (typeof window === 'undefined' || this.resizeListenerAttached) {
      return;
    }
    window.addEventListener('resize', this.handleViewportChange);
    window.addEventListener('orientationchange', this.handleViewportChange);
    window.visualViewport?.addEventListener('resize', this.handleViewportChange);
    this.resizeListenerAttached = true;
  }

  private detachViewportListeners(): void {
    if (typeof window === 'undefined' || !this.resizeListenerAttached) {
      return;
    }
    window.removeEventListener('resize', this.handleViewportChange);
    window.removeEventListener('orientationchange', this.handleViewportChange);
    window.visualViewport?.removeEventListener('resize', this.handleViewportChange);
    this.resizeListenerAttached = false;
  }
}
