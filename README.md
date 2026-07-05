# product_list

A Flutter app configured with **build flavors** (`dev` and `prod`) on both Android
and iOS. The active flavor is exposed to Dart at runtime through a `flavor`
`MethodChannel` and shown on the home screen.

## Requirements

| Tool | Version / Notes |
| --- | --- |
| Flutter SDK | **3.44.4** (bundles Dart `^3.12.2` — required by `pubspec.yaml`) |
| Dart | `>= 3.12.2` (comes with the Flutter SDK above) |
| Android | Android SDK + an emulator or device |
| iOS | Xcode + CocoaPods, and a running Simulator or a signed device |

This repo is developed with [`fvm`](https://fvm.app). The required SDK is already
installed at `~/fvm/versions/3.44.4`. Either call it directly:

```bash
~/fvm/versions/3.44.4/bin/flutter <command>
```

…or pin it for the project once (writes `.fvmrc`) so plain `fvm flutter` works:

```bash
fvm use 3.44.4
fvm flutter <command>
```

> The default `fvm` global (`~/fvm/default`) is too old for this project — use
> 3.44.4.

## Setup

```bash
flutter pub get
```

## Running

This project defines flavors, so you **must** pass `--flavor`. A bare
`flutter run` will fail with "you must specify a --flavor".

```bash
# Development flavor
flutter run --flavor dev

# Production flavor
flutter run --flavor prod
```

The active flavor is printed to the Flutter console (`::: native flavor = dev`)
and displayed on screen as `Flavor: dev` / `Flavor: prod`.

### Flavor reference

| Flavor | Android applicationId | iOS bundle id |
| --- | --- | --- |
| `dev` | `cc.almostme.product.list.dev` | `cc.almostme.product.list.dev` |
| `prod` | `cc.almostme.product.list.prod` | `cc.almostme.product.list.prod` |

The Android `applicationId` matches the iOS bundle id per flavor. Each flavor uses
a distinct id, so `dev` and `prod` install side-by-side. (The Kotlin `namespace`
stays `com.example.product_list`, which is independent of the `applicationId`.)

## Building

```bash
# Android APK
flutter build apk --flavor prod

# iOS (no code signing, e.g. for a simulator/CI check)
flutter build ios --flavor prod --no-codesign
```

## Testing

```bash
# Run the unit + widget test suites
flutter test

# Or narrow to one area
flutter test test/models    # unit — JSON parsing
flutter test test/bloc      # unit — bloc logic
flutter test test/services  # unit — endpoint selection
flutter test test/widget    # widget tests
```

| Kind | Location | Covers |
| --- | --- | --- |
| **Unit** | `test/models/` | `Product` / `ProductList` / `Category` `fromJson` — field mapping, `int → double` coercion, nested reviews, empty-list defaults. |
| **Unit** | `test/bloc/` | `SearchScreenBloc` and `ProductDetailScreenBloc` — load/search flow, loading/error stream emissions, debounce window, the stale-request race guard, the null-id branch, and reset paths, with `ProductServices` mocked via [`mocktail`](https://pub.dev/packages/mocktail). No network. |
| **Unit** | `test/services/` | `ProductServices.searchProductBy` — picks `/products/search` vs `/products/category/{slug}` by argument, with the Dio layer mocked. |
| **Widget** | `test/widget/` | Rendering + interaction for `ProductRow` (details, discount badge, thumbnail fallback, review pluralization, tap), the `WmErrorState` / `WmEmptyState` states, and the shared `WmSpinner` / `WmRetryButton` / `WmSearchPill` / `WmIconButton` components. Plus `ProductListScreen` paging — first page load, load-more on scroll, and the stop-at-total guard — with `ProductServices` mocked. Runs offline (`GoogleFonts.config.allowRuntimeFetching = false`). |

## How the flavor is detected

- **Android** — Gradle product flavors generate `BuildConfig.FLAVOR`, returned by
  `MainActivity` over the `flavor` `MethodChannel`.
- **iOS** — a `flavor` build setting is injected into `Info.plist`, read by
  `AppDelegate` and returned over the same channel.
- **Dart** — `lib/flavor_channel.dart` calls `getFlavor` on the `flavor` channel.
