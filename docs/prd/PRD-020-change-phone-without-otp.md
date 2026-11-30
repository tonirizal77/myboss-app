# PRD-020: Ganti Nomor HP di Profile Tanpa OTP

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

Mengganti nomor HP di Edit Profile saat ini butuh dua kali OTP: verifikasi nomor lama (`/profile/phone/send-verification` + `verify-verification`), lalu verifikasi nomor baru dengan `reset_token`. Sejak PRD-018 login memakai email saja, sehingga nomor HP hanya data kontak dan tidak perlu diverifikasi. Flow dua OTP ini memperlambat user tanpa manfaat keamanan.

## Goals

1. User bisa mengganti nomor HP dari Edit Profile tanpa OTP.
2. Profile langsung menampilkan nomor baru setelah disimpan.
3. Ganti email tetap memakai OTP (tidak berubah).

## Keputusan & Asumsi

0. **Diganti oleh PRD-021:** nomor kini diedit langsung di Edit Profile dan disimpan lewat `PUT /profile/update` (`name`, `avatar_id`, `phone`); halaman nomor baru dan `PUT /profile/phone` sudah dihapus.
1. Nomor baru disimpan lewat endpoint khusus `PUT /profile/phone` dengan body `{ "phone": "+62…" }` (`Endpoints.changePhoneProfile`, `ChangePhoneUc`). Awalnya lewat `PUT /profile/update` (kirim ulang nama + `avatar_id`); diganti setelah backend menyediakan endpoint ini (MYB-757).
2. Terkonfirmasi: backend menyimpan nomor tanpa OTP.
3. Kode OTP ganti nomor (`FromPage.changeNumber` / `changeNewNumber`, `VerifyModel.newPhone`, endpoint `/profile/phone/send-verification` & `verify-verification` beserta mock-nya) sudah dihapus (MYB-757).
4. Batal di halaman nomor baru kembali ke Edit Profile (sebelumnya ke halaman utama).

## Out of Scope

- Mengubah flow ganti email.
- Perubahan backend.

## Target Selesai

2026-11-27 (3 task × 30 menit).

## User Stories / Scope

### Story: Ganti nomor HP di profile tanpa OTP

Sebagai member MyBoss, saya ingin mengganti nomor HP di profile tanpa verifikasi OTP supaya cepat.

**Acceptance Criteria:**
- Ikon edit nomor HP di Edit Profile langsung membuka halaman "New Phone Number", tanpa halaman verifikasi/OTP.
- Simpan memanggil `PUT /profile/phone` dengan `{phone: "+62…"}`; sukses → pesan sukses, nomor baru langsung tampil di Edit Profile (dari nomor yang dikirim, tanpa refresh `/profile/info` yang bisa masih membawa nomor lama), kembali ke Edit Profile; gagal → pesan error dari server, tetap di halaman.
- Nomor yang sama dengan nomor sekarang ditolak (`edit_profile.error_phone_same`); Simpan nonaktif selama nomor kosong/tidak valid.
- Batal kembali ke Edit Profile.
- Halaman Edit Profile di bawahnya tidak ikut tertutup/menampilkan toast saat nomor disimpan.
- `flutter analyze` bersih dan `flutter test` lulus.

**Task breakdown (5):**
1. Edit Profile: tombol edit HP langsung ke halaman nomor baru (tanpa OTP)
2. Halaman nomor baru: simpan via PUT /profile/update (AccountFlows.changePhone), validasi & batal
3. Verifikasi analyze + test, PRD-020 dan Sera mapping
4. Nomor HP baru belum tampil di Edit Profile setelah simpan (bug)
5. Ganti nomor via PUT /profile/phone + hapus kode OTP ganti nomor
