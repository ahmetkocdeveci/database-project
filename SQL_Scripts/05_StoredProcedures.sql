-- ============================================================
-- 05 - STORED PROCEDURES - En az 3 adet
-- ============================================================
USE SinavTakvimDB;
GO

-- ============================================================
-- SP 1: Sınav Oluştur + Salon Ata + Gözetmen Ata
--        (Transaction ile bütünlük garantisi)
-- ============================================================
CREATE OR ALTER PROCEDURE sp_SinavOlusturVeAta
    @DersID     INT,
    @Tarih      DATE,
    @OturumID   INT,
    @SinavID    INT OUTPUT,
    @Mesaj      NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DerslikIDler TABLE (DerslikID INT);
    DECLARE @OgrenciSayisi INT, @BolumID INT, @Yariyil INT, @DersKodu VARCHAR(20);

    -- Ders bilgisini al
    SELECT @OgrenciSayisi = OgrenciSayisi, @BolumID = BolumID,
           @Yariyil = Yariyil, @DersKodu = DersKodu
    FROM Dersler WHERE DersID = @DersID AND Aktif = 1;

    IF @OgrenciSayisi IS NULL
    BEGIN
        SET @Mesaj = 'Hata: Ders bulunamadı veya aktif değil.';
        RETURN -1;
    END;

    -- Dönem çakışması kontrolü
    IF EXISTS (
        SELECT 1
        FROM Sinavlar s
        INNER JOIN Dersler d ON s.DersID = d.DersID
        WHERE s.Tarih = @Tarih AND s.OturumID = @OturumID
          AND d.BolumID = @BolumID AND d.Yariyil = @Yariyil
          AND d.Ders_Turu = 'Zorunlu' AND d.DersID != @DersID
    )
    BEGIN
        SET @Mesaj = 'Hata: Aynı bölüm ve yarıyılda bu oturumda başka bir sınav var! Dönem çakışması.';
        RETURN -2;
    END;

    -- Günlük limit uyarısı (soft check)
    DECLARE @GunlukSinavSayisi INT;
    SELECT @GunlukSinavSayisi = COUNT(*)
    FROM Sinavlar s
    INNER JOIN Dersler d ON s.DersID = d.DersID
    WHERE s.Tarih = @Tarih AND d.BolumID = @BolumID AND d.Yariyil = @Yariyil;

    BEGIN TRANSACTION;
    BEGIN TRY
        -- Sınavı ekle
        INSERT INTO Sinavlar (DersID, Tarih, OturumID)
        VALUES (@DersID, @Tarih, @OturumID);
        
        SELECT @SinavID = SinavID FROM Sinavlar 
        WHERE DersID = @DersID AND Tarih = @Tarih AND OturumID = @OturumID;

        -- Optimal salon listesini bul (UDF kullan)
        DECLARE @KatOneri INT = NULL;
        DECLARE @TotalKap INT = 0;

        -- Salon ata
        DECLARE @DID INT, @DKap INT;
        DECLARE @KalanOgrenci INT = @OgrenciSayisi;
        DECLARE @SiraTablo TABLE (DerslikID INT, Kapasite INT);

        INSERT INTO @SiraTablo
        SELECT DerslikID, Kapasite
        FROM fn_OptimalSalonOnerisi(@OgrenciSayisi, @Tarih, @OturumID, @KatOneri);

        IF NOT EXISTS (SELECT 1 FROM @SiraTablo)
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Mesaj = 'Hata: Uygun boş salon bulunamadı.';
            RETURN -3;
        END;

        -- Kapasite yeterliliğini kontrol et
        SELECT @TotalKap = SUM(Kapasite) FROM @SiraTablo;
        IF @TotalKap < @OgrenciSayisi
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Mesaj = 'Hata: Mevcut boş salonların toplam kapasitesi (' +
                          CAST(@TotalKap AS VARCHAR) + ') öğrenci sayısından (' +
                          CAST(@OgrenciSayisi AS VARCHAR) + ') az!';
            RETURN -4;
        END;

        -- Salonları Sinav_Salonlari tablosuna ekle
        DECLARE @KalanKap INT = @OgrenciSayisi;
        DECLARE c CURSOR FOR SELECT DerslikID, Kapasite FROM @SiraTablo ORDER BY Kapasite DESC;
        OPEN c;
        FETCH NEXT FROM c INTO @DID, @DKap;
        WHILE @@FETCH_STATUS = 0 AND @KalanKap > 0
        BEGIN
            INSERT INTO Sinav_Salonlari (SinavID, DerslikID, OturumID, Tarih)
            VALUES (@SinavID, @DID, @OturumID, @Tarih);
            SET @KalanKap = @KalanKap - @DKap;
            FETCH NEXT FROM c INTO @DID, @DKap;
        END;
        CLOSE c; DEALLOCATE c;

        COMMIT TRANSACTION;

        IF @GunlukSinavSayisi >= 2
            SET @Mesaj = 'Başarılı. UYARI: Bu bölüm/yarıyıl için bugün 2''den fazla sınav (' +
                          CAST(@GunlukSinavSayisi+1 AS VARCHAR) + ') planlandı!';
        ELSE
            SET @Mesaj = 'Başarılı: Sınav oluşturuldu ve salonlar atandı. SinavID: ' + CAST(@SinavID AS VARCHAR);

        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @Mesaj = 'Kritik Hata: ' + ERROR_MESSAGE();
        RETURN -99;
    END CATCH;
END;
GO

PRINT 'SP sp_SinavOlusturVeAta oluşturuldu.';
GO

-- ============================================================
-- SP 2: Gözetmen Ata (Havuz sistemi + adil dağıtım)
-- ============================================================
CREATE OR ALTER PROCEDURE sp_GozetmenAta
    @SinavID   INT,
    @Mesaj     NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Tarih DATE, @OturumID INT, @BolumID INT;

    -- Sınav ve ders bilgisini al
    SELECT @Tarih = s.Tarih, @OturumID = s.OturumID, @BolumID = d.BolumID
    FROM Sinavlar s
    INNER JOIN Dersler d ON s.DersID = d.DersID
    WHERE s.SinavID = @SinavID;

    IF @Tarih IS NULL
    BEGIN
        SET @Mesaj = 'Hata: Sınav bulunamadı.';
        RETURN -1;
    END;

    -- İhtiyaç duyulan gözetmen sayısı = salon sayısı
    DECLARE @GerekliGozetmen INT;
    SELECT @GerekliGozetmen = COUNT(*) FROM Sinav_Salonlari WHERE SinavID = @SinavID;

    IF @GerekliGozetmen = 0
    BEGIN
        SET @Mesaj = 'Hata: Bu sınava salon atanmamış.';
        RETURN -2;
    END;

    -- Zaten atanmış olanları çıkar
    DECLARE @AtanmisGozetmen INT;
    SELECT @AtanmisGozetmen = COUNT(DISTINCT ga.PersonelID)
    FROM Gozetmen_Atamalari ga
    INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
    WHERE ss.SinavID = @SinavID;

    IF @AtanmisGozetmen >= @GerekliGozetmen
    BEGIN
        SET @Mesaj = 'Bilgi: Bu sınav için yeterli gözetmen zaten atanmış (' + CAST(@AtanmisGozetmen AS VARCHAR) + ' kişi).';
        RETURN 0;
    END;

    DECLARE @KalanGozetmen INT = @GerekliGozetmen - @AtanmisGozetmen;

    -- Uygun gözetmenleri bul: önce aynı bölüm, sonra fakülte havuzu
    -- Adil dağıtım: en az yüklü kişi önce gelir
    DECLARE @Adaylar TABLE (
        PersonelID INT, BolumID INT, YukPuani INT,
        ArkaArkaOturum INT, SiraNo INT IDENTITY(1,1)
    );

    INSERT INTO @Adaylar (PersonelID, BolumID, YukPuani, ArkaArkaOturum)
    SELECT
        p.PersonelID,
        p.BolumID,
        dbo.fn_GozetmenYukPuani(p.PersonelID),
        dbo.fn_ArkaArkaOturumSayisi(p.PersonelID, @Tarih, @OturumID)
    FROM Personel p
    WHERE p.Aktif = 1
      AND dbo.fn_PersonelMusaitMi(p.PersonelID, @Tarih, @OturumID) = 1
      -- Arka arkaya 3 oturum kuralı: bu oturumdan önce 3 arka arkaya görevliyse atama yapma
      AND dbo.fn_ArkaArkaOturumSayisi(p.PersonelID, @Tarih, @OturumID) < 3
      -- Zaten bu sınava atanmamış
      AND NOT EXISTS (
          SELECT 1
          FROM Gozetmen_Atamalari ga
          INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
          WHERE ss.SinavID = @SinavID AND ga.PersonelID = p.PersonelID
      )
    ORDER BY
        CASE WHEN p.BolumID = @BolumID THEN 0 ELSE 1 END,  -- önce aynı bölüm
        dbo.fn_GozetmenYukPuani(p.PersonelID) ASC;           -- sonra en az yüklü

    IF NOT EXISTS (SELECT 1 FROM @Adaylar)
    BEGIN
        SET @Mesaj = 'Hata: Hiç uygun gözetmen bulunamadı (mazeret, çakışma veya 3 oturum kuralı).';
        RETURN -3;
    END;

    -- Salon başına gözetmen ata
    DECLARE @SalonID INT;
    DECLARE @PersonelID INT;
    DECLARE @AtananSayi INT = 0;

    DECLARE salon_c CURSOR FOR
        SELECT AtamaID FROM Sinav_Salonlari WHERE SinavID = @SinavID
        AND AtamaID NOT IN (SELECT DISTINCT SinavSalonID FROM Gozetmen_Atamalari);

    OPEN salon_c;
    FETCH NEXT FROM salon_c INTO @SalonID;

    WHILE @@FETCH_STATUS = 0 AND @AtananSayi < @KalanGozetmen
    BEGIN
        -- En uygun adayı seç
        SELECT TOP 1 @PersonelID = PersonelID FROM @Adaylar
        WHERE PersonelID NOT IN (
            SELECT DISTINCT ga.PersonelID
            FROM Gozetmen_Atamalari ga
            INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
            WHERE ss.SinavID = @SinavID
        )
        ORDER BY CASE WHEN BolumID = @BolumID THEN 0 ELSE 1 END, YukPuani ASC;

        IF @PersonelID IS NOT NULL
        BEGIN
            INSERT INTO Gozetmen_Atamalari (SinavSalonID, PersonelID)
            VALUES (@SalonID, @PersonelID);
            SET @AtananSayi = @AtananSayi + 1;
        END;

        FETCH NEXT FROM salon_c INTO @SalonID;
    END;

    CLOSE salon_c; DEALLOCATE salon_c;

    SET @Mesaj = 'Başarılı: ' + CAST(@AtananSayi AS VARCHAR) + ' gözetmen atandı.';
    RETURN 0;
END;
GO

PRINT 'SP sp_GozetmenAta oluşturuldu.';
GO

-- ============================================================
-- SP 3: Sınav Güncelle (Log + Trigger tetikler)
-- ============================================================
CREATE OR ALTER PROCEDURE sp_SinavGuncelle
    @SinavID      INT,
    @YeniTarih    DATE       = NULL,
    @YeniOturumID INT        = NULL,
    @YeniDurum    NVARCHAR(20) = NULL,
    @Mesaj        NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Sinavlar WHERE SinavID = @SinavID)
    BEGIN
        SET @Mesaj = 'Hata: Sınav bulunamadı.';
        RETURN -1;
    END;

    -- Dönem çakışması kontrolü (tarih/oturum değişiyorsa)
    IF @YeniTarih IS NOT NULL OR @YeniOturumID IS NOT NULL
    BEGIN
        DECLARE @KullTarih DATE, @KullOturum INT, @DersID2 INT;
        SELECT @KullTarih = ISNULL(@YeniTarih, Tarih),
               @KullOturum = ISNULL(@YeniOturumID, OturumID),
               @DersID2 = DersID
        FROM Sinavlar WHERE SinavID = @SinavID;

        DECLARE @BolumID2 INT, @Yariyil2 INT;
        SELECT @BolumID2 = BolumID, @Yariyil2 = Yariyil FROM Dersler WHERE DersID = @DersID2;

        IF EXISTS (
            SELECT 1 FROM Sinavlar s
            INNER JOIN Dersler d ON s.DersID = d.DersID
            WHERE s.Tarih = @KullTarih AND s.OturumID = @KullOturum
              AND d.BolumID = @BolumID2 AND d.Yariyil = @Yariyil2
              AND s.SinavID != @SinavID AND d.Ders_Turu = 'Zorunlu'
        )
        BEGIN
            SET @Mesaj = 'Hata: Dönem çakışması - Aynı bölüm/yarıyıl için bu zaman diliminde başka sınav var.';
            RETURN -2;
        END;
    END;

    BEGIN TRANSACTION;
    BEGIN TRY
        UPDATE Sinavlar SET
            Tarih    = ISNULL(@YeniTarih, Tarih),
            OturumID = ISNULL(@YeniOturumID, OturumID),
            Durum    = ISNULL(@YeniDurum, Durum),
            GuncellemeTarihi = GETDATE()
        WHERE SinavID = @SinavID;

        -- Salon tarihlerini de güncelle
        IF @YeniTarih IS NOT NULL
            UPDATE Sinav_Salonlari SET Tarih = @YeniTarih WHERE SinavID = @SinavID;
        IF @YeniOturumID IS NOT NULL
            UPDATE Sinav_Salonlari SET OturumID = @YeniOturumID WHERE SinavID = @SinavID;

        COMMIT TRANSACTION;
        SET @Mesaj = 'Başarılı: Sınav güncellendi.';
        RETURN 0;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @Mesaj = 'Kritik Hata: ' + ERROR_MESSAGE();
        RETURN -99;
    END CATCH;
END;
GO

PRINT 'SP sp_SinavGuncelle oluşturuldu.';
GO

-- ============================================================
-- SP 4: Çakışma Raporu Al
-- ============================================================
CREATE OR ALTER PROCEDURE sp_CakismaRaporuAl
    @Tarih DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Dönem çakışmaları
    SELECT 'DÖNEM ÇAKIŞMASI' AS RaporTuru, * FROM vw_DakilismaRaporu
    WHERE @Tarih IS NULL OR Tarih = @Tarih;

    -- Günlük aşım uyarısı
    SELECT 'GÜNLÜK SINAV AŞIMI' AS RaporTuru, * FROM vw_GunlukSinavYogunluk
    WHERE UyariDurumu != 'Normal'
    AND (@Tarih IS NULL OR Tarih = @Tarih);
END;
GO

PRINT 'SP sp_CakismaRaporuAl oluşturuldu.';
GO

-- ============================================================
-- SP 5 (BONUS): Veritabanı Yedekleme
-- ============================================================
CREATE OR ALTER PROCEDURE sp_VeritabaniYedekle
    @YedekKlasoru NVARCHAR(256) = 'C:\Yedekler',
    @Mesaj        NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DosyaAdi NVARCHAR(512);
    DECLARE @ZamanDamgasi VARCHAR(20) = FORMAT(GETDATE(), 'yyyyMMdd_HHmmss');

    SET @DosyaAdi = @YedekKlasoru + '\SinavTakvimDB_' + @ZamanDamgasi + '.bak';

    BEGIN TRY
        DECLARE @SQL NVARCHAR(1000);
        SET @SQL = 'BACKUP DATABASE [SinavTakvimDB] TO DISK = ''' + @DosyaAdi +
                   ''' WITH FORMAT, INIT, NAME = ''SinavTakvimDB Full Backup ' + @ZamanDamgasi + ''', STATS = 10;';
        EXEC sp_executesql @SQL;

        INSERT INTO Sistem_Log (Tablo, IslemTuru, Aciklama)
        VALUES ('SinavTakvimDB', 'BACKUP', 'Yedek alındı: ' + @DosyaAdi);

        SET @Mesaj = 'Başarılı: Yedek oluşturuldu -> ' + @DosyaAdi;
        RETURN 0;
    END TRY
    BEGIN CATCH
        SET @Mesaj = 'Hata: ' + ERROR_MESSAGE() + ' | Yol: ' + @DosyaAdi;
        RETURN -1;
    END CATCH;
END;
GO

PRINT 'SP sp_VeritabaniYedekle (BONUS) oluşturuldu.';
GO
