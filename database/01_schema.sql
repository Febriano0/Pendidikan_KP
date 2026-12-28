-- ============================================================================
-- DIPANDU KULON PROGO - DATABASE SCHEMA DEFINITION (SUPABASE / POSTGRESQL)
-- Modul Utama: Sarana dan Prasarana (Sarpras) & Integrasi Lintas Dimensi
-- Penanggung Jawab Database: Rayhan Haldi Hermawan & Kevin Febriano
-- Acuan: SRS IEEE 830-1998 Final & Notulensi Rapat Internal 07 November 2026
-- ============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. CUSTOM TYPES / ENUMS
DO $$ BEGIN
    CREATE TYPE app_role AS ENUM (
        'pimpinan',        -- Pimpinan / Bupati: Read-only Dashboard Eksekutif & DSS
        'super_admin',     -- Super Admin / Diskominfo: Akses Penuh, Backbone, & Integrasi
        'admin_disdikpora' -- Admin / Disdikpora: Manajemen Data Operasional & Validasi Dapodik
    );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE jenjang_pendidikan AS ENUM ('PAUD', 'SD', 'SMP', 'PKBM');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE status_sekolah AS ENUM ('Negeri', 'Swasta');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE status_spm AS ENUM (
        'Sangat Layak',
        'Layak',
        'Belum Layak',
        'Data Belum Terisi'
    );
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE prioritas_dak AS ENUM (
        'Prioritas 1 (Mendesak)',
        'Prioritas 2 (Rehab)',
        'Normal (Perawatan)',
        'Data Belum Terisi'
    );
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- 3. MASTER REFERENSI WILAYAH KULON PROGO
CREATE TABLE IF NOT EXISTS ref_kapanewon (
    id VARCHAR(32) PRIMARY KEY, -- e.g. 'samigaluh', 'wates', 'temon'
    nama VARCHAR(100) NOT NULL UNIQUE,
    zona VARCHAR(50) NOT NULL, -- 'Zona Utara (Menoreh)', 'Zona Tengah (Pusat/Wates)', 'Zona Selatan (Pesisir/YIA)'
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS ref_kalurahan (
    id VARCHAR(64) PRIMARY KEY, -- e.g. 'samigaluh-gerbosari'
    kapanewon_id VARCHAR(32) NOT NULL REFERENCES ref_kapanewon(id) ON DELETE RESTRICT,
    nama VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 4. TABEL UTAMA SATUAN PENDIDIKAN
CREATE TABLE IF NOT EXISTS satuan_pendidikan (
    npsn VARCHAR(8) PRIMARY KEY,
    nama VARCHAR(255) NOT NULL,
    jenjang jenjang_pendidikan NOT NULL DEFAULT 'SD',
    status status_sekolah NOT NULL DEFAULT 'Negeri',
    kapanewon_id VARCHAR(32) NOT NULL REFERENCES ref_kapanewon(id) ON DELETE RESTRICT,
    kalurahan_id VARCHAR(64) REFERENCES ref_kalurahan(id) ON DELETE SET NULL,
    alamat TEXT,
    koordinat_lat NUMERIC(10, 7),
    koordinat_lng NUMERIC(10, 7),
    sumber_data VARCHAR(100) NOT NULL DEFAULT 'Dapodik Sarpras Disdikpora',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 5. MODUL 3: KONDISI RUANG KELAS (FR-D1, FR-D4)
CREATE TABLE IF NOT EXISTS sarpras_ruang_kelas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    jumlah_baik INT,
    jumlah_rusak_ringan INT,
    jumlah_rusak_sedang INT,
    jumlah_rusak_berat INT,
    is_data_filled BOOLEAN NOT NULL DEFAULT TRUE,
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    keterangan TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_sarpras_ruang_npsn_tahun UNIQUE(npsn, tahun_pendataan)
);

-- 6. MODUL 3: FASILITAS SANITASI & AIR BERSIH SESUAI SPM (FR-D2)
CREATE TABLE IF NOT EXISTS sarpras_fasilitas_sanitasi (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    sumber_air_bersih VARCHAR(100),
    jumlah_jamban_layak INT,
    jumlah_jamban_rusak INT,
    status_spm status_spm NOT NULL DEFAULT 'Layak',
    keterangan_sanitasi VARCHAR(255),
    is_data_filled BOOLEAN NOT NULL DEFAULT TRUE,
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_sarpras_sanitasi_npsn_tahun UNIQUE(npsn, tahun_pendataan)
);

-- 7. MODUL 3: SARANA PENUNJANG & TIK/LAB/PERPUS (FR-D3)
CREATE TABLE IF NOT EXISTS sarpras_penunjang_belajar (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    ketersediaan_perpus BOOLEAN NOT NULL DEFAULT TRUE,
    jenis_perpus VARCHAR(100) DEFAULT 'Perpustakaan Standar',
    ketersediaan_lab BOOLEAN NOT NULL DEFAULT FALSE,
    jenis_lab VARCHAR(100) DEFAULT 'Lab Belum Ada',
    jumlah_komputer_tik INT NOT NULL DEFAULT 0,
    keterangan_tik VARCHAR(100) DEFAULT 'Cukup ANBK',
    is_data_filled BOOLEAN NOT NULL DEFAULT TRUE,
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_sarpras_penunjang_npsn_tahun UNIQUE(npsn, tahun_pendataan)
);

-- 8. MODUL 3: USULAN DAK FISIK & REHABILITASI GEDUNG (FR-D4)
CREATE TABLE IF NOT EXISTS usulan_dak_fisik (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    prioritas prioritas_dak NOT NULL DEFAULT 'Normal (Perawatan)',
    skor_urgensi_kerusakan NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    ruang_rusak_berat_acuan INT NOT NULL DEFAULT 0,
    estimasi_anggaran NUMERIC(15,2) NOT NULL DEFAULT 0.00,
    tahun_usulan INT NOT NULL DEFAULT 2027,
    status_verifikasi VARCHAR(50) NOT NULL DEFAULT 'Diusulkan Disdikpora',
    catatan_prioritas TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_usulan_dak_npsn_tahun UNIQUE(npsn, tahun_usulan)
);

-- 9. TABEL INTEGRASI DIMENSI PENDIDIKAN LAINNYA
-- Dimensi Akses & Pemerataan (Sub 1)
CREATE TABLE IF NOT EXISTS akses_pendidikan (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    angka_melanjutkan NUMERIC(5,2) DEFAULT 98.00,
    rasio_siswa_kelas VARCHAR(50) DEFAULT '1:24',
    jumlah_putus_sekolah INT DEFAULT 0,
    status_afirmasi_ats VARCHAR(100) DEFAULT 'Rendah Putus Sekolah',
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Dimensi Mutu & Capaian (Sub 2)
CREATE TABLE IF NOT EXISTS mutu_pendidikan (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    skor_literasi NUMERIC(5,2) DEFAULT 75.00,
    skor_numerasi NUMERIC(5,2) DEFAULT 70.00,
    skor_karakter NUMERIC(5,2) DEFAULT 80.00,
    status_akreditasi VARCHAR(10) DEFAULT 'A',
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Dimensi Ketenagaan GTK (Sub 4)
CREATE TABLE IF NOT EXISTS gtk_ketenagaan (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    total_guru INT DEFAULT 12,
    guru_s1 INT DEFAULT 12,
    guru_sertifikasi INT DEFAULT 10,
    rasio_guru_murid VARCHAR(20) DEFAULT '1:16',
    defisit_guru INT DEFAULT 0,
    kebutuhan_formasi VARCHAR(100) DEFAULT 'Terpenuhi',
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Dimensi Kelembagaan (Sub 5)
CREATE TABLE IF NOT EXISTS kelembagaan_tata_kelola (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    npsn VARCHAR(8) NOT NULL REFERENCES satuan_pendidikan(npsn) ON DELETE CASCADE,
    status_regrouping VARCHAR(100) DEFAULT 'Sekolah Mandiri',
    prestasi_daerah INT DEFAULT 3,
    status_coding_ai VARCHAR(100) DEFAULT 'Aktif Bimtek',
    tahun_pendataan INT NOT NULL DEFAULT 2026,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 10. INDEXING PERFORMA (Supabase Best Practices)
CREATE INDEX IF NOT EXISTS idx_satuan_pendidikan_kapanewon ON satuan_pendidikan(kapanewon_id);
CREATE INDEX IF NOT EXISTS idx_satuan_pendidikan_jenjang ON satuan_pendidikan(jenjang);
CREATE INDEX IF NOT EXISTS idx_sarpras_ruang_npsn ON sarpras_ruang_kelas(npsn);
CREATE INDEX IF NOT EXISTS idx_sarpras_ruang_rusak_berat ON sarpras_ruang_kelas(jumlah_rusak_berat DESC);
CREATE INDEX IF NOT EXISTS idx_sarpras_sanitasi_spm ON sarpras_fasilitas_sanitasi(status_spm);
CREATE INDEX IF NOT EXISTS idx_usulan_dak_prioritas ON usulan_dak_fisik(prioritas);
CREATE INDEX IF NOT EXISTS idx_usulan_dak_npsn ON usulan_dak_fisik(npsn);

-- 11. ANALYTICAL VIEWS UNTUK DASHBOARD BUPATI / PIMPINAN

-- View 1: Rincian Lengkap Sarpras Sekolah (FR-D1 s.d. FR-D5)
CREATE OR REPLACE VIEW v_sarpras_sekolah_detail AS
SELECT 
    sp.npsn,
    sp.nama AS nama_sekolah,
    sp.jenjang,
    sp.status AS status_sekolah,
    k.id AS kapanewon_id,
    k.nama AS kapanewon,
    COALESCE(kal.nama, '-') AS kalurahan,
    sp.sumber_data,
    -- Kondisi Ruang Kelas dengan label penanganan data kosong (FR-D5)
    CASE 
        WHEN rk.is_data_filled = FALSE OR rk.jumlah_baik IS NULL THEN 'Data Belum Terisi'
        ELSE concat(rk.jumlah_baik, ' Ruang')
    END AS kondisi_baik,
    CASE 
        WHEN rk.is_data_filled = FALSE OR rk.jumlah_rusak_ringan IS NULL THEN 'Data Belum Terisi'
        ELSE concat(rk.jumlah_rusak_ringan, ' Ruang')
    END AS kondisi_rusak_ringan,
    CASE 
        WHEN rk.is_data_filled = FALSE OR rk.jumlah_rusak_berat IS NULL THEN 'Data Belum Terisi'
        ELSE concat(rk.jumlah_rusak_berat, ' Ruang')
    END AS kondisi_rusak_berat,
    COALESCE(rk.jumlah_rusak_berat, 0) AS jumlah_rusak_berat_raw,
    -- Fasilitas Sanitasi (FR-D2)
    CASE 
        WHEN san.is_data_filled = FALSE OR san.status_spm = 'Data Belum Terisi' THEN 'Data Belum Terisi'
        ELSE san.keterangan_sanitasi
    END AS sanitasi_deskripsi,
    san.status_spm AS status_spm,
    -- Penunjang Belajar & TIK (FR-D3)
    CASE 
        WHEN pnj.is_data_filled = FALSE THEN 'Data Belum Terisi'
        WHEN pnj.ketersediaan_perpus = TRUE THEN 'Ada'
        ELSE 'Belum Ada'
    END AS status_perpus,
    CASE 
        WHEN pnj.is_data_filled = FALSE THEN 'Data Belum Terisi'
        WHEN pnj.ketersediaan_lab = TRUE THEN 'Ada'
        ELSE 'Belum Ada'
    END AS status_lab,
    CASE 
        WHEN pnj.is_data_filled = FALSE THEN 'Data Belum Terisi'
        ELSE concat(pnj.jumlah_komputer_tik, ' Unit (', pnj.keterangan_tik, ')')
    END AS sarana_tik,
    -- Prioritas DAK Otomatis (FR-D4 & FR-D5)
    CASE
        WHEN rk.is_data_filled = FALSE THEN 'Data Belum Terisi'::prioritas_dak
        ELSE COALESCE(dak.prioritas, 'Normal (Perawatan)'::prioritas_dak)
    END AS status_dak,
    CASE 
        WHEN rk.is_data_filled = FALSE OR dak.prioritas = 'Data Belum Terisi' THEN 'slate'
        WHEN dak.prioritas = 'Prioritas 1 (Mendesak)' THEN 'red'
        WHEN dak.prioritas = 'Prioritas 2 (Rehab)' THEN 'amber'
        WHEN dak.prioritas = 'Normal (Perawatan)' THEN 'emerald'
        ELSE 'slate'
    END AS status_color,
    COALESCE(rk.is_data_filled, FALSE) AS is_verified_complete
FROM satuan_pendidikan sp
JOIN ref_kapanewon k ON sp.kapanewon_id = k.id
LEFT JOIN ref_kalurahan kal ON sp.kalurahan_id = kal.id
LEFT JOIN sarpras_ruang_kelas rk ON sp.npsn = rk.npsn
LEFT JOIN sarpras_fasilitas_sanitasi san ON sp.npsn = san.npsn
LEFT JOIN sarpras_penunjang_belajar pnj ON sp.npsn = pnj.npsn
LEFT JOIN usulan_dak_fisik dak ON sp.npsn = dak.npsn;

-- View 2: Ringkasan Agregat Sarpras per Kapanewon (Untuk Quick KPI Peta)
CREATE OR REPLACE VIEW v_sarpras_agregat_kapanewon AS
SELECT 
    k.id AS kapanewon_id,
    k.nama AS kapanewon,
    k.zona,
    count(sp.npsn) AS total_sekolah,
    count(CASE WHEN san.is_data_filled = TRUE AND san.status_spm <> 'Data Belum Terisi' THEN 1 END) AS total_sekolah_terisi_sanitasi,
    count(CASE WHEN rk.is_data_filled = FALSE OR san.is_data_filled = FALSE OR san.status_spm = 'Data Belum Terisi' THEN 1 END) AS sekolah_belum_terisi,
    sum(CASE WHEN rk.is_data_filled = TRUE THEN COALESCE(rk.jumlah_baik, 0) ELSE 0 END) AS total_ruang_baik,
    sum(CASE WHEN rk.is_data_filled = TRUE THEN COALESCE(rk.jumlah_rusak_ringan, 0) ELSE 0 END) AS total_rusak_ringan,
    sum(CASE WHEN rk.is_data_filled = TRUE THEN COALESCE(rk.jumlah_rusak_berat, 0) ELSE 0 END) AS total_rusak_berat,
    count(CASE WHEN dak.prioritas = 'Prioritas 1 (Mendesak)' THEN 1 END) AS sekolah_prioritas_dak_1,
    count(CASE WHEN san.is_data_filled = TRUE AND san.status_spm IN ('Sangat Layak', 'Layak') THEN 1 END) AS sekolah_sanitasi_layak,
    round(
        (count(CASE WHEN san.is_data_filled = TRUE AND san.status_spm IN ('Sangat Layak', 'Layak') THEN 1 END)::numeric / 
        NULLIF(count(CASE WHEN san.is_data_filled = TRUE AND san.status_spm <> 'Data Belum Terisi' THEN 1 END), 0)::numeric) * 100, 
        1
    ) AS persentase_spm_layak
FROM ref_kapanewon k
LEFT JOIN satuan_pendidikan sp ON k.id = sp.kapanewon_id
LEFT JOIN sarpras_ruang_kelas rk ON sp.npsn = rk.npsn
LEFT JOIN sarpras_fasilitas_sanitasi san ON sp.npsn = san.npsn
LEFT JOIN usulan_dak_fisik dak ON sp.npsn = dak.npsn
GROUP BY k.id, k.nama, k.zona, k.sort_order
ORDER BY k.sort_order ASC;

-- View 3: Pemeringkatan Sekolah Prioritas DAK Fisik (Decision Support Bupati)
CREATE OR REPLACE VIEW v_pemeringkatan_dak_prioritas AS
SELECT 
    dense_rank() OVER (ORDER BY COALESCE(rk.jumlah_rusak_berat, 0) DESC, dak.skor_urgensi_kerusakan DESC) AS peringkat_urgensi,
    sp.npsn,
    sp.nama AS nama_sekolah,
    k.nama AS kapanewon,
    COALESCE(kal.nama, '-') AS kalurahan,
    COALESCE(rk.jumlah_rusak_berat, 0) AS ruang_rusak_berat,
    COALESCE(rk.jumlah_rusak_ringan, 0) AS ruang_rusak_ringan,
    COALESCE(rk.jumlah_baik, 0) AS ruang_baik,
    dak.prioritas AS status_prioritas,
    dak.estimasi_anggaran AS estimasi_kebutuhan_biaya,
    dak.catatan_prioritas
FROM usulan_dak_fisik dak
JOIN satuan_pendidikan sp ON dak.npsn = sp.npsn
JOIN ref_kapanewon k ON sp.kapanewon_id = k.id
LEFT JOIN ref_kalurahan kal ON sp.kalurahan_id = kal.id
LEFT JOIN sarpras_ruang_kelas rk ON sp.npsn = rk.npsn
WHERE dak.prioritas IN ('Prioritas 1 (Mendesak)', 'Prioritas 2 (Rehab)')
ORDER BY ruang_rusak_berat DESC, dak.skor_urgensi_kerusakan DESC;
