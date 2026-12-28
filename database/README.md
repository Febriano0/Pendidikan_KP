# Modul Basis Data DIPANDU (Supabase / PostgreSQL)

Dokumentasi arsitektur basis data relasional untuk sistem **DIPANDU (Dashboard Pendidikan Terpadu) Pemerintah Kabupaten Kulon Progo**.

- **Penanggung Jawab Basis Data**: Rayhan Haldi Hermawan & Kevin Febriano (Divisi Database)
- **Teknologi**: Supabase / PostgreSQL 15+
- **Rujukan Dokumen**: Notulensi Rapat Internal 07 November 2026 (Takom FMIPA UGM) & Dokumen SRS IEEE 830-1998 Final v2.0

---

## 1. Struktur Berkas SQL

```text
database/
├── 01_schema.sql        # Skema DDL tabel, tipe enum, relasi foreign key, indeks, dan views analitik
├── 02_security_rls.sql  # Konfigurasi Row Level Security (RLS) & Role-Based Access Control (3 Roles)
├── 03_seed_data.sql     # Dataset realistis 12 Kapanewon Kulon Progo, data sarpras, dan data uji FR-D5
└── README.md            # Dokumentasi arsitektur, panduan eksekusi, dan integrasi pengembang
```

---

## 2. Struktur Entitas & Relasi (Panduan ERD DrawDB)

Diagram relasi entitas berpusat pada entitas `satuan_pendidikan` yang dihubungkan dengan referensi wilayah serta modul-modul tematik:

```mermaid
erDiagram
    REF_KAPANEWON ||--o{ REF_KALURAHAN : "memiliki"
    REF_KAPANEWON ||--o{ SATUAN_PENDIDIKAN : "menaungi"
    REF_KALURAHAN ||--o{ SATUAN_PENDIDIKAN : "lokasi"
    
    SATUAN_PENDIDIKAN ||--|| SARPRAS_RUANG_KELAS : "kondisi fisik"
    SATUAN_PENDIDIKAN ||--|| SARPRAS_FASILITAS_SANITASI : "kelayakan air & toilet"
    SATUAN_PENDIDIKAN ||--|| SARPRAS_PENUNJANG_BELAJAR : "fasilitas TIK & lab"
    SATUAN_PENDIDIKAN ||--o| USULAN_DAK_FISIK : "rehabilitasi gedung"
    
    SATUAN_PENDIDIKAN ||--o| AKSES_PENDIDIKAN : "data akses"
    SATUAN_PENDIDIKAN ||--o| MUTU_PENDIDIKAN : "rapor pendidikan"
    SATUAN_PENDIDIKAN ||--o| GTK_KETENAGAAN : "distribusi guru"
    SATUAN_PENDIDIKAN ||--o| KELEMBAGAAN_TATA_KELOLA : "status kelembagaan"
```

### Rincian Tabel Modul 3: Sarana dan Prasarana (Tanggung Jawab Ray)
1. **`sarpras_ruang_kelas`**: Menyimpan proporsi ruang kelas (Baik, Rusak Ringan, Rusak Sedang, Rusak Berat) (FR-D1).
2. **`sarpras_fasilitas_sanitasi`**: Menyimpan sumber air bersih, jumlah jamban/toilet, dan status pemenuhan SPM (FR-D2).
3. **`sarpras_penunjang_belajar`**: Menyimpan status perpustakaan, laboratorium IPA/Komputer, dan jumlah perangkat TIK ANBK (FR-D3).
4. **`usulan_dak_fisik`**: Menyimpan pemeringkatan otomatis usulan DAK Fisik/Rehabilitasi berdasarkan tingkat kerusakan terberat (FR-D4).
5. **Penanganan Data Kosong (FR-D5)**: Kolom `is_data_filled` disiapkan untuk membedakan antara nilai kosong/belum diisi sekolah dengan nilai nol asli. Jika `is_data_filled = false`, sistem menampilkan label `"Data Belum Terisi"`.

---

## 3. Matriks Hak Akses (RBAC & Keamanan RLS)

Helper fungsi `public.get_user_role()` membaca klaim `app_metadata.role` pada JWT Supabase (hanya dapat diatur oleh server / `service_role`, bukan `user_metadata` yang dapat ditulis klien), dengan fallback aman ke `'pimpinan'`.

| Nama Peran | Deskripsi Pengguna | Hak Akses Tabel | Kebijakan RLS |
| :--- | :--- | :--- | :--- |
| **`pimpinan`** | Bupati Kulon Progo & Pejabat Utama | Read-Only (*SELECT*) | Hanya dapat melihat data analitik, visual peta, dan *decision support system*. Tidak dapat mengubah data. |
| **`super_admin`** | Tim IT Diskominfo Kulon Progo | Full Access (*ALL*) | Mengelola tabel referensi (`ref_kapanewon`, `ref_kalurahan`), integrasi teknis, backbone API, serta audit log sistem. |
| **`admin_disdikpora`** | Staf Operasional Dinas Pendidikan | Read-Write (*SELECT, INSERT, UPDATE, DELETE*) | Mengunggah data cadangan triwulanan, memperbarui isian Dapodik sekolah, dan memperbarui usulan DAK. |

---

## 4. Panduan Eksekusi di Supabase SQL Editor

Untuk menginisialisasi skema basis data di proyek Supabase baru:

1. Buka dashboard proyek Supabase di [https://supabase.com/dashboard](https://supabase.com/dashboard).
2. Masuk ke menu **SQL Editor**.
3. Jalankan berkas berurutan:
   * Eksekusi seluruh kode dalam [01_schema.sql](file:///c:/Users/Rayhan/Documents/Antigravity/Magang/Pendidikan_KP/database/01_schema.sql).
   * Eksekusi seluruh kode dalam [02_security_rls.sql](file:///c:/Users/Rayhan/Documents/Antigravity/Magang/Pendidikan_KP/database/02_security_rls.sql).
   * Eksekusi seluruh kode dalam [03_seed_data.sql](file:///c:/Users/Rayhan/Documents/Antigravity/Magang/Pendidikan_KP/database/03_seed_data.sql).
4. Pastikan view analitik `v_sarpras_sekolah_detail`, `v_sarpras_agregat_kapanewon`, dan `v_pemeringkatan_dak_prioritas` telah berhasil terbuat.
