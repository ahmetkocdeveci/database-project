-- ============================================================
-- 04 - USER DEFINED FUNCTIONS (UDF) - En az 3 adet
-- ============================================================
USE SinavTakvimDB;
GO

-- ============================================================
-- UDF 1: Bir personelin belirli tarih+oturumda müsait olup olmadığı
-- ============================================================
CREATE OR ALTER FUNCTION fn_PersonelMusaitMi (
    @PersonelID INT,
    @Tarih      DATE,
    @OturumID   INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @Sonuc BIT = 1;

    -- Mazeret kontrolü (tüm gün veya o oturum)
    IF EXISTS (
        SELECT 1 FROM Personel_Durum
        WHERE PersonelID = @PersonelID
          AND Tarih = @Tarih
          AND Uygun  = 0
          AND (OturumID IS NULL OR OturumID = @OturumID)
    ) SET @Sonuc = 0;

    -- Başka sınavda gözetmenlik yapıyor mu?
    IF @Sonuc = 1 AND EXISTS (
        SELECT 1
        FROM Gozetmen_Atamalari ga
        INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
        WHERE ga.PersonelID = @PersonelID
          AND ss.Tarih = @Tarih
          AND ss.OturumID = @OturumID
    ) SET @Sonuc = 0;

    -- Bir günde en fazla 4 oturumda görev alabilir (Kriter 6)
    IF @Sonuc = 1
    BEGIN
        DECLARE @GunlukGorev INT = 0;
        SELECT @GunlukGorev = COUNT(*)
        FROM Gozetmen_Atamalari ga
        INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
        WHERE ga.PersonelID = @PersonelID
          AND ss.Tarih = @Tarih;

        IF @GunlukGorev >= 4
            SET @Sonuc = 0;
    END;

    RETURN @Sonuc;
END;
GO

PRINT 'UDF fn_PersonelMusaitMi oluşturuldu.';
GO

-- ============================================================
-- UDF 2: Arka arkaya oturum sayısını hesapla (max 3 kuralı için)
-- ============================================================
CREATE OR ALTER FUNCTION fn_ArkaArkaOturumSayisi (
    @PersonelID INT,
    @Tarih      DATE,
    @OturumID   INT
)
RETURNS INT
AS
BEGIN
    DECLARE @SiradakiOturum INT = @OturumID - 1;
    DECLARE @Sayac INT = 0;

    -- Önceki oturumları say (geriye doğru)
    WHILE @SiradakiOturum > 0
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM Gozetmen_Atamalari ga
            INNER JOIN Sinav_Salonlari ss ON ga.SinavSalonID = ss.AtamaID
            WHERE ga.PersonelID = @PersonelID
              AND ss.Tarih = @Tarih
              AND ss.OturumID = @SiradakiOturum
        )
        BEGIN
            SET @Sayac = @Sayac + 1;
            SET @SiradakiOturum = @SiradakiOturum - 1;
        END
        ELSE BREAK;
    END;

    RETURN @Sayac;
END;
GO

PRINT 'UDF fn_ArkaArkaOturumSayisi oluşturuldu.';
GO

-- ============================================================
-- UDF 3: Bir sınav için toplam salon kapasitesini döndür
-- ============================================================
CREATE OR ALTER FUNCTION fn_SinavToplamKapasite (
    @SinavID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @ToplamKapasite INT;

    SELECT @ToplamKapasite = ISNULL(SUM(d.Kapasite), 0)
    FROM Sinav_Salonlari ss
    INNER JOIN Derslikler d ON ss.DerslikID = d.DerslikID
    WHERE ss.SinavID = @SinavID;

    RETURN @ToplamKapasite;
END;
GO

PRINT 'UDF fn_SinavToplamKapasite oluşturuldu.';
GO

-- ============================================================
-- UDF 4: Gözetmen yük puanı (adil dağıtım skoru)
-- ============================================================
CREATE OR ALTER FUNCTION fn_GozetmenYukPuani (
    @PersonelID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @Puan INT;

    SELECT @Puan = ISNULL(COUNT(ga.AtamaID), 0)
    FROM Gozetmen_Atamalari ga
    WHERE ga.PersonelID = @PersonelID;

    RETURN @Puan;
END;
GO

PRINT 'UDF fn_GozetmenYukPuani oluşturuldu.';
GO

-- ============================================================
-- UDF 5: Akıllı Salon Önerisi (Tablo değer döndüren UDF)
-- Verilen kapasiteye göre optimal derslik listesini döndürür
-- ============================================================
CREATE OR ALTER FUNCTION fn_OptimalSalonOnerisi (
    @OgrenciSayisi INT,
    @Tarih         DATE,
    @OturumID      INT,
    @TercihlenenKat INT = NULL   -- NULL ise kat fark etmez
)
RETURNS @SalonOneri TABLE (
    SiraNo       INT,
    DerslikID    INT,
    DerslikKodu  VARCHAR(20),
    Ad           NVARCHAR(100),
    Kat          INT,
    DerslikTipi  NVARCHAR(20),
    Kapasite     INT,
    KalanOgrenci INT,
    KumulatifDolum INT
)
AS
BEGIN
    DECLARE @Kalan INT = @OgrenciSayisi;
    DECLARE @Sira  INT = 1;

    -- Boş salonları büyükten küçüğe al, aynı kat önce
    DECLARE salon_cursor CURSOR LOCAL FOR
        SELECT d.DerslikID, d.DerslikKodu, d.Ad, d.Kat, d.DerslikTipi, d.Kapasite
        FROM Derslikler d
        WHERE d.Aktif = 1
          AND NOT EXISTS (
              SELECT 1 FROM Sinav_Salonlari ss
              WHERE ss.DerslikID = d.DerslikID
                AND ss.Tarih    = @Tarih
                AND ss.OturumID = @OturumID
          )
        ORDER BY
            CASE WHEN @TercihlenenKat IS NOT NULL AND d.Kat = @TercihlenenKat THEN 0 ELSE 1 END,
            d.Kapasite DESC;

    OPEN salon_cursor;
    DECLARE @DID INT, @DKod VARCHAR(20), @Dad NVARCHAR(100), @DKat INT, @DTip NVARCHAR(20), @DKap INT;

    FETCH NEXT FROM salon_cursor INTO @DID, @DKod, @Dad, @DKat, @DTip, @DKap;

    WHILE @@FETCH_STATUS = 0 AND @Kalan > 0
    BEGIN
        DECLARE @EklenenKapasite INT = CASE WHEN @DKap > @Kalan THEN @Kalan ELSE @DKap END;

        INSERT INTO @SalonOneri VALUES (
            @Sira, @DID, @DKod, @Dad, @DKat, @DTip, @DKap,
            CASE WHEN @Kalan - @DKap < 0 THEN 0 ELSE @Kalan - @DKap END,
            @OgrenciSayisi - (@Kalan - @EklenenKapasite)
        );

        SET @Kalan = @Kalan - @DKap;
        SET @Sira  = @Sira + 1;

        FETCH NEXT FROM salon_cursor INTO @DID, @DKod, @Dad, @DKat, @DTip, @DKap;
    END;

    CLOSE salon_cursor;
    DEALLOCATE salon_cursor;

    RETURN;
END;
GO

PRINT 'UDF fn_OptimalSalonOnerisi oluşturuldu.';
GO
