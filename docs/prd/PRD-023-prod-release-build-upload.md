# PRD-023: Build Release Prod dan Upload ke Versioning Sera-App

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

Run flavor `prod` di HP uji gagal dengan `INSTALL_FAILED_VERSION_DOWNGRADE`: `pubspec.yaml` memakai blok Production `1.0.1+1`, sedangkan HP sudah punya app prod/staging dengan versionCode lebih tinggi. Setelah versi diselaraskan, dibutuhkan APK prod release yang ditandatangani keystore rilis dan terdaftar di Versioning Sera-App supaya QA bisa mengujinya.

## Goals

1. `flutter run --flavor prod` terpasang sebagai upgrade biasa, tanpa uninstall dan tanpa kehilangan data.
2. Ada APK prod release (`1.0.1+7`) yang terverifikasi ditandatangani keystore rilis.
3. APK itu terdaftar di Versioning Sera-App (channel QA) dengan catatan jelas bahwa ini flavor prod.

## Keputusan & Asumsi

1. Versi aktif di `pubspec.yaml` = `1.0.1+7` (blok Staging aktif, blok Production di-comment). Nomor build untuk rilis prod final belum diputuskan; blok Production masih `+1` dan akan ditolak HP yang sudah `+7`.
2. APK prod release berupa APK universal (semua ABI, 80.9 MB), versionCode 7, package `com.olsmobile.myboss_app.prod`. Entri `1.0.1+7` staging arm64 (build number 2007) tetap ada terpisah.
3. Skema signing APK: v2 saja (cukup untuk `minSdk` 24). v3 (key rotation) belum diaktifkan.
4. Field `build_environment` entri Versioning tidak bisa diisi lewat tool MCP; diisi manual di UI Sera-App bila perlu.

## Out of Scope

- Rilis ke Play Store (AAB / Play App Signing).
- Aktivasi signing v3 dan rotasi keystore.
- Keputusan nomor build rilis prod final.

## Target Selesai

2026-12-23 (5 task × 30 menit).

## User Stories / Scope

### Story: APK prod release siap diuji QA

Sebagai developer, saya ingin APK prod release yang valid dan terdaftar di Sera-App, supaya QA dan tim bisa memasang serta mengujinya.

**Acceptance Criteria:**
- Versi di `pubspec.yaml` ≥ versionCode terpasang di HP uji; run flavor prod berhasil sebagai upgrade.
- `flutter build apk --release --flavor prod` selesai tanpa error; `apksigner verify` lolos dan sertifikat bukan "Android Debug".
- Blok `release` di `android/app/build.gradle.kts` tidak lagi memuat komentar TODO yang menyesatkan; perubahan di-commit dan di-push ke `dev_myboss_v1`.
- Build `1.0.1+7` (package `.prod`, versionCode 7) terdaftar di Versioning Sera-App, channel QA, dengan catatan QA yang menyebut flavor prod.

**Task breakdown (5):**
1. Selaraskan versi `pubspec.yaml` ke 1.0.1+7 agar run flavor prod tidak kena INSTALL_FAILED_VERSION_DOWNGRADE
2. Build APK prod release (flavor prod, signing keystore rilis)
3. Verifikasi signing APK prod release dengan apksigner
4. Hapus komentar TODO signing di build.gradle.kts, commit dan push ke dev_myboss_v1
5. Upload APK prod ke Versioning Sera-App (QA) dengan catatan flavor prod
