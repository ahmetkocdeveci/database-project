// ====================================================
// app.js – Front‑end logic for STYS (Sınav Takvim Yönetim Sistemi)
// ====================================================

// ----------------------------------------------------
// Utility helpers
// ----------------------------------------------------
const apiBase = '/api'; // Adjust to your backend URL

function showToast(message, duration = 3000) {
  const toast = document.getElementById('backupToast');
  toast.textContent = message;
  toast.classList.remove('hidden');
  setTimeout(() => toast.classList.add('hidden'), duration);
}

function fetchJSON(url, options = {}) {
  return fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  }).then(r => {
    if (!r.ok) throw new Error(`HTTP ${r.status}`);
    return r.json();
  });
}

// ----------------------------------------------------
// Authentication (demo – replace with real auth)
// ----------------------------------------------------
let currentUser = null; // {name, role}

function doLogin() {
  const user = document.getElementById('loginUser').value.trim();
  const pass = document.getElementById('loginPass').value.trim();

  // Simple mock: check against hard‑coded credentials
  const creds = {
    App_Admin: { password: 'Admin@2025!Secure', role: 'admin' },
    App_Viewer: { password: 'Viewer@2025!ReadOnly', role: 'viewer' },
  };

  if (creds[user] && creds[user].password === pass) {
    currentUser = { name: user, role: creds[user].role };
    afterLogin();
  } else {
    document.getElementById('loginError').classList.remove('hidden');
  }
}

function afterLogin() {
  // hide login overlay, show app
  document.getElementById('loginOverlay').classList.add('hidden');
  document.getElementById('mainApp').classList.remove('hidden');

  // update sidebar user info
  document.getElementById('sidebarUser').textContent = currentUser.name;
  document.getElementById('sidebarRole').textContent = currentUser.role === 'admin' ? 'Yönetici' : 'Gözetmen';
  document.getElementById('loginRoleBadge').classList.toggle('admin', currentUser.role === 'admin');
  document.getElementById('loginRoleBadge').classList.toggle('viewer', currentUser.role === 'viewer');
  document.getElementById('loginRoleBadge').textContent = currentUser.role === 'admin' ? 'App_Admin – Tam Yetkili' : 'App_Viewer – Sınırlı';

  // hide/show admin‑only UI elements
  document.querySelectorAll('.admin-only').forEach(el => {
    el.style.display = currentUser.role === 'admin' ? '' : 'none';
  });

  // default page
  showPage('dashboard');
  loadDashboard();
}

function doLogout() {
  currentUser = null;
  // reset UI
  document.getElementById('loginOverlay').classList.remove('hidden');
  document.getElementById('mainApp').classList.add('hidden');
  document.getElementById('loginError').classList.add('hidden');
  document.getElementById('loginUser').value = '';
  document.getElementById('loginPass').value = '';
}

// ----------------------------------------------------
// Navigation & Page handling
// ----------------------------------------------------
function showPage(pageId) {
  // hide all pages
  document.querySelectorAll('.page').forEach(p => p.classList.add('hidden'));
  // activate selected page
  const page = document.getElementById(`page-${pageId}`);
  if (page) page.classList.remove('hidden');
  // update active nav item & title
  document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
  const nav = document.getElementById(`nav-${pageId}`);
  if (nav) nav.classList.add('active');
  document.getElementById('pageTitle').textContent = nav ? nav.textContent.trim() : '';
  document.getElementById('breadcrumb').textContent = `Ana Sayfa / ${nav ? nav.textContent.trim() : ''}`;

  // load page‑specific data
  switch (pageId) {
    case 'dashboard': loadDashboard(); break;
    case 'sinavlar': loadSinavlar(); break;
    case 'dersler': loadDersler(); break;
    case 'derslikler': loadDerslikler(); break;
    case 'personel': loadPersonel(); break;
    case 'oturumlar': loadOturumlar(); break;
    case 'program': loadProgram(); break;
    case 'cakisma': loadCakisma(); break;
    case 'gozetmenyuk': loadGozetmenYuk(); break;
    case 'log': loadLog(); break;
    case 'guvenlik': loadGuvenlik(); break;
    default: break;
  }
}

function toggleSidebar() {
  document.getElementById('sidebar').classList.toggle('open');
}

// ----------------------------------------------------
// Data loaders (simple fetch wrappers – adapt to your API)
// ----------------------------------------------------
async function loadDashboard() {
  try {
    const stats = await fetchJSON(`${apiBase}/stats`);
    document.getElementById('statSinavSayisi').textContent = stats.sinavCount;
    document.getElementById('statDerslikSayisi').textContent = stats.derslikCount;
    document.getElementById('statPersonelSayisi').textContent = stats.personelCount;
    document.getElementById('statCakismaSayisi').textContent = stats.cakismaCount;
    // upcoming exams list
    const yaklasan = await fetchJSON(`${apiBase}/sinavlar/upcoming`);
    const container = document.getElementById('yaklasanSinavlar');
    container.innerHTML = yaklasan.map(renderSinavCard).join('');
    // gözetmen yük grafiği – simple bar chart using divs
    const yukData = await fetchJSON(`${apiBase}/gozetmen/yuk`);
    renderYukChart(yukData);
  } catch (e) {
    console.error('Dashboard load error', e);
  }
}

function renderSinavCard(item) {
  return `<div class="card" style="margin-bottom: .5rem;">
    <div><strong>${item.dersKodu}</strong> – ${item.dersAdi}</div>
    <div>${item.tarih} (${item.oturum}) – ${item.salonSayisi} salon</div>
    <div class="chip ${item.durum === 'Planlandı' ? 'chip-blue' : 'chip-green'}">${item.durum}</div>
  </div>`;
}

function renderYukChart(data) {
  const wrap = document.getElementById('yukDagilimChart');
  if (!wrap) return;
  wrap.innerHTML = data.map(p => {
    const percent = Math.min(100, (p.toplamGorevSayisi / data[0].toplamGorevSayisi) * 100);
    return `<div class="yuk-bar-item">
      <div class="yuk-name">${p.unvan} ${p.ad} ${p.soyad}</div>
      <div class="yuk-bar-wrap"><div class="yuk-bar-fill" style="width:${percent}%"></div></div>
      <div class="yuk-count">${p.toplamGorevSayisi}</div>
    </div>`;
  }).join('');
}

async function loadSinavlar() {
  try {
    const list = await fetchJSON(`${apiBase}/sinavlar`);
    const tbody = document.getElementById('sinavTableBody');
    tbody.innerHTML = list.map(s => {
      const salonStr = s.salonlar.join(', ');
      const actionBtn = currentUser.role === 'admin' ? `<button class="btn-sm btn-danger" onclick="silSinav(${s.sinavID})">Sil</button>` : '';
      return `<tr>
        <td>${s.sinavID}</td><td>${s.dersKodu}</td><td>${s.bolumAdi}</td><td>${s.yariyil}</td>
        <td>${s.tarih}</td><td>${s.oturumKodu}</td><td>${salonStr}</td><td>${s.durum}</td>
        <td class="admin-only">${actionBtn}</td>
      </tr>`;
    }).join('');
    // populate drop‑downs for hesaplama module
    populateSelect('hesaplamaDers', list.map(s => ({value:s.dersID, text:s.dersAdi})));
    const oturumList = await fetchJSON(`${apiBase}/oturumlar`);
    populateSelect('hesaplamaOturum', oturumList.map(o => ({value:o.oturumID, text:o.tanim})));
  } catch (e) { console.error(e); }
}

function populateSelect(selectId, options) {
  const sel = document.getElementById(selectId);
  if (!sel) return;
  sel.innerHTML = options.map(o => `<option value="${o.value}">${o.text}</option>`).join('');
}

async function salonHesapla() {
  const dersID = document.getElementById('hesaplamaDers').value;
  const tarih = document.getElementById('hesaplamaTarih').value;
  const oturumID = document.getElementById('hesaplamaOturum').value;
  if (!dersID || !tarih || !oturumID) return alert('Lütfen tüm alanları doldurun');
  try {
    const result = await fetchJSON(`${apiBase}/salonHesapla`, {
      method: 'POST',
      body: JSON.stringify({dersID, tarih, oturumID})
    });
    const div = document.getElementById('hesaplamaResult');
    if (result.success) {
      const steps = result.salonlar.map((s, i) => `
        <div class="salon-step"><span class="step-num">${i+1}</span> ${s.derslikKodu} (kapasite ${s.kapasite}) – kalan ${s.kalanOgrenci}</div>`).join('');
      div.innerHTML = `<h4>Önerilen Salonlar</h4>${steps}<p>Toplam Kapasite: ${result.toplamKapasite}</p>`;
    } else {
      div.innerHTML = `<div class="alert-error">${result.message}</div>`;
    }
    div.classList.remove('hidden');
  } catch (e) { console.error(e); }
}

async function loadDersler() {
  const list = await fetchJSON(`${apiBase}/dersler`);
  const tbody = document.getElementById('dersTableBody');
  tbody.innerHTML = list.map(d => {
    const btn = currentUser.role === 'admin' ? `<button class="btn-sm btn-danger" onclick="silDers(${d.dersID})">Sil</button>` : '';
    return `<tr><td>${d.dersKodu}</td><td>${d.ad}</td><td>${d.bolumAdi}</td><td>${d.yariyil}</td><td>${d.ders_Turu}</td><td>${d.ogrenciSayisi}</td><td class="admin-only">${btn}</td></tr>`;
  }).join('');
  // fill ders dropdown for yeni sınav modal
  const sel = document.getElementById('m_dersID');
  if (sel) sel.innerHTML = list.map(d => `<option value="${d.dersID}">${d.dersKodu} – ${d.ad}</option>`).join('');
}

async function loadDerslikler() {
  const list = await fetchJSON(`${apiBase}/derslikler`);
  const tbody = document.getElementById('derslikTableBody');
  tbody.innerHTML = list.map(dl => {
    const btn = currentUser.role === 'admin' ? `<button class="btn-sm btn-danger" onclick="silDerslik(${dl.derslikID})">Sil</button>` : '';
    return `<tr><td>${dl.derslikKodu}</td><td>${dl.ad}</td><td>${dl.kat}</td><td>${dl.derslikTipi}</td><td>${dl.kapasite}</td><td>${dl.aktif ? 'Aktif' : 'Pasif'}</td><td class="admin-only">${btn}</td></tr>`;
  }).join('');
  const sel = document.getElementById('m_dkodu');
  // not needed here
}

async function loadPersonel() {
  const list = await fetchJSON(`${apiBase}/personel`);
  const tbody = document.getElementById('personelTableBody');
  tbody.innerHTML = list.map(p => {
    const btn = currentUser.role === 'admin' ? `<button class="btn-sm btn-danger" onclick="silPersonel(${p.personelID})">Sil</button>` : '';
    return `<tr><td>${p.unvan}</td><td>${p.ad} ${p.soyad}</td><td>${p.bolumAdi}</td><td>${p.email}</td><td>${p.aktif ? 'Aktif' : 'Pasif'}</td><td class="admin-only">${btn}</td></tr>`;
  }).join('');
  const sel = document.getElementById('m_pBolum');
  if (sel) {
    const bolumList = await fetchJSON(`${apiBase}/bolumler`);
    sel.innerHTML = bolumList.map(b => `<option value="${b.bolumID}">${b.bolumAdi}</option>`).join('');
  }
}

async function loadOturumlar() {
  const list = await fetchJSON(`${apiBase}/oturumlar`);
  const container = document.getElementById('oturumlarBody');
  container.innerHTML = list.map(o => `
    <div class="oturum-card">
      <div class="oturum-time">${o.baslangicSaat} - ${o.bitisSaat}</div>
      <div class="oturum-name">${o.tanim}</div>
      <div class="oturum-num">${o.oturumKodu}</div>
    </div>`).join('');
}

async function loadProgram() {
  const data = await fetchJSON(`${apiBase}/program`);
  const container = document.getElementById('programBody');
  container.innerHTML = data.map(day => `
    <div class="program-day">
      <div class="day-header">${day.tarih}</div>
      ${day.entries.map(e => `
        <div class="program-row">
          <div>${e.oturumKodu}</div>
          <div>${e.bolumAdi}</div>
          <div>${e.dersKodu} – ${e.dersAdi}</div>
          <div>${e.salonlar.join(', ')}</div>
          <div class="chip-${e.durum === 'Planlandı' ? 'blue' : 'green'}">${e.durum}</div>
        </div>`).join('')}
    </div>`).join('');
}

async function loadCakisma() {
  const data = await fetchJSON(`${apiBase}/cakisma`);
  const container = document.getElementById('cakismaBody');
  if (data.length === 0) {
    container.innerHTML = `<div class="no-conflict"><div class="big-icon">✅</div>Çakışma yok.</div>`;
    return;
  }
  container.innerHTML = data.map(r => `
    <div class="conflict-card">
      <div class="conflict-title">${r.uyariMesaji}</div>
      <div class="conflict-detail">
        <strong>${r.tarih}</strong> – ${r.oturumAdi} – ${r.bolumAdi}<br/>
        ${r.ders1Kodu} (${r.ders1Adi}) ↔ ${r.ders2Kodu} (${r.ders2Adi})
      </div>
    </div>`).join('');
}

async function loadGozetmenYuk() {
  const list = await fetchJSON(`${apiBase}/gozetmenYuk`);
  const container = document.getElementById('gozetmenYukBody');
  container.innerHTML = list.map(p => `
    <div class="yuk-bar-item">
      <div class="yuk-name">${p.unvan} ${p.ad} ${p.soyad}</div>
      <div class="yuk-bar-wrap"><div class="yuk-bar-fill" style="width:${Math.min(100, (p.toplamGorevSayisi / list[0].toplamGorevSayisi) * 100)}%"></div></div>
      <div class="yuk-count">${p.toplamGorevSayisi}</div>
    </div>`).join('');
}

async function loadLog() {
  const logs = await fetchJSON(`${apiBase}/log`);
  const tbody = document.getElementById('logTableBody');
  tbody.innerHTML = logs.map(l => {
    const rowClass = l.islemTuru.toLowerCase();
    return `<tr class="log-row-${rowClass}"><td>${l.logID}</td><td>${l.tablo}</td><td>${l.islemTuru}</td><td>${l.eskiDeger||''}</td><td>${l.yeniDeger||''}</td><td>${l.kullanici}</td><td>${l.islemTarihi}</td></tr>`;
  }).join('');
}

async function loadGuvenlik() {
  const roles = await fetchJSON(`${apiBase}/guvenlik`);
  const container = document.getElementById('guvenlikBody');
  const rows = roles.map(r => `
    <tr>
      <td>${r.role}</td>
      <td>${r.permissions.map(p => p.granted ? '<span class="perm-yes">✔</span>' : '<span class="perm-no">✖</span>').join(' ')}</td>
    </tr>`).join('');
  container.innerHTML = `<table class="role-table"><thead><tr><th>Rol</th><th>İzinler</th></tr></thead><tbody>${rows}</tbody></table>`;
}

// ----------------------------------------------------
// CRUD operations (example – implement according to your backend)
// ----------------------------------------------------
async function sinavEkle() {
  const dersID = document.getElementById('m_dersID').value;
  const tarih = document.getElementById('m_tarih').value;
  const oturumID = document.getElementById('m_oturumID').value;
  if (!dersID || !tarih || !oturumID) return alert('Lütfen tüm alanları doldurun');
  try {
    const resp = await fetchJSON(`${apiBase}/sinavOlustur`, { method: 'POST', body: JSON.stringify({dersID, tarih, oturumID}) });
    document.getElementById('m_sinavSuccess').textContent = resp.message || 'Sınav oluşturuldu';
    document.getElementById('m_sinavSuccess').classList.remove('hidden');
    closeModal('sinavModal');
    loadSinavlar();
  } catch (e) { document.getElementById('m_sinavError').textContent = e.message; document.getElementById('m_sinavError').classList.remove('hidden'); }
}

async function dersEkle() {
  const payload = {
    dersKodu: document.getElementById('m_dersKodu').value,
    bolumID: document.getElementById('m_dersBolum').value,
    ad: document.getElementById('m_dersAdi').value,
    yariyil: document.getElementById('m_yariyil').value,
    kontenjan: document.getElementById('m_kontenjan').value,
    ders_Turu: document.getElementById('m_dersTur').value,
  };
  try {
    const res = await fetchJSON(`${apiBase}/dersEkle`, { method: 'POST', body: JSON.stringify(payload) });
    alert(res.message || 'Ders eklendi');
    closeModal('dersModal');
    loadDersler();
  } catch (e) { alert('Hata: ' + e.message); }
}

async function derslikEkle() {
  const payload = {
    derslikKodu: document.getElementById('m_dkodu').value,
    ad: document.getElementById('m_dad').value,
    kat: document.getElementById('m_dkat').value,
    kapasite: document.getElementById('m_dkap').value,
    derslikTipi: document.getElementById('m_dtip').value,
  };
  try {
    const res = await fetchJSON(`${apiBase}/derslikEkle`, { method: 'POST', body: JSON.stringify(payload) });
    alert(res.message || 'Derslik eklendi');
    closeModal('derslikModal');
    loadDerslikler();
  } catch (e) { alert('Hata: ' + e.message); }
}

async function personelEkle() {
  const payload = {
    unvan: document.getElementById('m_unvan').value,
    bolumID: document.getElementById('m_pBolum').value,
    ad: document.getElementById('m_pad').value,
    soyad: document.getElementById('m_psoyad').value,
    email: document.getElementById('m_pemail').value,
  };
  try {
    const res = await fetchJSON(`${apiBase}/personelEkle`, { method: 'POST', body: JSON.stringify(payload) });
    alert(res.message || 'Personel eklendi');
    closeModal('personelModal');
    loadPersonel();
  } catch (e) { alert('Hata: ' + e.message); }
}

// ----------------------------------------------------
// Modal helper
// ----------------------------------------------------
function openModal(id) {
  document.getElementById(id).classList.remove('hidden');
}
function closeModal(id) {
  document.getElementById(id).classList.add('hidden');
  // clean possible alerts inside modal
  const modal = document.getElementById(id);
  modal.querySelectorAll('.alert-error, .alert-success').forEach(el => el.classList.add('hidden'));
}

// ----------------------------------------------------
// Backup (admin only)
// ----------------------------------------------------
function takeBackup() {
  if (currentUser.role !== 'admin') return;
  showToast('Yedek alınıyor...');
  fetchJSON(`${apiBase}/yedekle`)
    .then(r => showToast(r.message || 'Yedek alındı'))
    .catch(err => showToast('Yedek hatası: ' + err.message));
}

// ----------------------------------------------------
// Initialisation
// ----------------------------------------------------
document.addEventListener('DOMContentLoaded', () => {
  // attach login handler
  document.getElementById('loginUser').focus();
});

// Export functions for inline onclick attributes
window.doLogin = doLogin;
window.doLogout = doLogout;
window.toggleSidebar = toggleSidebar;
window.showPage = showPage;
window.salonHesapla = salonHesapla;
window.sinavEkle = sinavEkle;
window.dersEkle = dersEkle;
window.derslikEkle = derslikEkle;
window.personelEkle = personelEkle;
window.openModal = openModal;
window.closeModal = closeModal;
window.takeBackup = takeBackup;
