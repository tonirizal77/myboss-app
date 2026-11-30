# PRD-018: Login & OTP via Email (Login, Register, Ubah Profil, Hapus Akun)

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

Desain baru menjadikan email satu-satunya identitas login dan satu-satunya channel OTP. Sekarang login punya toggle Phone/Email, sedangkan OTP register, ubah nomor HP, dan hapus akun dikirim lewat WhatsApp ke nomor HP (lihat PRD-016, `verify_channel.dart` dan `verify_flows.dart`).

Desain:
- **Login**: logo MyBoss, judul "Earn points, Get free quality gadgets", satu field Email (ikon amplop), tombol Login, link "Make a new account", tombol tutup (X) di kanan atas.
- **Register**: header "Join & get benefits" + tombol tutup, pilihan avatar, field Name (ikon user), Email (ikon amplop, helper "It will be used to log in"), Phone number (+62, opsional), tombol "Sign me in", teks "Already have an account?" + link "Sign in".

## Goals

1. Login hanya dengan email; OTP dikirim ke email.
2. Register: OTP dikirim ke email; nomor HP opsional.
3. Semua OTP lain (ubah nomor HP, ubah email, hapus akun) dikirim ke email.
4. Halaman verifikasi selalu tampil sebagai "Verifikasi Email" dengan email tujuan yang benar.

## Keputusan & Asumsi

1. Nomor HP di register opsional: kosong = valid; kalau diisi harus valid. Nomor hanya dikirim ke `sign-up` kalau diisi.
2. Hapus akun: OTP dikirim ke email akun.
3. (asumsi) Ubah nomor HP tetap dua langkah di endpoint yang sama (`/profile/phone/*`). Kedua OTP dikirim ke **email akun** dengan `type: email`, bukan ke nomor lama/baru.
4. `sign-up/send` terkonfirmasi lewat Postman: body `{email, phone}`, `phone` hanya dikirim bila diisi. (asumsi) Backend menerima email pada: `profile/phone/send-verification` (`type: email`), `customer/delete/send-otp` (`{email}`). `sign-in` dengan `{email}` sudah tercatat di `endpoints.dart`. Sisanya belum dikonfirmasi backend.
5. Endpoint auth/OTP **tidak** dimasukkan ke `ServerAccess.mockOverrides`: token mock dari `sign-in`/`sign-up` akan ditolak (401) oleh endpoint server lain. Alur email diuji dengan `DATA_SOURCE=mock`; `MockServerInterceptor` mencocokkan path (bukan body), jadi file mock yang ada sudah mencakup body email.
6. (asumsi) Link "Make a new account" / "Sign in" tetap hanya tampil di mobile seperti sekarang (tablet/desktop menampilkan Login & Register berdampingan).
7. (asumsi) Teks persetujuan T&C di register tetap ada di bawah tombol walaupun tidak tampak di desain, sampai ada keputusan produk.
8. Channel OTP selalu `VerifyChannel.email`; enum WhatsApp tetap ada untuk kompatibilitas tapi tidak dipakai.

## Out of Scope

- Login dengan nomor HP / OTP WhatsApp.
- Perubahan endpoint backend.
- Menghapus halaman lama `verifications_page` dan `confirm_otp_profile*`.

## Target Selesai

2026-11-26 (12 task × 30 menit).

## User Stories / Scope

### Story: Login hanya dengan email

Sebagai pengguna, saya ingin masuk cukup dengan email dan kode OTP yang dikirim ke email saya.

**Acceptance Criteria:**
- Halaman login sesuai desain: tidak ada toggle Phone/Email, satu field Email dengan ikon amplop.
- Tombol Login aktif hanya untuk email valid; pesan error tampil setelah user mengetik email tidak valid.
- Login mengirim `{email}` ke `sign-in/send`, lalu `{email, otp_code}` ke `sign-in`.
- Halaman OTP menampilkan "Verifikasi Email" dan email tujuan ter-mask sesuai pengaturan.
- Ada widget test form login (tanpa toggle, validasi email).

**Task breakdown (3):**
1. Form login email-only (hapus toggle & phone field) sesuai desain
2. VerifyFlows login hanya email + bersihkan terjemahan tab phone/email
3. Widget test form login email

### Story: Register dengan OTP email dan nomor HP opsional

Sebagai calon member, saya ingin mendaftar dengan email sebagai akun login, dan nomor HP boleh dikosongkan.

**Acceptance Criteria:**
- Halaman register sesuai desain: urutan Name, Email (helper "It will be used to log in"), Phone number; tombol "Sign me in".
- Tombol aktif bila nama valid (>2 karakter) dan email valid; nomor HP kosong tetap boleh, nomor terisi tapi tidak valid membuat tombol nonaktif.
- OTP register dikirim ke email (`sign-up/send {email, phone}`); `sign-up` mengirim data register + `otp_code`. Di kedua request `phone` hanya dikirim bila diisi.
- Halaman OTP register menampilkan email tujuan.
- Setelah register berhasil, pesan "Registrasi berhasil" tampil di Main Page.
- Teks tersedia dalam bahasa Indonesia dan Inggris.
- Ada widget test validasi register (phone kosong, phone tidak valid, email tidak valid).

**Task breakdown (6):**
1. Form register sesuai desain: urutan field, helper email, label tombol
2. Validasi nomor HP opsional + body sign-up tanpa phone kosong
3. OTP register ke email (VerifyFlows.verifyRegister + getOtpCode) + terjemahan en/id
4. Widget test validasi form register
5. Body sign-up/send {email, phone} sesuai Postman (phone opsional)
6. Fix pesan "Registrasi berhasil" tidak tampil setelah register (Flushbar → MyBossToast)

### Story: OTP ubah profil dan hapus akun via email

Sebagai member, saya ingin semua kode verifikasi dikirim ke email saya, termasuk saat mengubah nomor HP dan menghapus akun.

**Acceptance Criteria:**
- Ubah nomor HP: OTP langkah nomor lama dan nomor baru dikirim ke email akun (`type: email`); halaman OTP menampilkan email, bukan nomor.
- Ubah email tetap: OTP ke email lama, lalu ke email baru.
- Hapus akun: OTP dikirim ke email akun; halaman verifikasi menampilkan email.
- `verify_channel.dart` selalu mengembalikan channel email dengan kontak tujuan yang benar per alur; unit test diperbarui.

**Task breakdown (3):**
1. Channel OTP selalu email + kontak tujuan per alur + update unit test
2. Ubah nomor HP: OTP ke email akun (type email) di VerifyFlows
3. Hapus akun: OTP ke email akun

### Story: Mock dan verifikasi alur OTP email

Sebagai developer/QA, saya ingin alur email bisa diuji walau backend belum siap.

**Acceptance Criteria:**
- Mock JSON mencakup semua endpoint OTP email (mode `DATA_SOURCE=mock`); auth tidak memakai `mockOverrides` (lihat keputusan no. 5).
- Alur login, register (dengan & tanpa nomor HP), ubah nomor HP, ubah email, dan hapus akun berjalan di mode mock pada macOS (3 ukuran) dan Android.
- Daftar konfirmasi ke backend (asumsi no. 3 dan 4) tercatat di story comment.

**Task breakdown (2):**
1. Mock/mockOverrides endpoint OTP email
2. Verifikasi manual alur OTP email (macOS 3 ukuran + Android)
