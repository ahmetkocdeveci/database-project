-- ============================================================
-- HFTTF YZM 2126 - VERİTABANI SİSTEMLERİNE GİRİŞ DERSİ
-- Sınav Takvim Yönetim Sistemi (STYS)
-- 01 - Veritabanı Kurulumu ve Tablo Oluşturma
-- ============================================================

USE master;
GO

-- Varsa eski veritabanını sil
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'SinavTakvimDB')
BEGIN
    ALTER DATABASE SinavTakvimDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SinavTakvimDB;
END
GO

-- Veritabanını oluştur
CREATE DATABASE SinavTakvimDB
    COLLATE Turkish_CI_AS;
GO

USE SinavTakvimDB;
GO

-- ============================================================
-- BÖLÜM TABLOSU
-- ============================================================
CREATE TABLE Bolumler (
    BolumID     INT IDENTITY(1,1) PRIMARY KEY,
    BolumKodu   VARCHAR(10)  NOT NULL UNIQUE,
    BolumAdi    NVARCHAR(100) NOT NULL,
    Aktif       BIT          NOT NULL DEFAULT 1,
    OlusturmaTarihi DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- OTURUMLAR (SLOT) TABLOSU
-- ============================================================
CREATE TABLE Oturumlar (
    OturumID        INT IDENTITY(1,1) PRIMARY KEY,
    OturumKodu      VARCHAR(10)   NOT NULL UNIQUE,
    Tanim           NVARCHAR(100) NOT NULL,
    BaslangicSaat   TIME(0)       NOT NULL,
    BitisSaat       TIME(0)       NOT NULL,
    Aktif           BIT           NOT NULL DEFAULT 1,
    CONSTRAINT CHK_Oturum_Saat CHECK (BitisSaat > BaslangicSaat)
);
GO

-- ============================================================
-- DERSLİKLER TABLOSU
-- ============================================================
CREATE TABLE Derslikler (
    DerslikID   INT IDENTITY(1,1) PRIMARY KEY,
    DerslikKodu VARCHAR(20)   NOT NULL UNIQUE,
    Ad          NVARCHAR(100) NOT NULL,
    Kat         INT           NOT NULL DEFAULT 0,
    Kapasite    INT           NOT NULL,
    DerslikTipi NVARCHAR(20)  NOT NULL DEFAULT 'Sinif',
    Aktif       BIT           NOT NULL DEFAULT 1,
    CONSTRAINT CHK_Derslik_Kapasite CHECK (Kapasite > 0),
    CONSTRAINT CHK_Derslik_Tipi CHECK (DerslikTipi IN ('Sinif','Amfi','Lab'))
);
GO

-- ============================================================
-- PERSONEL TABLOSU
-- ============================================================
CREATE TABLE Personel (
    PersonelID  INT IDENTITY(1,1) PRIMARY KEY,
    BolumID     INT           NOT NULL,
    Unvan       NVARCHAR(30)  NOT NULL,
    Ad          NVARCHAR(50)  NOT NULL,
    Soyad       NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL UNIQUE,
    Telefon     VARCHAR(20)   NULL,
    Aktif       BIT           NOT NULL DEFAULT 1,
    OlusturmaTarihi DATETIME  NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Personel_Bolum FOREIGN KEY (BolumID) REFERENCES Bolumler(BolumID),
    CONSTRAINT CHK_Personel_Unvan CHECK (Unvan IN (
        'Prof. Dr.','Doç. Dr.','Dr. Öğr. Üyesi','Öğr. Gör. Dr.','Öğr. Gör.','Arş. Gör. Dr.','Arş. Gör.'
    ))
);
GO

-- ============================================================
-- PERSONEL DURUM / MAZERET TABLOSU
-- ============================================================
CREATE TABLE Personel_Durum (
    DurumID     INT IDENTITY(1,1) PRIMARY KEY,
    PersonelID  INT          NOT NULL,
    Tarih       DATE         NOT NULL,
    OturumID    INT          NULL,        -- NULL ise tüm gün
    MazeretTuru NVARCHAR(50) NOT NULL,
    Aciklama    NVARCHAR(255) NULL,
    Uygun       BIT          NOT NULL DEFAULT 0,
    OlusturmaTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_PD_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID),
    CONSTRAINT FK_PD_Oturum   FOREIGN KEY (OturumID)   REFERENCES Oturumlar(OturumID),
    CONSTRAINT CHK_PD_MazeretTuru CHECK (MazeretTuru IN (
        'İzinli','Danışmanlık Saati','Sağlık','Kongre','Uzaktan'
    )),
    CONSTRAINT UQ_PersonelDurum UNIQUE (PersonelID, Tarih, OturumID)
);
GO

-- ============================================================
-- DERSLER TABLOSU
-- ============================================================
CREATE TABLE Dersler (
    DersID          INT IDENTITY(1,1) PRIMARY KEY,
    BolumID         INT           NOT NULL,
    DersKodu        VARCHAR(20)   NOT NULL UNIQUE,
    Ad              NVARCHAR(150) NOT NULL,
    Ders_Turu       NVARCHAR(20)  NOT NULL DEFAULT 'Zorunlu',
    OgrenciSayisi   INT           NOT NULL,
    Yariyil         INT           NOT NULL,
    Aktif           BIT           NOT NULL DEFAULT 1,
    CONSTRAINT FK_Ders_Bolum FOREIGN KEY (BolumID) REFERENCES Bolumler(BolumID),
    CONSTRAINT CHK_Ders_Kontenjan CHECK (OgrenciSayisi > 0),
    CONSTRAINT CHK_Ders_Yariyil   CHECK (Yariyil BETWEEN 1 AND 8),
    CONSTRAINT CHK_Ders_Turu      CHECK (Ders_Turu IN ('Zorunlu','Seçmeli'))
);
GO

-- ============================================================
-- SINAVLAR TABLOSU
-- ============================================================
CREATE TABLE Sinavlar (
    SinavID         INT IDENTITY(1,1) PRIMARY KEY,
    DersID          INT          NOT NULL,
    Tarih           DATE         NOT NULL,
    OturumID        INT          NOT NULL,
    Durum           NVARCHAR(20) NOT NULL DEFAULT 'Planlandı',
    OlusturmaTarihi DATETIME     NOT NULL DEFAULT GETDATE(),
    GuncellemeTarihi DATETIME    NULL,
    CONSTRAINT FK_Sinav_Ders   FOREIGN KEY (DersID)   REFERENCES Dersler(DersID),
    CONSTRAINT FK_Sinav_Oturum FOREIGN KEY (OturumID) REFERENCES Oturumlar(OturumID),
    CONSTRAINT CHK_Sinav_Durum CHECK (Durum IN ('Planlandı','Aktif','Tamamlandı','İptal')),
    CONSTRAINT UQ_Sinav_Ders   UNIQUE (DersID, Tarih, OturumID)
);
GO

-- ============================================================
-- SINAV SALONLARI (ARA TABLO)
-- ============================================================
CREATE TABLE Sinav_Salonlari (
    AtamaID     INT IDENTITY(1,1) PRIMARY KEY,
    SinavID     INT NOT NULL,
    DerslikID   INT NOT NULL,
    OturumID    INT NOT NULL,
    Tarih       DATE NOT NULL,
    CONSTRAINT FK_SS_Sinav   FOREIGN KEY (SinavID)   REFERENCES Sinavlar(SinavID),
    CONSTRAINT FK_SS_Derslik FOREIGN KEY (DerslikID) REFERENCES Derslikler(DerslikID),
    CONSTRAINT FK_SS_Oturum  FOREIGN KEY (OturumID)  REFERENCES Oturumlar(OturumID),
    CONSTRAINT UQ_SinavSalon UNIQUE (DerslikID, Tarih, OturumID)  -- Salon aynı anda tek sınav
);
GO

-- ============================================================
-- GÖZETMENLİK ATAMALARİ
-- ============================================================
CREATE TABLE Gozetmen_Atamalari (
    AtamaID         INT IDENTITY(1,1) PRIMARY KEY,
    SinavSalonID    INT NOT NULL,   -- Sinav_Salonlari.AtamaID
    PersonelID      INT NOT NULL,
    OlusturmaTarihi DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_GA_SinavSalon FOREIGN KEY (SinavSalonID) REFERENCES Sinav_Salonlari(AtamaID),
    CONSTRAINT FK_GA_Personel   FOREIGN KEY (PersonelID)   REFERENCES Personel(PersonelID),
    CONSTRAINT UQ_GozetmenAtama UNIQUE (SinavSalonID, PersonelID)
);
GO

-- ============================================================
-- LOG TABLOSU (Ek İster - Değişiklik Takibi)
-- ============================================================
CREATE TABLE Sistem_Log (
    LogID           INT IDENTITY(1,1) PRIMARY KEY,
    Tablo           NVARCHAR(50)  NOT NULL,
    IslemTuru       NVARCHAR(10)  NOT NULL,  -- INSERT, UPDATE, DELETE
    KayitID         INT           NULL,
    EskiDeger       NVARCHAR(MAX) NULL,
    YeniDeger       NVARCHAR(MAX) NULL,
    Kullanici       NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER,
    IslemTarihi     DATETIME      NOT NULL DEFAULT GETDATE(),
    Aciklama        NVARCHAR(500) NULL
);
GO

PRINT 'Tüm tablolar başarıyla oluşturuldu.';
GO
