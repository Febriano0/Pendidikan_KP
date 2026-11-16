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
   * Mengambil data detail Sarpras untuk tabel sub3
   * @param {Object} filters { kapanewon, dakPrioritas, searchQuery }
   * @returns {Promise<Array>}
   */
  async fetchSarprasData(filters = {}) {
    // Jika Supabase terkonfigurasi, coba ambil dari view Supabase REST API
    if (this.config.isConfigured()) {
      try {
        let endpoint = `${this.config.url}/rest/v1/v_sarpras_sekolah_detail?select=*`;
        if (filters.kapanewon && filters.kapanewon !== 'all') {
          endpoint += `&kapanewon_id=eq.${encodeURIComponent(filters.kapanewon.toLowerCase())}`;
        }
        if (filters.dakPrioritas && filters.dakPrioritas !== 'all') {
          endpoint += `&status_dak=eq.${encodeURIComponent(filters.dakPrioritas)}`;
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
          return cloudData.map(item => ({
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
            isVerified: item.is_verified_complete
          }));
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

    if (filters.dakPrioritas && filters.dakPrioritas !== 'all') {
      dataset = dataset.filter(d => {
        if (filters.dakPrioritas === 'PRIORITAS_1') return (d.dak || '').includes('PRIORITAS 1');
        if (filters.dakPrioritas === 'PRIORITAS_2') return (d.dak || '').includes('PRIORITAS 2');
        if (filters.dakPrioritas === 'NORMAL') return (d.dak || '').includes('Normal');
        if (filters.dakPrioritas === 'BELUM_TERISI') return (d.dak || '').includes('Belum Terisi') || d.isDataUnfilled === true;
        return true;
      });
    }

    if (filters.searchQuery) {
      const q = filters.searchQuery.toLowerCase();
      dataset = dataset.filter(d =>
        (d.nama && d.nama.toLowerCase().includes(q)) ||
        (d.kapanewon && d.kapanewon.toLowerCase().includes(q)) ||
        (d.kalurahan && d.kalurahan.toLowerCase().includes(q)) ||
        (d.npsn && d.npsn.includes(q))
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
        .filter(s => (s.dak || '').includes('PRIORITAS'))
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
