# PRD-022: Home — Produk Terbaru Saat Belum Ada Produk Populer

## Project Sera-App

- Project key: MYB (Oraimo Project)
- Epic existing: MYB-1 (Mobile App - Create New App for MyBoss (Oraimo))

## Latar Belakang

Carousel "Our Popular Products" di Home (guest dan member) memakai `GET /catalog/lists` dengan filter `is_popular = 1` dan disembunyikan bila hasilnya kosong. Di server prod belum ada produk yang ditandai populer (katalog berisi 78 produk, populer 0), sehingga Home tampil tanpa katalog sama sekali.

## Goals

1. Home tetap menampilkan katalog walau belum ada produk populer.
2. Begitu backend menandai produk populer, carousel otomatis kembali ke "Our Popular Products".

## Keputusan & Asumsi

1. Fallback hanya saat request populer **berhasil dan kosong**. Request populer gagal → carousel tetap tersembunyi (perilaku lama).
2. "Terbaru" = `id` produk terbesar (id auto-increment = urutan dibuat). Server belum mendukung `sort` (`sort=newest` dan `sort=name_asc` dijawab error) dan tidak mengirim tanggal dibuat. App mengambil `per_page=100` dari `/catalog/lists` (tanpa filter), mengurutkan `id` menurun, dan menampilkan 8 kartu.
3. Cabang dengan lebih dari 100 produk: "terbaru" dihitung dari 100 produk yang dikirim server, bukan seluruh katalog. Diganti `sort=newest` begitu backend mendukungnya (TODO(backend) di kode).
4. Judul fallback: "Our Latest Products" / "Produk Terbaru Kami". Link "View all N+ products" tetap memakai total katalog cabang.

## Out of Scope

- Perubahan backend (penandaan `is_popular`, dukungan `sort`).
- Fallback untuk reward poin atau daftar cabang yang kosong.

## Target Selesai

2026-12-15 (2 task × 30 menit).

## User Stories / Scope

### Story: Produk terbaru di Home saat belum ada produk populer

Sebagai pengunjung atau member MyBoss, saya ingin tetap melihat produk di Home walau toko belum menandai produk populer.

**Acceptance Criteria:**
- Populer berisi produk → carousel "Our Popular Products" seperti sebelumnya, tanpa request tambahan.
- Populer kosong → carousel "Our Latest Products" berisi maksimal 8 produk dengan `id` terbesar dari cabang yang dipilih.
- Populer gagal → tidak ada request fallback, carousel tersembunyi.
- Ganti cabang → jenis dan isi carousel dihitung ulang untuk cabang baru; jawaban cabang lama diabaikan.
- Ada unit test untuk urutan terbaru dan logika fallback di cubit; `flutter analyze` bersih dan `flutter test` lulus.

**Task breakdown (2):**
1. Repo + usecase produk terbaru (urut `id` menurun) dan fallback di PopularProductsCubit
2. Judul carousel "Our Latest Products" + unit test fallback
