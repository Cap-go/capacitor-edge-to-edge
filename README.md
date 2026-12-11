# @capgo/capacitor-edge-to-edge

<a href="https://capgo.app/?ref=plugin_edge_to_edge"><img src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-edge-to-edge" alt="Capgo - Build Capacitor apps with AI, ship updates instantly" /></a>

<div align="center">
  <p><b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and roll back in one click.</p>
  <h2><a href="https://capgo.app/register/?ref=plugin_edge_to_edge">➡️ Get started for free</a></h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

> 🤖 **Building with an AI coding agent?** Install [Capgo skills](https://capgo.app/skills/?ref=plugin_edge_to_edge) so Claude Code, Codex, Cursor, Copilot, or Gemini CLI know how to install and use `@capgo/capacitor-edge-to-edge` in your Capacitor app: `npx skills add Cap-go/capgo-skills`. Then ask your agent: *"Add @capgo/capacitor-edge-to-edge to my Capacitor app and wire it up."* [Agent setup guides](https://capgo.app/agents/?ref=plugin_edge_to_edge) · [Hosted MCP](https://capgo.app/docs/ai/mcp/?ref=plugin_edge_to_edge)

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews, tests and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human reviews, tests and merges.
- A human, Martin, reviews, tests and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Why this plugin exists

Android 15 (API 35) and Android 16 (API 36) enforce edge-to-edge rendering for all apps targeting modern SDKs, which causes Capacitor WebView content to overlap the status bar, camera cutouts, gesture navigation bar, and software keyboard unless insets are handled natively. Meanwhile, `env(safe-area-inset-*)` in Android WebView often reports `0px`, and iOS apps still need reliable safe-area tracking across Dynamic Island, notches, orientation changes, and split-screen resizing.

`@capgo/capacitor-edge-to-edge` solves both problems in one Capacitor 9 plugin:

- **Android 15/16 edge-to-edge support:** Automatically hooks `ViewCompat.setOnApplyWindowInsetsListener` for `systemBars() | displayCutout() | ime()`, applies WebView margins and backdrop color, and uses `WindowInsetsControllerCompat` with zero deprecated APIs.
- **Cross-platform safe-area CSS variables:** Exposes `--safe-area-inset-top`, `--safe-area-inset-right`, `--safe-area-inset-bottom`, and `--safe-area-inset-left` on `:root` in CSS pixels across Android, iOS (including Dynamic Island & home indicator), and Web.
- **Reactive inset events & bar styling:** Emits `insetsChanged` whenever device orientation, cutouts, window traits, or the IME keyboard change, and lets you configure status bar and navigation bar icon appearance (`'light'` or `'dark'`).

## Compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v9.\*.\*       | v9.\*.\*                | ✅         |
| v8.\*.\*       | v8.\*.\*                | On demand  |

## Install

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-edge-to-edge` plugin in my project.
```

If you prefer Manual Setup, install the plugin and sync your native projects:

```bash
npm install @capgo/capacitor-edge-to-edge
npx cap sync
```

## Configuration

Configure defaults in `capacitor.config.ts`:

```typescript
import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.example.app',
  appName: 'My App',
  webDir: 'dist',
  plugins: {
    EdgeToEdge: {
      backgroundColor: '#0F172A',
      injectCssVariables: true,
      applyMargins: true,
    },
  },
};

export default config;
```

### Using the injected CSS variables

When `injectCssVariables` is enabled (the default), the plugin writes the current safe-area insets directly to `:root`:

```css
.app-header {
  padding-top: var(--safe-area-inset-top, env(safe-area-inset-top, 0px));
}

.app-footer {
  padding-bottom: var(--safe-area-inset-bottom, env(safe-area-inset-bottom, 0px));
}
```

> **Note:** On Android, if `applyMargins: true` is enabled, the WebView itself is already inset away from the system bars, so you typically do not need to add `--safe-area-inset-top` / `--safe-area-inset-bottom` padding inside the WebView at the same time. Set `applyMargins: false` if you prefer full-bleed WebView rendering controlled purely via CSS variables.

## Usage

```typescript
import { EdgeToEdge } from '@capgo/capacitor-edge-to-edge';

// Read current insets in CSS pixels
const insets = await EdgeToEdge.getInsets();
console.log(insets); // { top: 59, right: 0, bottom: 34, left: 0 }

// Set the system bar / WebView backdrop color (#RRGGBB or #AARRGGBB)
await EdgeToEdge.setBackgroundColor({ color: '#0F172A' });

// Set status bar and navigation bar icon appearance ('light' for dark backgrounds, 'dark' for light backgrounds)
await EdgeToEdge.setStatusBarStyle({ style: 'light' });
await EdgeToEdge.setNavigationBarStyle({ style: 'light' });

// Listen for rotation, split-screen, or keyboard inset changes
const listener = await EdgeToEdge.addListener('insetsChanged', (updatedInsets) => {
  console.log('Safe area insets changed:', updatedInsets);
});

// Temporarily disable or re-enable edge-to-edge handling
await EdgeToEdge.disable();
await EdgeToEdge.enable();

// Clean up listener
await listener.remove();
```

## Migration Guides

### Migrating from `@capawesome/capacitor-android-edge-to-edge-support`

`@capgo/capacitor-edge-to-edge` provides drop-in Android margin + backdrop behavior while adding iOS support, CSS variable injection, status/navigation bar styling, and live `insetsChanged` events:

1. Swap the package:
   ```bash
   npm uninstall @capawesome/capacitor-android-edge-to-edge-support
   npm install @capgo/capacitor-edge-to-edge
   npx cap sync
   ```
2. Update your `capacitor.config.ts` key from `EdgeToEdge` (same key name!):
   ```typescript
   plugins: {
     EdgeToEdge: {
       backgroundColor: '#FFFFFF',
       applyMargins: true,
       injectCssVariables: true,
     },
   }
   ```
3. Update imports:
   ```typescript
   // Before
   import { EdgeToEdge } from '@capawesome/capacitor-android-edge-to-edge-support';

   // After
   import { EdgeToEdge } from '@capgo/capacitor-edge-to-edge';

   await EdgeToEdge.enable();
   await EdgeToEdge.disable();
   await EdgeToEdge.setBackgroundColor({ color: '#FFFFFF' });
   ```

### Migrating from `@capacitor-community/safe-area`

`@capgo/capacitor-edge-to-edge` replaces `@capacitor-community/safe-area` with Capacitor 9 support, modern Android `WindowInsetsCompat` / `WindowInsetsControllerCompat` APIs, and unified bar styling:

1. Swap the package:
   ```bash
   npm uninstall @capacitor-community/safe-area
   npm install @capgo/capacitor-edge-to-edge
   npx cap sync
   ```
2. Update your `capacitor.config.ts` if you want CSS-only full-bleed safe-area handling (matching `@capacitor-community/safe-area`):
   ```typescript
   plugins: {
     EdgeToEdge: {
       applyMargins: false,
       injectCssVariables: true,
     },
   }
   ```
3. Update your TypeScript calls:
   ```typescript
   // Before
   import { SafeArea } from '@capacitor-community/safe-area';
   await SafeArea.enable({ config: { customColorsForSystemBars: true, statusBarColor: '#00000000' } });

   // After
   import { EdgeToEdge } from '@capgo/capacitor-edge-to-edge';
   await EdgeToEdge.enable();
   const insets = await EdgeToEdge.getInsets();
   await EdgeToEdge.setStatusBarStyle({ style: 'light' });
   ```
4. CSS variables `--safe-area-inset-top`, `--safe-area-inset-right`, `--safe-area-inset-bottom`, and `--safe-area-inset-left` continue to work on `:root`.

## Platform Notes

- **Android:** Requires Capacitor 9. Uses `WindowCompat.setDecorFitsSystemWindows(window, false)`, `ViewCompat.setOnApplyWindowInsetsListener`, `WindowInsetsCompat.Type.systemBars() | displayCutout() | ime()`, and `WindowInsetsControllerCompat`. No deprecated window color or `systemUiVisibility` APIs are used.
- **iOS:** Reads `UIWindow.safeAreaInsets` (covering Dynamic Island, notches, and home indicator), injects `--safe-area-inset-*` into `WKWebView`, applies backdrop color to window and scrollView, updates `statusBarStyle`, and reacts to orientation and trait changes. `setNavigationBarStyle` resolves as a clean no-op on iOS.
- **Web:** Measures computed CSS `env(safe-area-inset-*)` values, mirrors them onto `--safe-area-inset-*` CSS variables on `:root`, listens to viewport resize/orientation changes, and applies `setBackgroundColor` to `:root`.

## Example App

The `example-app/` folder is linked via `file:..` and provides an interactive shell for testing all plugin methods and live `insetsChanged` updates.

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Looking for a smaller, single-purpose plugin?

If you only need one isolated capability from this plugin without the full feature set:

- [`@capgo/capacitor-navigation-bar`](https://github.com/Cap-go/capacitor-navigation-bar) ([docs](https://capgo.app/docs/plugins/navigation-bar/)) — Focused alternative if you only need Android navigation bar background color and light/dark button styling. Simple Android-only plugin for navigation bar color (`setNavigationBarColor`/`getNavigationBarColor`) and immersive `hide()`/`show()` without edge-to-edge inset management.

### Complementary Capgo plugins

- [`@capgo/capacitor-home-indicator`](https://github.com/Cap-go/capacitor-home-indicator) ([docs](https://capgo.app/docs/plugins/home-indicator/)) — Hiding and showing the iOS bottom home indicator (`hide`/`show`/`isHidden`) for fullscreen immersive views. iOS counterpart to `capacitor-navigation-bar`'s Android `hide`/`show`, complementing `capacitor-edge-to-edge`.
- [`@capgo/capacitor-native-navigation`](https://github.com/Cap-go/capacitor-native-navigation) ([docs](https://capgo.app/docs/plugins/native-navigation/)) — Native navbar, native tabbar, safe-area inset handling, and WebView snapshot transitions. Use when you want full native navigation chrome; use `capacitor-edge-to-edge` if you only need safe-area insets and bar styling with web navigation.
- [`@capgo/capacitor-transitions`](https://github.com/Cap-go/capacitor-transitions) ([docs](https://capgo.app/docs/plugins/transitions/)) — Lightweight framework-agnostic iOS-style page transitions and edge swipe-back in web CSS/JS. Narrow web-only transition alternative if you don't need the native navbar/tabbar shell from `capacitor-native-navigation`.
- [`@capgo/capacitor-sheets`](https://github.com/Cap-go/capacitor-sheets) ([docs](https://capgo.app/docs/plugins/sheets/)) — Framework-agnostic swipeable bottom sheets, drawers, and dialogs for Capacitor apps. Pairs naturally with `capacitor-transitions` and `capacitor-native-navigation`.

<!-- capgo-related-plugins:end -->

## API

<docgen-index>

* [`enable()`](#enable)
* [`disable()`](#disable)
* [`getInsets()`](#getinsets)
* [`setBackgroundColor(...)`](#setbackgroundcolor)
* [`setStatusBarStyle(...)`](#setstatusbarstyle)
* [`setNavigationBarStyle(...)`](#setnavigationbarstyle)
* [`addListener('insetsChanged', ...)`](#addlistenerinsetschanged-)
* [`removeAllListeners()`](#removealllisteners)
* [`getPluginVersion()`](#getpluginversion)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

Capacitor plugin for Android 15/16 edge-to-edge support, safe-area CSS insets,
and status/navigation bar styling on iOS and Android.

### enable()

```typescript
enable() => Promise<void>
```

Enable edge-to-edge handling, apply configured safe-area insets/margins and
backdrop color, and inject `--safe-area-inset-*` CSS variables.

**Since:** 9.0.0

--------------------


### disable()

```typescript
disable() => Promise<void>
```

Disable edge-to-edge margin and background color overrides and clear
plugin-injected `--safe-area-inset-*` inline CSS variables.

**Since:** 9.0.0

--------------------


### getInsets()

```typescript
getInsets() => Promise<SafeAreaInsets>
```

Get the current safe-area insets in CSS pixels (`top`, `right`, `bottom`, `left`).

**Returns:** <code>Promise&lt;<a href="#safeareainsets">SafeAreaInsets</a>&gt;</code>

**Since:** 9.0.0

--------------------


### setBackgroundColor(...)

```typescript
setBackgroundColor(options: BackgroundColorOptions) => Promise<void>
```

Set the background color behind system bars and the WebView backdrop.

Accepts `#RRGGBB` or `#AARRGGBB` hex strings.

| Param         | Type                                                                      | Description               |
| ------------- | ------------------------------------------------------------------------- | ------------------------- |
| **`options`** | <code><a href="#backgroundcoloroptions">BackgroundColorOptions</a></code> | Background color options. |

**Since:** 9.0.0

--------------------


### setStatusBarStyle(...)

```typescript
setStatusBarStyle(options: StatusBarStyleOptions) => Promise<void>
```

Set the status bar icon and text appearance (`'light'` or `'dark'`).

- `'light'`: Light icons and text (best for dark backgrounds).
- `'dark'`: Dark icons and text (best for light backgrounds).

| Param         | Type                                                                    | Description               |
| ------------- | ----------------------------------------------------------------------- | ------------------------- |
| **`options`** | <code><a href="#statusbarstyleoptions">StatusBarStyleOptions</a></code> | Status bar style options. |

**Since:** 9.0.0

--------------------


### setNavigationBarStyle(...)

```typescript
setNavigationBarStyle(options: NavigationBarStyleOptions) => Promise<void>
```

Set the system navigation bar icon appearance (`'light'` or `'dark'`).

- `'light'`: Light icons (best for dark backgrounds).
- `'dark'`: Dark icons (best for light backgrounds).

Only changes system UI appearance on Android; resolves as a no-op on iOS and Web.

| Param         | Type                                                                            | Description                   |
| ------------- | ------------------------------------------------------------------------------- | ----------------------------- |
| **`options`** | <code><a href="#navigationbarstyleoptions">NavigationBarStyleOptions</a></code> | Navigation bar style options. |

**Since:** 9.0.0

--------------------


### addListener('insetsChanged', ...)

```typescript
addListener(eventName: 'insetsChanged', listenerFunc: (insets: SafeAreaInsets) => void) => Promise<PluginListenerHandle>
```

Listen for changes to the device safe-area insets (for example on rotation,
split-screen resize, or software keyboard appearance).

| Param              | Type                                                                           | Description                                                                             |
| ------------------ | ------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------- |
| **`eventName`**    | <code>'insetsChanged'</code>                                                   | Must be `'insetsChanged'`.                                                              |
| **`listenerFunc`** | <code>(insets: <a href="#safeareainsets">SafeAreaInsets</a>) =&gt; void</code> | Callback invoked with the updated {@link <a href="#safeareainsets">SafeAreaInsets</a>}. |

**Returns:** <code>Promise&lt;<a href="#pluginlistenerhandle">PluginListenerHandle</a>&gt;</code>

**Since:** 9.0.0

--------------------


### removeAllListeners()

```typescript
removeAllListeners() => Promise<void>
```

Remove all registered listeners for this plugin.

**Since:** 9.0.0

--------------------


### getPluginVersion()

```typescript
getPluginVersion() => Promise<PluginVersionResult>
```

Return the native/web plugin implementation version string.

**Returns:** <code>Promise&lt;<a href="#pluginversionresult">PluginVersionResult</a>&gt;</code>

**Since:** 9.0.0

--------------------


### Interfaces


#### SafeAreaInsets

Safe-area insets in CSS pixels (dp on Android, points on iOS).

| Prop         | Type                | Description                                                                  |
| ------------ | ------------------- | ---------------------------------------------------------------------------- |
| **`top`**    | <code>number</code> | Top inset in CSS pixels (status bar / notch / Dynamic Island).               |
| **`right`**  | <code>number</code> | Right inset in CSS pixels (landscape display cutout / navigation bar).       |
| **`bottom`** | <code>number</code> | Bottom inset in CSS pixels (home indicator / navigation bar / IME keyboard). |
| **`left`**   | <code>number</code> | Left inset in CSS pixels (landscape display cutout / navigation bar).        |


#### BackgroundColorOptions

Options for setting the system bar / WebView backdrop color.

| Prop        | Type                | Description                                              |
| ----------- | ------------------- | -------------------------------------------------------- |
| **`color`** | <code>string</code> | Background color in `#RRGGBB` or `#AARRGGBB` hex format. |


#### StatusBarStyleOptions

Options for configuring the status bar icon/text style.

| Prop        | Type                                          | Description                                                                                                                                                     |
| ----------- | --------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`style`** | <code><a href="#barstyle">BarStyle</a></code> | Desired status bar icon and text appearance. - `'light'`: Light icons and text (for dark backgrounds). - `'dark'`: Dark icons and text (for light backgrounds). |


#### NavigationBarStyleOptions

Options for configuring the navigation bar icon style.

| Prop        | Type                                          | Description                                                                                                                              |
| ----------- | --------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| **`style`** | <code><a href="#barstyle">BarStyle</a></code> | Desired navigation bar icon appearance. - `'light'`: Light icons (for dark backgrounds). - `'dark'`: Dark icons (for light backgrounds). |


#### PluginListenerHandle

| Prop         | Type                                      |
| ------------ | ----------------------------------------- |
| **`remove`** | <code>() =&gt; Promise&lt;void&gt;</code> |


#### PluginVersionResult

Plugin version payload.

| Prop          | Type                | Description                                                 |
| ------------- | ------------------- | ----------------------------------------------------------- |
| **`version`** | <code>string</code> | Version identifier returned by the platform implementation. |


### Type Aliases


#### BarStyle

Icon and text appearance style for system bars.

- `'light'`: Light icons and text (recommended for dark backgrounds).
- `'dark'`: Dark icons and text (recommended for light backgrounds).

<code>'light' | 'dark'</code>

</docgen-api>
