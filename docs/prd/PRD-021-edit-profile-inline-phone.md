# PRD-021: Edit Profile — Edit Nomor HP Langsung

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

PRD-020 menghapus OTP ganti nomor HP, tapi nomor masih diganti lewat halaman terpisah ("New Phone Number") yang dibuka dari ikon edit. Desain baru (Figma `Edit Profile` → `Phone Number Updated`) menjadikan nomor HP field biasa di Edit Profile: user mengetik nomor baru lalu menekan Simpan, muncul toast "Phone number updated!", dan tetap di Edit Profile. Backend `PUT /profile/update` kini menerima `phone` bersama `name` dan `avatar_id`.

## Goals

1. Nomor HP diedit langsung di Edit Profile, tanpa halaman terpisah dan tanpa OTP.
2. Simpan memakai satu request `PUT /profile/update`.
3. Setelah mengganti nomor saja, user tetap di Edit Profile dengan pesan sukses sesuai desain.

## Keputusan & Asumsi

1. Simpan mengirim `{ "name", "avatar_id", "phone": "+62…" }` ke `PUT /profile/update`; `phone` tidak dikirim bila kosong. Endpoint `PUT /profile/phone` (PRD-020, MYB-757) tidak dipakai lagi dan dihapus dari app.
2. Hanya nomor yang berubah → toast "Phone number updated!" / "Nomor telepon berhasil diperbarui!", fokus input dilepas, tetap di Edit Profile. Nama/avatar ikut berubah → "Profile successfully updated!" lalu Edit Profile ditutup (perilaku lama).
3. Nomor yang tampil setelah simpan adalah nomor yang dikirim, bukan dari response (lihat MYB-756).
4. Field telepon memakai +62 (Indonesia). Akun yang sudah punya nomor tidak boleh mengosongkannya ("Phone number is required"); akun tanpa nomor boleh membiarkannya kosong.
5. Field diisi `+62<nomor>`: `IntlMobileField` mendeteksi negara dari awalan `+`; nomor tanpa `+` membuatnya jatuh ke negara pertama di daftarnya (Afghanistan +93).

## Out of Scope

- Perubahan flow ganti email (tetap dengan OTP).
- Pilihan kode negara selain Indonesia.
- Perubahan backend.

## Target Selesai

2026-11-30 (3 task × 30 menit).

## User Stories / Scope

### Story: Edit nomor HP langsung di Edit Profile

Sebagai member MyBoss, saya ingin mengganti nomor HP langsung di halaman Edit Profile dan menyimpannya dengan tombol Simpan, tanpa halaman terpisah dan tanpa OTP.

**Acceptance Criteria:**
- Field nomor HP di Edit Profile adalah input +62 berisi nomor tersimpan; tidak ada ikon edit dan halaman "New Phone Number".
- Kode negara yang tampil +62 (Indonesia), bukan negara lain.
- Nomor tidak valid → tombol Simpan nonaktif; mengosongkan nomor yang sudah ada → pesan "Phone number is required".
- Simpan mengirim satu `PUT /profile/update` dengan `name`, `avatar_id`, dan `phone`.
- Hanya nomor berubah → toast "Phone number updated!", keyboard tertutup, tetap di Edit Profile dengan nomor baru.
- Nama/avatar berubah → pesan sukses lalu kembali ke Akun.
- Gagal → pesan error dari server, tetap di Edit Profile.
- Ada unit/widget test untuk konversi nomor, pilihan pesan setelah Simpan, dan deteksi kode negara; `flutter analyze` bersih dan `flutter test` lulus.

**Task breakdown (3):**
1. Field nomor HP inline di Edit Profile + validasi, hapus halaman New Phone Number
2. Save satu request /profile/update {name, avatar_id, phone} + toast "Phone number updated!"
3. Fix kode negara field telepon (+93 → +62) + unit/widget test
