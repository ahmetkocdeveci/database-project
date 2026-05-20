-- ============================================================
-- 03 - VIEWS (GÖRÜNÜMLER) - En az 3 adet
-- ============================================================
USE SinavTakvimDB;
GO

-- ============================================================
-- VIEW 1: Tam Sınav Programı (Sınav takvimi çıktısı)
-- ============================================================
CREATE OR ALTER VIEW vw_SinavProgrami AS
SELECT
    s.SinavID,
    s.Tarih,
    FORMAT(s.Tarih, 'dddd', 'tr-TR')   AS Gun,
    o.OturumKodu,
    o.Tanim                             AS OturumAdi,
    CONVERT(VARCHAR(5), o.BaslangicSaat) AS BaslangicSaat,
    CONVERT(VARCHAR(5), o.BitisSaat)     AS BitisSaat,
    b.BolumKodu,
    b.BolumAdi,
    d.DersKodu,
    d.Ad                                AS DersAdi,
    d.Yariyil,
    d.OgrenciSayisi,
    d.Ders_Turu,
    s.Durum,
    (
        SELECT COUNT(*)
        FROM Sinav_Salonlari ss
        WHERE ss.SinavID = s.SinavID
    )                                   AS SalonSayisi,
    (
        SELECT STRING_AGG(dk.DerslikKodu + ' (' + CAST(dk.Kapasite AS VARCHAR) + ')', ', ')
        FROM Sinav_Salonlari ss
        INNER JOIN Derslikler dk ON ss.DerslikID = dk.DerslikID
        WHERE ss.SinavID = s.SinavID
    )                                   AS AtananSalonlar,
    (
        SELECT STRING_AGG(p.Unvan + ' ' + p.Ad + ' ' + p.Soyad, ', ')
        FROM Sinav_Salonlari ss
        INNER JOIN Gozetmen_Atamalari ga ON ss.AtamaID = ga.SinavSalonID
        INNER JOIN Personel p ON ga.PersonelID = p.PersonelID
        WHERE ss.SinavID = s.SinavID
    )                                   AS GozetmenListesi
FROM Sinavlar s
INNER JOIN Dersler  d ON s.DersID   = d.DersID
INNER JOIN Bolumler b ON d.BolumID  = b.BolumID
INNER JOIN Oturumlar o ON s.OturumID = o.OturumID
WHERE s.Durum != 'İptal';
GO

PRINT 'VIEW vw_SinavProgrami oluşturuldu.';
GO

-- ============================================================
-- VIEW 2: Gözetmen Yük Analizi
-- ============================================================
CREATE OR ALTER VIEW vw_GozetmenYukAnalizi AS
SELECT
    p.PersonelID,
    p.Unvan,
    p.Ad,
    p.Soyad,
    b.BolumKodu,
    b.BolumAdi,
    COUNT(ga.AtamaID)           AS ToplamGorevSayisi,
    SUM(
        DATEDIFF(MINUTE, o.BaslangicSaat, o.BitisSaat)
    )                           AS ToplamDakika,
    CAST(SUM(
        DATEDIFF(MINUTE, o.BaslangicSaat, o.BitisSaat)
    ) / 60.0 AS DECIMAL(6,2))  AS ToplamSaat,
    STRING_AGG(
        CONVERT(VARCHAR(10), ss_t.Tarih, 120) + ' ' + o.OturumKodu,
        ', '
    )                           AS GorevDetay
FROM Personel p
INNER JOIN Bolumler b ON p.BolumID = b.BolumID
LEFT JOIN Gozetmen_Atamalari ga ON p.PersonelID = ga.PersonelID
LEFT JOIN Sinav_Salonlari ss_t ON ga.SinavSalonID = ss_t.AtamaID
LEFT JOIN Oturumlar o ON ss_t.OturumID = o.OturumID
WHERE p.Aktif = 1
GROUP BY p.PersonelID, p.Unvan, p.Ad, p.Soyad, b.BolumKodu, b.BolumAdi;
GO

PRINT 'VIEW vw_GozetmenYukAnalizi oluşturuldu.';
GO

-- ============================================================
-- VIEW 3: Derslik Doluluk Durumu (Tarih ve Oturum bazlı)
-- ============================================================
CREATE OR ALTER VIEW vw_DerslikDoluluk AS
SELECT
    dk.DerslikID,
    dk.DerslikKodu,
    dk.Ad                               AS DerslikAdi,
    dk.Kat,
    dk.Kapasite,
    dk.DerslikTipi,
    ss.Tarih,
    o.OturumKodu,
    o.Tanim                             AS OturumAdi,
    CONVERT(VARCHAR(5), o.BaslangicSaat) AS BaslangicSaat,
    CONVERT(VARCHAR(5), o.BitisSaat)     AS BitisSaat,
    CASE WHEN ss.SinavID IS NOT NULL THEN 'Dolu' ELSE 'Boş' END AS Durum,
    d.DersKodu,
    d.Ad                                AS DersAdi
FROM Derslikler dk
CROSS JOIN (
    SELECT DISTINCT Tarih FROM Sinavlar WHERE Durum != 'İptal'
) t
CROSS JOIN Oturumlar o
LEFT JOIN Sinav_Salonlari ss
    ON dk.DerslikID = ss.DerslikID AND t.Tarih = ss.Tarih AND o.OturumID = ss.OturumID
LEFT JOIN Sinavlar sv   ON ss.SinavID = sv.SinavID
LEFT JOIN Dersler d     ON sv.DersID  = d.DersID
WHERE dk.Aktif = 1 AND o.Aktif = 1;
GO

PRINT 'VIEW vw_DerslikDoluluk oluşturuldu.';
GO

-- ============================================================
-- VIEW 4: Dönem Çakışma Raporu (Uyarı listesi)
-- ============================================================
CREATE OR ALTER VIEW vw_DakilismaRaporu AS
SELECT
    s1.Tarih,
    o.OturumKodu,
    o.Tanim  AS OturumAdi,
    d1.Yariyil,
    b1.BolumAdi,
    d1.DersKodu AS Ders1Kodu, d1.Ad AS Ders1Adi,
    d2.DersKodu AS Ders2Kodu, d2.Ad AS Ders2Adi,
    'ÇAKIŞMA: Aynı yarıyıl/bölüm, aynı oturum!' AS UyariMesaji
FROM Sinavlar s1
INNER JOIN Sinavlar s2
    ON s1.SinavID < s2.SinavID
    AND s1.Tarih    = s2.Tarih
    AND s1.OturumID = s2.OturumID
INNER JOIN Dersler  d1 ON s1.DersID = d1.DersID
INNER JOIN Dersler  d2 ON s2.DersID = d2.DersID
INNER JOIN Bolumler b1 ON d1.BolumID = b1.BolumID
INNER JOIN Oturumlar o ON s1.OturumID = o.OturumID
WHERE d1.BolumID  = d2.BolumID
  AND d1.Yariyil  = d2.Yariyil
  AND d1.Ders_Turu = 'Zorunlu'
  AND d2.Ders_Turu = 'Zorunlu';
GO

PRINT 'VIEW vw_DakilismaRaporu oluşturuldu.';
GO

-- ============================================================
-- VIEW 5: Günlük Sınav Yoğunluk Raporu (Uyarı: 2'den fazla sınav)
-- ============================================================
CREATE OR ALTER VIEW vw_GunlukSinavYogunluk AS
SELECT
    s.Tarih,
    d.Yariyil,
    d.BolumID,
    b.BolumAdi,
    COUNT(s.SinavID) AS SinavSayisi,
    CASE WHEN COUNT(s.SinavID) > 2 THEN 'UYARI: Günde 2+ sınav!' ELSE 'Normal' END AS UyariDurumu
FROM Sinavlar s
INNER JOIN Dersler  d ON s.DersID  = d.DersID
INNER JOIN Bolumler b ON d.BolumID = b.BolumID
WHERE s.Durum != 'İptal' AND d.Ders_Turu = 'Zorunlu'
GROUP BY s.Tarih, d.Yariyil, d.BolumID, b.BolumAdi;
GO

PRINT 'VIEW vw_GunlukSinavYogunluk oluşturuldu.';
GO

-- App_Viewer'a sadece VIEW okuma yetkisi ver
GRANT SELECT ON vw_SinavProgrami      TO App_Viewer;
GRANT SELECT ON vw_GozetmenYukAnalizi TO App_Viewer;
GRANT SELECT ON vw_DerslikDoluluk     TO App_Viewer;
GRANT SELECT ON vw_DakilismaRaporu   TO App_Viewer;
GRANT SELECT ON vw_GunlukSinavYogunluk TO App_Viewer;
GO

PRINT 'Tüm VIEW''ler oluşturuldu ve izinler verildi.';
GO
