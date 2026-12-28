-- ============================================================================
-- DIPANDU KULON PROGO - SEED DATA MASTER & SAMPLE OPERASIONAL
-- Data: 12 Kapanewon, Satuan Pendidikan, dan Sarpras Sekolah Kulon Progo
-- Penanggung Jawab: Rayhan Haldi Hermawan & Kevin Febriano
-- ============================================================================

-- 1. SEED DATA REFERENSI 12 KAPANEWON
INSERT INTO ref_kapanewon (id, nama, zona, sort_order) VALUES
('samigaluh', 'Samigaluh', 'Zona Utara (Menoreh)', 1),
('kalibawang', 'Kalibawang', 'Zona Utara (Menoreh)', 2),
('girimulyo', 'Girimulyo', 'Zona Utara (Menoreh)', 3),
('kokap', 'Kokap', 'Zona Utara (Menoreh)', 4),
('nanggulan', 'Nanggulan', 'Zona Tengah (Pusat/Wates)', 5),
('sentolo', 'Sentolo', 'Zona Tengah (Pusat/Wates)', 6),
('pengasih', 'Pengasih', 'Zona Tengah (Pusat/Wates)', 7),
('wates', 'Wates', 'Zona Tengah (Pusat/Wates)', 8),
('temon', 'Temon', 'Zona Selatan (Pesisir/YIA)', 9),
('panjatan', 'Panjatan', 'Zona Selatan (Pesisir/YIA)', 10),
('lendah', 'Lendah', 'Zona Selatan (Pesisir/YIA)', 11),
('galur', 'Galur', 'Zona Selatan (Pesisir/YIA)', 12)
ON CONFLICT (id) DO UPDATE SET 
    nama = EXCLUDED.nama,
    zona = EXCLUDED.zona,
    sort_order = EXCLUDED.sort_order;

-- 2. SEED DATA KALURAHAN SAMPEL
INSERT INTO ref_kalurahan (id, kapanewon_id, nama) VALUES
('samigaluh-gerbosari', 'samigaluh', 'Gerbosari'),
('samigaluh-ngargosari', 'samigaluh', 'Ngargosari'),
('kokap-hargorejo', 'kokap', 'Hargorejo'),
('kokap-hargotirto', 'kokap', 'Hargotirto'),
('girimulyo-giripurwo', 'girimulyo', 'Giripurwo'),
('girimulyo-pendoworejo', 'girimulyo', 'Pendoworejo'),
('wates-bendungan', 'wates', 'Bendungan'),
('wates-wates', 'wates', 'Wates'),
('pengasih-pengasih', 'pengasih', 'Pengasih'),
('pengasih-sendangsari', 'pengasih', 'Sendangsari'),
('temon-temonkulon', 'temon', 'Temon Kulon'),
('temon-glagah', 'temon', 'Glagah'),
('sentolo-sentolo', 'sentolo', 'Sentolo'),
('sentolo-sukoreno', 'sentolo', 'Sukoreno'),
('kalibawang-banjarharjo', 'kalibawang', 'Banjarharjo'),
('kalibawang-banjaroyo', 'kalibawang', 'Banjaroyo'),
('lendah-jatirejo', 'lendah', 'Jatirejo'),
('lendah-sidorejo', 'lendah', 'Sidorejo'),
('galur-kranggan', 'galur', 'Kranggan'),
('galur-brosot', 'galur', 'Brosot'),
('panjatan-gotakan', 'panjatan', 'Gotakan'),
('panjatan-garongan', 'panjatan', 'Garongan'),
('nanggulan-wijimulyo', 'nanggulan', 'Wijimulyo'),
('nanggulan-jatisarono', 'nanggulan', 'Jatisarono')
ON CONFLICT (id) DO NOTHING;

-- 3. SEED DATA SATUAN PENDIDIKAN (12 KAPANEWON)
INSERT INTO satuan_pendidikan (npsn, nama, jenjang, status, kapanewon_id, kalurahan_id, alamat, sumber_data) VALUES
('20402825', 'SD Negeri Samigaluh 2', 'SD', 'Negeri', 'samigaluh', 'samigaluh-gerbosari', 'Gerbosari, Samigaluh, Kulon Progo', 'Dapodik Sarpras'),
('20402820', 'SMP Negeri 2 Kokap', 'SMP', 'Negeri', 'kokap', 'kokap-hargorejo', 'Hargorejo, Kokap, Kulon Progo', 'Dapodik Sarpras'),
('20402840', 'SD Negeri Girimulyo 1', 'SD', 'Negeri', 'girimulyo', 'girimulyo-giripurwo', 'Giripurwo, Girimulyo, Kulon Progo', 'Dapodik Sarpras'),
('20402811', 'SMP Negeri 1 Wates', 'SMP', 'Negeri', 'wates', 'wates-bendungan', 'Jl. Terbah No. 3, Bendungan, Wates', 'Dapodik Sarpras'),
('20402815', 'SD Negeri Pengasih 1', 'SD', 'Negeri', 'pengasih', 'pengasih-pengasih', 'Pengasih, Pengasih, Kulon Progo', 'Dapodik Sarpras'),
('20402835', 'SMP Negeri 1 Temon', 'SMP', 'Negeri', 'temon', 'temon-temonkulon', 'Temon Kulon, Temon, Kulon Progo', 'Dapodik Sarpras'),
('20402830', 'SD Negeri Sentolo 1', 'SD', 'Negeri', 'sentolo', 'sentolo-sentolo', 'Sentolo, Sentolo, Kulon Progo', 'Dapodik Sarpras'),
('20402855', 'SD Negeri Kalibawang 2', 'SD', 'Negeri', 'kalibawang', 'kalibawang-banjarharjo', 'Banjarharjo, Kalibawang, Kulon Progo', 'Dapodik Sarpras'),
('20402860', 'SD Negeri Lendah 1', 'SD', 'Negeri', 'lendah', 'lendah-jatirejo', 'Jatirejo, Lendah, Kulon Progo', 'Dapodik Sarpras'),
('20402865', 'SD Negeri Galur 2', 'SD', 'Negeri', 'galur', 'galur-kranggan', 'Kranggan, Galur, Kulon Progo', 'Dapodik Sarpras'),
('20402845', 'SD Negeri Panjatan 1', 'SD', 'Negeri', 'panjatan', 'panjatan-gotakan', 'Gotakan, Panjatan, Kulon Progo', 'Dapodik Sarpras'),
('20402850', 'SD Negeri Nanggulan 1', 'SD', 'Negeri', 'nanggulan', 'nanggulan-wijimulyo', 'Wijimulyo, Nanggulan, Kulon Progo', 'Dapodik Sarpras'),
-- Kasus Khusus FR-D5: Sekolah dengan instrumen survei Dapodik belum lengkap
('20402899', 'SD Negeri Ngargosari 3', 'SD', 'Negeri', 'samigaluh', 'samigaluh-ngargosari', 'Ngargosari, Samigaluh, Kulon Progo', 'Dapodik Sarpras')
ON CONFLICT (npsn) DO UPDATE SET
    nama = EXCLUDED.nama,
    kapanewon_id = EXCLUDED.kapanewon_id,
    kalurahan_id = EXCLUDED.kalurahan_id;

-- 4. SEED DATA KONDISI RUANG KELAS (FR-D1, FR-D4, FR-D5)
INSERT INTO sarpras_ruang_kelas (npsn, jumlah_baik, jumlah_rusak_ringan, jumlah_rusak_sedang, jumlah_rusak_berat, is_data_filled, tahun_pendataan) VALUES
('20402825', 3, 2, 1, 4, TRUE, 2026), -- Samigaluh 2: Rusak Berat 4 (Prioritas 1)
('20402820', 5, 3, 0, 3, TRUE, 2026), -- Kokap 2: Rusak Berat 3 (Prioritas 1)
('20402840', 4, 4, 1, 2, TRUE, 2026), -- Girimulyo 1: Rusak Berat 2 (Prioritas 2)
('20402811', 18, 2, 0, 0, TRUE, 2026), -- Wates 1: Kondisi Sangat Baik (Normal)
('20402815', 12, 1, 0, 0, TRUE, 2026), -- Pengasih 1: Kondisi Baik
('20402835', 14, 2, 0, 0, TRUE, 2026), -- Temon 1: Kondisi Sangat Baik
('20402830', 10, 2, 0, 1, TRUE, 2026), -- Sentolo 1: Rusak Berat 1 (Prioritas 2)
('20402855', 6, 3, 1, 2, TRUE, 2026), -- Kalibawang 2: Rusak Berat 2 (Prioritas 1)
('20402860', 8, 3, 0, 1, TRUE, 2026), -- Lendah 1: Rusak Berat 1 (Prioritas 2)
('20402865', 7, 2, 0, 1, TRUE, 2026), -- Galur 2: Rusak Berat 1 (Prioritas 2)
('20402845', 9, 2, 0, 0, TRUE, 2026), -- Panjatan 1: Kondisi Baik
('20402850', 11, 1, 0, 0, TRUE, 2026), -- Nanggulan 1: Kondisi Baik
-- Kasus Uji FR-D5: Belum terisi di Dapodik (is_data_filled = FALSE, NULL data)
('20402899', NULL, NULL, NULL, NULL, FALSE, 2026)
ON CONFLICT (npsn, tahun_pendataan) DO UPDATE SET
    jumlah_baik = EXCLUDED.jumlah_baik,
    jumlah_rusak_ringan = EXCLUDED.jumlah_rusak_ringan,
    jumlah_rusak_berat = EXCLUDED.jumlah_rusak_berat,
    is_data_filled = EXCLUDED.is_data_filled;

-- 5. SEED DATA FASILITAS SANITASI AIR BERSIH (FR-D2)
INSERT INTO sarpras_fasilitas_sanitasi (npsn, sumber_air_bersih, jumlah_jamban_layak, jumlah_jamban_rusak, status_spm, keterangan_sanitasi, is_data_filled, tahun_pendataan) VALUES
('20402825', 'Mata Air Pegunungan', 2, 2, 'Belum Layak', 'Perlu Rehab (2 WC)', TRUE, 2026),
('20402820', 'Sumur Bor', 3, 2, 'Layak', 'Perlu Rehab (3 WC)', TRUE, 2026),
('20402840', 'Mata Air', 4, 1, 'Belum Layak', 'Layak (4 WC)', TRUE, 2026),
('20402811', 'PDAM Tirta Binangun', 8, 0, 'Sangat Layak', 'Sangat Layak (8 WC)', TRUE, 2026),
('20402815', 'PDAM Tirta Binangun', 6, 0, 'Layak', 'Layak (6 WC)', TRUE, 2026),
('20402835', 'PDAM Tirta Binangun', 8, 0, 'Sangat Layak', 'Sangat Layak (8 WC)', TRUE, 2026),
('20402830', 'Sumur Terlindung', 5, 1, 'Layak', 'Layak (5 WC)', TRUE, 2026),
('20402855', 'Mata Air', 2, 2, 'Belum Layak', 'Perlu Rehab (2 WC)', TRUE, 2026),
('20402860', 'Sumur Terlindung', 4, 0, 'Layak', 'Layak (4 WC)', TRUE, 2026),
('20402865', 'Sumur Terlindung', 4, 1, 'Layak', 'Layak (4 WC)', TRUE, 2026),
('20402845', 'Sumur Terlindung', 5, 0, 'Layak', 'Layak (5 WC)', TRUE, 2026),
('20402850', 'Sumur Terlindung', 6, 0, 'Layak', 'Layak (6 WC)', TRUE, 2026),
-- Uji FR-D5: Belum terisi
('20402899', NULL, NULL, NULL, 'Data Belum Terisi', 'Data Belum Terisi', FALSE, 2026)
ON CONFLICT (npsn, tahun_pendataan) DO UPDATE SET
    status_spm = EXCLUDED.status_spm,
    keterangan_sanitasi = EXCLUDED.keterangan_sanitasi,
    is_data_filled = EXCLUDED.is_data_filled;

-- 6. SEED DATA SARANA PENUNJANG & TIK (FR-D3)
INSERT INTO sarpras_penunjang_belajar (npsn, ketersediaan_perpus, jenis_perpus, ketersediaan_lab, jenis_lab, jumlah_komputer_tik, keterangan_tik, is_data_filled, tahun_pendataan) VALUES
('20402825', TRUE, 'Perpus Standar', FALSE, 'Belum Ada', 8, 'Defisit TIK', TRUE, 2026),
('20402820', TRUE, 'Perpus Terakreditasi B', TRUE, 'Lab Komputer & IPA', 15, 'Kurang TIK', TRUE, 2026),
('20402840', TRUE, 'Perpus Standar', FALSE, 'Belum Ada', 12, 'Cukup', TRUE, 2026),
('20402811', TRUE, 'Perpus Digital', TRUE, 'Lab IPA/Komputer Lengkap', 36, 'Lengkap ANBK', TRUE, 2026),
('20402815', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 28, 'Lengkap ANBK', TRUE, 2026),
('20402835', TRUE, 'Perpus Standar', TRUE, 'Lab IPA/Komputer', 32, 'Lengkap ANBK', TRUE, 2026),
('20402830', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 20, 'Cukup ANBK', TRUE, 2026),
('20402855', TRUE, 'Perpus Standar', FALSE, 'Belum Ada', 10, 'Defisit TIK', TRUE, 2026),
('20402860', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 18, 'Cukup ANBK', TRUE, 2026),
('20402865', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 16, 'Cukup ANBK', TRUE, 2026),
('20402845', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 20, 'Cukup ANBK', TRUE, 2026),
('20402850', TRUE, 'Perpus Standar', TRUE, 'Lab Komputer', 24, 'Lengkap ANBK', TRUE, 2026),
-- Uji FR-D5: Belum terisi
('20402899', FALSE, 'Belum Ada', FALSE, 'Belum Ada', 0, 'Data Belum Terisi', FALSE, 2026)
ON CONFLICT (npsn, tahun_pendataan) DO UPDATE SET
    ketersediaan_perpus = EXCLUDED.ketersediaan_perpus,
    ketersediaan_lab = EXCLUDED.ketersediaan_lab,
    jumlah_komputer_tik = EXCLUDED.jumlah_komputer_tik,
    is_data_filled = EXCLUDED.is_data_filled;

-- 7. SEED DATA USULAN DAK FISIK (FR-D4)
INSERT INTO usulan_dak_fisik (npsn, prioritas, skor_urgensi_kerusakan, ruang_rusak_berat_acuan, estimasi_anggaran, tahun_usulan, catatan_prioritas) VALUES
('20402825', 'Prioritas 1 (Mendesak)', 92.50, 4, 380000000.00, 2027, '4 Ruang kelas atap rapuh dan rawan longsor lereng Menoreh'),
('20402820', 'Prioritas 1 (Mendesak)', 87.00, 3, 285000000.00, 2027, '3 Ruang kelas lantai retak dan kusen lapuk'),
('20402855', 'Prioritas 1 (Mendesak)', 84.50, 2, 210000000.00, 2027, '2 Ruang kelas rusak berat dan defisit TIK'),
('20402840', 'Prioritas 2 (Rehab)', 68.00, 2, 175000000.00, 2027, 'Perbaikan 2 ruang kelas rusak sedang-berat & MCK'),
('20402830', 'Prioritas 2 (Rehab)', 55.00, 1, 95000000.00, 2027, 'Rehabilitasi 1 ruang kelas bagian plafon'),
('20402860', 'Prioritas 2 (Rehab)', 52.00, 1, 90000000.00, 2027, 'Rehabilitasi dinding dan atap 1 ruang'),
('20402865', 'Prioritas 2 (Rehab)', 50.00, 1, 85000000.00, 2027, 'Rehabilitasi 1 ruang kelas barat'),
('20402811', 'Normal (Perawatan)', 12.00, 0, 25000000.00, 2027, 'Pemeliharaan cat rutin gedung sekolah'),
('20402815', 'Normal (Perawatan)', 15.00, 0, 30000000.00, 2027, 'Pemeliharaan instalasi listrik dan taman'),
('20402835', 'Normal (Perawatan)', 10.00, 0, 20000000.00, 2027, 'Pemeliharaan fasilitas olahraga dan paving'),
('20402845', 'Normal (Perawatan)', 18.00, 0, 35000000.00, 2027, 'Pemeliharaan talang air'),
('20402850', 'Normal (Perawatan)', 14.00, 0, 25000000.00, 2027, 'Pemeliharaan pagar dan ruang perpustakaan'),
('20402899', 'Data Belum Terisi', 0.00, 0, 0.00, 2027, 'Menunggu pengisian form instrumen sarpras sekolah')
ON CONFLICT (npsn, tahun_usulan) DO UPDATE SET
    prioritas = EXCLUDED.prioritas,
    skor_urgensi_kerusakan = EXCLUDED.skor_urgensi_kerusakan,
    ruang_rusak_berat_acuan = EXCLUDED.ruang_rusak_berat_acuan,
    estimasi_anggaran = EXCLUDED.estimasi_anggaran;
