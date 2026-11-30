# Upgrade Flutter 3.22 → 3.50

Branch: `chore/upgrade-flutter-3.50`. Status: **selesai** — build Android
jalan, `flutter analyze` tinggal 2 info deprecated FCM (lihat "Sisa pekerjaan").

## Ringkasan perubahan

| Area | Perubahan |
|---|---|
| SDK | `.fvmrc` → `3.50.1`; `pubspec.yaml` → `sdk: ^3.14.0`, `flutter: '>=3.50.0'` |
| Dependency | Semua dinaikkan ke major terbaru (`pub upgrade --major-versions`), lalu `material_ui`, `cupertino_ui`, `vector_graphics`, `retrofit` dikunci ke versi terpasang |
| Android — Gradle | AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20 (minimum Flutter 3.50: AGP 9.1.1 / Gradle 9.3.1 / KGP 2.4.10); `buildDir` → `layout.buildDirectory` |
| Android — app | Java 17, `compileSdk 37` (butuh `flutter_local_notifications` 23), `ndkVersion` dari Flutter (NDK 28.2), `desugar_jdk_libs` 2.1.5, `buildFeatures.resValues true` (flavor memakai `resValue app_name`) |
| Android — Kotlin | Built-in Kotlin AGP 9 aktif (`android.builtInKotlin=true`): plugin `kotlin-android` dihapus, `kotlinOptions` → `kotlin { compilerOptions { jvmTarget = JVM_17 } }`; `android.newDsl=false` masih dimatikan |
| Android — Windows | `kotlin.incremental=false` — project di `D:` dan pub cache di `C:` membuat incremental cache Kotlin gagal |
| iOS | Deployment target 15.5 (`google_mlkit_face_detection` & Firebase); `ios/Podfile` ditambahkan |
| Material/Cupertino | Semua import `package:flutter/material.dart` / `cupertino.dart` di `lib/` → `material_ui` / `cupertino_ui` (`dart fix --code=migrate_design_widgets`) |
| API deprecated | `withOpacity` → `withValues(alpha:)`, `onPopInvoked` → `onPopInvokedWithResult`, `CardTheme` → `CardThemeData`, `DropdownButtonFormField.value` → `initialValue`, `Radio` → `RadioGroup` |
| Package major | freezed 3 (`abstract class`), flutter_local_notifications 23 (named parameter), file_picker 13 (API statis, `PlatformFile`), go_router 18 (`pushReplacement` void), injectable 3, hive_ce_generator 1.12 (registrar kosong tidak dibuat) |
| Dependency dihapus | `flutter_exif_rotation` — tidak dipakai dan masih menerapkan Kotlin Gradle Plugin |

## Setup di laptop

```bash
fvm install 3.50.1
fvm use 3.50.1 --force
fvm flutter clean
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter run --flavor dev -t lib/main.dev.dart
```

Android SDK yang dibutuhkan (Android Studio → Settings → Android SDK):

- **SDK Platforms:** Android API 37
- **SDK Tools** (centang "Show Package Details"): NDK (Side by side)
  `28.2.13676358`, Android SDK Command-line Tools (latest)

## Masalah yang sudah ditemui

| Gejala | Penyebab & solusi |
|---|---|
| VS Code menampilkan error `'_' is already defined`, `Expected an identifier`, parameter `ColorScheme` tidak dikenal | Analyzer VS Code memakai Dart lama. Pastikan `.fvm/versions/3.50.1` ada (Windows: aktifkan Developer Mode agar symlink fvm terbuat), lalu **Flutter: Change SDK** → 3.50.1 dan **Dart: Restart Analysis Server** |
| `Can't load Kernel binary: Invalid kernel binary format version` | Snapshot build_runner dari Dart lama → `fvm dart run build_runner clean` atau hapus `.dart_tool` |
| `Android sdkmanager did not install NDK 28.2.13676358` | Pasang NDK manual lewat Android Studio (lihat di atas) |
| `Could not close incremental caches` (Kotlin) | Sudah diatasi `kotlin.incremental=false`; bila masih muncul: `flutter clean` + `cd android && gradlew --stop` |
| Log `ImpellerValidationBreak … FramebufferBlend Pipeline … 'inout'` di emulator | Bug driver OpenGL ES emulator, bukan kode aplikasi. Ganti renderer emulator ke SwiftShader/ANGLE (Vulkan), pakai AVD API 36+, atau tes di HP asli |

## `MaterialUiCompatibilityBridge` — tidak dipakai

Bridge hanya diperlukan bila package pihak ketiga memakai `Theme`,
`MaterialLocalizations`, atau widget Material dari `flutter/material.dart`.
Hasil pengecekan package yang masih mengimpor `flutter/material.dart`:

| Package | Kesimpulan |
|---|---|
| `flutter_localizations`, `flutter_test`, `leak_tracker_flutter_testing`, `flutter_gen_core` | SDK / test / code generator — tidak ikut runtime UI |
| `material_ui`, `cupertino_ui` | Package pengganti itu sendiri |
| `camera_web`, `image_picker_for_web`, `url_launcher_web` | Khusus web — aplikasi ini mobile |
| `camera`, `camera_avfoundation`, `google_mlkit_face_detection`, `hive_ce_flutter`, `nested`, `loading_animation_widget` | Hanya memakai tipe dasar (`Color`, `Size`, widget umum), tidak membaca tema Material |
| `octo_image` (dipakai `cached_network_image`) | Default placeholder/error memakai widget Material, tapi `AppImage` selalu mengisi `placeholder` & `errorWidget` sendiri |

Pasang bridge di `MaterialApp.router(builder: ...)` bila kelak menambah
package UI yang masih memakai `flutter/material.dart` dan tampilannya tidak
mengikuti `AppTheme`, atau muncul error `No MaterialLocalizations found`.
Cara cek ulang (PowerShell, dari root project):

```powershell
$cfg = Get-Content .dart_tool\package_config.json | ConvertFrom-Json
$cfg.packages | Where-Object { $_.rootUri -like 'file:*' -and $_.name -notin @('flutter','emas') } | ForEach-Object {
  $lib = Join-Path ([uri]$_.rootUri).LocalPath 'lib'
  if (Test-Path $lib) {
    $hits = Get-ChildItem $lib -Recurse -Filter *.dart -ErrorAction SilentlyContinue |
      Select-String -Pattern "package:flutter/(material|cupertino)\.dart" -List
    if ($hits) { '{0,-35} {1} file' -f $_.name, @($hits).Count }
  }
}
```

## Sisa pekerjaan

- **FCM `getToken` / `onTokenRefresh` deprecated** → migrasi ke
  `register()` + `onRegistered` (Firebase Installation ID). Ditunda sampai
  backend push notification siap menerima FID.
- **`android.newDsl=false`** → aktifkan setelah Flutter Gradle Plugin dan
  semua plugin mendukung DSL baru AGP 9.

Referensi:
- https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui
- https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin
- https://flutter.dev/blog/whats-new-in-flutter-3-50
