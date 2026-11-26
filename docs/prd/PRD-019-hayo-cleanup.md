# PRD-019: Bersihkan Sisa HaYo yang Tidak Dipakai

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

`myboss_app` di-scaffold dari `hayo_app`. Sebagian sisa HaYo masih tampil ke user (FAQ HaYo, email support `@hayo.co.id`). Sebagian lagi sudah tidak dipakai: widget tier/stamp "Cool/Cooler/Coolest", halaman OTP lama, aset tanpa referensi, dan komentar/dokumen yang menyebut HaYo sebagai sumber konten. Test `delete_account_test.dart` juga masih mengharapkan path `/hayo/` yang sudah tidak dipakai, sehingga test gagal.

## Goals

1. Tidak ada konten HaYo yang tampil ke user.
2. Kode, aset, dan terjemahan sisa HaYo yang tidak dipakai dihapus.
3. Komentar dan dokumen tidak lagi menyebut HaYo sebagai sumber konten/endpoint yang aktif.
4. Seluruh test lulus lagi (path endpoint saat ini, tanpa test counter bawaan template).

## Keputusan & Asumsi

1. Menu FAQ disembunyikan: halaman `FaqPage` statis, route, flow, dan 12 teks FAQ HaYo (en/id) dihapus. Endpoint `/faq` dan event `AccountEvent.faq` tetap ada untuk FAQ MyBoss nanti.
2. Email support di sheet hapus akun disembunyikan sampai ada alamat MyBoss resmi.
3. PRD lama (`docs/prd/PRD-00x`) adalah catatan historis dan tidak diubah.
4. `docs/api/ENDPOINT-MIGRATION.md` (inventaris migrasi hayo → MyBoss) sudah usang dan dihapus.
5. Komentar yang menjelaskan fakta dependensi saat ini (mis. palet `mobile_app_core`) dipertahankan; yang hanya mencatat asal-usul "ported from hayo" dihapus.
6. (asumsi) Aset dianggap tidak dipakai bila tidak dirujuk di `lib/`, `test/`, maupun `assets/mock/`.

## Out of Scope

- Mengganti konten FAQ dengan konten MyBoss.
- Menghapus cabang WhatsApp di halaman OTP (`VerifyChannel.whatsapp`, lihat PRD-018).
- Mengubah PRD lama.

## Target Selesai

2026-11-26 (8 task × 30 menit).

## User Stories / Scope

### Story: Hapus konten HaYo yang tampil ke user

Sebagai pengguna MyBoss, saya tidak ingin melihat informasi milik brand lain di aplikasi.

**Acceptance Criteria:**
- Menu Akun tidak lagi menampilkan FAQ; route `faq` dan teks FAQ HaYo (en/id) sudah dihapus.
- Sheet hapus akun tidak menampilkan alamat `@hayo.co.id` maupun baris email support.

**Task breakdown (2):**
1. Sembunyikan FAQ: hapus FaqPage statis, route, menu, dan teks FAQ HaYo en/id
2. Sheet hapus akun tanpa email support hayo

### Story: Hapus kode dan aset sisa HaYo yang tidak dipakai

Sebagai developer, saya ingin codebase tanpa kode dan aset HaYo yang mati supaya mudah dirawat.

**Acceptance Criteria:**
- Widget tier/stamp (`CardMemberHome`, `CardMessage`, `CardMessageFree`) beserta terjemahan `home.tier_*`/`home.message_*` dan aset tier/bg yang hanya dipakai widget itu dihapus.
- Halaman OTP lama `ConfirmOtpProfilePage` + widget `confirm_otp_profile*` + route-nya, serta kode mati `_oldDesign`/`_buttonPhoneNumber`, dihapus.
- Konstanta `Assets` dan file aset tanpa referensi dihapus.
- `flutter analyze` bersih.

**Task breakdown (3):**
1. Hapus widget tier/stamp HaYo + terjemahan + aset terkait
2. Hapus halaman OTP lama dan kode mati di verification_profile_page
3. Hapus konstanta Assets dan file aset yang tidak dirujuk

### Story: Rapikan dokumen, komentar, dan test dari HaYo

Sebagai developer, saya ingin dokumentasi dan test mencerminkan MyBoss, bukan HaYo.

**Acceptance Criteria:**
- `pubspec.yaml`, `README.md`, `CLAUDE.md`, dan komentar kode tidak lagi menyebut HaYo sebagai sumber konten/endpoint aktif; `ENDPOINT-MIGRATION.md` dihapus; dua baris komentar URL socket hayo di `.env` dihapus (isi lain tidak diubah).
- `delete_account_test.dart` memeriksa path endpoint saat ini; `widget_test.dart` (counter bawaan template) dihapus; `flutter test` lulus seluruhnya.
- Akun, sheet hapus akun, dan Home member dicek di macOS (mock).

**Task breakdown (3):**
1. Rapikan pubspec, README, CLAUDE.md, komentar kode, .env; hapus ENDPOINT-MIGRATION.md
2. Perbaiki delete_account_test ke path endpoint saat ini + hapus widget_test template
3. Verifikasi macOS (Akun, sheet hapus akun, Home member)
