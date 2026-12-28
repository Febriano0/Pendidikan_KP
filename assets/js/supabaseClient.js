/**
 * SUPABASE CLIENT & DATA PROVIDER SERVICE - DIPANDU KULON PROGO
 * Penanggung Jawab Database: Rayhan Haldi Hermawan & Kevin Febriano
 * Mendukung arsitektur Dual-Mode: Supabase Live Cloud DB & Resilient Local Fallback
 */

const SupabaseConfig = {
  // Pengaturan Supabase default dapat ditimpa melalui localStorage
  url: localStorage.getItem('DIPANDU_SUPABASE_URL') || '',
  anonKey: localStorage.getItem('DIPANDU_SUPABASE_ANON_KEY') || '',
  currentRole: localStorage.getItem('DIPANDU_USER_ROLE') || 'pimpinan',

  isConfigured() {
    return Boolean(this.url && this.anonKey && this.url.startsWith('https://'));
  },

  setConfig(url, anonKey) {
    this.url = url;
    this.anonKey = anonKey;
    localStorage.setItem('DIPANDU_SUPABASE_URL', url);
    localStorage.setItem('DIPANDU_SUPABASE_ANON_KEY', anonKey);
  },

  setRole(role) {
    if (['pimpinan', 'super_admin', 'admin_disdikpora'].includes(role)) {
      this.currentRole = role;
      localStorage.setItem('DIPANDU_USER_ROLE', role);
    }
  }
};

class SupabaseDataService {
  constructor() {
    this.config = SupabaseConfig;
    this.mode = this.config.isConfigured() ? 'SUPABASE_CLOUD' : 'LOCAL_FALLBACK';
  }

  getMode() {
    return this.config.isConfigured() ? 'SUPABASE_CLOUD' : 'LOCAL_FALLBACK';
  }

  /**
   * Menormalisasi nilai filter prioritas DAK agar selaras dengan enum SQL `prioritas_dak`
   * @param {string} filterVal
   * @returns {string}
   */
  normalizeDakFilter(filterVal) {
    if (!filterVal) return 'all';
    const v = String(filterVal).trim().toLowerCase();
    if (v === 'all' || v === '') return 'all';
    if (v === 'prioritas-1' || v === 'prioritas_1' || v === 'prioritas 1 (mendesak)' || v.includes('prioritas 1')) {
      return 'Prioritas 1 (Mendesak)';
    }
    if (v === 'prioritas-2' || v === 'prioritas_2' || v === 'prioritas 2 (rehab)' || v.includes('prioritas 2')) {
      return 'Prioritas 2 (Rehab)';
    }
    if (v === 'normal' || v === 'normal (perawatan)') {
      return 'Normal (Perawatan)';
    }
    if (v === 'unfilled' || v === 'belum_terisi' || v === 'data belum terisi' || v.includes('belum terisi')) {
      return 'Data Belum Terisi';
    }
    return filterVal;
  }

  /**
   * Mengambil data detail Sarpras untuk tabel sub3
   * @param {Object} filters { kapanewon, dakPrioritas, searchQuery }
   * @returns {Promise<Array>}
   */
  async fetchSarprasData(filters = {}) {
    const normalizedDak = this.normalizeDakFilter(filters.dakPrioritas);
    const searchQ = (filters.searchQuery || '').trim().toLowerCase();

    // Jika Supabase terkonfigurasi, coba ambil dari view Supabase REST API
    if (this.config.isConfigured()) {
      try {
        let endpoint = `${this.config.url}/rest/v1/v_sarpras_sekolah_detail?select=*`;
        if (filters.kapanewon && filters.kapanewon !== 'all') {
          endpoint += `&kapanewon_id=eq.${encodeURIComponent(filters.kapanewon.toLowerCase())}`;
        }
        if (normalizedDak !== 'all') {
          endpoint += `&status_dak=eq.${encodeURIComponent(normalizedDak)}`;
        }

        const response = await fetch(endpoint, {
          method: 'GET',
          headers: {
            'apikey': this.config.anonKey,
            'Authorization': `Bearer ${this.config.anonKey}`,
            'Content-Type': 'application/json'
          }
        });

        if (response.ok) {
          const cloudData = await response.json();
          // Transformasikan ke struktur yang kompatibel dengan tabel front-end
          let mapped = cloudData.map(item => ({
            npsn: item.npsn,
            nama: item.nama_sekolah,
            kapanewon: item.kapanewon,
            kalurahan: item.kalurahan,
            sumber: item.sumber_data,
            baik: item.kondisi_baik,
            rusakRingan: item.kondisi_rusak_ringan,
            rusakBerat: item.kondisi_rusak_berat,
            sanitasi: item.sanitasi_deskripsi,
            saranaTik: item.sarana_tik,
            spm: item.status_spm,
            perpus: item.status_perpus,
            lab: item.status_lab,
            dak: item.status_dak,
            statusColor: item.status_color,
            isVerified: item.is_verified_complete,
            isDataUnfilled: item.is_verified_complete === false || item.status_dak === 'Data Belum Terisi'
          }));

          if (searchQ) {
            mapped = mapped.filter(d =>
              (d.nama && d.nama.toLowerCase().includes(searchQ)) ||
              (d.kapanewon && d.kapanewon.toLowerCase().includes(searchQ)) ||
              (d.kalurahan && d.kalurahan.toLowerCase().includes(searchQ)) ||
              (d.sanitasi && d.sanitasi.toLowerCase().includes(searchQ)) ||
              (d.saranaTik && d.saranaTik.toLowerCase().includes(searchQ)) ||
              (d.npsn && d.npsn.includes(searchQ))
            );
          }

          return mapped;
        }
      } catch (err) {
        console.warn('Gagal memuat data dari Supabase, beralih otomatis ke Local Fallback DB:', err);
      }
    }

    // Local Fallback: Membaca dari objek DB.sarpras di data.js
    let dataset = (typeof DB !== 'undefined' && DB.sarpras) ? [...DB.sarpras] : [];

    if (filters.kapanewon && filters.kapanewon !== 'all') {
      dataset = dataset.filter(d => d.kapanewon.toLowerCase().includes(filters.kapanewon.toLowerCase()));
    }

    if (normalizedDak !== 'all') {
      dataset = dataset.filter(d => {
        const dakVal = (d.dak || '').toLowerCase();
        if (normalizedDak === 'Data Belum Terisi') {
          return dakVal === 'data belum terisi' || dakVal.includes('belum terisi') || d.isDataUnfilled === true;
        }
        return dakVal === normalizedDak.toLowerCase();
      });
    }

    if (searchQ) {
      dataset = dataset.filter(d =>
        (d.nama && d.nama.toLowerCase().includes(searchQ)) ||
        (d.kapanewon && d.kapanewon.toLowerCase().includes(searchQ)) ||
        (d.kalurahan && d.kalurahan.toLowerCase().includes(searchQ)) ||
        (d.sanitasi && d.sanitasi.toLowerCase().includes(searchQ)) ||
        (d.saranaTik && d.saranaTik.toLowerCase().includes(searchQ)) ||
        (d.npsn && d.npsn.includes(searchQ))
      );
    }

    return dataset;
  }

  /**
   * Mengambil pemeringkatan usulan DAK Fisik
   */
  async fetchDakRanking() {
    if (this.config.isConfigured()) {
      try {
        const endpoint = `${this.config.url}/rest/v1/v_pemeringkatan_dak_prioritas?select=*`;
        const res = await fetch(endpoint, {
          headers: {
            'apikey': this.config.anonKey,
            'Authorization': `Bearer ${this.config.anonKey}`
          }
        });
        if (res.ok) return await res.json();
      } catch (e) {
        console.warn('Gagal mengambil pemeringkatan DAK dari cloud:', e);
      }
    }

    // Fallback: Urutkan DB.sarpras berdasarkan rusakBerat tertinggi
    if (typeof DB !== 'undefined' && DB.sarpras) {
      return [...DB.sarpras]
        .filter(s => (s.dak || '').toLowerCase().includes('prioritas'))
        .sort((a, b) => {
          const valA = parseInt(a.rusakBerat) || 0;
          const valB = parseInt(b.rusakBerat) || 0;
          return valB - valA;
        });
    }
    return [];
  }
}

// Inisialisasi global service instance
window.supabaseDataService = new SupabaseDataService();
