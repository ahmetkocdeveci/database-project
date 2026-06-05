<script setup>
import { ref, computed, onMounted } from 'vue'

// ==========================================
// 1. DATA MODELS & SEED DATA (Mock Database)
// ==========================================

// Bolumler
const bolumler = ref([
  { id: 1, kod: 'YMU', ad: 'Yazılım Mühendisliği' },
  { id: 2, kod: 'ELM', ad: 'Elektrik Mühendisliği' },
  { id: 3, kod: 'MKM', ad: 'Makine Mühendisliği' },
  { id: 4, kod: 'MKT', ad: 'Mekatronik Mühendisliği' },
  { id: 5, kod: 'ESM', ad: 'Enerji Sistemleri Mühendisliği' }
])

// Oturumlar (Slots)
const oturumlar = ref([
  { id: 1, kod: 'OTR-1', tanim: 'Sabah-1', baslangic: '09:00', bitis: '10:00' },
  { id: 2, kod: 'OTR-2', tanim: 'Sabah-2', baslangic: '10:30', bitis: '11:30' },
  { id: 3, kod: 'OTR-3', tanim: 'Öğle', baslangic: '12:00', bitis: '13:00' },
  { id: 4, kod: 'OTR-4', tanim: 'Öğleden Sonra-1', baslangic: '13:45', bitis: '14:45' },
  { id: 5, kod: 'OTR-5', tanim: 'Öğleden Sonra-2', baslangic: '15:15', bitis: '16:30' }
])

// Derslikler (Classrooms)
const derslikler = ref([
  // Küçük Sınıflar (36)
  { id: 1, kod: '205', ad: 'Derslik 205 (Küçük)', kat: 2, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 2, kod: '206', ad: 'Derslik 206 (Küçük)', kat: 2, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 3, kod: '207', ad: 'Derslik 207 (Küçük)', kat: 2, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 4, kod: '208', ad: 'Derslik 208 (Küçük)', kat: 2, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 5, kod: '305', ad: 'Derslik 305 (Küçük)', kat: 3, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 6, kod: '306', ad: 'Derslik 306 (Küçük)', kat: 3, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 7, kod: '307', ad: 'Derslik 307 (Küçük)', kat: 3, kapasite: 36, tip: 'Sinif', aktif: true },
  { id: 8, kod: '308', ad: 'Derslik 308 (Küçük)', kat: 3, kapasite: 36, tip: 'Sinif', aktif: true },
  // Orta Sınıflar
  { id: 9, kod: '309', ad: 'Derslik 309 (Orta - 40)', kat: 3, kapasite: 40, tip: 'Sinif', aktif: true },
  { id: 10, kod: '311', ad: 'Derslik 311 (Orta - 50)', kat: 3, kapasite: 50, tip: 'Sinif', aktif: true },
  // Büyük Sınıflar (60)
  { id: 11, kod: '209', ad: 'Derslik 209 (Büyük)', kat: 2, kapasite: 60, tip: 'Amfi', aktif: true },
  { id: 12, kod: '210', ad: 'Derslik 210 (Büyük)', kat: 2, kapasite: 60, tip: 'Amfi', aktif: true },
  { id: 13, kod: '310', ad: 'Derslik 310 (Büyük)', kat: 3, kapasite: 60, tip: 'Amfi', aktif: true },
  { id: 14, kod: '409', ad: 'Derslik 409 (Büyük)', kat: 4, kapasite: 60, tip: 'Amfi', aktif: true },
  { id: 15, kod: '410', ad: 'Derslik 410 (Büyük)', kat: 4, kapasite: 60, tip: 'Amfi', aktif: true }
])

// Personel (Staff / Gözetmen Havuzu)
const personel = ref([
  // YMU (1-6)
  { id: 1, bolumId: 1, unvan: 'Prof. Dr.', ad: 'Ahmet', soyad: 'Koçdeveci', email: 'ahmet.kocdeveci@hfttf.edu.tr', aktif: true },
  { id: 2, bolumId: 1, unvan: 'Doç. Dr.', ad: 'Hakan', soyad: 'Işık', email: 'hakan.isik@hfttf.edu.tr', aktif: true },
  { id: 3, bolumId: 1, unvan: 'Dr. Öğr. Üyesi', ad: 'Merve', soyad: 'Taş', email: 'merve.tas@hfttf.edu.tr', aktif: true },
  { id: 4, bolumId: 1, unvan: 'Öğr. Gör.', ad: 'Sinan', soyad: 'Yalçın', email: 'sinan.yalcin@hfttf.edu.tr', aktif: true },
  { id: 5, bolumId: 1, unvan: 'Arş. Gör. Dr.', ad: 'Canan', soyad: 'Demir', email: 'canan.demir@hfttf.edu.tr', aktif: true },
  { id: 6, bolumId: 1, unvan: 'Arş. Gör.', ad: 'Uğur', soyad: 'Sarı', email: 'ugur.sari@hfttf.edu.tr', aktif: true },
  // ELM (7-10)
  { id: 7, bolumId: 2, unvan: 'Prof. Dr.', ad: 'Süleyman', soyad: 'Güneş', email: 'suleyman.gunes@hfttf.edu.tr', aktif: true },
  { id: 8, bolumId: 2, unvan: 'Dr. Öğr. Üyesi', ad: 'Bülent', soyad: 'Yıldırım', email: 'bulent.yildirim@hfttf.edu.tr', aktif: true },
  { id: 9, bolumId: 2, unvan: 'Öğr. Gör.', ad: 'Elif', soyad: 'Polat', email: 'elif.polat@hfttf.edu.tr', aktif: true },
  { id: 10, bolumId: 2, unvan: 'Arş. Gör.', ad: 'Oğuz', soyad: 'Şen', email: 'oguz.sen@hfttf.edu.tr', aktif: true },
  // MKM (11-14)
  { id: 11, bolumId: 3, unvan: 'Prof. Dr.', ad: 'Cemil', soyad: 'Yılmaz', email: 'cemil.yilmaz@hfttf.edu.tr', aktif: true },
  { id: 12, bolumId: 3, unvan: 'Doç. Dr.', ad: 'Zeki', soyad: 'Öztürk', email: 'zeki.ozturk@hfttf.edu.tr', aktif: true },
  { id: 13, bolumId: 3, unvan: 'Dr. Öğr. Üyesi', ad: 'Deniz', soyad: 'Aksoy', email: 'deniz.aksoy@hfttf.edu.tr', aktif: true },
  { id: 14, bolumId: 3, unvan: 'Arş. Gör.', ad: 'Mustafa', soyad: 'Kaya', email: 'mustafa.kaya@hfttf.edu.tr', aktif: true },
  // MKT (15-17)
  { id: 15, bolumId: 4, unvan: 'Prof. Dr.', ad: 'Murat', soyad: 'Çelik', email: 'murat.celik@hfttf.edu.tr', aktif: true },
  { id: 16, bolumId: 4, unvan: 'Dr. Öğr. Üyesi', ad: 'Selin', soyad: 'Köse', email: 'selin.kose@hfttf.edu.tr', aktif: true },
  { id: 17, bolumId: 4, unvan: 'Arş. Gör.', ad: 'Fatih', soyad: 'Aydın', email: 'fatih.aydin@hfttf.edu.tr', aktif: true },
  // ESM (18-20)
  { id: 18, bolumId: 5, unvan: 'Prof. Dr.', ad: 'Güler', soyad: 'Arslan', email: 'guler.arslan@hfttf.edu.tr', aktif: true },
  { id: 19, bolumId: 5, unvan: 'Öğr. Gör. Dr.', ad: 'Kemal', soyad: 'Yurt', email: 'kemal.yurt@hfttf.edu.tr', aktif: true },
  { id: 20, bolumId: 5, unvan: 'Arş. Gör.', ad: 'Ebru', soyad: 'Doğan', email: 'ebru.dogan@hfttf.edu.tr', aktif: true }
])

// Personel Mazeret / Durum
const personelDurum = ref([
  { id: 1, personelId: 1, tarih: '2026-06-10', oturumId: null, mazeretTuru: 'İzinli', uygun: false },
  { id: 2, personelId: 6, tarih: '2026-06-11', oturumId: 1, mazeretTuru: 'Danışmanlık Saati', uygun: false }
])

// Dersler (Yarıyıl ve Kontenjan Bilgisi)
const dersler = ref([
  // YMU
  { id: 1, bolumId: 1, dersKodu: 'YMU 101', ad: 'Algoritma ve Programlama I', dersTuru: 'Zorunlu', ogrenciSayisi: 60, yariyil: 1 },
  { id: 2, bolumId: 1, dersKodu: 'YMU 201', ad: 'Nesne Yönelimli Programlama', dersTuru: 'Zorunlu', ogrenciSayisi: 80, yariyil: 3 },
  { id: 3, bolumId: 1, dersKodu: 'YMU 301', ad: 'Yazılım Tasarımı ve Mimarisi', dersTuru: 'Zorunlu', ogrenciSayisi: 150, yariyil: 5 },
  { id: 4, bolumId: 1, dersKodu: 'YMU 401', ad: 'Bulut Bilişim Teknolojileri', dersTuru: 'Zorunlu', ogrenciSayisi: 50, yariyil: 7 },
  { id: 5, bolumId: 1, dersKodu: 'YMU 102', ad: 'Algoritma ve Programlama II', dersTuru: 'Zorunlu', ogrenciSayisi: 60, yariyil: 2 },
  { id: 6, bolumId: 1, dersKodu: 'YZM 2126', ad: 'Veritabanı Sistemlerine Giriş', dersTuru: 'Zorunlu', ogrenciSayisi: 150, yariyil: 4 },
  { id: 7, bolumId: 1, dersKodu: 'YMU 302', ad: 'Web Uygulama Geliştirme', dersTuru: 'Zorunlu', ogrenciSayisi: 80, yariyil: 6 },
  { id: 8, bolumId: 1, dersKodu: 'YMU 402', ad: 'Yazılım Kalite Güvencesi ve Test', dersTuru: 'Zorunlu', ogrenciSayisi: 50, yariyil: 8 },
  { id: 9, bolumId: 1, dersKodu: 'YMU 451', ad: 'Yapay Öğrenmeye Giriş', dersTuru: 'Seçmeli', ogrenciSayisi: 36, yariyil: 7 },
  // ELM
  { id: 10, bolumId: 2, dersKodu: 'ELM 101', ad: 'Devre Analizi I', dersTuru: 'Zorunlu', ogrenciSayisi: 150, yariyil: 1 },
  { id: 11, bolumId: 2, dersKodu: 'ELM 201', ad: 'Elektromanyetik Alan Teorisi', dersTuru: 'Zorunlu', ogrenciSayisi: 60, yariyil: 3 },
  { id: 12, bolumId: 2, dersKodu: 'ELM 301', ad: 'Sinyaller ve Sistemler', dersTuru: 'Zorunlu', ogrenciSayisi: 80, yariyil: 5 },
  // MKM
  { id: 13, bolumId: 3, dersKodu: 'MKM 101', ad: 'Teknik Resim', dersTuru: 'Zorunlu', ogrenciSayisi: 60, yariyil: 1 },
  { id: 14, bolumId: 3, dersKodu: 'MKM 201', ad: 'Statik', dersTuru: 'Zorunlu', ogrenciSayisi: 80, yariyil: 3 },
  { id: 15, bolumId: 3, dersKodu: 'MKM 301', ad: 'Akışkanlar Mekaniği I', dersTuru: 'Zorunlu', ogrenciSayisi: 150, yariyil: 5 }
])

// Sinavlar
const sinavlar = ref([
  { id: 1, dersId: 2, tarih: '2026-06-10', oturumId: 1, durum: 'Planlandı' },
  { id: 2, dersId: 3, tarih: '2026-06-10', oturumId: 3, durum: 'Planlandı' },
  { id: 3, dersId: 6, tarih: '2026-06-11', oturumId: 1, durum: 'Planlandı' }
])

// Sinav_Salonlari (Ara Tablo)
const sinavSalonlari = ref([
  // YMU 201 (id: 1, 80 students) -> Derslik 209 (id 11, cap 60), Derslik 205 (id 1, cap 36)
  { id: 1, sinavId: 1, derslikId: 11, oturumId: 1, tarih: '2026-06-10' },
  { id: 2, sinavId: 1, derslikId: 1, oturumId: 1, tarih: '2026-06-10' },
  // YMU 301 (id: 2, 150 students) -> Derslik 210 (id 12, cap 60), Derslik 310 (id 13, cap 60), Derslik 206 (id 2, cap 36)
  { id: 3, sinavId: 2, derslikId: 12, oturumId: 3, tarih: '2026-06-10' },
  { id: 4, sinavId: 2, derslikId: 13, oturumId: 3, tarih: '2026-06-10' },
  { id: 5, sinavId: 2, derslikId: 2, oturumId: 3, tarih: '2026-06-10' }
])

// Gozetmen_Atamalari
const gozetmenAtamalari = ref([
  // YMU 201 -> Hakan Işık (id 2), Merve Taş (id 3)
  { id: 1, sinavSalonId: 1, personelId: 2 },
  { id: 2, sinavSalonId: 2, personelId: 3 }
])

// Sistem Logları (Ek İster 2)
const sistemLoglar = ref([
  { id: 1, tablo: 'Sinavlar', islemTuru: 'INSERT', kayitId: 1, eskiDeger: null, yeniDeger: 'DersID: 2, Tarih: 2026-06-10, OturumID: 1', kullanici: 'App_Admin', islemTarihi: '2026-05-21 14:22:05', aciklama: 'Nesne Yönelimli Programlama sınavı oluşturuldu.' },
  { id: 2, tablo: 'Sinav_Salonlari', islemTuru: 'INSERT', kayitId: 1, eskiDeger: null, yeniDeger: 'SinavID: 1, DerslikID: 11 & 1', kullanici: 'App_Admin', islemTarihi: '2026-05-21 14:23:44', aciklama: 'YMU 201 sınavına 209 ve 205 salonları atandı.' }
])

// ==========================================
// 2. STATE MANAGEMENT & AUTHENTICATION
// ==========================================
const currentRole = ref('admin') // 'admin' veya 'viewer' (App_Admin / App_Viewer)
const isLoggedIn = ref(false)
const loginUser = ref('App_Admin')
const loginPass = ref('Admin@2025!Secure')
const loginError = ref(false)

const activePage = ref('dashboard')
const sidebarOpen = ref(false)
const showToastMsg = ref('')
const toastActive = ref(false)

// Modals
const modalActive = ref({
  sinav: false,
  ders: false,
  derslik: false,
  personel: false,
  gozetmenManuel: false
})

// Hydration loading state
const isHydrated = ref(false)

// Manuel Gözetmen Atama State'leri
const selectedSalonForManual = ref(null)
const manuelGozetmenError = ref('')
const manuelGozetmenSuccess = ref('')

// Yeni Kayıt Form Değerleri
const formSinav = ref({ dersId: '', tarih: '2026-06-10', oturumId: '' })
const formDers = ref({ dersKodu: '', bolumId: '', ad: '', yariyil: 1, ogrenciSayisi: 60, dersTuru: 'Zorunlu' })
const formDerslik = ref({ kod: '', ad: '', kat: 0, kapasite: 36, tip: 'Sinif' })
const formPersonel = ref({ unvan: 'Prof. Dr.', bolumId: '', ad: '', soyad: '', email: '' })

// Sınav Hata / Uyarı Mesajları
const sinavError = ref('')
const sinavSuccess = ref('')

// Akıllı Salon Hesaplama (Modül 2) Formu
const hesaplaDersId = ref('')
const hesaplaTarih = ref('2026-06-10')
const hesaplaOturumId = ref('')
const hesaplaSonuc = ref(null)

// Search Filter
const searchQuery = ref('')

// ==========================================
// 3. CORE LOGIC (SQL FUNCTIONS / SP EMULATORS)
// ==========================================

// UDF: fn_PersonelMusaitMi
function fn_PersonelMusaitMi(personelId, tarih, oturumId) {
  // 1. Mazeret Kontrolü
  const mazeret = personelDurum.value.find(d => 
    d.personelId === personelId && 
    d.tarih === tarih && 
    !d.uygun && 
    (d.oturumId === null || d.oturumId === oturumId)
  )
  if (mazeret) return false

  // 2. Başka atama kontrolü
  const atama = gozetmenAtamalari.value.find(ga => {
    const ss = sinavSalonlari.value.find(s => s.id === ga.sinavSalonId)
    return ss && ss.tarih === tarih && ss.oturumId === oturumId && ga.personelId === personelId
  })
  if (atama) return false

  // 3. Bir günde en fazla 4 oturumda görev alabilir kontrolü (Kriter 6)
  const gunlukGorevler = gozetmenAtamalari.value.filter(ga => {
    const ss = sinavSalonlari.value.find(s => s.id === ga.sinavSalonId)
    return ss && ss.tarih === tarih && ga.personelId === personelId
  })
  if (gunlukGorevler.length >= 4) return false

  return true
}

// UDF: fn_ArkaArkaOturumSayisi
function fn_ArkaArkaOturumSayisi(personelId, tarih, oturumId) {
  let sayac = 0
  let targetOturum = oturumId - 1 // Hedef oturumun bir eksiğinden geriye doğru say (İndeks düzeltmesi!)
  
  while (targetOturum > 0) {
    const atandi = gozetmenAtamalari.value.some(ga => {
      const ss = sinavSalonlari.value.find(s => s.id === ga.sinavSalonId)
      return ss && ss.tarih === tarih && ss.oturumId === targetOturum && ga.personelId === personelId
    })
    if (atandi) {
      sayac++
      targetOturum--
    } else {
      break
    }
  }
  return sayac
}

// UDF: fn_GozetmenYukPuani
function fn_GozetmenYukPuani(personelId) {
  return gozetmenAtamalari.value.filter(ga => ga.personelId === personelId).length
}

// SP: sp_SinavOlusturVeAta (MODÜL 2 - AKILLI SALON HESAPLAMA DA DAHİL)
function sp_SinavOlusturVeAta(dersId, tarih, oturumId) {
  sinavError.value = ''
  sinavSuccess.value = ''

  const ders = dersler.value.find(d => d.id === parseInt(dersId))
  if (!ders) {
    sinavError.value = 'Hata: Ders bulunamadı.'
    return false
  }

  // 1. Dönem Çakışması Kontrolü (İŞ KURALI A.1 - Kriter 1)
  // Aynı yarıyılda yer alan zorunlu derslerin sınavları aynı oturuma konulamaz.
  const cakisanSinav = sinavlar.value.find(s => {
    if (s.tarih !== tarih || s.oturumId !== parseInt(oturumId) || s.durum === 'İptal') return false
    const d = dersler.value.find(x => x.id === s.dersId)
    return d && d.bolumId === ders.bolumId && d.yariyil === ders.yariyil && d.dersTuru === 'Zorunlu' && ders.dersTuru === 'Zorunlu'
  })

  if (cakisanSinav) {
    const cakisanDers = dersler.value.find(x => x.id === cakisanSinav.dersId)
    sinavError.value = `ROLLBACK TETİKLENDİ: Dönem Çakışması! Aynı yarıyıldaki zorunlu "${cakisanDers.dersKodu}" dersinin sınavı bu oturumda zaten planlanmış.`
    
    // Log Hatası
    logEkle('Sinavlar', 'ROLLBACK', null, null, `Çakışma Engellendi: ${ders.dersKodu} -> ${cakisanDers.dersKodu}`, 'Sistem çakışmayı önledi ve işlemi geri aldı.')
    return false
  }

  // 2. Günlük Sınav Limiti Kontrolü (İŞ KURALI A.2 - Kriter 2 - Kısım 1)
  // Bir günde aynı yarıyıla ait en fazla 2 sınav planlanabilir.
  const gunlukSinavlar = sinavlar.value.filter(s => {
    if (s.tarih !== tarih || s.durum === 'İptal') return false
    const d = dersler.value.find(x => x.id === s.dersId)
    return d && d.bolumId === ders.bolumId && d.yariyil === ders.yariyil && d.dersTuru === 'Zorunlu'
  })

  if (gunlukSinavlar.length >= 2 && ders.dersTuru === 'Zorunlu') {
    sinavError.value = `ROLLBACK TETİKLENDİ: Bir yarıyıla ait bir günde en fazla 2 sınav yapılabilir! (Kriter 2 İhlali)`
    logEkle('Sinavlar', 'ROLLBACK', null, null, `Günlük Sınav Sınırı: ${ders.dersKodu}`, 'Sistem günlük sınav limitini aşan işlemi geri aldı.')
    return false
  }

  // 3. Oturum Boşluğu Kontrolü (Kriter 2 - Kısım 2)
  // Aynı gün planlanan iki sınav arasında en az bir oturum boşluk olmalıdır.
  if (gunlukSinavlar.length === 1 && ders.dersTuru === 'Zorunlu') {
    const digerSinav = gunlukSinavlar[0]
    if (Math.abs(parseInt(oturumId) - digerSinav.oturumId) < 2) {
      sinavError.value = `ROLLBACK TETİKLENDİ: Aynı gün yapılan iki sınav arasında en az bir oturum boşluk olmalıdır! (Ardışık Sınav Yasağı)`
      logEkle('Sinavlar', 'ROLLBACK', null, null, `Ardışık Sınav Engeli: ${ders.dersKodu}`, 'Sistem ardışık sınav yasağını ihlal eden işlemi geri aldı.')
      return false
    }
  }

  // 4. AKILLI SALON HESAPLAMA (MODÜL 2)
  // En verimli salon kombinasyonu, mümkünse aynı katta
  const bosSalonlar = derslikler.value
    .filter(d => d.aktif)
    .filter(d => {
      // Bu saatte başka sınav var mı?
      return !sinavSalonlari.value.some(ss => ss.tarih === tarih && ss.oturumId === parseInt(oturumId) && ss.derslikId === d.id)
    })
    .sort((a, b) => b.kapasite - a.kapasite) // Büyük amfiler önce

  if (bosSalonlar.length === 0) {
    sinavError.value = 'Hata: Bu zaman diliminde boş salon kalmadı!'
    return false
  }

  let kalanKapasite = ders.ogrenciSayisi
  const secilenSalonlar = []
  
  // Önce en büyük boş salonları seçerek ilerle (Açgözlü Yaklaşım - Greedy)
  for (const salon of bosSalonlar) {
    if (kalanKapasite <= 0) break
    secilenSalonlar.push(salon)
    kalanKapasite -= salon.kapasite
  }

  if (kalanKapasite > 0) {
    sinavError.value = `Hata: Yetersiz Salon Kapasitesi! Mevcut tüm boş salonlar yetmiyor (Eksik kapasite: ${kalanKapasite}).`
    return false
  }

  // Sınav & Salonları Ekle (T-SQL Transaction Taklidi)
  const yeniSinavId = sinavlar.value.length + 1
  sinavlar.value.push({
    id: yeniSinavId,
    dersId: ders.id,
    tarih: tarih,
    oturumId: parseInt(oturumId),
    durum: 'Planlandı'
  })

  // Salon Atamalarını Yap
  secilenSalonlar.forEach(s => {
    sinavSalonlari.value.push({
      id: sinavSalonlari.value.length + 1,
      sinavId: yeniSinavId,
      derslikId: s.id,
      oturumId: parseInt(oturumId),
      tarih: tarih
    })
  })

  // Log At
  logEkle('Sinavlar', 'INSERT', yeniSinavId, null, `Ders: ${ders.dersKodu}, Salonlar: ${secilenSalonlar.map(s => s.kod).join(', ')}`, 'Yeni sınav ve akıllı salon atamaları başarıyla yapıldı.')

  sinavSuccess.value = `Başarılı: Sınav oluşturuldu ve ${secilenSalonlar.length} salon (${secilenSalonlar.map(s => s.kod).join(', ')}) akıllıca atandı!`
  
  // Dashboard ve listeleri yenile
  loadDashboardStats()
  return true
}

// SP: sp_GozetmenAta (MODÜL 3 - HAVUZ SİSTEMİ)
function sp_GozetmenAta(sinavId) {
  const sinav = sinavlar.value.find(s => s.id === sinavId)
  if (!sinav) return 'Sınav bulunamadı.'

  const ders = dersler.value.find(d => d.id === sinav.dersId)
  const salonlar = sinavSalonlari.value.filter(ss => ss.sinavId === sinavId)

  if (salonlar.length === 0) return 'Önce bu sınava salon atamalısınız.'

  let atananSayisi = 0

  salonlar.forEach(ss => {
    // Bu salona zaten gözetmen atanmış mı?
    const zatenAtanmis = gozetmenAtamalari.value.some(ga => ga.sinavSalonId === ss.id)
    if (zatenAtanmis) return

    // 1. Uygun Gözetmen Havuzunu Oluştur
    // Mazereti olmayan ve o saatte boş olan tüm personeller
    const uygunAdaylar = personel.value
      .filter(p => p.aktif)
      .filter(p => fn_PersonelMusaitMi(p.id, sinav.tarih, sinav.oturumId))
      // Arka arkaya 3 oturum kuralı: Bu oturum atanırsa 3'ü geçmemeli
      .filter(p => fn_ArkaArkaOturumSayisi(p.id, sinav.tarih, sinav.oturumId) < 3)

    if (uygunAdaylar.length === 0) return

    // 2. Sıralama & Önceliklendirme
    // KURAL: Öncelik kendi bölüm hocası, sonra ortak havuz. 
    // ADİL DAĞITIM: Görev yükü (YukPuani) en az olan hoca önce gelir.
    const adayListesi = uygunAdaylar.map(p => ({
      p,
      kendiBolumu: p.bolumId === ders.bolumId,
      yuk: fn_GozetmenYukPuani(p.id)
    })).sort((a, b) => {
      if (a.kendiBolumu !== b.kendiBolumu) {
        return a.kendiBolumu ? -1 : 1 // Önce kendi bölümü
      }
      return a.yuk - b.yuk // Yükü az olan önce
    })

    if (adayListesi.length > 0) {
      const enUygun = adayListesi[0].p
      gozetmenAtamalari.value.push({
        id: gozetmenAtamalari.value.length + 1,
        sinavSalonId: ss.id,
        personelId: enUygun.id
      })
      atananSayisi++

      logEkle('Gozetmen_Atamalari', 'INSERT', gozetmenAtamalari.value.length, null, `Salon: ${derslikler.value.find(d => d.id === ss.derslikId).kod} -> Gözetmen: ${enUygun.ad} ${enUygun.soyad}`, 'Havuz sisteminden en uygun gözetmen adil yük dağılımına göre atandı.')
    }
  })

  triggerToast(`Başarılı: ${atananSayisi} gözetmen başarıyla atandı!`)
  loadDashboardStats()
}

// ==========================================
// MANUEL GÖZETMEN ATAMA & KURAL KONTROLLERİ (TRIGGER SİMÜLASYONU)
// ==========================================

function openManuelGozetmenModal(sinav, salon) {
  selectedSalonForManual.value = {
    sinavId: sinav.sinavId,
    dersKod: sinav.dersKod,
    dersAd: sinav.dersAd,
    tarih: sinav.tarih,
    oturumId: sinavlar.value.find(x => x.id === sinav.sinavId)?.oturumId,
    salonId: salon.salonId,
    salonKod: salon.salonKod,
    gozetmenId: salon.gozetmenId
  }
  manuelGozetmenError.value = ''
  manuelGozetmenSuccess.value = ''
  modalActive.value.gozetmenManuel = true
}

function getPersonelStatusDetails(personelId, tarih, oturumId) {
  // 1. Mazeret Kontrolü (trg_GozetmenAtama_KuralKontrol - fn_PersonelMusaitMi)
  const mazeret = personelDurum.value.find(d => 
    d.personelId === personelId && 
    d.tarih === tarih && 
    !d.uygun && 
    (d.oturumId === null || d.oturumId === oturumId)
  )
  if (mazeret) {
    return {
      status: 'mazeret',
      text: `Mazeretli (${mazeret.mazeretTuru})`,
      class: 'chip-orange',
      allowed: false
    }
  }

  // 2. Zaman Çakışması Kontrolü (Aynı saatte başka salonda görevli mi?)
  const cakisma = gozetmenAtamalari.value.find(ga => {
    const ss = sinavSalonlari.value.find(s => s.id === ga.sinavSalonId)
    // Şu an atadığımız salon haricindeki diğer salonlardaki çakışmaya bakılır
    return ss && ss.id !== selectedSalonForManual.value?.salonId && ss.tarih === tarih && ss.oturumId === oturumId && ga.personelId === personelId
  })
  if (cakisma) {
    const ss = sinavSalonlari.value.find(s => s.id === cakisma.sinavSalonId)
    const sinav = sinavlar.value.find(x => x.id === ss.sinavId)
    const ders = dersler.value.find(x => x.id === sinav?.dersId)
    return {
      status: 'clash',
      text: `Çakışma (${ders ? ders.dersKodu : 'Sınav'} - ${derslikler.value.find(d => d.id === ss.derslikId)?.kod})`,
      class: 'chip-red',
      allowed: false
    }
  }

  // 3. Arka arkaya 3 oturum kuralı (fn_ArkaArkaOturumSayisi >= 3)
  const arkaArkaCount = fn_ArkaArkaOturumSayisi(personelId, tarih, oturumId)
  if (arkaArkaCount >= 3) {
    return {
      status: 'consecutive',
      text: `Arka Arkaya Görev Sınırı (Şu an: ${arkaArkaCount})`,
      class: 'chip-orange',
      allowed: false
    }
  }

  // 4. Günlük en fazla 4 oturum limiti (Kriter 6)
  const gunlukGorevler = gozetmenAtamalari.value.filter(ga => {
    const ss = sinavSalonlari.value.find(s => s.id === ga.sinavSalonId)
    return ss && ss.tarih === tarih && ga.personelId === personelId
  })
  if (gunlukGorevler.length >= 4) {
    return {
      status: 'limit',
      text: 'Günlük 4 Görev Limiti Aşıldı!',
      class: 'chip-orange',
      allowed: false
    }
  }

  return {
    status: 'ok',
    text: 'Müsait',
    class: 'chip-green',
    allowed: true
  }
}

function sp_GozetmenManuelAta(personelId) {
  manuelGozetmenError.value = ''
  manuelGozetmenSuccess.value = ''

  const salon = selectedSalonForManual.value
  if (!salon) return

  const p = personel.value.find(x => x.id === personelId)
  if (!p) return

  // Kural kontrollerini çalıştır (T-SQL Trigger Simülasyonu)
  const status = getPersonelStatusDetails(p.id, salon.tarih, salon.oturumId)

  if (!status.allowed) {
    manuelGozetmenError.value = `ROLLBACK TETİKLENDİ: Gözetmen Atama Kural İhlali! ${p.unvan} ${p.ad} ${p.soyad} bu salon için uygun değil. Gerekçe: ${status.text}`
    
    // Veritabanı loglarına ROLLBACK işleme
    logEkle('Gozetmen_Atamalari', 'ROLLBACK', null, null, `Manuel Atama Engellendi: Salon ${salon.salonKod} -> ${p.ad} ${p.soyad}`, `Gözetmen tetikleyicisi (trg_GozetmenAtama_KuralKontrol) kısıt ihlali tespit etti ve işlemi geri aldı: ${status.text}`)
    return
  }

  // Atamayı yap / güncelle
  const mevcutAtamaIndex = gozetmenAtamalari.value.findIndex(ga => ga.sinavSalonId === salon.salonId)
  
  if (mevcutAtamaIndex !== -1) {
    const eskiPersId = gozetmenAtamalari.value[mevcutAtamaIndex].personelId
    const eskiPers = personel.value.find(x => x.id === eskiPersId)
    gozetmenAtamalari.value[mevcutAtamaIndex].personelId = p.id

    logEkle('Gozetmen_Atamalari', 'UPDATE', gozetmenAtamalari.value[mevcutAtamaIndex].id, `Gözetmen: ${eskiPers?.ad} ${eskiPers?.soyad}`, `Gözetmen: ${p.ad} ${p.soyad}`, `Salon ${salon.salonKod} gözetmeni manuel değiştirildi.`)
  } else {
    const yeniId = gozetmenAtamalari.value.length + 1
    gozetmenAtamalari.value.push({
      id: yeniId,
      sinavSalonId: salon.salonId,
      personelId: p.id
    })

    logEkle('Gozetmen_Atamalari', 'INSERT', yeniId, null, `Salon: ${salon.salonKod} -> Gözetmen: ${p.ad} ${p.soyad}`, 'Gözetmen manuel atandı.')
  }

  manuelGozetmenSuccess.value = `Başarılı: ${p.unvan} ${p.ad} ${p.soyad} gözetmeni ${salon.salonKod} salonuna manuel olarak atandı!`
  triggerToast(`Gözetmen başarıyla manuel atandı: ${p.ad} ${p.soyad}`)
  loadDashboardStats()

  setTimeout(() => {
    modalActive.value.gozetmenManuel = false
  }, 1200)
}

function gozetmenTemizle(salonId) {
  const index = gozetmenAtamalari.value.findIndex(ga => ga.sinavSalonId === salonId)
  if (index !== -1) {
    const ga = gozetmenAtamalari.value[index]
    const p = personel.value.find(x => x.id === ga.personelId)
    gozetmenAtamalari.value.splice(index, 1)

    logEkle('Gozetmen_Atamalari', 'DELETE', ga.id, `Gözetmen: ${p ? p.ad + ' ' + p.soyad : ga.personelId}`, null, 'Sınav salonundan gözetmen kaldırıldı.')
    triggerToast('Gözetmen ataması kaldırıldı.')
    loadDashboardStats()
  }
}

function saveToLocalStorage() {
  if (process.client) {
    localStorage.setItem('stys_sinavlar', JSON.stringify(sinavlar.value))
    localStorage.setItem('stys_sinav_salonlari', JSON.stringify(sinavSalonlari.value))
    localStorage.setItem('stys_gozetmen_atamalari', JSON.stringify(gozetmenAtamalari.value))
    localStorage.setItem('stys_dersler', JSON.stringify(dersler.value))
    localStorage.setItem('stys_derslikler', JSON.stringify(derslikler.value))
    localStorage.setItem('stys_personel', JSON.stringify(personel.value))
    localStorage.setItem('stys_personel_durum', JSON.stringify(personelDurum.value))
    localStorage.setItem('stys_sistem_loglar', JSON.stringify(sistemLoglar.value))
  }
}

// Log Ekleme Fonksiyonu (Ek İster 2)
function logEkle(tablo, islemTuru, kayitId, eskiDeger, yeniDeger, aciklama) {
  sistemLoglar.value.unshift({
    id: sistemLoglar.value.length + 1,
    tablo,
    islemTuru,
    kayitId,
    eskiDeger,
    yeniDeger,
    kullanici: currentRole.value === 'admin' ? 'App_Admin' : 'App_Viewer',
    islemTarihi: new Date().toISOString().replace('T', ' ').substring(0, 19),
    aciklama
  })
  saveToLocalStorage()
}

// Backup Database (Ek İster 3.1)
function sp_VeritabaniYedekle() {
  triggerToast('💾 BACKUP DATABASE [SinavTakvimDB] çalıştırılıyor...')
  setTimeout(() => {
    logEkle('Database', 'BACKUP', null, null, 'SinavTakvimDB_FullBackup.bak', 'C:\\Yedekler klasörüne veritabanı yedeği alındı.')
    triggerToast('✅ Yedek Dosyası Başarıyla Oluşturuldu: C:\\Yedekler\\SinavTakvimDB_FullBackup.bak')
  }, 1500)
}

// ==========================================
// 4. COMPUTED & REPORTING (VIEWS)
// ==========================================

// VIEW 1: vw_SinavProgrami
const vw_SinavProgrami = computed(() => {
  return sinavlar.value.map(s => {
    const ders = dersler.value.find(d => d.id === s.dersId)
    const bolum = bolumler.value.find(b => b.id === ders?.bolumId)
    const oturum = oturumlar.value.find(o => o.id === s.oturumId)
    
    // Salonlar
    const salonlarList = sinavSalonlari.value
      .filter(ss => ss.sinavId === s.id)
      .map(ss => {
        const d = derslikler.value.find(dl => dl.id === ss.derslikId)
        // Gözetmen
        const gozetmen = gozetmenAtamalari.value.find(ga => ga.sinavSalonId === ss.id)
        const pers = personel.value.find(p => p.id === gozetmen?.personelId)
        return {
          salonId: ss.id,
          derslikId: ss.derslikId,
          salonKod: d?.kod || '',
          gozetmen: pers ? `${pers.unvan} ${pers.ad} ${pers.soyad}` : 'Atanmadı',
          gozetmenId: pers ? pers.id : null,
          kapasite: d?.kapasite || 0
        }
      })

    return {
      sinavId: s.id,
      tarih: s.tarih,
      oturumKod: oturum?.kod || '',
      oturumTanim: oturum?.tanim || '',
      bolumKod: bolum?.kod || '',
      bolumAd: bolum?.ad || '',
      dersKod: ders?.dersKodu || '',
      dersAd: ders?.ad || '',
      yariyil: ders?.yariyil || '',
      kontenjan: ders?.ogrenciSayisi || 0,
      durum: s.durum,
      salonlar: salonlarList
    }
  }).filter(s => {
    if (!searchQuery.value) return true
    const q = searchQuery.value.toLowerCase()
    return s.dersAd.toLowerCase().includes(q) || 
           s.dersKod.toLowerCase().includes(q) || 
           s.bolumAd.toLowerCase().includes(q)
  })
})

// VIEW 2: vw_GozetmenYukAnalizi
const vw_GozetmenYukAnalizi = computed(() => {
  return personel.value.map(p => {
    const b = bolumler.value.find(bol => bol.id === p.bolumId)
    const gorevleri = gozetmenAtamalari.value.filter(ga => ga.personelId === p.id)
    return {
      personelId: p.id,
      unvan: p.unvan,
      ad: p.ad,
      soyad: p.soyad,
      bolumKod: b?.kod || '',
      toplamGorev: gorevleri.length,
      toplamSaat: (gorevleri.length * 1.5).toFixed(1) // Her oturum 1.5 saat
    }
  }).sort((a, b) => b.toplamGorev - a.toplamGorev)
})

// VIEW 3: vw_DerslikDoluluk
const vw_DerslikDoluluk = computed(() => {
  return derslikler.value.map(dl => {
    const atamalar = sinavSalonlari.value.filter(ss => ss.derslikId === dl.id)
    return {
      derslikId: dl.id,
      kod: dl.kod,
      ad: dl.ad,
      kapasite: dl.kapasite,
      tip: dl.tip,
      kat: dl.kat,
      dolulukOrani: atamalar.length > 0 ? 'Dolu' : 'Boş',
      toplamSinav: atamalar.length
    }
  })
})

// VIEW 4: vw_DakilismaRaporu (Bölüm Yarıyıl Çakışmaları)
const vw_DakilismaRaporu = computed(() => {
  const cakismalar = []
  
  // Tüm sınav kombinasyonlarını karşılaştır
  for (let i = 0; i < sinavlar.value.length; i++) {
    for (let j = i + 1; j < sinavlar.value.length; j++) {
      const s1 = sinavlar.value[i]
      const s2 = sinavlar.value[j]
      
      if (s1.tarih === s2.tarih && s1.oturumId === s2.oturumId && s1.durum !== 'İptal' && s2.durum !== 'İptal') {
        const d1 = dersler.value.find(d => d.id === s1.dersId)
        const d2 = dersler.value.find(d => d.id === s2.dersId)
        
        if (d1 && d2 && d1.bolumId === d2.bolumId && d1.yariyil === d2.yariyil && d1.dersTuru === 'Zorunlu' && d2.dersTuru === 'Zorunlu') {
          cakismalar.push({
            tarih: s1.tarih,
            oturum: oturumlar.value.find(o => o.id === s1.oturumId)?.tanim,
            bolum: bolumler.value.find(b => b.id === d1.bolumId)?.ad,
            ders1: `${d1.dersKodu} - ${d1.ad}`,
            ders2: `${d2.dersKodu} - ${d2.ad}`,
            uyari: 'KRİTİK ÇAKIŞMA: Aynı bölüm ve yarıyıldaki iki zorunlu ders aynı oturumda!'
          })
        }
      }
    }
  }
  return cakismalar
})

// VIEW 5: vw_GunlukSinavYogunluk (Aynı günde 2+ sınav kontrolü)
const vw_GunlukSinavYogunluk = computed(() => {
  const yogunluklar = []
  
  // Tarih, Yarıyıl ve Bölüm bazlı sınavları grupla
  const gruplar = {}
  sinavlar.value.forEach(s => {
    if (s.durum === 'İptal') return
    const d = dersler.value.find(x => x.id === s.dersId)
    if (!d || d.dersTuru !== 'Zorunlu') return
    
    const key = `${s.tarih}_${d.bolumId}_${d.yariyil}`
    if (!gruplar[key]) {
      gruplar[key] = {
        tarih: s.tarih,
        bolumAd: bolumler.value.find(b => b.id === d.bolumId)?.ad,
        yariyil: d.yariyil,
        sinavlar: []
      }
    }
    gruplar[key].sinavlar.push(d.ad)
  })

  Object.values(gruplar).forEach(g => {
    if (g.sinavlar.length > 2) {
      yogunluklar.push({
        tarih: g.tarih,
        bolumAd: g.bolumAd,
        yariyil: g.yariyil,
        sinavSayisi: g.sinavlar.length,
        dersler: g.sinavlar.join(', '),
        uyari: '⚠️ UYARI: Bir günde 2\'den fazla sınav planlandı!'
      })
    }
  })

  return yogunluklar
})

// ==========================================
// 5. INTERACTIVE PAGE LOGIC
// ==========================================

// Dashboard Sayacı
const statSinav = ref(0)
const statDerslik = ref(0)
const statPersonel = ref(0)
const statCakisma = ref(0)

function loadDashboardStats() {
  statSinav.value = sinavlar.value.filter(s => s.durum !== 'İptal').length
  statDerslik.value = derslikler.value.filter(d => d.aktif).length
  statPersonel.value = personel.value.filter(p => p.aktif).length
  statCakisma.value = vw_DakilismaRaporu.value.length
}

function login() {
  loginError.value = false
  if (loginUser.value === 'App_Admin' && loginPass.value === 'Admin@2025!Secure') {
    currentRole.value = 'admin'
    isLoggedIn.value = true
    if (process.client) {
      localStorage.setItem('stys_is_logged_in', 'true')
      localStorage.setItem('stys_current_role', 'admin')
    }
    loadDashboardStats()
    triggerToast('Başarıyla yönetici girişi yapıldı (Tam Yetki).')
  } else if (loginUser.value === 'App_Viewer' && loginPass.value === 'Viewer@2025!ReadOnly') {
    currentRole.value = 'viewer'
    isLoggedIn.value = true
    if (process.client) {
      localStorage.setItem('stys_is_logged_in', 'true')
      localStorage.setItem('stys_current_role', 'viewer')
    }
    loadDashboardStats()
    triggerToast('Gözetmen girişi yapıldı (Sadece Okuma Yetkisi).')
  } else {
    loginError.value = true
  }
}

function logout() {
  isLoggedIn.value = false
  loginUser.value = ''
  loginPass.value = ''
  if (process.client) {
    localStorage.removeItem('stys_is_logged_in')
    localStorage.removeItem('stys_current_role')
  }
}

function setLoginRole(role) {
  if (role === 'admin') {
    loginUser.value = 'App_Admin'
    loginPass.value = 'Admin@2025!Secure'
  } else {
    loginUser.value = 'App_Viewer'
    loginPass.value = 'Viewer@2025!ReadOnly'
  }
}

function triggerToast(msg) {
  showToastMsg.value = msg
  toastActive.value = true
  setTimeout(() => {
    toastActive.value = false
  }, 4000)
}

function showPage(pageName) {
  activePage.value = pageName
  sidebarOpen.value = false
  if (process.client) {
    localStorage.setItem('stys_active_page', pageName)
  }
}

// Akıllı Salon Hesaplama Butonu
function salonHesapla() {
  hesaplaSonuc.value = null
  const ders = dersler.value.find(d => d.id === parseInt(hesaplaDersId.value))
  if (!ders) return

  const bosSalonlar = derslikler.value
    .filter(d => d.aktif)
    .filter(d => {
      return !sinavSalonlari.value.some(ss => ss.tarih === hesaplaTarih.value && ss.oturumId === parseInt(hesaplaOturumId.value) && ss.derslikId === d.id)
    })
    .sort((a, b) => b.kapasite - a.kapasite)

  let kalan = ders.ogrenciSayisi
  const secilenler = []

  for (const salon of bosSalonlar) {
    if (kalan <= 0) break
    secilenler.push(salon)
    kalan -= salon.kapasite
  }

  hesaplaSonuc.value = {
    dersKod: ders.dersKodu,
    ogrenci: ders.ogrenciSayisi,
    salonlar: secilenler,
    basarili: kalan <= 0,
    gerekliGozetmen: secilenler.length
  }
}

// Modal CRUD İşlemleri
function sinavEkle() {
  const success = sp_SinavOlusturVeAta(formSinav.value.dersId, formSinav.value.tarih, formSinav.value.oturumId)
  if (success) {
    modalActive.value.sinav = false
    // Formu sıfırla
    formSinav.value.dersId = ''
    formSinav.value.oturumId = ''
  }
}

function dersEkle() {
  const yeniId = dersler.value.length + 1
  dersler.value.push({
    id: yeniId,
    bolumId: parseInt(formDers.value.bolumId),
    dersKodu: formDers.value.dersKodu,
    ad: formDers.value.ad,
    yariyil: parseInt(formDers.value.yariyil),
    ogrenciSayisi: parseInt(formDers.value.ogrenciSayisi),
    dersTuru: formDers.value.dersTuru
  })
  
  logEkle('Dersler', 'INSERT', yeniId, null, `Ders: ${formDers.value.dersKodu}`, 'Yeni ders müfredata eklendi.')
  modalActive.value.ders = false
  triggerToast('Yeni ders başarıyla oluşturuldu.')
  loadDashboardStats()
}

function derslikEkle() {
  const yeniId = derslikler.value.length + 1
  derslikler.value.push({
    id: yeniId,
    kod: formDerslik.value.kod,
    ad: formDerslik.value.ad,
    kat: parseInt(formDerslik.value.kat),
    kapasite: parseInt(formDerslik.value.kapasite),
    tip: formDerslik.value.tip,
    aktif: true
  })
  
  logEkle('Derslikler', 'INSERT', yeniId, null, `Derslik: ${formDerslik.value.kod}`, 'Yeni salon sisteme dahil edildi.')
  modalActive.value.derslik = false
  triggerToast('Yeni derslik sisteme başarıyla eklendi.')
  loadDashboardStats()
}

function personelEkle() {
  const yeniId = personel.value.length + 1
  personel.value.push({
    id: yeniId,
    unvan: formPersonel.value.unvan,
    bolumId: parseInt(formPersonel.value.bolumId),
    ad: formPersonel.value.ad,
    soyad: formPersonel.value.soyad,
    email: formPersonel.value.email,
    aktif: true
  })
  
  logEkle('Personel', 'INSERT', yeniId, null, `Personel: ${formPersonel.value.ad} ${formPersonel.value.soyad}`, 'Yeni gözetmen havuzuna dahil edildi.')
  modalActive.value.personel = false
  triggerToast('Yeni personel gözetmen havuzuna başarıyla eklendi.')
  loadDashboardStats()
}

// Sınav Durumu İptal Etme
function iptalEt(sinavId) {
  if (currentRole.value !== 'admin') return
  const sinav = sinavlar.value.find(s => s.id === sinavId)
  if (sinav) {
    const eskiDurum = sinav.durum
    sinav.durum = 'İptal'
    
    // Salon ve gözetmen atamalarını temizle
    const salonlar = sinavSalonlari.value.filter(ss => ss.sinavId === sinavId)
    salonlar.forEach(ss => {
      gozetmenAtamalari.value = gozetmenAtamalari.value.filter(ga => ga.sinavSalonId !== ss.id)
    })
    sinavSalonlari.value = sinavSalonlari.value.filter(ss => ss.sinavId !== sinavId)

    logEkle('Sinavlar', 'UPDATE', sinavId, `Durum: ${eskiDurum}`, 'Durum: İptal', 'Sınav iptal edildi ve tüm atamalar kaldırıldı.')
    triggerToast('Sınav iptal edildi.')
    loadDashboardStats()
  }
}

function databaseSifirla() {
  if (process.client) {
    localStorage.clear()
    window.location.reload()
  }
}

// Sayfa yüklendiğinde
onMounted(() => {
  if (process.client) {
    const savedSinavlar = localStorage.getItem('stys_sinavlar')
    const savedSalonlar = localStorage.getItem('stys_sinav_salonlari')
    const savedGozetmen = localStorage.getItem('stys_gozetmen_atamalari')
    const savedDersler = localStorage.getItem('stys_dersler')
    const savedDerslikler = localStorage.getItem('stys_derslikler')
    const savedPersonel = localStorage.getItem('stys_personel')
    const savedPersonelDurum = localStorage.getItem('stys_personel_durum')
    const savedLogs = localStorage.getItem('stys_sistem_loglar')
    
    // Oturum Kalıcılığı (Session Persistence)
    const savedLoggedIn = localStorage.getItem('stys_is_logged_in')
    const savedRole = localStorage.getItem('stys_current_role')

    if (savedSinavlar) sinavlar.value = JSON.parse(savedSinavlar)
    if (savedSalonlar) sinavSalonlari.value = JSON.parse(savedSalonlar)
    if (savedGozetmen) gozetmenAtamalari.value = JSON.parse(savedGozetmen)
    if (savedDersler) dersler.value = JSON.parse(savedDersler)
    if (savedDerslikler) derslikler.value = JSON.parse(savedDerslikler)
    if (savedPersonel) personel.value = JSON.parse(savedPersonel)
    if (savedPersonelDurum) personelDurum.value = JSON.parse(savedPersonelDurum)
    if (savedLogs) sistemLoglar.value = JSON.parse(savedLogs)
    
    if (savedLoggedIn === 'true') isLoggedIn.value = true
    if (savedRole) currentRole.value = savedRole

    // Aktif Sayfa Kalıcılığı (Active Page Tab Persistence)
    const savedActivePage = localStorage.getItem('stys_active_page')
    if (savedActivePage) activePage.value = savedActivePage

    // Hidrasyon yükleme bitti
    isHydrated.value = true
  }
  loadDashboardStats()
})
</script>

<template>
  <div class="stys-app">
    <!-- HİDRASYON YÜKLEME EKRANI (OTURUM KONTROLÜ) -->
    <div v-if="!isHydrated" class="loading-overlay">
      <div class="spinner-card">
        <div class="spinner"></div>
        <p style="font-weight: 600; font-size: 0.9rem; letter-spacing: 0.5px;">Giriş Durumu Kontrol Ediliyor...</p>
      </div>
    </div>

    <!-- LOGIN PANEL -->
    <div v-else-if="!isLoggedIn" class="login-overlay">
      <div class="login-card">
        <div class="login-logo">
          <div class="logo-icon">🎓</div>
          <h1>STYS</h1>
          <p>Sınav Takvim Yönetim Sistemi</p>
          <span class="uni-name">HFTTF YAZILIM MÜHENDİSLİĞİ BÖLÜMÜ</span>
        </div>
        <div class="login-tabs">
          <button class="tab-btn" :class="{ active: loginUser === 'App_Admin' }" @click="setLoginRole('admin')">🔑 Yönetici Girişi</button>
          <button class="tab-btn" :class="{ active: loginUser === 'App_Viewer' }" @click="setLoginRole('viewer')">👁 Gözetmen Girişi</button>
        </div>
        <div class="login-form">
          <div class="form-group">
            <label>Kullanıcı Adı</label>
            <input type="text" v-model="loginUser" placeholder="Kullanıcı Adı" />
          </div>
          <div class="form-group">
            <label>Şifre</label>
            <input type="password" v-model="loginPass" placeholder="••••••••" />
          </div>
          <div v-if="loginError" class="login-error">❌ Geçersiz kullanıcı adı veya şifre!</div>
          <button class="btn-login" @click="login">Sisteme Giriş Yap</button>
        </div>
        <div class="login-info">
          <span v-if="loginUser === 'App_Admin'" class="role-badge admin">App_Admin – Okuma ve Yazma Yetkili</span>
          <span v-else class="role-badge viewer">App_Viewer – Sadece Okuma (Kısıtlı Görünüm)</span>
        </div>
      </div>
    </div>

    <!-- MAIN DASHBOARD APP -->
    <div v-else id="mainApp">
      <!-- SIDEBAR -->
      <aside class="sidebar" :class="{ open: sidebarOpen }">
        <div class="sidebar-header">
          <div class="sidebar-logo">🎓</div>
          <div>
            <div class="sidebar-title">STYS</div>
            <div class="sidebar-sub">Sınav Takvim Yönetimi</div>
          </div>
        </div>
        <nav class="sidebar-nav">
          <div class="nav-section-title">GENEL</div>
          <a class="nav-item" :class="{ active: activePage === 'dashboard' }" @click="showPage('dashboard')">
            <span class="nav-icon">📊</span> Dashboard
          </a>
          
          <div class="nav-section-title">MODÜLLER</div>
          <a class="nav-item" :class="{ active: activePage === 'sinavlar' }" @click="showPage('sinavlar')">
            <span class="nav-icon">📅</span> Sınav Planlama (Modül 2-3)
          </a>
          <a class="nav-item" :class="{ active: activePage === 'dersler' }" @click="showPage('dersler')">
            <span class="nav-icon">📚</span> Ders Yönetimi
          </a>
          <a class="nav-item" :class="{ active: activePage === 'derslikler' }" @click="showPage('derslikler')">
            <span class="nav-icon">🏫</span> Derslikler (Mekanlar)
          </a>
          <a class="nav-item" :class="{ active: activePage === 'personel' }" @click="showPage('personel')">
            <span class="nav-icon">👤</span> Akademik Personel
          </a>

          <div class="nav-section-title">RAPORLAR & GÖRÜNÜMLER</div>
          <a class="nav-item" :class="{ active: activePage === 'program' }" @click="showPage('program')">
            <span class="nav-icon">📋</span> Sınav Programı (View 1)
          </a>
          <a class="nav-item" :class="{ active: activePage === 'cakisma' }" @click="showPage('cakisma')">
            <span class="nav-icon">⚠️</span> Çakışma & Uyarılar (View 4-5)
          </a>
          <a class="nav-item" :class="{ active: activePage === 'gozetmenyuk' }" @click="showPage('gozetmenyuk')">
            <span class="nav-icon">⚖️</span> Gözetmen Görev Yükü (View 2)
          </a>

          <div class="nav-section-title">GÜVENLİK & SİSTEM</div>
          <a class="nav-item" :class="{ active: activePage === 'log' }" @click="showPage('log')">
            <span class="nav-icon">📝</span> Sistem Logları (Ek İster 2)
          </a>
        </nav>
        
        <div class="sidebar-footer">
          <div class="user-badge">
            <div class="user-avatar">{{ currentRole === 'admin' ? 'A' : 'V' }}</div>
            <div>
              <div class="user-name">{{ currentRole === 'admin' ? 'App_Admin' : 'App_Viewer' }}</div>
              <div class="user-role">{{ currentRole === 'admin' ? 'Yönetici' : 'Gözetmen/Okuyucu' }}</div>
            </div>
          </div>
          <button class="btn-logout" @click="logout">Çıkış Yap</button>
        </div>
      </aside>

      <!-- MAIN CONTENT -->
      <main class="main-content">
        <header class="topbar">
          <div class="topbar-left">
            <button class="menu-toggle" @click="sidebarOpen = !sidebarOpen">☰</button>
            <div>
              <h2 class="page-title">{{ activePage.toUpperCase() }}</h2>
              <div class="breadcrumb">Ana Sayfa / {{ activePage }}</div>
            </div>
          </div>
          <div class="topbar-right">
            <div class="db-status">
              <span class="status-dot"></span>
              <span>SQL SERVER: SinavTakvimDB (3NF)</span>
            </div>
            <button v-if="currentRole === 'admin'" class="btn-backup" @click="sp_VeritabaniYedekle">💾 Veritabanı Yedekle (UDF/SP)</button>
            <button v-if="currentRole === 'admin'" class="btn-backup" style="border-color: rgba(239, 68, 68, 0.3); color: #f87171;" @click="databaseSifirla">🔄 Verileri Sıfırla (Seed)</button>
          </div>
        </header>

        <!-- PAGE CONTENT -->

        <!-- 1. DASHBOARD -->
        <div v-if="activePage === 'dashboard'" class="page">
          <div class="stats-grid">
            <div class="stat-card blue">
              <div class="stat-icon">📅</div>
              <div class="stat-value">{{ statSinav }}</div>
              <div class="stat-label">Planlanan Sınavlar</div>
            </div>
            <div class="stat-card green">
              <div class="stat-icon">🏫</div>
              <div class="stat-value">{{ statDerslik }}</div>
              <div class="stat-label">Toplam Salon</div>
            </div>
            <div class="stat-card purple">
              <div class="stat-icon">👤</div>
              <div class="stat-value">{{ statPersonel }}</div>
              <div class="stat-label">Gözetmen Havuzu</div>
            </div>
            <div class="stat-card orange">
              <div class="stat-icon">⚠️</div>
              <div class="stat-value">{{ statCakisma }}</div>
              <div class="stat-label">Kritik Çakışma</div>
            </div>
          </div>

          <div class="dashboard-grid">
            <!-- Program Hızlı Görünüm -->
            <div class="card">
              <div class="card-header">
                <h3>📅 Yaklaşan Sınavlar ( vw_SinavProgrami )</h3>
              </div>
              <div class="card-body">
                <table class="data-table">
                  <thead>
                    <tr>
                      <th>Ders</th>
                      <th>Tarih</th>
                      <th>Oturum</th>
                      <th>Salonlar</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr v-for="s in vw_SinavProgrami.slice(0, 4)" :key="s.sinavId">
                      <td><strong>{{ s.dersKod }}</strong><br/>{{ s.dersAd }}</td>
                      <td>{{ s.tarih }}</td>
                      <td>{{ s.oturumKod }}</td>
                      <td>{{ s.salonlar.map(x => x.salonKod).join(', ') }}</td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>

            <!-- Gözetmen Yük Hızlı Görünüm -->
            <div class="card">
              <div class="card-header">
                <h3>⚖️ Gözetmen Yük Dağılım Grafiği ( Adil Görev Dağılımı )</h3>
              </div>
              <div class="card-body">
                <div v-for="g in vw_GozetmenYukAnalizi.slice(0, 5)" :key="g.personelId" class="yuk-bar-item">
                  <div class="yuk-name">{{ g.unvan }} {{ g.ad }} {{ g.soyad }}</div>
                  <div class="yuk-bar-wrap">
                    <div class="yuk-bar-fill" :style="{ width: (g.toplamGorev * 20) + '%' }"></div>
                  </div>
                  <div class="yuk-count">{{ g.toplamGorev }} Görev</div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 2. SINAVLAR & PLANLAMA -->
        <div v-if="activePage === 'sinavlar'" class="page">
          <!-- Akıllı Salon Hesaplama Paneli -->
          <div class="card" style="margin-bottom: 1.5rem;">
            <div class="card-header" style="background: rgba(124, 58, 237, 0.1);">
              <h3>🧮 Modül 2: Akıllı Salon Hesaplama & Kapasite Planlama</h3>
            </div>
            <div class="card-body">
              <p style="font-size: 0.85rem; color: var(--text2); margin-bottom: 1rem;">
                Bir dersin kontenjanına göre en verimli sınav-salon kombinasyonunu otomatik hesaplar. Büyük amfiler önceliklendirilir.
              </p>
              <div class="form-row" style="align-items: flex-end;">
                <div class="form-group" style="flex: 2;">
                  <label>Planlanacak Ders</label>
                  <select v-model="hesaplaDersId">
                    <option v-for="d in dersler" :value="d.id">{{ d.dersKodu }} - {{ d.ad }} ({{ d.ogrenciSayisi }} Öğrenci)</option>
                  </select>
                </div>
                <div class="form-group">
                  <label>Sınav Tarihi</label>
                  <input type="date" v-model="hesaplaTarih" />
                </div>
                <div class="form-group">
                  <label>Oturum (Saat Dilimi)</label>
                  <select v-model="hesaplaOturumId">
                    <option v-for="o in oturumlar" :value="o.id">{{ o.kod }} ({{ o.baslangic }}-{{ o.bitis }})</option>
                  </select>
                </div>
                <button class="btn-primary" @click="salonHesapla">Kapasiteyi Hesapla</button>
              </div>

              <!-- Sonuç Kartı -->
              <div v-if="hesaplaSonuc" class="hesaplama-result" style="margin-top: 1rem;">
                <div v-if="hesaplaSonuc.basarili">
                  <h4 style="color: var(--green2);">✅ Salon Ataması Mümkün</h4>
                  <p style="font-size: 0.85rem; margin-top: 0.5rem;">
                    <strong>{{ hesaplaSonuc.dersKod }}</strong> sınavı için toplam <strong>{{ hesaplaSonuc.ogrenci }}</strong> öğrenciye yerleşim yapıldı.<br/>
                    Sistem tarafından ayrılan optimal salonlar:
                  </p>
                  <div style="margin: 0.8rem 0;">
                    <div v-for="(s, idx) in hesaplaSonuc.salonlar" :key="s.id" class="salon-step">
                      <span class="step-num">{{ idx + 1 }}</span>
                      <strong>{{ s.kod }}</strong> (Kat: {{ s.kat }}, Tip: {{ s.tip }}, Kapasite: {{ s.kapasite }})
                    </div>
                  </div>
                  <p style="font-size: 0.85rem;">Gerekli Gözetmen Sayısı: <span class="badge">{{ hesaplaSonuc.gerekliGozetmen }}</span></p>
                </div>
                <div v-else>
                  <h4 style="color: var(--red);">❌ Salon Kapasitesi Yetersiz veya Çakışma Var</h4>
                  <p style="font-size: 0.85rem; margin-top: 0.5rem; color: var(--text2);">
                    Seçilen tarih ve oturumda yeterli büyüklükte boş derslik kombinasyonu bulunamadı!
                  </p>
                </div>
              </div>
            </div>
          </div>

          <!-- Sınav Listesi & İşlemler -->
          <div class="card">
            <div class="card-header" style="justify-content: space-between;">
              <h3>📅 Sınav Planı ve Atamalar</h3>
              <div class="card-header-actions" v-if="currentRole === 'admin'">
                <button class="btn-primary" @click="modalActive.sinav = true">+ Yeni Sınav ve Salon Planla (SP)</button>
              </div>
            </div>
            <div class="card-body table-container">
              <div class="search-box" style="margin-bottom: 1rem;">
                <input type="text" v-model="searchQuery" placeholder="Sınav veya ders kodu ile filtrele..." />
              </div>
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Ders</th>
                    <th>Tarih</th>
                    <th>Oturum</th>
                    <th>Salon & Gözetmen Atamaları</th>
                    <th>Durum</th>
                    <th v-if="currentRole === 'admin'">İşlemler</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="s in vw_SinavProgrami" :key="s.sinavId">
                    <td>
                      <strong>{{ s.dersKod }}</strong><br/>
                      <span style="font-size: 0.8rem; color: var(--text2);">{{ s.dersAd }} ({{ s.kontenjan }} Öğrenci)</span>
                    </td>
                    <td>{{ s.tarih }}</td>
                    <td><span class="chip chip-gray">{{ s.oturumKod }}</span></td>
                    <td>
                      <div v-if="s.salonlar.length === 0" style="color: var(--text3); font-style: italic;">
                        Salon Atanmamış
                      </div>
                      <div v-else v-for="sl in s.salonlar" class="salon-goz-badge" style="margin-bottom: 0.3rem; display: flex; justify-content: space-between; align-items: center; gap: 0.5rem;">
                        <span>
                          🏫 <strong>{{ sl.salonKod }}</strong> ➔ 👤 <span :class="{'no-inv': sl.gozetmen === 'Atanmadı'}">{{ sl.gozetmen }}</span>
                        </span>
                        <div v-if="currentRole === 'admin'" style="display: flex; gap: 0.2rem;">
                          <button class="btn-sm btn-secondary" style="padding: 0.15rem 0.35rem; font-size: 0.65rem;" title="Manuel Gözetmen Seç" @click="openManuelGozetmenModal(s, sl)">✍️ Seç</button>
                          <button v-if="sl.gozetmen !== 'Atanmadı'" class="btn-sm btn-danger" style="padding: 0.15rem 0.35rem; font-size: 0.65rem;" title="Atamayı Kaldır" @click="gozetmenTemizle(sl.salonId)">✕</button>
                        </div>
                      </div>
                    </td>
                    <td>
                      <span :class="['chip', s.durum === 'Planlandı' ? 'chip-blue' : 'chip-red']">{{ s.durum }}</span>
                    </td>
                    <td v-if="currentRole === 'admin'">
                      <div class="btn-group" style="display: flex; gap: 0.3rem;">
                        <button class="btn-sm btn-primary" @click="sp_GozetmenAta(s.sinavId)">👤 Gözetmen Ata</button>
                        <button class="btn-sm btn-danger" @click="iptalEt(s.sinavId)">İptal Et</button>
                      </div>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 3. DERS YÖNETİMİ -->
        <div v-if="activePage === 'dersler'" class="page">
          <div class="card">
            <div class="card-header" style="justify-content: space-between;">
              <h3>📚 Müfredat Ders Listesi (Normalizasyon - 3NF)</h3>
              <button v-if="currentRole === 'admin'" class="btn-primary" @click="modalActive.ders = true">+ Yeni Ders Ekle</button>
            </div>
            <div class="card-body table-container">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Ders Kodu</th>
                    <th>Ders Adı</th>
                    <th>Bölüm</th>
                    <th>Yarıyıl</th>
                    <th>Tür</th>
                    <th>Kontenjan</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="d in dersler" :key="d.id">
                    <td><strong>{{ d.dersKodu }}</strong></td>
                    <td>{{ d.ad }}</td>
                    <td>{{ bolumler.find(b => b.id === d.bolumId)?.ad }}</td>
                    <td>{{ d.yariyil }}. Yarıyıl</td>
                    <td><span :class="['chip', d.dersTuru === 'Zorunlu' ? 'chip-purple' : 'chip-gray']">{{ d.dersTuru }}</span></td>
                    <td><strong>{{ d.ogrenciSayisi }}</strong></td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 4. DERSLİKLER -->
        <div v-if="activePage === 'derslikler'" class="page">
          <div class="card">
            <div class="card-header" style="justify-content: space-between;">
              <h3>🏫 Derslikler ve Kapasite Bilgileri (vw_DerslikDoluluk)</h3>
              <button v-if="currentRole === 'admin'" class="btn-primary" @click="modalActive.derslik = true">+ Yeni Salon Tanımla</button>
            </div>
            <div class="card-body table-container">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Salon Kodu</th>
                    <th>Açıklama</th>
                    <th>Bulunduğu Kat</th>
                    <th>Kapasite</th>
                    <th>Tip</th>
                    <th>Durum</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="dl in vw_DerslikDoluluk" :key="dl.derslikId">
                    <td><strong>{{ dl.kod }}</strong></td>
                    <td>{{ dl.ad }}</td>
                    <td>{{ dl.kat === 0 ? 'Zemin Kat' : `${dl.kat}. Kat` }}</td>
                    <td><strong>{{ dl.kapasite }} Öğrenci</strong></td>
                    <td><span class="chip chip-blue">{{ dl.tip }}</span></td>
                    <td>
                      <span :class="['chip', dl.dolulukOrani === 'Dolu' ? 'chip-orange' : 'chip-green']">
                        {{ dl.dolulukOrani }} ({{ dl.toplamSinav }} Sınav)
                      </span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 5. PERSONEL -->
        <div v-if="activePage === 'personel'" class="page">
          <div class="card">
            <div class="card-header" style="justify-content: space-between;">
              <h3>👤 Akademik Personel ve Gözetmen Havuzu</h3>
              <button v-if="currentRole === 'admin'" class="btn-primary" @click="modalActive.personel = true">+ Yeni Personel Ekle</button>
            </div>
            <div class="card-body table-container">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Unvan Ad Soyad</th>
                    <th>Bölüm</th>
                    <th>E-posta</th>
                    <th>Mazeret / İzin Durumu</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="p in personel" :key="p.id">
                    <td><strong>{{ p.unvan }} {{ p.ad }} {{ p.soyad }}</strong></td>
                    <td>{{ bolumler.find(b => b.id === p.bolumId)?.ad }}</td>
                    <td>{{ p.email }}</td>
                    <td>
                      <div v-for="d in personelDurum.filter(x => x.personelId === p.id)" class="mazeret-tag">
                        ⚠️ {{ d.tarih }} ({{ d.mazeretTuru }})
                      </div>
                      <span v-if="personelDurum.filter(x => x.personelId === p.id).length === 0" class="chip chip-green">Müsait (Mazereti Yok)</span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 6. PROGRAM RAPORU -->
        <div v-if="activePage === 'program'" class="page">
          <div class="card">
            <div class="card-header">
              <h3>📋 vw_SinavProgrami Çıktısı (Resmi Sınav Takvimi)</h3>
            </div>
            <div class="card-body table-container">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Tarih & Oturum</th>
                    <th>Bölüm / Yarıyıl</th>
                    <th>Ders</th>
                    <th>Salon ve Atanan Gözetmen</th>
                    <th>Kontenjan</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="s in vw_SinavProgrami" :key="s.sinavId">
                    <td>
                      <strong>📅 {{ s.tarih }}</strong><br/>
                      <span style="font-size: 0.8rem; color: var(--text2);">{{ s.oturumTanim }}</span>
                    </td>
                    <td>{{ s.bolumAd }} ({{ s.yariyil }}. Yarıyıl)</td>
                    <td><strong>{{ s.dersKod }}</strong> - {{ s.dersAd }}</td>
                    <td>
                      <div v-for="sl in s.salonlar" style="margin-bottom: 0.2rem;">
                        🏫 <strong>{{ sl.salonKod }}</strong> ➔ 👤 {{ sl.gozetmen }}
                      </div>
                    </td>
                    <td><strong>{{ s.kontenjan }}</strong></td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 7. ÇAKIŞMA RAPORU -->
        <div v-if="activePage === 'cakisma'" class="page">
          <!-- Kritik Dönem Çakışmaları -->
          <div class="card" style="margin-bottom: 1.5rem;">
            <div class="card-header" style="background: rgba(220, 38, 38, 0.1);">
              <h3>⚠️ Yarıyıl Dönem Çakışma Raporu (vw_DakilismaRaporu)</h3>
            </div>
            <div class="card-body">
              <div v-if="vw_DakilismaRaporu.length === 0" class="no-conflict">
                <div class="big-icon">✅</div>
                <p>Harika! Şu anda planlanan tüm derslerin sınavları **çakışmasız** durumdadır.</p>
              </div>
              <div v-else>
                <div v-for="(c, idx) in vw_DakilismaRaporu" :key="idx" class="conflict-card">
                  <div class="conflict-title">💥 DÖNEM ÇAKIŞMASI UYARISI</div>
                  <div class="conflict-detail">
                    <strong>Tarih:</strong> {{ c.tarih }} | <strong>Oturum:</strong> {{ c.oturum }}<br/>
                    <strong>Bölüm:</strong> {{ c.bolum }}<br/>
                    <strong>Çakışan Sınavlar:</strong> {{ c.ders1 }} <strong>VE</strong> {{ c.ders2 }}<br/>
                    <span style="color: var(--red); font-weight: 600;">Aynı yarıyıldaki zorunlu iki ders aynı oturumda planlanamaz!</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Günlük Sınav Yogunlugu -->
          <div class="card">
            <div class="card-header" style="background: rgba(234, 88, 12, 0.1);">
              <h3>📅 Günlük Sınav Limiti Aşım Raporu (vw_GunlukSinavYogunluk)</h3>
            </div>
            <div class="card-body">
              <div v-if="vw_GunlukSinavYogunluk.length === 0" class="no-conflict">
                <div class="big-icon">✅</div>
                <p>Günde 2'den fazla sınavı olan hiçbir yarıyıl/bölüm bulunmamaktadır.</p>
              </div>
              <div v-else>
                <div v-for="(y, idx) in vw_GunlukSinavYogunluk" :key="idx" class="conflict-card" style="background: rgba(234, 88, 12, 0.05); border-color: rgba(234, 88, 12, 0.3);">
                  <div class="conflict-title" style="color: var(--orange2);">⚠️ GÜNLÜK SINAV LİMİTİ AŞILDI</div>
                  <div class="conflict-detail">
                    <strong>Tarih:</strong> {{ y.tarih }} | <strong>Bölüm:</strong> {{ y.bolumAd }} ({{ y.yariyil }}. Sınıf)<br/>
                    <strong>Sınav Sayısı:</strong> {{ y.sinavSayisi }} Sınav<br/>
                    <strong>Dersler:</strong> {{ y.dersler }}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 8. GÖZETMEN YÜKÜ -->
        <div v-if="activePage === 'gozetmenyuk'" class="page">
          <div class="card">
            <div class="card-header">
              <h3>⚖️ vw_GozetmenYukAnalizi (Gözetmen Görev Yükü Dengesi)</h3>
            </div>
            <div class="card-body table-container">
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Unvan Ad Soyad</th>
                    <th>Bölüm</th>
                    <th>Toplam Sınav Görevi</th>
                    <th>Toplam Çalışma Süresi (Saat)</th>
                    <th>Yük Durumu</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="g in vw_GozetmenYukAnalizi" :key="g.personelId">
                    <td><strong>{{ g.unvan }} {{ g.ad }} {{ g.soyad }}</strong></td>
                    <td>{{ g.bolumKod }}</td>
                    <td><strong>{{ g.toplamGorev }} Görev</strong></td>
                    <td>{{ g.toplamSaat }} Saat</td>
                    <td>
                      <span v-if="g.toplamGorev >= 4" class="chip chip-red">Aşırı Yüklü</span>
                      <span v-else-if="g.toplamGorev >= 2" class="chip chip-orange">Orta Derece</span>
                      <span v-else class="chip chip-green">Dengeli</span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- 9. SİSTEM LOGLARI -->
        <div v-if="activePage === 'log'" class="page">
          <div class="card">
            <div class="card-header">
              <h3>📝 Sistem Log Kayıtları (Değişiklik ve Transaction Takibi)</h3>
            </div>
            <div class="card-body table-container">
              <p style="font-size: 0.85rem; color: var(--text2); margin-bottom: 1rem;">
                T-SQL Tetikleyicileri (Trigger) ve Stored Procedure'ler tarafından veritabanında gerçekleştirilen tüm INSERT, UPDATE ve ROLLBACK işlemleri burada loglanır.
              </p>
              <table class="data-table">
                <thead>
                  <tr>
                    <th>Log ID</th>
                    <th>Tablo</th>
                    <th>İşlem</th>
                    <th>Detay / Yapılan Değişiklik</th>
                    <th>Açıklama</th>
                    <th>Kullanıcı</th>
                    <th>İşlem Tarihi</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="l in sistemLoglar" :key="l.id" :class="{'log-row-rollback': l.islemTuru === 'ROLLBACK'}">
                    <td><strong>#{{ l.id }}</strong></td>
                    <td><span class="chip chip-gray">{{ l.tablo }}</span></td>
                    <td>
                      <span :class="['chip', l.islemTuru === 'INSERT' ? 'chip-green' : l.islemTuru === 'ROLLBACK' ? 'chip-red' : 'chip-orange']">
                        {{ l.islemTuru }}
                      </span>
                    </td>
                    <td>{{ l.yeniDeger }}</td>
                    <td>{{ l.aciklama }}</td>
                    <td><strong>{{ l.kullanici }}</strong></td>
                    <td>{{ l.islemTarihi }}</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

      </main>
    </div>

    <!-- MODALS -->

    <!-- Sınav Ekleme Modalı -->
    <div v-if="modalActive.sinav" class="modal-overlay">
      <div class="modal">
        <div class="modal-header">
          <h3>Yeni Sınav ve Salon Planla</h3>
          <button @click="modalActive.sinav = false">✕</button>
        </div>
        <div class="modal-body">
          <div class="form-group">
            <label>Planlanacak Ders</label>
            <select v-model="formSinav.dersId">
              <option v-for="d in dersler" :value="d.id">{{ d.dersKodu }} - {{ d.ad }} ({{ d.ogrenciSayisi }} Öğrenci)</option>
            </select>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Sınav Tarihi</label>
              <input type="date" v-model="formSinav.tarih" />
            </div>
            <div class="form-group">
              <label>Oturum (Saat Slotu)</label>
              <select v-model="formSinav.oturumId">
                <option v-for="o in oturumlar" :value="o.id">{{ o.tanim }} ({{ o.baslangic }}-{{ o.bitis }})</option>
              </select>
            </div>
          </div>
          <!-- Hata ve Başarı Geri Bildirimleri (Trigger Simülasyonu) -->
          <div v-if="sinavError" class="alert-error">{{ sinavError }}</div>
          <div v-if="sinavSuccess" class="alert-success">{{ sinavSuccess }}</div>
        </div>
        <div class="modal-footer">
          <button class="btn-secondary" @click="modalActive.sinav = false">Kapat</button>
          <button class="btn-primary" @click="sinavEkle">Planlamayı Kaydet (T-SQL SP)</button>
        </div>
      </div>
    </div>

    <!-- Manuel Gözetmen Seçme Modalı -->
    <div v-if="modalActive.gozetmenManuel && selectedSalonForManual" class="modal-overlay">
      <div class="modal" style="width: 750px; max-width: 95vw;">
        <div class="modal-header">
          <h3>👤 Gözetmen Ata veya Değiştir (Manuel)</h3>
          <button @click="modalActive.gozetmenManuel = false">✕</button>
        </div>
        <div class="modal-body" style="max-height: 70vh; overflow-y: auto;">
          <div class="card" style="background: var(--bg3); border-color: var(--border); margin-bottom: 1rem; padding: 1rem;">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; font-size: 0.85rem;">
              <div><strong>Ders:</strong> {{ selectedSalonForManual.dersKod }} - {{ selectedSalonForManual.dersAd }}</div>
              <div><strong>Salon:</strong> Sınıf/Amfi {{ selectedSalonForManual.salonKod }}</div>
              <div><strong>Tarih:</strong> {{ selectedSalonForManual.tarih }}</div>
              <div><strong>Oturum:</strong> {{ oturumlar.find(o => o.id === selectedSalonForManual.oturumId)?.tanim || 'Sabah-1' }} ({{ oturumlar.find(o => o.id === selectedSalonForManual.oturumId)?.baslangic }}-{{ oturumlar.find(o => o.id === selectedSalonForManual.oturumId)?.bitis }})</div>
            </div>
          </div>

          <p style="font-size: 0.8rem; color: var(--text2); margin-bottom: 0.8rem;">
            Aşağıdaki akademik personel listesinden seçim yapabilirsiniz. Mazeretli veya çakışması olan hocalar için atama yapıldığında veritabanı kural tetikleyicisi (**trg_GozetmenAtama_KuralKontrol**) tetiklenecek ve işlemi **ROLLBACK** ile iptal edecektir.
          </p>

          <!-- Hata ve Başarı Bildirimleri (Trigger Simülasyonu) -->
          <div v-if="manuelGozetmenError" class="alert-error" style="margin-bottom: 1rem; font-size: 0.85rem;">
            {{ manuelGozetmenError }}
          </div>
          <div v-if="manuelGozetmenSuccess" class="alert-success" style="margin-bottom: 1rem; font-size: 0.85rem;">
            {{ manuelGozetmenSuccess }}
          </div>

          <!-- Personel Grid Listesi -->
          <table class="data-table">
            <thead>
              <tr>
                <th>Ad Soyad</th>
                <th>Bölüm</th>
                <th>Yük Puanı</th>
                <th>Durum / Kural Kısıtı</th>
                <th>İşlem</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="p in personel" :key="p.id">
                <td>
                  <strong>{{ p.unvan }} {{ p.ad }} {{ p.soyad }}</strong>
                </td>
                <td>{{ bolumler.find(b => b.id === p.bolumId)?.kod }}</td>
                <td>
                  <span class="chip chip-gray" style="font-weight: bold;">
                    ⚖️ {{ fn_GozetmenYukPuani(p.id) }} Görev
                  </span>
                </td>
                <td>
                  <span :class="['chip', getPersonelStatusDetails(p.id, selectedSalonForManual.tarih, selectedSalonForManual.oturumId).class]">
                    {{ getPersonelStatusDetails(p.id, selectedSalonForManual.tarih, selectedSalonForManual.oturumId).text }}
                  </span>
                </td>
                <td>
                  <button 
                    class="btn-sm" 
                    :class="[selectedSalonForManual.gozetmenId === p.id ? 'btn-secondary' : 'btn-primary']"
                    @click="sp_GozetmenManuelAta(p.id)"
                  >
                    {{ selectedSalonForManual.gozetmenId === p.id ? 'Zaten Atanmış' : 'Seç ve Ata' }}
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        <div class="modal-footer">
          <button class="btn-secondary" @click="modalActive.gozetmenManuel = false">Kapat</button>
        </div>
      </div>
    </div>

    <!-- Ders Ekleme Modalı -->
    <div v-if="modalActive.ders" class="modal-overlay">
      <div class="modal">
        <div class="modal-header">
          <h3>Yeni Ders Ekle</h3>
          <button @click="modalActive.ders = false">✕</button>
        </div>
        <div class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label>Ders Kodu</label>
              <input type="text" v-model="formDers.dersKodu" placeholder="Örn: BMU 2105" />
            </div>
            <div class="form-group">
              <label>Bağlı Olduğu Bölüm</label>
              <select v-model="formDers.bolumId">
                <option v-for="b in bolumler" :value="b.id">{{ b.ad }}</option>
              </select>
            </div>
          </div>
          <div class="form-group">
            <label>Ders Adı</label>
            <input type="text" v-model="formDers.ad" placeholder="Dersin Tam Adı" />
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Yarıyıl</label>
              <input type="number" v-model="formDers.yariyil" min="1" max="8" />
            </div>
            <div class="form-group">
              <label>Kontenjan (Öğrenci Sayısı)</label>
              <input type="number" v-model="formDers.ogrenciSayisi" min="1" />
            </div>
            <div class="form-group">
              <label>Ders Türü</label>
              <select v-model="formDers.dersTuru">
                <option>Zorunlu</option>
                <option>Seçmeli</option>
              </select>
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn-secondary" @click="modalActive.ders = false">İptal</button>
          <button class="btn-primary" @click="dersEkle">Dersi Kaydet</button>
        </div>
      </div>
    </div>

    <!-- Derslik Ekleme Modalı -->
    <div v-if="modalActive.derslik" class="modal-overlay">
      <div class="modal">
        <div class="modal-header">
          <h3>Yeni Salon Tanımla</h3>
          <button @click="modalActive.derslik = false">✕</button>
        </div>
        <div class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label>Derslik Kodu</label>
              <input type="text" v-model="formDerslik.kod" placeholder="Örn: Z-04" />
            </div>
            <div class="form-group">
              <label>Salon Adı</label>
              <input type="text" v-model="formDerslik.ad" placeholder="Örn: Z Blok 04 Nolu Sınıf" />
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Bulunduğu Kat</label>
              <input type="number" v-model="formDerslik.kat" />
            </div>
            <div class="form-group">
              <label>Öğrenci Kontenjanı</label>
              <input type="number" v-model="formDerslik.kapasite" min="1" />
            </div>
            <div class="form-group">
              <label>Derslik Tipi</label>
              <select v-model="formDerslik.tip">
                <option>Sinif</option>
                <option>Amfi</option>
                <option>Lab</option>
              </select>
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn-secondary" @click="modalActive.derslik = false">İptal</button>
          <button class="btn-primary" @click="derslikEkle">Salonu Kaydet</button>
        </div>
      </div>
    </div>

    <!-- Personel Ekleme Modalı -->
    <div v-if="modalActive.personel" class="modal-overlay">
      <div class="modal">
        <div class="modal-header">
          <h3>Gözetmen Havuzuna Personel Ekle</h3>
          <button @click="modalActive.personel = false">✕</button>
        </div>
        <div class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label>Akademik Unvan</label>
              <select v-model="formPersonel.unvan">
                <option>Prof. Dr.</option>
                <option>Doç. Dr.</option>
                <option>Dr. Öğr. Üyesi</option>
                <option>Öğr. Gör.</option>
                <option>Arş. Gör.</option>
              </select>
            </div>
            <div class="form-group">
              <label>Bölümü</label>
              <select v-model="formPersonel.bolumId">
                <option v-for="b in bolumler" :value="b.id">{{ b.ad }}</option>
              </select>
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Ad</label>
              <input type="text" v-model="formPersonel.ad" />
            </div>
            <div class="form-group">
              <label>Soyad</label>
              <input type="text" v-model="formPersonel.soyad" />
            </div>
          </div>
          <div class="form-group">
            <label>E-posta Adresi</label>
            <input type="email" v-model="formPersonel.email" placeholder="kullanici@hfttf.edu.tr" />
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn-secondary" @click="modalActive.personel = false">İptal</button>
          <button class="btn-primary" @click="personelEkle">Personeli Kaydet</button>
        </div>
      </div>
    </div>

    <!-- TOAST BİLDİRİM -->
    <div v-if="toastActive" class="toast">
      {{ showToastMsg }}
    </div>

  </div>
</template>

<style>
/* ====================================================
   STYS – CSS Design System (Premium Dark Aesthetics)
   ==================================================== */
:root {
  --bg:        #080b10;
  --bg2:       #0e131f;
  --bg3:       #151c2e;
  --border:    #222f47;
  --accent:    #5b21b6;
  --accent2:   #7c3aed;
  --green:     #064e3b;
  --green2:    #10b981;
  --orange:    #7c2d12;
  --orange2:   #f97316;
  --purple:    #4c1d95;
  --purple2:   #8b5cf6;
  --red:       #7f1d1d;
  --text:      #f1f5f9;
  --text2:     #94a3b8;
  --text3:     #64748b;
  --sidebar-w: 270px;
  --radius:    14px;
  --shadow:    0 10px 30px -10px rgba(0,0,0,0.7);
  --trans:     0.25s ease;
}

body {
  background: var(--bg);
  color: var(--text);
  margin: 0;
  font-family: 'Inter', sans-serif;
  overflow-x: hidden;
}

/* Loading Overlay */
.loading-overlay {
  position: fixed;
  inset: 0;
  background: var(--bg);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 2000;
}
.spinner-card {
  text-align: center;
  color: var(--text2);
}
.spinner {
  width: 50px;
  height: 50px;
  border: 3px solid rgba(124, 58, 237, 0.1);
  border-radius: 50%;
  border-top-color: var(--accent2);
  animation: spin 1s ease-in-out infinite;
  margin: 0 auto 1.2rem;
}
@keyframes spin {
  to { transform: rotate(360deg); }
}

/* Auth Page */
.login-overlay {
  position: fixed;
  inset: 0;
  background: radial-gradient(circle at 50% 50%, #151c2e 0%, #080b10 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}
.login-card {
  background: rgba(14, 19, 31, 0.75);
  backdrop-filter: blur(12px);
  border: 1px solid var(--border);
  border-radius: 20px;
  padding: 3rem 2.5rem;
  width: 440px;
  box-shadow: 0 20px 50px rgba(0,0,0,0.5);
}
.login-logo {
  text-align: center;
  margin-bottom: 2rem;
}
.logo-icon {
  font-size: 3.5rem;
  margin-bottom: 0.5rem;
}
.login-logo h1 {
  font-size: 2.2rem;
  font-weight: 800;
  background: linear-gradient(135deg, #a78bfa, #60a5fa);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  margin: 0;
}
.login-logo p {
  color: var(--text2);
  margin: 0.3rem 0;
  font-size: 0.9rem;
}
.uni-name {
  font-size: 0.7rem;
  color: #a78bfa;
  border: 1px solid rgba(167, 139, 250, 0.3);
  padding: 0.2rem 0.6rem;
  border-radius: 100px;
  background: rgba(167, 139, 250, 0.1);
  display: inline-block;
  margin-top: 0.5rem;
}
.login-tabs {
  display: flex;
  background: var(--bg3);
  padding: 0.3rem;
  border-radius: 10px;
  margin-bottom: 1.5rem;
}
.tab-btn {
  flex: 1;
  background: transparent;
  border: none;
  color: var(--text2);
  padding: 0.6rem;
  border-radius: 8px;
  cursor: pointer;
  font-family: inherit;
  transition: var(--trans);
}
.tab-btn.active {
  background: var(--accent2);
  color: #fff;
  font-weight: 600;
}
.login-form {
  display: flex;
  flex-direction: column;
  gap: 1.2rem;
}
.form-group {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
}
.form-group label {
  font-size: 0.8rem;
  color: var(--text2);
  font-weight: 500;
}
.form-group input, .form-group select {
  background: var(--bg3);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 0.75rem 1rem;
  color: var(--text);
  font-size: 0.9rem;
  outline: none;
  transition: var(--trans);
}
.form-group input:focus, .form-group select:focus {
  border-color: var(--accent2);
  box-shadow: 0 0 0 3px rgba(124, 58, 237, 0.25);
}
.btn-login {
  background: linear-gradient(135deg, var(--accent2), #3b82f6);
  border: none;
  color: #fff;
  padding: 0.9rem;
  border-radius: 10px;
  font-weight: 700;
  cursor: pointer;
  transition: var(--trans);
}
.btn-login:hover {
  transform: translateY(-2px);
  box-shadow: 0 5px 15px rgba(124, 58, 237, 0.4);
}
.login-error {
  background: rgba(220, 38, 38, 0.1);
  border: 1px solid rgba(220, 38, 38, 0.3);
  color: #f87171;
  padding: 0.6rem;
  border-radius: 8px;
  font-size: 0.85rem;
  text-align: center;
}
.login-info {
  margin-top: 1.5rem;
  text-align: center;
}

/* Layout */
#mainApp {
  display: flex;
  min-height: 100vh;
}
.sidebar {
  width: var(--sidebar-w);
  background: var(--bg2);
  border-right: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  position: fixed;
  top: 0;
  bottom: 0;
  left: 0;
  z-index: 100;
}
.sidebar-header {
  padding: 1.5rem;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  border-bottom: 1px solid var(--border);
}
.sidebar-logo {
  font-size: 2rem;
}
.sidebar-title {
  font-weight: 800;
  font-size: 1.2rem;
  letter-spacing: 1px;
}
.sidebar-sub {
  font-size: 0.7rem;
  color: var(--text3);
}
.sidebar-nav {
  flex: 1;
  padding: 1.5rem 0.75rem;
  overflow-y: auto;
}
.nav-section-title {
  font-size: 0.65rem;
  font-weight: 800;
  color: var(--text3);
  letter-spacing: 1px;
  margin-top: 1.5rem;
  margin-bottom: 0.5rem;
  padding-left: 0.75rem;
}
.nav-item {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.7rem 0.75rem;
  color: var(--text2);
  border-radius: 10px;
  cursor: pointer;
  transition: var(--trans);
  font-size: 0.88rem;
}
.nav-item:hover, .nav-item.active {
  color: #fff;
  background: rgba(124, 58, 237, 0.15);
  box-shadow: inset 3px 0 0 var(--accent2);
}
.nav-icon {
  font-size: 1.1rem;
}
.sidebar-footer {
  padding: 1rem;
  border-top: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  gap: 0.8rem;
}
.user-badge {
  display: flex;
  align-items: center;
  gap: 0.6rem;
}
.user-avatar {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--accent2), #3b82f6);
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 800;
  color: #fff;
}
.user-name {
  font-size: 0.85rem;
  font-weight: 700;
}
.user-role {
  font-size: 0.7rem;
  color: var(--text3);
}
.btn-logout {
  background: transparent;
  border: 1px solid var(--border);
  color: var(--text2);
  padding: 0.5rem;
  border-radius: 8px;
  cursor: pointer;
  font-family: inherit;
  transition: var(--trans);
}
.btn-logout:hover {
  border-color: #ef4444;
  color: #ef4444;
}

/* Main Content */
.main-content {
  margin-left: var(--sidebar-w);
  flex: 1;
  display: flex;
  flex-direction: column;
}
.topbar {
  background: rgba(14, 19, 31, 0.8);
  backdrop-filter: blur(10px);
  border-bottom: 1px solid var(--border);
  padding: 1rem 2rem;
  display: flex;
  justify-content: space-between;
  align-items: center;
  position: sticky;
  top: 0;
  z-index: 50;
}
.topbar-left {
  display: flex;
  align-items: center;
  gap: 1rem;
}
.menu-toggle {
  display: none;
  background: transparent;
  border: 1px solid var(--border);
  color: var(--text);
  font-size: 1.2rem;
  padding: 0.4rem;
  border-radius: 6px;
  cursor: pointer;
}
.page-title {
  margin: 0;
  font-size: 1.3rem;
  font-weight: 800;
}
.breadcrumb {
  font-size: 0.7rem;
  color: var(--text3);
  margin-top: 0.2rem;
}
.topbar-right {
  display: flex;
  align-items: center;
  gap: 1rem;
}
.db-status {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.75rem;
  color: var(--green2);
  background: rgba(16, 185, 129, 0.1);
  padding: 0.4rem 0.8rem;
  border-radius: 100px;
  border: 1px solid rgba(16, 185, 129, 0.2);
}
.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--green2);
}
.btn-backup {
  background: var(--bg3);
  border: 1px solid var(--border);
  color: var(--text);
  padding: 0.45rem 0.9rem;
  border-radius: 8px;
  font-family: inherit;
  font-size: 0.75rem;
  cursor: pointer;
  transition: var(--trans);
}
.btn-backup:hover {
  border-color: var(--accent2);
  background: var(--accent2);
}

/* Page Components */
.page {
  padding: 2rem;
  animation: fadeIn 0.3s ease;
}
@keyframes fadeIn {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

/* Stats */
.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1.5rem;
  margin-bottom: 2rem;
}
.stat-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 1.5rem;
  position: relative;
  overflow: hidden;
}
.stat-card::after {
  content: '';
  position: absolute;
  top: 0;
  right: 0;
  width: 50px;
  height: 50px;
  background: radial-gradient(circle, rgba(124,58,237,0.15) 0%, transparent 70%);
}
.stat-icon {
  font-size: 1.8rem;
  margin-bottom: 0.5rem;
}
.stat-value {
  font-size: 2.2rem;
  font-weight: 800;
  margin-bottom: 0.2rem;
}
.stat-label {
  font-size: 0.8rem;
  color: var(--text2);
}

/* Dashboard Grid */
.dashboard-grid {
  display: grid;
  grid-template-columns: 1.5fr 1fr;
  gap: 1.5rem;
}

/* Card */
.card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  overflow: hidden;
}
.card-header {
  padding: 1.25rem 1.5rem;
  border-bottom: 1px solid var(--border);
  display: flex;
  align-items: center;
}
.card-header h3 {
  margin: 0;
  font-size: 1rem;
  font-weight: 700;
  background: linear-gradient(135deg, #fff 0%, var(--text2) 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}
.card-body {
  padding: 1.5rem;
}

/* Data Table */
.table-container {
  overflow-x: auto;
}
.data-table {
  width: 100%;
  border-collapse: collapse;
}
.data-table th {
  text-align: left;
  padding: 0.75rem 1rem;
  font-size: 0.75rem;
  color: var(--text3);
  text-transform: uppercase;
  letter-spacing: 0.5px;
  border-bottom: 1px solid var(--border);
}
.data-table td {
  padding: 1rem;
  border-bottom: 1px solid rgba(34, 47, 71, 0.4);
  font-size: 0.85rem;
  vertical-align: middle;
}
.data-table tr:hover td {
  background: rgba(124, 58, 237, 0.05);
}

/* Badges & Chips */
.chip {
  display: inline-block;
  padding: 0.2rem 0.6rem;
  border-radius: 100px;
  font-size: 0.7rem;
  font-weight: 700;
}
.chip-blue { background: rgba(59, 130, 246, 0.1); color: #60a5fa; border: 1px solid rgba(59, 130, 246, 0.2); }
.chip-green { background: rgba(16, 185, 129, 0.1); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.2); }
.chip-orange { background: rgba(249, 115, 22, 0.1); color: #fb923c; border: 1px solid rgba(249, 115, 22, 0.2); }
.chip-red { background: rgba(239, 68, 68, 0.1); color: #f87171; border: 1px solid rgba(239, 68, 68, 0.2); }
.chip-purple { background: rgba(139, 92, 246, 0.1); color: #c084fc; border: 1px solid rgba(139, 92, 246, 0.2); }
.chip-gray { background: rgba(100, 116, 139, 0.1); color: #94a3b8; border: 1px solid rgba(100, 116, 139, 0.2); }

.badge {
  background: var(--accent2);
  color: #fff;
  padding: 0.15rem 0.4rem;
  border-radius: 4px;
  font-size: 0.7rem;
  margin-left: 0.5rem;
}

/* Buttons */
.btn-primary {
  background: var(--accent2);
  color: #fff;
  border: none;
  padding: 0.55rem 1.1rem;
  border-radius: 8px;
  font-family: inherit;
  font-size: 0.8rem;
  font-weight: 600;
  cursor: pointer;
  transition: var(--trans);
}
.btn-primary:hover {
  background: #8b5cf6;
  transform: translateY(-1px);
}
.btn-secondary {
  background: var(--bg3);
  border: 1px solid var(--border);
  color: var(--text);
  padding: 0.55rem 1.1rem;
  border-radius: 8px;
  font-family: inherit;
  font-size: 0.8rem;
  cursor: pointer;
  transition: var(--trans);
}
.btn-secondary:hover {
  border-color: var(--text2);
}
.btn-danger {
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.2);
  color: #f87171;
  padding: 0.4rem 0.8rem;
  border-radius: 6px;
  font-family: inherit;
  font-size: 0.75rem;
  cursor: pointer;
  transition: var(--trans);
}
.btn-danger:hover {
  background: rgba(239, 68, 68, 0.25);
}
.btn-sm {
  padding: 0.3rem 0.6rem;
  font-size: 0.75rem;
}

/* Forms */
.form-row {
  display: flex;
  gap: 1rem;
  margin-bottom: 1rem;
}
.form-row .form-group {
  flex: 1;
}

/* Modals */
.modal-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.6);
  backdrop-filter: blur(4px);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 200;
}
.modal {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 16px;
  width: 550px;
  max-width: 90vw;
  box-shadow: 0 20px 40px rgba(0,0,0,0.5);
  animation: modalIn 0.3s cubic-bezier(0.34,1.56,0.64,1);
}
@keyframes modalIn {
  from { opacity: 0; transform: scale(0.9) translateY(20px); }
  to { opacity: 1; transform: scale(1) translateY(0); }
}
.modal-header {
  padding: 1.25rem 1.5rem;
  border-bottom: 1px solid var(--border);
  display: flex;
  justify-content: space-between;
  align-items: center;
}
.modal-header h3 {
  margin: 0;
  font-size: 1.1rem;
}
.modal-header button {
  background: transparent;
  border: none;
  color: var(--text3);
  font-size: 1.2rem;
  cursor: pointer;
}
.modal-body {
  padding: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}
.modal-footer {
  padding: 1rem 1.5rem;
  border-top: 1px solid var(--border);
  display: flex;
  justify-content: flex-end;
  gap: 0.75rem;
}

/* Sınav Salon & Gözetmen Badge */
.salon-goz-badge {
  background: var(--bg3);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 0.4rem 0.8rem;
  font-size: 0.8rem;
}
.no-inv {
  color: var(--orange2);
  font-style: italic;
}

/* Akıllı Salon Hesaplama */
.salon-step {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.6rem;
  background: var(--bg3);
  border-radius: 8px;
  margin-bottom: 0.5rem;
  border: 1px solid var(--border);
}
.step-num {
  background: var(--accent2);
  color: #fff;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.75rem;
  font-weight: 700;
  flex-shrink: 0;
}

/* Toast */
.toast {
  position: fixed;
  bottom: 2rem;
  right: 2rem;
  background: var(--bg2);
  border: 1px solid var(--green2);
  color: var(--green2);
  padding: 1rem 1.5rem;
  border-radius: 10px;
  font-size: 0.85rem;
  font-weight: 600;
  box-shadow: 0 10px 25px rgba(0,0,0,0.5);
  animation: slideUp 0.3s ease;
  z-index: 999;
}
@keyframes slideUp {
  from { transform: translateY(20px); opacity: 0; }
  to { transform: translateY(0); opacity: 1; }
}

/* Conflicts & Warnings */
.conflict-card {
  background: rgba(239, 68, 68, 0.05);
  border: 1px solid rgba(239, 68, 68, 0.2);
  border-radius: 10px;
  padding: 1rem;
  margin-bottom: 1rem;
}
.conflict-title {
  color: #ef4444;
  font-weight: 700;
  font-size: 0.9rem;
  margin-bottom: 0.4rem;
}
.conflict-detail {
  font-size: 0.8rem;
  color: var(--text2);
  line-height: 1.5;
}
.no-conflict {
  text-align: center;
  padding: 2rem;
  color: var(--green2);
}

.alert-error {
  background: rgba(239, 68, 68, 0.1);
  border: 1px solid rgba(239, 68, 68, 0.25);
  color: #f87171;
  padding: 0.75rem;
  border-radius: 8px;
  font-size: 0.8rem;
}
.alert-success {
  background: rgba(16, 185, 129, 0.1);
  border: 1px solid rgba(16, 185, 129, 0.25);
  color: #34d399;
  padding: 0.75rem;
  border-radius: 8px;
  font-size: 0.8rem;
}

/* Log Style */
.log-row-rollback td {
  background: rgba(239, 68, 68, 0.04);
}

/* Gözetmen Yük Barları */
.yuk-bar-item {
  display: flex;
  align-items: center;
  gap: 1rem;
  margin-bottom: 0.85rem;
}
.yuk-name {
  min-width: 180px;
  font-size: 0.8rem;
}
.yuk-bar-wrap {
  flex: 1;
  height: 8px;
  background: var(--bg3);
  border-radius: 10px;
  overflow: hidden;
}
.yuk-bar-fill {
  height: 100%;
  background: linear-gradient(90deg, var(--accent2), #3b82f6);
  border-radius: 10px;
  transition: width 0.5s ease;
}
.yuk-count {
  font-size: 0.8rem;
  color: var(--text2);
  min-width: 60px;
  text-align: right;
}

.mazeret-tag {
  background: rgba(249, 115, 22, 0.1);
  color: #fb923c;
  font-size: 0.72rem;
  padding: 0.15rem 0.4rem;
  border-radius: 4px;
  display: inline-block;
  margin-right: 0.3rem;
  border: 1px solid rgba(249, 115, 22, 0.2);
}

/* Responsive */
@media (max-width: 1024px) {
  .stats-grid { grid-template-columns: 1fr 1fr; }
  .dashboard-grid { grid-template-columns: 1fr; }
}
@media (max-width: 768px) {
  .sidebar {
    transform: translateX(-100%);
    transition: transform var(--trans);
  }
  .sidebar.open {
    transform: translateX(0);
  }
  .main-content {
    margin-left: 0;
  }
  .menu-toggle {
    display: block;
  }
}
</style>
