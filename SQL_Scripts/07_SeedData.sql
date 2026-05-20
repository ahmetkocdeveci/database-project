-- ============================================================
-- 07 - ÖRNEK VERİ (Seed Data)
-- ============================================================
USE SinavTakvimDB;
GO

-- Bölümler
INSERT INTO Bolumler (BolumKodu, BolumAdi) VALUES
('BMU', 'Bilgisayar Mühendisliği'),
('EMU', 'Elektrik-Elektronik Mühendisliği'),
('MMU', 'Makine Mühendisliği'),
('YMU', 'Yazılım Mühendisliği'),
('ENM', 'Endüstri Mühendisliği');
GO

-- Oturumlar (5 adet slot)
INSERT INTO Oturumlar (OturumKodu, Tanim, BaslangicSaat, BitisSaat) VALUES
('OTR-1', 'Sabah 1. Oturum', '09:00', '10:30'),
('OTR-2', 'Sabah 2. Oturum', '11:00', '12:30'),
('OTR-3', 'Öğleden Sonra 1. Oturum', '13:30', '15:00'),
('OTR-4', 'Öğleden Sonra 2. Oturum', '15:30', '17:00'),
('OTR-5', 'Akşam Oturumu', '17:30', '19:00');
GO

-- Derslikler
INSERT INTO Derslikler (DerslikKodu, Ad, Kat, Kapasite, DerslikTipi) VALUES
('AMF-1',  'Amfi-1 (Ana Bina)',       0, 120, 'Amfi'),
('AMF-2',  'Amfi-2 (Ana Bina)',       0, 100, 'Amfi'),
('Z-01',   'Z Blok Sınıf 01',         0,  60, 'Sinif'),
('Z-02',   'Z Blok Sınıf 02',         0,  60, 'Sinif'),
('Z-03',   'Z Blok Sınıf 03',         0,  50, 'Sinif'),
('A-101',  'A Blok 1.Kat - 101',      1,  60, 'Sinif'),
('A-102',  'A Blok 1.Kat - 102',      1,  60, 'Sinif'),
('A-201',  'A Blok 2.Kat - 201',      2,  45, 'Sinif'),
('LAB-01', 'Bilgisayar Laboratuvarı', 1,  30, 'Lab'),
('LAB-02', 'Elektronik Laboratuvarı', 1,  30, 'Lab');
GO

-- Personel
INSERT INTO Personel (BolumID, Unvan, Ad, Soyad, Email) VALUES
(1, 'Prof. Dr.',         'Ahmet',   'Yıldız',    'ahmet.yildiz@hfttf.edu.tr'),
(1, 'Doç. Dr.',          'Mehmet',  'Kaya',       'mehmet.kaya@hfttf.edu.tr'),
(1, 'Dr. Öğr. Üyesi',    'Zeynep',  'Çelik',      'zeynep.celik@hfttf.edu.tr'),
(1, 'Arş. Gör.',         'Burak',   'Demir',      'burak.demir@hfttf.edu.tr'),
(2, 'Prof. Dr.',         'Fatma',   'Arslan',     'fatma.arslan@hfttf.edu.tr'),
(2, 'Dr. Öğr. Üyesi',    'Ali',     'Şahin',      'ali.sahin@hfttf.edu.tr'),
(2, 'Arş. Gör.',         'Selin',   'Güneş',      'selin.gunes@hfttf.edu.tr'),
(3, 'Prof. Dr.',         'Hasan',   'Özturk',     'hasan.ozturk@hfttf.edu.tr'),
(3, 'Öğr. Gör.',         'Ayşe',    'Kurt',       'ayse.kurt@hfttf.edu.tr'),
(4, 'Doç. Dr.',          'Emre',    'Yılmaz',     'emre.yilmaz@hfttf.edu.tr'),
(4, 'Dr. Öğr. Üyesi',    'Cansu',   'Polat',      'cansu.polat@hfttf.edu.tr'),
(4, 'Arş. Gör. Dr.',     'Tarık',   'Aydın',      'tarik.aydin@hfttf.edu.tr'),
(5, 'Öğr. Gör. Dr.',     'Gülşen',  'Koç',        'gulsen.koc@hfttf.edu.tr'),
(5, 'Arş. Gör.',         'Murat',   'Doğan',      'murat.dogan@hfttf.edu.tr');
GO

-- Personel Mazeret (bazı günler izinli)
INSERT INTO Personel_Durum (PersonelID, Tarih, OturumID, MazeretTuru, Uygun) VALUES
(1, '2025-06-10', NULL, 'Kongre', 0),    -- Prof. Ahmet Yıldız tüm gün kongrede
(2, '2025-06-11', 1,   'Danışmanlık Saati', 0),  -- Doç. Mehmet 1. oturumda danışmanlık
(3, '2025-06-12', NULL, 'İzinli', 0),
(5, '2025-06-10', 2,   'Danışmanlık Saati', 0);
GO

-- Dersler (Yarıyıl bazlı)
INSERT INTO Dersler (BolumID, DersKodu, Ad, Ders_Turu, OgrenciSayisi, Yariyil) VALUES
-- BMU 1. Yarıyıl
(1, 'BMU 1101', 'Matematik I',                   'Zorunlu',  95, 1),
(1, 'BMU 1103', 'Fizik I',                        'Zorunlu',  90, 1),
(1, 'BMU 1105', 'Programlamaya Giriş',            'Zorunlu',  95, 1),
-- BMU 3. Yarıyıl
(1, 'YZM 2126', 'Veritabanı Sistemlerine Giriş', 'Zorunlu', 132, 3),
(1, 'BMU 2103', 'Veri Yapıları ve Algoritmalar',  'Zorunlu',  85, 3),
(1, 'BMU 2101', 'Ayrık Matematik',                'Zorunlu',  88, 3),
-- BMU 5. Yarıyıl
(1, 'BMU 3101', 'Yapay Zeka',                     'Zorunlu',  70, 5),
(1, 'BMU 3103', 'İşletim Sistemleri',             'Zorunlu',  75, 5),
-- YMU 3. Yarıyıl
(4, 'YMU 2101', 'Nesne Yönelimli Prog.',          'Zorunlu',  80, 3),
(4, 'YMU 2103', 'Yazılım Mühendisliği',           'Zorunlu',  78, 3),
-- EMU 2. Yarıyıl
(2, 'EMU 1201', 'Devre Analizi',                  'Zorunlu',  65, 2),
(2, 'EMU 1203', 'Elektromanyetik Alan Teorisi',   'Zorunlu',  60, 2),
-- Seçmeli
(1, 'BMU 4901', 'Makine Öğrenmesi',               'Seçmeli',  45, 7),
(4, 'YMU 4901', 'Mobil Uygulama Geliştirme',      'Seçmeli',  38, 7);
GO

PRINT 'Örnek veriler başarıyla eklendi.';
GO

-- Örnek Sınavlar
INSERT INTO Sinavlar (DersID, Tarih, OturumID) VALUES
(1,  '2025-06-09', 1),  -- Matematik I
(2,  '2025-06-09', 2),  -- Fizik I
(4,  '2025-06-10', 1),  -- YZM 2126 Veritabanı
(5,  '2025-06-10', 2),  -- Veri Yapıları
(7,  '2025-06-11', 1),  -- Yapay Zeka
(9,  '2025-06-10', 3),  -- YMU NOP
(11, '2025-06-12', 1),  -- Devre Analizi
(3,  '2025-06-09', 3);  -- Programlamaya Giriş
GO

-- Örnek Salon Atamaları (Sadece bazıları - otomatik SP ile yapılacaklar hariç)
-- Matematik I (95 kişi) -> AMF-1 (120)
INSERT INTO Sinav_Salonlari (SinavID, DerslikID, OturumID, Tarih)
SELECT s.SinavID, d.DerslikID, s.OturumID, s.Tarih
FROM Sinavlar s
CROSS JOIN Derslikler d
WHERE s.DersID = 1 AND d.DerslikKodu = 'AMF-1';

-- Fizik I (90 kişi) -> AMF-2 (100)
INSERT INTO Sinav_Salonlari (SinavID, DerslikID, OturumID, Tarih)
SELECT s.SinavID, d.DerslikID, s.OturumID, s.Tarih
FROM Sinavlar s
CROSS JOIN Derslikler d
WHERE s.DersID = 2 AND d.DerslikKodu = 'AMF-2';

-- YZM 2126 (132 kişi) -> AMF-1 (120) + Z-01 (60) = 180 >= 132 ✓
INSERT INTO Sinav_Salonlari (SinavID, DerslikID, OturumID, Tarih)
SELECT s.SinavID, d.DerslikID, s.OturumID, s.Tarih
FROM Sinavlar s
CROSS JOIN Derslikler d
WHERE s.DersID = 4 AND d.DerslikKodu IN ('AMF-1', 'Z-01');

PRINT 'Örnek sınav ve salon atamaları tamamlandı.';
GO
