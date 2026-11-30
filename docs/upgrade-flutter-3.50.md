# Upgrade Flutter 3.22 → 3.50

Branch: `chore/upgrade-flutter-3.50`. Dikerjakan dua fase supaya risiko kecil.

## Fase 1 — SDK, native, API deprecated (branch ini)

Sudah diubah:

| Area | Perubahan |
|---|---|
| SDK | `.fvmrc` → `3.50.1`; `pubspec.yaml` → `sdk: ^3.14.0`, `flutter: '>=3.50.0'` |
| Android | AGP 9.3.1, Gradle 9.5.0, Kotlin Gradle Plugin 2.4.20 (minimum Flutter 3.50: AGP 9.1.1 / Gradle 9.3.1 / KGP 2.4.10) |
| Android | Java 17, `compileSdk`/`ndkVersion` dari Flutter (API 36), `desugar_jdk_libs` 2.1.5, `buildDir` → `layout.buildDirectory` |
| Android | `android.builtInKotlin=false`, `android.newDsl=false` — sementara, sampai semua plugin pihak ketiga bermigrasi ke built-in Kotlin |
| iOS | Deployment target 15.5 (kebutuhan `google_mlkit_face_detection` & Firebase); `ios/Podfile` ditambahkan |
| Dart | `withOpacity` → `withValues(alpha:)` (88×), `PopScope.onPopInvoked` → `onPopInvokedWithResult`, `CardTheme` → `CardThemeData`, `DropdownButtonFormField.value` → `initialValue`, `Radio` → `RadioGroup`, freezed: `abstract class` |

Langkah di laptop:

```bash
fvm install 3.50.1
fvm use 3.50.1 --force
fvm flutter clean
fvm flutter pub upgrade --major-versions
fvm dart run build_runner build --delete-conflicting-outputs
fvm dart fix --apply
fvm flutter analyze
fvm flutter run --flavor dev -t lib/main.dev.dart
```

`pub upgrade --major-versions` menaikkan semua dependency ke versi terbaru
yang kompatibel. Beberapa package punya major baru dengan breaking change
(mis. `freezed` 3, `flutter_local_notifications`, `file_picker`, `get_it`,
`go_router`, Firebase). Error dari langkah ini diperbaiki berdasarkan output
`flutter analyze`.

Bila build Android gagal karena plugin yang masih menerapkan Kotlin Gradle
Plugin, biarkan `android.builtInKotlin=false` dan laporkan ke pembuat plugin.

## Fase 2 — `material_ui` / `cupertino_ui` (setelah Fase 1 build)

Flutter 3.50 men-deprecate `package:flutter/material.dart` dan
`package:flutter/cupertino.dart` (belum dihapus). Migrasinya:

```bash
fvm dart fix --apply --code=migrate_design_widgets
fvm flutter pub add material_ui   # bila belum ditambahkan otomatis
fvm dart fix --apply
fvm flutter analyze
```

Lalu bungkus app dengan `MaterialUiCompatibilityBridge` di
`MaterialApp.router(builder: ...)` selama masih ada package pihak ketiga yang
memakai `flutter/material.dart` (mis. go_router, cached_network_image).
Ganti `GlobalMaterialLocalizations.delegate` & kawan-kawan dengan
`GlobalMaterialLocalizations.delegates` dari `material_ui`.

Referensi:
- https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin
- https://flutter.dev/blog/whats-new-in-flutter-3-50
