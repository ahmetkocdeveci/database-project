-- ============================================================
-- 06 - TRIGGERS (TETİKLEYİCİLER) - En az 2 adet
-- ============================================================
USE SinavTakvimDB;
GO

-- ============================================================
-- TRIGGER 1: Sınav Güncelleme Log Kaydı
-- Sınav tarihi veya oturumu değiştirildiğinde log yaz
-- ============================================================
CREATE OR ALTER TRIGGER trg_Sinav_GuncellemeSonrasi
ON Sinavlar
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SinavID     INT;
    DECLARE @EskiTarih   DATE;
    DECLARE @EskiOturum  NVARCHAR(50);
    DECLARE @YeniTarih   DATE;
    DECLARE @YeniOturum  NVARCHAR(50);
    DECLARE @EskiDurum   NVARCHAR(20);
    DECLARE @YeniDurum   NVARCHAR(20);
    DECLARE @DersAdi     NVARCHAR(150);

    SELECT
        @SinavID    = i.SinavID,
        @YeniTarih  = i.Tarih,
        @YeniDurum  = i.Durum,
        @EskiTarih  = d.Tarih,
        @EskiDurum  = d.Durum
    FROM inserted i
    INNER JOIN deleted d ON i.SinavID = d.SinavID;

    SELECT @DersAdi    = Dersler.Ad
    FROM Sinavlar
    INNER JOIN Dersler ON Sinavlar.DersID = Dersler.DersID
    WHERE Sinavlar.SinavID = @SinavID;

    SELECT @YeniOturum = Tanim FROM Oturumlar
    INNER JOIN inserted ON inserted.OturumID = Oturumlar.OturumID;

    SELECT @EskiOturum = Tanim FROM Oturumlar
    INNER JOIN deleted ON deleted.OturumID = Oturumlar.OturumID;

    -- Sadece anlamlı değişiklik varsa log at
    IF @EskiTarih != @YeniTarih OR @EskiOturum != @YeniOturum OR @EskiDurum != @YeniDurum
    BEGIN
        INSERT INTO Sistem_Log (Tablo, IslemTuru, KayitID, EskiDeger, YeniDeger, Aciklama)
        VALUES (
            'Sinavlar',
            'UPDATE',
            @SinavID,
            'Eski Tarih: ' + CONVERT(VARCHAR(10), @EskiTarih, 103) +
            ' | Eski Oturum: ' + ISNULL(@EskiOturum, '-') +
            ' | Eski Durum: ' + @EskiDurum,
            'Yeni Tarih: ' + CONVERT(VARCHAR(10), @YeniTarih, 103) +
            ' | Yeni Oturum: ' + ISNULL(@YeniOturum, '-') +
            ' | Yeni Durum: ' + @YeniDurum,
            'Sınav güncellendi: ' + ISNULL(@DersAdi, 'SinavID:' + CAST(@SinavID AS VARCHAR))
        );
    END;
END;
GO

PRINT 'TRIGGER trg_Sinav_GuncellemeSonrasi oluşturuldu.';
GO

-- ============================================================
-- TRIGGER 2: Salon Çakışma Engelleme (INSERT kontrolü)
-- Aynı tarih+oturumda aynı salon iki sınava atanamaz
-- (UNIQUE constraint zaten var ama trigger daha açıklayıcı hata verir)
-- ============================================================
CREATE OR ALTER TRIGGER trg_SinavSalon_CakismaKontrol
ON Sinav_Salonlari
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DerslikID INT, @Tarih DATE, @OturumID INT, @SinavID INT;
    DECLARE @DerslikAdi NVARCHAR(100);
    DECLARE @TarihStr VARCHAR(10);

    SELECT @DerslikID = DerslikID, @Tarih = Tarih,
           @OturumID = OturumID, @SinavID = SinavID
    FROM inserted;

    SET @TarihStr = CONVERT(VARCHAR(10), @Tarih, 104); -- DD.MM.YYYY

    -- Salon çakışma kontrolü
    IF EXISTS (
        SELECT 1 FROM Sinav_Salonlari
        WHERE DerslikID = @DerslikID
          AND Tarih     = @Tarih
          AND OturumID  = @OturumID
    )
    BEGIN
        SELECT @DerslikAdi = Ad FROM Derslikler WHERE DerslikID = @DerslikID;
        RAISERROR (
            'Salon Çakışması: "%s" dersliği %s tarihinde bu oturumda zaten dolu!',
            16, 1, @DerslikAdi, @TarihStr
        );
        RETURN;
    END;

    -- Kapasite yeterliliği kontrolü (derslik aktif mi)
    IF NOT EXISTS (SELECT 1 FROM Derslikler WHERE DerslikID = @DerslikID AND Aktif = 1)
    BEGIN
        RAISERROR ('Hata: Derslik aktif değil veya bulunamadı!', 16, 1);
        RETURN;
    END;

    -- Geçerliyse ekle
    INSERT INTO Sinav_Salonlari (SinavID, DerslikID, OturumID, Tarih)
    SELECT SinavID, DerslikID, OturumID, Tarih FROM inserted;

    -- Log kaydı
    INSERT INTO Sistem_Log (Tablo, IslemTuru, KayitID, YeniDeger, Aciklama)
    VALUES (
        'Sinav_Salonlari', 'INSERT', @SinavID,
        'DerslikID: ' + CAST(@DerslikID AS VARCHAR) + ' | Tarih: ' +
        CONVERT(VARCHAR, @Tarih, 103) + ' | OturumID: ' + CAST(@OturumID AS VARCHAR),
        'Salon atama yapıldı.'
    );
END;
GO

PRINT 'TRIGGER trg_SinavSalon_CakismaKontrol oluşturuldu.';
GO

-- ============================================================
-- TRIGGER 3: Gözetmen Çakışma ve Kural Kontrolü
-- ============================================================
CREATE OR ALTER TRIGGER trg_GozetmenAtama_KuralKontrol
ON Gozetmen_Atamalari
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PersonelID INT, @SinavSalonID INT;
    DECLARE @Tarih DATE, @OturumID INT;
    DECLARE @PersonelAdi NVARCHAR(100);

    SELECT @PersonelID = PersonelID, @SinavSalonID = SinavSalonID FROM inserted;

    -- Salon bilgisini al
    SELECT @Tarih = Tarih, @OturumID = OturumID
    FROM Sinav_Salonlari WHERE AtamaID = @SinavSalonID;

    SELECT @PersonelAdi = Ad + ' ' + Soyad FROM Personel WHERE PersonelID = @PersonelID;

    -- Zaman çakışması
    IF dbo.fn_PersonelMusaitMi(@PersonelID, @Tarih, @OturumID) = 0
    BEGIN
        RAISERROR (
            'Gözetmen Çakışması: %s zaten bu tarih/oturumda görevli veya mazeretli!',
            16, 1, @PersonelAdi
        );
        RETURN;
    END;

    -- Arka arkaya 3 oturum kuralı
    IF dbo.fn_ArkaArkaOturumSayisi(@PersonelID, @Tarih, @OturumID) >= 3
    BEGIN
        RAISERROR (
            'Kural İhlali: %s arka arkaya 3 oturumda görev yapıyor, bu oturuma atanamaz!',
            16, 1, @PersonelAdi
        );
        RETURN;
    END;

    -- Geçerliyse ekle
    INSERT INTO Gozetmen_Atamalari (SinavSalonID, PersonelID)
    SELECT SinavSalonID, PersonelID FROM inserted;

    -- Log
    INSERT INTO Sistem_Log (Tablo, IslemTuru, KayitID, YeniDeger, Aciklama)
    VALUES (
        'Gozetmen_Atamalari', 'INSERT', @SinavSalonID,
        'PersonelID: ' + CAST(@PersonelID AS VARCHAR),
        'Gözetmen atandı: ' + @PersonelAdi
    );
END;
GO

PRINT 'TRIGGER trg_GozetmenAtama_KuralKontrol oluşturuldu.';
GO

-- ============================================================
-- TRIGGER 4: Sınav Kural Kontrolleri (Dönem Çakışması, Max 2 Sınav, En az 1 Oturum Boşluk)
-- ============================================================
CREATE OR ALTER TRIGGER trg_Sinav_KuralKontrol
ON Sinavlar
INSTEAD OF INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DersID INT, @Tarih DATE, @OturumID INT, @SinavID INT, @Durum NVARCHAR(20);
    DECLARE @BolumID INT, @Yariyil INT, @DersKodu VARCHAR(20), @DersAdi NVARCHAR(150), @DersTuru NVARCHAR(20);

    -- inserted tablosundan yeni/güncellenen sınav bilgilerini al
    SELECT @SinavID = SinavID, @DersID = DersID, @Tarih = Tarih, @OturumID = OturumID, @Durum = Durum
    FROM inserted;

    -- Eğer iptal edildiyse kuralları atla
    IF @Durum = 'İptal'
    BEGIN
        IF EXISTS (SELECT 1 FROM deleted WHERE SinavID = @SinavID)
        BEGIN
            UPDATE Sinavlar SET Durum = 'İptal', GuncellemeTarihi = GETDATE() WHERE SinavID = @SinavID;
        END
        ELSE
        BEGIN
            INSERT INTO Sinavlar (DersID, Tarih, OturumID, Durum)
            SELECT DersID, Tarih, OturumID, Durum FROM inserted;
        END
        RETURN;
    END;

    -- Ders bilgilerini çek
    SELECT @BolumID = BolumID, @Yariyil = Yariyil, @DersKodu = DersKodu, @DersAdi = Ad, @DersTuru = Ders_Turu
    FROM Dersler WHERE DersID = @DersID;

    -- Kural 1: Aynı yarıyıldaki zorunlu derslerin sınavları aynı oturuma atanamaz (Dönem çakışması)
    IF @DersTuru = 'Zorunlu' AND EXISTS (
        SELECT 1 FROM Sinavlar s
        INNER JOIN Dersler d ON s.DersID = d.DersID
        WHERE s.Tarih = @Tarih 
          AND s.OturumID = @OturumID
          AND d.BolumID = @BolumID 
          AND d.Yariyil = @Yariyil
          AND d.Ders_Turu = 'Zorunlu'
          AND s.SinavID != ISNULL(@SinavID, 0)
          AND s.Durum != 'İptal'
    )
    BEGIN
        RAISERROR ('Kural İhlali (Kriter 1): Aynı bölüm ve yarıyıla ait zorunlu derslerin sınavları aynı oturuma atanamaz (Dönem Çakışması)!', 16, 1);
        RETURN;
    END;

    -- Kural 2: Bir günde aynı yarıyıla ait max 2 sınav olabilir (Zorunlu dersler için)
    DECLARE @MevcutSinavSayisi INT = 0;
    SELECT @MevcutSinavSayisi = COUNT(*)
    FROM Sinavlar s
    INNER JOIN Dersler d ON s.DersID = d.DersID
    WHERE s.Tarih = @Tarih
      AND d.BolumID = @BolumID
      AND d.Yariyil = @Yariyil
      AND d.Ders_Turu = 'Zorunlu'
      AND s.SinavID != ISNULL(@SinavID, 0)
      AND s.Durum != 'İptal';

    IF @DersTuru = 'Zorunlu' AND @MevcutSinavSayisi >= 2
    BEGIN
        RAISERROR ('Kural İhlali (Kriter 2): Bir yarıyıla ait bir günde en fazla 2 sınav yapılabilir!', 16, 1);
        RETURN;
    END;

    -- Kural 3: Aynı gün 2 sınav varsa, aralarında en az bir oturum boşluk bulunmalıdır (ardışık olamazlar)
    IF @DersTuru = 'Zorunlu' AND @MevcutSinavSayisi = 1
    BEGIN
        DECLARE @DigerOturumID INT;
        SELECT @DigerOturumID = s.OturumID
        FROM Sinavlar s
        INNER JOIN Dersler d ON s.DersID = d.DersID
        WHERE s.Tarih = @Tarih
          AND d.BolumID = @BolumID
          AND d.Yariyil = @Yariyil
          AND d.Ders_Turu = 'Zorunlu'
          AND s.SinavID != ISNULL(@SinavID, 0)
          AND s.Durum != 'İptal';

        IF ABS(@OturumID - @DigerOturumID) < 2
        BEGIN
            RAISERROR ('Kural İhlali (Kriter 2): Aynı gün yapılan iki sınav arasında en az bir oturum boşluk olmalıdır (Ardışık Sınav Yasağı)!', 16, 1);
            RETURN;
        END;
    END;

    -- Eğer INSERT ise ekle
    IF NOT EXISTS (SELECT 1 FROM deleted WHERE SinavID = @SinavID)
    BEGIN
        INSERT INTO Sinavlar (DersID, Tarih, OturumID, Durum)
        VALUES (@DersID, @Tarih, @OturumID, @Durum);
    END
    ELSE -- Eğer UPDATE ise güncelle
    BEGIN
        UPDATE Sinavlar SET
            DersID = @DersID,
            Tarih = @Tarih,
            OturumID = @OturumID,
            Durum = @Durum,
            GuncellemeTarihi = GETDATE()
        WHERE SinavID = @SinavID;
    END;
END;
GO

PRINT 'TRIGGER trg_Sinav_KuralKontrol oluşturuldu.';
GO
