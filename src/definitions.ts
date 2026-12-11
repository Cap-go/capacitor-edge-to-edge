/// <reference types="@capacitor/cli" />

import type { PluginListenerHandle } from '@capacitor/core';

declare module '@capacitor/cli' {
  export interface PluginsConfig {
    /**
     * Configuration options for `@capgo/capacitor-edge-to-edge`.
     */
    EdgeToEdge?: EdgeToEdgeConfig;
  }
}

/**
 * Plugin configuration options set under `plugins.EdgeToEdge` in `capacitor.config.ts`.
 *
 * @since 9.0.0
 */
export interface EdgeToEdgeConfig {
  /**
   * Default background color applied behind the system bars and WebView when
   * edge-to-edge mode is enabled. Accepts `#RRGGBB` or `#AARRGGBB` hex strings.
   *
   * @default "#FFFFFF"
   * @example "#0F172A"
   * @since 9.0.0
   */
  backgroundColor?: string;

  /**
   * Automatically inject `--safe-area-inset-top`, `--safe-area-inset-right`,
   * `--safe-area-inset-bottom`, and `--safe-area-inset-left` CSS custom properties
   * on `:root` whenever safe-area insets change.
   *
   * @default true
   * @since 9.0.0
   */
  injectCssVariables?: boolean;

  /**
   * Apply safe-area margins around the Android WebView container so app content
   * does not overlap the status bar, display cutout, navigation bar, or IME keyboard.
   * Matches `@capawesome/capacitor-android-edge-to-edge-support` behavior.
   *
   * Only applies on Android.
   *
   * @default true
   * @since 9.0.0
   */
  applyMargins?: boolean;
}

/**
 * Safe-area insets in CSS pixels (dp on Android, points on iOS).
 *
 * @since 9.0.0
 */
export interface SafeAreaInsets {
  /**
   * Top inset in CSS pixels (status bar / notch / Dynamic Island).
   */
  top: number;

  /**
   * Right inset in CSS pixels (landscape display cutout / navigation bar).
   */
  right: number;

  /**
   * Bottom inset in CSS pixels (home indicator / navigation bar / IME keyboard).
   */
  bottom: number;

  /**
   * Left inset in CSS pixels (landscape display cutout / navigation bar).
   */
  left: number;
}

/**
 * Options for setting the system bar / WebView backdrop color.
 *
 * @since 9.0.0
 */
export interface BackgroundColorOptions {
  /**
   * Background color in `#RRGGBB` or `#AARRGGBB` hex format.
   *
   * @example "#0F172A"
   */
  color: string;
}

/**
 * Icon and text appearance style for system bars.
 *
 * - `'light'`: Light icons and text (recommended for dark backgrounds).
 * - `'dark'`: Dark icons and text (recommended for light backgrounds).
 *
 * @since 9.0.0
 */
export type BarStyle = 'light' | 'dark';

/**
 * Options for configuring the status bar icon/text style.
 *
 * @since 9.0.0
 */
export interface StatusBarStyleOptions {
  /**
   * Desired status bar icon and text appearance.
   *
   * - `'light'`: Light icons and text (for dark backgrounds).
   * - `'dark'`: Dark icons and text (for light backgrounds).
   */
  style: BarStyle;
}

/**
 * Options for configuring the navigation bar icon style.
 *
 * @since 9.0.0
 */
export interface NavigationBarStyleOptions {
  /**
   * Desired navigation bar icon appearance.
   *
   * - `'light'`: Light icons (for dark backgrounds).
   * - `'dark'`: Dark icons (for light backgrounds).
   */
  style: BarStyle;
}

/**
 * Plugin version payload.
 *
 * @since 9.0.0
 */
export interface PluginVersionResult {
  /**
   * Version identifier returned by the platform implementation.
   */
  version: string;
}

/**
 * Capacitor plugin for Android 15/16 edge-to-edge support, safe-area CSS insets,
 * and status/navigation bar styling on iOS and Android.
 *
 * @since 9.0.0
 */
export interface EdgeToEdgePlugin {
  /**
   * Enable edge-to-edge handling, apply configured safe-area insets/margins and
   * backdrop color, and inject `--safe-area-inset-*` CSS variables.
   *
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.enable();
   * ```
   */
  enable(): Promise<void>;

  /**
   * Disable edge-to-edge margin and background color overrides and clear
   * plugin-injected `--safe-area-inset-*` inline CSS variables.
   *
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.disable();
   * ```
   */
  disable(): Promise<void>;

  /**
   * Get the current safe-area insets in CSS pixels (`top`, `right`, `bottom`, `left`).
   *
   * @returns Promise resolving to the current {@link SafeAreaInsets}.
   * @since 9.0.0
   * @example
   * ```typescript
   * const insets = await EdgeToEdge.getInsets();
   * console.log(insets.top, insets.bottom);
   * ```
   */
  getInsets(): Promise<SafeAreaInsets>;

  /**
   * Set the background color behind system bars and the WebView backdrop.
   *
   * Accepts `#RRGGBB` or `#AARRGGBB` hex strings.
   *
   * @param options Background color options.
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.setBackgroundColor({ color: '#0F172A' });
   * ```
   */
  setBackgroundColor(options: BackgroundColorOptions): Promise<void>;

  /**
   * Set the status bar icon and text appearance (`'light'` or `'dark'`).
   *
   * - `'light'`: Light icons and text (best for dark backgrounds).
   * - `'dark'`: Dark icons and text (best for light backgrounds).
   *
   * @param options Status bar style options.
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.setStatusBarStyle({ style: 'light' });
   * ```
   */
  setStatusBarStyle(options: StatusBarStyleOptions): Promise<void>;

  /**
   * Set the system navigation bar icon appearance (`'light'` or `'dark'`).
   *
   * - `'light'`: Light icons (best for dark backgrounds).
   * - `'dark'`: Dark icons (best for light backgrounds).
   *
   * Only changes system UI appearance on Android; resolves as a no-op on iOS and Web.
   *
   * @param options Navigation bar style options.
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.setNavigationBarStyle({ style: 'light' });
   * ```
   */
  setNavigationBarStyle(options: NavigationBarStyleOptions): Promise<void>;

  /**
   * Listen for changes to the device safe-area insets (for example on rotation,
   * split-screen resize, or software keyboard appearance).
   *
   * @param eventName Must be `'insetsChanged'`.
   * @param listenerFunc Callback invoked with the updated {@link SafeAreaInsets}.
   * @returns Promise resolving to a {@link PluginListenerHandle}.
   * @since 9.0.0
   * @example
   * ```typescript
   * const handle = await EdgeToEdge.addListener('insetsChanged', (insets) => {
   *   console.log('Insets changed:', insets);
   * });
   * ```
   */
  addListener(
    eventName: 'insetsChanged',
    listenerFunc: (insets: SafeAreaInsets) => void,
  ): Promise<PluginListenerHandle>;

  /**
   * Remove all registered listeners for this plugin.
   *
   * @since 9.0.0
   * @example
   * ```typescript
   * await EdgeToEdge.removeAllListeners();
   * ```
   */
  removeAllListeners(): Promise<void>;

  /**
   * Return the native/web plugin implementation version string.
   *
   * @returns Promise resolving to the {@link PluginVersionResult}.
   * @since 9.0.0
   * @example
   * ```typescript
   * const { version } = await EdgeToEdge.getPluginVersion();
   * ```
   */
  getPluginVersion(): Promise<PluginVersionResult>;
}
