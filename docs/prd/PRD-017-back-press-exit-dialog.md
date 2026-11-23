# PRD-017: Tombol Back Konsisten & Dialog Keluar di Halaman Awal

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

Di Redmi Note 14 Pro 5G (Android 16), dialog "Keluar dari aplikasi?" di Main Page tidak selalu muncul. Setelah dialog ditutup dengan Batal (atau dengan back), back berikutnya langsung menutup aplikasi tanpa dialog. Perilaku normal baru kembali setelah pindah halaman.

Penyebab: `AndroidManifest.xml` memakai `enableOnBackInvokedCallback="true"` (predictive back, API 33+), jadi Android hanya meneruskan back ke Flutter selama Flutter melaporkan `setFrameworkHandlesBack(true)`. Semua route ada di dalam `ShellRoute`, sehingga `PopScope` Main Page ada di navigator shell, sedangkan dialog dibuka di navigator root. Saat dialog (atau flushbar/bottom sheet) ditutup, navigator root melaporkan `canHandlePop: false` dan Flutter mematikan penanganan back. Back berikutnya ditangani Android dan aplikasi tertutup.

## Goals

1. Setiap back di Main Page selalu menampilkan dialog keluar, juga setelah dialog atau route lain di navigator root ditutup.
2. Halaman awal sebelum login (`MainPageFirst`: Login/Register) juga meminta konfirmasi sebelum keluar.
3. Build APK staging tersedia untuk diuji QA di device Android 16.

## Keputusan & Asumsi

1. Back selalu ditangani Flutter (`MaterialApp.router.onNavigationNotification` selalu memanggil `SystemNavigator.setFrameworkHandlesBack(true)`). `PopScope` yang menentukan; kalau tidak ada route yang bisa di-pop, `WidgetsBinding` memanggil `SystemNavigator.pop()`.
2. Konsekuensi yang diterima: di halaman paling awal, animasi predictive back "intip ke home screen" milik Android tidak muncul lagi.
3. Dialog keluar dipakai bersama oleh `MainPage` dan `MainPageFirst` (`_confirmExitApp`).
4. Back di tab Register (`MainPageFirst`) memunculkan dialog keluar, tidak kembali ke tab Login dulu.

## Out of Scope

- Mencegah back menutup dialog keluar (`barrierDismissible: false` tidak memblokir back).
- Back di tab Register kembali ke tab Login.

## Target Selesai

2026-11-23 (5 task × 30 menit).

## User Stories / Scope

### Story: Tombol back konsisten dengan Android predictive back

Sebagai pengguna Android 13 ke atas, saya ingin dialog keluar selalu muncul saat menekan back di Main Page supaya aplikasi tidak tertutup tanpa sengaja.

**Acceptance Criteria:**
- Back → dialog → Batal → back lagi: dialog muncul lagi, berulang kali.
- Back saat dialog terbuka menutup dialog; back berikutnya memunculkan dialog lagi.
- Setelah flushbar, bottom sheet, atau dialog lain ditutup, back tetap memunculkan dialog keluar.
- Back di halaman detail kembali ke halaman sebelumnya, bukan memunculkan dialog keluar.
- Berlaku untuk navigasi gesture dan 3 tombol.

**Task breakdown (2):**
1. Analisa back tidak konsisten di Android 16 (predictive back, ShellRoute, NavigationNotification)
2. Back selalu ditangani Flutter lewat onNavigationNotification di main.dart

### Story: Dialog keluar di halaman awal (Login/Register)

Sebagai pengguna yang belum login, saya ingin dikonfirmasi dulu saat menekan back di halaman Login/Register supaya tidak keluar dari app secara tidak sengaja.

**Acceptance Criteria:**
- Back di `MainPageFirst` menampilkan dialog keluar yang sama dengan Main Page.
- Ya, keluar menutup aplikasi; Batal menutup dialog saja.

**Task breakdown (1):**
1. Fungsi dialog keluar bersama + PopScope di MainPageFirst

### Story: Build staging 1.0.1+5 untuk QA

Sebagai QA, saya ingin APK staging yang memuat perbaikan back supaya bisa diuji di device Android 16.

**Acceptance Criteria:**
- APK staging release 1.0.1+5 (arm64 versionCode 2005) ter-build dan terdaftar di Sera dengan changelog dan catatan QA.
- Skenario back di atas lolos uji manual di Redmi Note 14 Pro 5G (Android 16).

**Task breakdown (2):**
1. Build APK staging 1.0.1+5 + changelog dan catatan QA
2. Verifikasi manual tombol back di Redmi Note 14 Pro 5G (Android 16)
