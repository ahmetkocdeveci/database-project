-- ============================================================
-- 07 - ÖRNEK GERÇEKÇİ VERİLER (Seed Data - Hoca Kriterlerine Uygun)
-- ============================================================
USE SinavTakvimDB;
GO

-- Eski verileri güvenli bir şekilde temizle (Sıralı Delete)
DELETE FROM Gozetmen_Atamalari;
DELETE FROM Sinav_Salonlari;
DELETE FROM Sinavlar;
DELETE FROM Personel_Durum;
DELETE FROM Personel;
DELETE FROM Dersler;
DELETE FROM Derslikler;
DELETE FROM Oturumlar;
DELETE FROM Bolumler;
DELETE FROM Sistem_Log;
GO

-- ============================================================
-- 1. BÖLÜMLER
-- ============================================================
INSERT INTO Bolumler (BolumKodu, BolumAdi) VALUES
('YMU', 'Yazılım Mühendisliği'),
('ELM', 'Elektrik Mühendisliği'),
('MKM', 'Makine Mühendisliği'),
('MKT', 'Mekatronik Mühendisliği'),
('ESM', 'Enerji Sistemleri Mühendisliği');
GO

-- ============================================================
-- 2. OTURUMLAR
-- ============================================================
INSERT INTO Oturumlar (OturumKodu, Tanim, BaslangicSaat, BitisSaat) VALUES
('OTR-1', 'Sabah-1', '09:00', '10:00'),
('OTR-2', 'Sabah-2', '10:30', '11:30'),
('OTR-3', 'Öğle', '12:00', '13:00'),
('OTR-4', 'Öğleden Sonra-1', '13:45', '14:45'),
('OTR-5', 'Öğleden Sonra-2', '15:15', '16:30');
GO

-- ============================================================
-- 3. DERSLİKLER (Hocanın Duyurusundaki Birebir Kodlar ve Sınav Kontenjanları)
-- ============================================================
INSERT INTO Derslikler (DerslikKodu, Ad, Kat, Kapasite, DerslikTipi) VALUES
-- Küçük Sınıflar (Sınav Kontenjanı: 36)
('205', 'Derslik 205 (Küçük)', 2, 36, 'Sinif'),
('206', 'Derslik 206 (Küçük)', 2, 36, 'Sinif'),
('207', 'Derslik 207 (Küçük)', 2, 36, 'Sinif'),
('208', 'Derslik 208 (Küçük)', 2, 36, 'Sinif'),
('305', 'Derslik 305 (Küçük)', 3, 36, 'Sinif'),
('306', 'Derslik 306 (Küçük)', 3, 36, 'Sinif'),
('307', 'Derslik 307 (Küçük)', 3, 36, 'Sinif'),
('308', 'Derslik 308 (Küçük)', 3, 36, 'Sinif'),

-- Orta Sınıflar
('309', 'Derslik 309 (Orta - 40)', 3, 40, 'Sinif'),
('311', 'Derslik 311 (Orta - 50)', 3, 50, 'Sinif'),

-- Büyük Sınıflar (Sınav Kontenjanı: 60)
('209', 'Derslik 209 (Büyük)', 2, 60, 'Amfi'),
('210', 'Derslik 210 (Büyük)', 2, 60, 'Amfi'),
('310', 'Derslik 310 (Büyük)', 3, 60, 'Amfi'),
('409', 'Derslik 409 (Büyük)', 4, 60, 'Amfi'),
('410', 'Derslik 410 (Büyük)', 4, 60, 'Amfi');
GO

-- ============================================================
-- 4. PERSONEL (Bölüm Akademik Kadroları)
-- ============================================================
DECLARE @YMU_ID INT, @ELM_ID INT, @MKM_ID INT, @MKT_ID INT, @ESM_ID INT;
SELECT @YMU_ID = BolumID FROM Bolumler WHERE BolumKodu = 'YMU';
SELECT @ELM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'ELM';
SELECT @MKM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'MKM';
SELECT @MKT_ID = BolumID FROM Bolumler WHERE BolumKodu = 'MKT';
SELECT @ESM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'ESM';

-- Yazılım Mühendisliği Akademik Kadrosu
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(@YMU_ID, 'Prof. Dr.', 'Ahmet', 'Koçdeveci', 'ahmet.kocdeveci@hfttf.edu.tr'),
(@YMU_ID, 'Doç. Dr.', 'Hakan', 'Işık', 'hakan.isik@hfttf.edu.tr'),
(@YMU_ID, 'Dr. Öğr. Üyesi', 'Merve', 'Taş', 'merve.tas@hfttf.edu.tr'),
(@YMU_ID, 'Öğr. Gör.', 'Sinan', 'Yalçın', 'sinan.yalcin@hfttf.edu.tr'),
(@YMU_ID, 'Arş. Gör. Dr.', 'Canan', 'Demir', 'canan.demir@hfttf.edu.tr'),
(@YMU_ID, 'Arş. Gör.', 'Uğur', 'Sarı', 'ugur.sari@hfttf.edu.tr');

-- Elektrik Mühendisliği Akademik Kadrosu
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(@ELM_ID, 'Prof. Dr.', 'Süleyman', 'Güneş', 'suleyman.gunes@hfttf.edu.tr'),
(@ELM_ID, 'Dr. Öğr. Üyesi', 'Bülent', 'Yıldırım', 'bulent.yildirim@hfttf.edu.tr'),
(@ELM_ID, 'Öğr. Gör.', 'Elif', 'Polat', 'elif.polat@hfttf.edu.tr'),
(@ELM_ID, 'Arş. Gör.', 'Oğuz', 'Şen', 'oguz.sen@hfttf.edu.tr');

-- Makine Mühendisliği Akademik Kadrosu
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(@MKM_ID, 'Prof. Dr.', 'Cemil', 'Yılmaz', 'cemil.yilmaz@hfttf.edu.tr'),
(@MKM_ID, 'Doç. Dr.', 'Zeki', 'Öztürk', 'zeki.ozturk@hfttf.edu.tr'),
(@MKM_ID, 'Dr. Öğr. Üyesi', 'Deniz', 'Aksoy', 'deniz.aksoy@hfttf.edu.tr'),
(@MKM_ID, 'Arş. Gör.', 'Mustafa', 'Kaya', 'mustafa.kaya@hfttf.edu.tr');

-- Mekatronik Mühendisliği Akademik Kadrosu
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(@MKT_ID, 'Prof. Dr.', 'Murat', 'Çelik', 'murat.celik@hfttf.edu.tr'),
(@MKT_ID, 'Dr. Öğr. Üyesi', 'Selin', 'Köse', 'selin.kose@hfttf.edu.tr'),
(@MKT_ID, 'Arş. Gör.', 'Fatih', 'Aydın', 'fatih.aydin@hfttf.edu.tr');

-- Enerji Sistemleri Mühendisliği Akademik Kadrosu
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(@ESM_ID, 'Prof. Dr.', 'Güler', 'Arslan', 'guler.arslan@hfttf.edu.tr'),
(@ESM_ID, 'Öğr. Gör. Dr.', 'Kemal', 'Yurt', 'kemal.yurt@hfttf.edu.tr'),
(@ESM_ID, 'Arş. Gör.', 'Ebru', 'Doğan', 'ebru.dogan@hfttf.edu.tr');
GO

-- ============================================================
-- 5. PERSONEL MAZERET (İzin / Yoğunluk Tanımları)
-- ============================================================
-- YMU Bölüm Başkanı Prof. Dr. Ahmet Koçdeveci 10 Haziran'da İzinli
INSERT INTO Personel_Durum (PersonelID, Tarih, OturumID, MazeretTuru, Uygun, Aciklama)
SELECT PersonelID, '2026-06-10', NULL, 'İzinli', 0, 'Yıllık İzin'
FROM Personel WHERE Email = 'ahmet.kocdeveci@hfttf.edu.tr';

-- YMU Arş. Gör. Uğur Sarı 11 Haziran 1. Oturumda Danışmanlık mazeretli
INSERT INTO Personel_Durum (PersonelID, Tarih, OturumID, MazeretTuru, Uygun, Aciklama)
SELECT PersonelID, '2026-06-11', 1, 'Danışmanlık Saati', 0, 'Öğrenci Görüşmesi'
FROM Personel WHERE Email = 'ugur.sari@hfttf.edu.tr';
GO

-- ============================================================
-- 6. DERSLER (2025-2026 Güz ve Bahar Dönemleri / 1-8. Yarıyıllar)
-- Ders Kontenjanı Formülü:
-- Küçük Sınıflar (205) -> 60 kişi (Multi-salon testi için ideal: 36 + 36 gerekir!)
-- 309 Nolu Sınıf -> 80 kişi
-- 311 Nolu Sınıf -> 50 kişi
-- Büyük Sınıflar (209) -> 150 kişi (Multi-salon testi için ideal: 60 + 60 + 36 gerekir!)
-- ============================================================
DECLARE @YMU_ID INT, @ELM_ID INT, @MKM_ID INT, @MKT_ID INT, @ESM_ID INT;
SELECT @YMU_ID = BolumID FROM Bolumler WHERE BolumKodu = 'YMU';
SELECT @ELM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'ELM';
SELECT @MKM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'MKM';
SELECT @MKT_ID = BolumID FROM Bolumler WHERE BolumKodu = 'MKT';
SELECT @ESM_ID = BolumID FROM Bolumler WHERE BolumKodu = 'ESM';

INSERT INTO Dersler (BolumID, DersKodu, Ad, Ders_Turu, OgrenciSayisi, Yariyil) VALUES
-- ==================== YAZILIM MÜHENDİSLİĞİ ====================
-- Güz Dönemi Dersleri (1, 3, 5, 7. Yarıyıllar)
(@YMU_ID, 'YMU 101', 'Algoritma ve Programlama I', 'Zorunlu', 60, 1),
(@YMU_ID, 'YMU 201', 'Nesne Yönelimli Programlama', 'Zorunlu', 80, 3),
(@YMU_ID, 'YMU 301', 'Yazılım Tasarımı ve Mimarisi', 'Zorunlu', 150, 5),
(@YMU_ID, 'YMU 401', 'Bulut Bilişim Teknolojileri', 'Zorunlu', 50, 7),
-- Bahar Dönemi Dersleri (2, 4, 6, 8. Yarıyıllar)
(@YMU_ID, 'YMU 102', 'Algoritma ve Programlama II', 'Zorunlu', 60, 2),
(@YMU_ID, 'YZM 2126', 'Veritabanı Sistemlerine Giriş', 'Zorunlu', 150, 4), -- Büyük Sınıflar (150)
(@YMU_ID, 'YMU 302', 'Web Uygulama Geliştirme', 'Zorunlu', 80, 6),
(@YMU_ID, 'YMU 402', 'Yazılım Kalite Güvencesi ve Test', 'Zorunlu', 50, 8),
-- Seçmeli Dersler
(@YMU_ID, 'YMU 451', 'Yapay Öğrenmeye Giriş', 'Seçmeli', 36, 7),

-- ==================== ELEKTRİK MÜHENDİSLİĞİ ====================
-- Güz Dönemi Dersleri
(@ELM_ID, 'ELM 101', 'Devre Analizi I', 'Zorunlu', 150, 1),
(@ELM_ID, 'ELM 201', 'Elektromanyetik Alan Teorisi', 'Zorunlu', 60, 3),
(@ELM_ID, 'ELM 301', 'Sinyaller ve Sistemler', 'Zorunlu', 80, 5),
-- Bahar Dönemi Dersleri
(@ELM_ID, 'ELM 102', 'Devre Analizi II', 'Zorunlu', 150, 2),
(@ELM_ID, 'ELM 202', 'Elektronik Devreleri', 'Zorunlu', 60, 4),
(@ELM_ID, 'ELM 302', 'Kontrol Sistemleri', 'Zorunlu', 50, 6),

-- ==================== MAKİNE MÜHENDİSLİĞİ ====================
-- Güz Dönemi Dersleri
(@MKM_ID, 'MKM 101', 'Teknik Resim', 'Zorunlu', 60, 1),
(@MKM_ID, 'MKM 201', 'Statik', 'Zorunlu', 80, 3),
(@MKM_ID, 'MKM 301', 'Akışkanlar Mekaniği I', 'Zorunlu', 150, 5),
-- Bahar Dönemi Dersleri
(@MKM_ID, 'MKM 102', 'Bilgisayar Destekli Tasarım', 'Zorunlu', 60, 2),
(@MKM_ID, 'MKM 202', 'Dinamik', 'Zorunlu', 80, 4),
(@MKM_ID, 'MKM 302', 'Isı Transferi', 'Zorunlu', 50, 6),

-- ==================== MEKATRONİK MÜHENDİSLİĞİ ====================
-- Güz Dönemi Dersleri
(@MKT_ID, 'MKT 101', 'Mekatronik Mühendisliğine Giriş', 'Zorunlu', 60, 1),
(@MKT_ID, 'MKT 201', 'Mikrodenetleyiciler', 'Zorunlu', 80, 3),
(@MKT_ID, 'MKT 301', 'Robotik Sistemler', 'Zorunlu', 150, 5),
-- Bahar Dönemi Dersleri
(@MKT_ID, 'MKT 102', 'Sistem Dinamiği', 'Zorunlu', 60, 2),
(@MKT_ID, 'MKT 202', 'Sensörler ve Dönüştürücüler', 'Zorunlu', 50, 4),
(@MKT_ID, 'MKT 302', 'Endüstriyel Otomasyon', 'Zorunlu', 80, 6),

-- ==================== ENERJİ SİSTEMLERİ MÜHENDİSLİĞİ ====================
-- Güz Dönemi Dersleri
(@ESM_ID, 'ESM 101', 'Enerji Teknolojileri', 'Zorunlu', 50, 1),
(@ESM_ID, 'ESM 201', 'Termodinamik I', 'Zorunlu', 60, 3),
(@ESM_ID, 'ESM 301', 'Güneş Enerjisi Sistemleri', 'Zorunlu', 80, 5),
-- Bahar Dönemi Dersleri
(@ESM_ID, 'ESM 102', 'Termodinamik II', 'Zorunlu', 60, 2),
(@ESM_ID, 'ESM 202', 'Rüzgar Enerjisi', 'Zorunlu', 50, 4),
(@ESM_ID, 'ESM 302', 'Enerji Depolama Sistemleri', 'Zorunlu', 80, 6);
GO

-- ============================================================
-- 7. ÖRNEK SINAV VE SALON/GÖZETMEN ATAMALARI (1 HAZİRAN İÇİN HAZIRLIK)
-- ============================================================
-- Sınav 1: YMU 201 (80 Kişi) -> 10 Haziran 2026, Oturum 1 (Sabah-1)
-- 80 Kişi olduğu için otomatik olarak 2 salon alacaktır.
DECLARE @DersID INT, @SinavID INT, @Mesaj NVARCHAR(500);
SELECT @DersID = DersID FROM Dersler WHERE DersKodu = 'YMU 201';
EXEC sp_SinavOlusturVeAta @DersID, '2026-06-10', 1, @SinavID OUTPUT, @Mesaj OUTPUT;
PRINT @Mesaj;

-- Sınav 1'in gözetmenlerini otomatik ata (Yazarız ve adil dağıtır)
EXEC sp_GozetmenAta @SinavID, @Mesaj OUTPUT;
PRINT @Mesaj;

-- Sınav 2: YMU 301 (150 Kişi) -> 10 Haziran 2026, Oturum 3 (Öğle - 1. ve 2. oturumlar ardışık boşluk kuralı gereği atlanmıştır)
DECLARE @DersID2 INT, @SinavID2 INT, @Mesaj2 NVARCHAR(500);
SELECT @DersID2 = DersID FROM Dersler WHERE DersKodu = 'YMU 301';
EXEC sp_SinavOlusturVeAta @DersID2, '2026-06-10', 3, @SinavID2 OUTPUT, @Mesaj2 OUTPUT;
PRINT @Mesaj2;

EXEC sp_GozetmenAta @SinavID2, @Mesaj2 OUTPUT;
PRINT @Mesaj2;

-- Sınav 3: YZM 2126 (150 Kişi) -> 11 Haziran 2026, Oturum 1 (Sabah-1)
DECLARE @DersID3 INT, @SinavID3 INT, @Mesaj3 NVARCHAR(500);
SELECT @DersID3 = DersID FROM Dersler WHERE DersKodu = 'YZM 2126';
EXEC sp_SinavOlusturVeAta @DersID3, '2026-06-11', 1, @SinavID3 OUTPUT, @Mesaj3 OUTPUT;
PRINT @Mesaj3;

EXEC sp_GozetmenAta @SinavID3, @Mesaj3 OUTPUT;
PRINT @Mesaj3;
GO

PRINT 'Tüm hoca kriterlerine uygun Seed Veriler başarıyla yüklendi.';
GO
