# Pendidikan_KP
Portal Eksekutif Dashboard Pendidikan Terpadu (DIPANDU) Kabupaten Kulon Progo

## Pembagian Peran Anggota Tim (Notulensi 07 November 2026)
* **Landing Page, Login Page, Dashboard Utama & Database Lead**: Kevin Febriano
* **Akses dan Pemerataan Pendidikan & System Architect**: Dimas Stevano Ethanuel
* **Mutu dan Capaian Pembelajaran & UI/UX Lead**: Muhammad Rayyan Buna Satria
* **Sarana dan Prasarana, SRS Lead & Database Engineer**: Rayhan Haldi Hermawan (Ray)
* **Ketenagaan Pendidik dan Kependidikan & Sequence Lead**: Lindra Hastungkara Singgih
* **Kelembagaan, Tata Kelola, Prestasi & User Flow Lead**: Dhimas Early Oceandy

---

## Modul Basis Data (Branch: `ray-database`)
Arsitektur basis data Supabase / PostgreSQL telah dibangun di direktori `database/`:
* `database/01_schema.sql`: Skema DDL tabel master, entitas Sarpras, relasi 12 Kapanewon, dan view analitik eksekutif.
* `database/02_security_rls.sql`: Konfigurasi Row-Level Security (RLS) untuk 3 Role Pengguna (`pimpinan`, `super_admin`, `admin_disdikpora`).
* `database/03_seed_data.sql`: Dataset realistis 12 Kapanewon Kulon Progo beserta kasus uji data kosong (FR-D5).
* `database/README.md`: Panduan ERD dan integrasi pengembang.

## Pembaruan Modul Sarpras (`sub3-sarpras`)
* **FR-D4 (Prioritas DAK Fisik)**: Filter interaktif DAK (Prioritas 1 Mendesak, Prioritas 2 Rehab, Normal Perawatan) dan otomatisasi pengurutan ruang rusak berat.
* **FR-D5 (Penanganan Nilai Kosong)**: Tampilan visual tegas `Data Belum Terisi` untuk instrumen Dapodik yang belum lengkap (mencegah penafsiran nol palsu).
* **Ekspor Data Eksekutif**: Fitur unduh berkas CSV daftar prioritas DAK untuk kebutuhan rapat dinas/bupati.
* **Supabase Client Helper**: `assets/js/supabaseClient.js` dengan arsitektur hybrid (Supabase Cloud + Local Fallback Resilience).

