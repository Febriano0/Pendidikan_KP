-- ============================================================================
-- DIPANDU KULON PROGO - SECURITY & ROW-LEVEL SECURITY (RLS) POLICIES
-- Modul: Row-Level Security & Role-Based Access Control (RBAC) 3 Roles
-- Acuan: Rapat Internal Tim 07 November 2026 (Takom FMIPA UGM) & Supabase Best Practices
-- ============================================================================

-- 1. AKTIFKAN ROW LEVEL SECURITY (RLS) DI SELURUH TABEL
ALTER TABLE ref_kapanewon ENABLE ROW LEVEL SECURITY;
ALTER TABLE ref_kalurahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE satuan_pendidikan ENABLE ROW LEVEL SECURITY;
ALTER TABLE sarpras_ruang_kelas ENABLE ROW LEVEL SECURITY;
ALTER TABLE sarpras_fasilitas_sanitasi ENABLE ROW LEVEL SECURITY;
ALTER TABLE sarpras_penunjang_belajar ENABLE ROW LEVEL SECURITY;
ALTER TABLE usulan_dak_fisik ENABLE ROW LEVEL SECURITY;
ALTER TABLE akses_pendidikan ENABLE ROW LEVEL SECURITY;
ALTER TABLE mutu_pendidikan ENABLE ROW LEVEL SECURITY;
ALTER TABLE gtk_ketenagaan ENABLE ROW LEVEL SECURITY;
ALTER TABLE kelembagaan_tata_kelola ENABLE ROW LEVEL SECURITY;

-- 2. HELPER FUNCTION: MENDAPATKAN ROLE PENGGUNA DARI JWT CLAIM / METADATA SUPABASE
CREATE OR REPLACE FUNCTION auth.get_user_role()
RETURNS app_role AS $$
BEGIN
    -- Membaca custom role dari auth.jwt() atau user_metadata Supabase
    -- Default fallback adalah 'pimpinan' (read-only akses aman)
    RETURN COALESCE(
        (current_setting('request.jwt.claims', true)::jsonb -> 'user_metadata' ->> 'role')::app_role,
        'pimpinan'::app_role
    );
EXCEPTION WHEN OTHERS THEN
    RETURN 'pimpinan'::app_role;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

-- 3. KEBIJAKAN AKSES TABEL REFERENSI (PUBLIC SELECT, SUPER_ADMIN MODIFY)
CREATE POLICY "Public Read Referensi Kapanewon"
    ON ref_kapanewon FOR SELECT
    USING (true);

CREATE POLICY "Public Read Referensi Kalurahan"
    ON ref_kalurahan FOR SELECT
    USING (true);

-- 4. KEBIJAKAN AKSES SATUAN PENDIDIKAN
-- Rule 1: Read-only untuk Publik / Anon & Pimpinan Bupati (Executive Dashboard)
CREATE POLICY "Semua Pengguna Dapat Melihat Sekolah Aktif"
    ON satuan_pendidikan FOR SELECT
    USING (is_active = true);

-- Rule 2: Admin Disdikpora & Super Admin Diskominfo Dapat Mengelola Data Sekolah
CREATE POLICY "Admin Mengelola Satuan Pendidikan"
    ON satuan_pendidikan FOR ALL
    TO authenticated
    USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'))
    WITH CHECK (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- 5. KEBIJAKAN AKSES MODUL 3: SARANA DAN PRASARANA
-- A. Tabel Kondisi Ruang Kelas
CREATE POLICY "Semua Pengguna Melihat Kondisi Ruang Kelas"
    ON sarpras_ruang_kelas FOR SELECT
    USING (true);

CREATE POLICY "Admin Memperbarui Kondisi Ruang Kelas"
    ON sarpras_ruang_kelas FOR ALL
    TO authenticated
    USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'))
    WITH CHECK (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- B. Tabel Fasilitas Sanitasi
CREATE POLICY "Semua Pengguna Melihat Fasilitas Sanitasi"
    ON sarpras_fasilitas_sanitasi FOR SELECT
    USING (true);

CREATE POLICY "Admin Memperbarui Fasilitas Sanitasi"
    ON sarpras_fasilitas_sanitasi FOR ALL
    TO authenticated
    USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'))
    WITH CHECK (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- C. Tabel Sarana Penunjang & TIK
CREATE POLICY "Semua Pengguna Melihat Sarana Penunjang"
    ON sarpras_penunjang_belajar FOR SELECT
    USING (true);

CREATE POLICY "Admin Memperbarui Sarana Penunjang"
    ON sarpras_penunjang_belajar FOR ALL
    TO authenticated
    USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'))
    WITH CHECK (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- D. Tabel Usulan DAK Fisik
CREATE POLICY "Semua Pengguna Melihat Usulan DAK Fisik"
    ON usulan_dak_fisik FOR SELECT
    USING (true);

CREATE POLICY "Admin Memperbarui Usulan DAK Fisik"
    ON usulan_dak_fisik FOR ALL
    TO authenticated
    USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'))
    WITH CHECK (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- 6. KEBIJAKAN AKSES MODUL TERINTEGRASI (AKSES, MUTU, GTK, KELEMBAGAAN)
CREATE POLICY "Semua Pengguna Melihat Akses Pendidikan" ON akses_pendidikan FOR SELECT USING (true);
CREATE POLICY "Admin Memperbarui Akses Pendidikan" ON akses_pendidikan FOR ALL TO authenticated USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

CREATE POLICY "Semua Pengguna Melihat Mutu Pendidikan" ON mutu_pendidikan FOR SELECT USING (true);
CREATE POLICY "Admin Memperbarui Mutu Pendidikan" ON mutu_pendidikan FOR ALL TO authenticated USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

CREATE POLICY "Semua Pengguna Melihat GTK Ketenagaan" ON gtk_ketenagaan FOR SELECT USING (true);
CREATE POLICY "Admin Memperbarui GTK Ketenagaan" ON gtk_ketenagaan FOR ALL TO authenticated USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

CREATE POLICY "Semua Pengguna Melihat Kelembagaan" ON kelembagaan_tata_kelola FOR SELECT USING (true);
CREATE POLICY "Admin Memperbarui Kelembagaan" ON kelembagaan_tata_kelola FOR ALL TO authenticated USING (auth.get_user_role() IN ('admin_disdikpora', 'super_admin'));

-- 7. TRIGGER OTOMATIS: UPDATE TIMESTAMP updated_at
CREATE OR REPLACE FUNCTION trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_timestamp_satuan_pendidikan ON satuan_pendidikan;
CREATE TRIGGER set_timestamp_satuan_pendidikan
BEFORE UPDATE ON satuan_pendidikan
FOR EACH ROW EXECUTE PROCEDURE trigger_set_timestamp();

DROP TRIGGER IF EXISTS set_timestamp_sarpras_ruang ON sarpras_ruang_kelas;
CREATE TRIGGER set_timestamp_sarpras_ruang
BEFORE UPDATE ON sarpras_ruang_kelas
FOR EACH ROW EXECUTE PROCEDURE trigger_set_timestamp();

DROP TRIGGER IF EXISTS set_timestamp_sarpras_sanitasi ON sarpras_fasilitas_sanitasi;
CREATE TRIGGER set_timestamp_sarpras_sanitasi
BEFORE UPDATE ON sarpras_fasilitas_sanitasi
FOR EACH ROW EXECUTE PROCEDURE trigger_set_timestamp();

DROP TRIGGER IF EXISTS set_timestamp_sarpras_penunjang ON sarpras_penunjang_belajar;
CREATE TRIGGER set_timestamp_sarpras_penunjang
BEFORE UPDATE ON sarpras_penunjang_belajar
FOR EACH ROW EXECUTE PROCEDURE trigger_set_timestamp();

DROP TRIGGER IF EXISTS set_timestamp_usulan_dak ON usulan_dak_fisik;
CREATE TRIGGER set_timestamp_usulan_dak
BEFORE UPDATE ON usulan_dak_fisik
FOR EACH ROW EXECUTE PROCEDURE trigger_set_timestamp();
