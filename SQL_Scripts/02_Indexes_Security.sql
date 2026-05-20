-- ============================================================
-- 02 - İNDEKSLER VE GÜVENLİK (ROLE-BASED ACCESS)
-- ============================================================
USE SinavTakvimDB;
GO

-- ============================================================
-- PERFORMANS İNDEKSLERİ
-- ============================================================

-- Sınavlar: Tarih ve oturum bazlı sorgular için
CREATE INDEX IX_Sinavlar_Tarih_Oturum
    ON Sinavlar(Tarih, OturumID)
    INCLUDE (DersID, Durum);

-- Sınavlar: Ders bazlı sorgular
CREATE INDEX IX_Sinavlar_DersID
    ON Sinavlar(DersID);

-- Dersler: Bölüm ve yarıyıl bazlı çakışma kontrolü
CREATE INDEX IX_Dersler_Bolum_Yariyil
    ON Dersler(BolumID, Yariyil)
    INCLUDE (DersKodu, Ad, OgrenciSayisi);

-- Personel: Bölüm bazlı havuz sorguları
CREATE INDEX IX_Personel_BolumID
    ON Personel(BolumID)
    INCLUDE (Unvan, Ad, Soyad, Aktif);

-- Personel_Durum: Tarih + personel bazlı mazeret sorguları
CREATE INDEX IX_PersonelDurum_Tarih
    ON Personel_Durum(Tarih, PersonelID)
    INCLUDE (OturumID, Uygun);

-- Sinav_Salonlari: Salon + tarih bazlı çakışma kontrolü
CREATE INDEX IX_SinavSalon_DerslikTarih
    ON Sinav_Salonlari(DerslikID, Tarih, OturumID);

-- Sinav_Salonlari: Sınav bazlı
CREATE INDEX IX_SinavSalon_SinavID
    ON Sinav_Salonlari(SinavID)
    INCLUDE (DerslikID, OturumID, Tarih);

-- Gozetmen_Atamalari: Personel bazlı yük kontrolü
CREATE INDEX IX_GozetmenAtama_Personel
    ON Gozetmen_Atamalari(PersonelID)
    INCLUDE (SinavSalonID);

-- Sistem_Log: Tarih bazlı log sorguları
CREATE INDEX IX_SistemLog_Tarih
    ON Sistem_Log(IslemTarihi DESC)
    INCLUDE (Tablo, IslemTuru, Kullanici);

PRINT 'İndeksler oluşturuldu.';
GO

-- ============================================================
-- GÜVENLİK - KULLANICI ROLÜ TABANLI ERİŞİM (Ek İster)
-- ============================================================

-- Önce login'leri oluştur (server level)
IF NOT EXISTS (SELECT name FROM sys.server_principals WHERE name = 'App_Admin')
    CREATE LOGIN App_Admin WITH PASSWORD = 'Admin@2025!Secure', DEFAULT_DATABASE = SinavTakvimDB;
GO
IF NOT EXISTS (SELECT name FROM sys.server_principals WHERE name = 'App_Viewer')
    CREATE LOGIN App_Viewer WITH PASSWORD = 'Viewer@2025!ReadOnly', DEFAULT_DATABASE = SinavTakvimDB;
GO

-- Database user'larını oluştur
IF NOT EXISTS (SELECT name FROM sys.database_principals WHERE name = 'App_Admin')
    CREATE USER App_Admin FOR LOGIN App_Admin;
GO
IF NOT EXISTS (SELECT name FROM sys.database_principals WHERE name = 'App_Viewer')
    CREATE USER App_Viewer FOR LOGIN App_Viewer;
GO

-- App_Admin: Tüm tablolara tam yetki
GRANT SELECT, INSERT, UPDATE, DELETE ON Bolumler        TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Oturumlar       TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Derslikler      TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Personel        TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Personel_Durum  TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Dersler         TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Sinavlar        TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Sinav_Salonlari TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Gozetmen_Atamalari TO App_Admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON Sistem_Log      TO App_Admin;
GRANT EXECUTE ON SCHEMA::dbo TO App_Admin;  -- SP ve UDF çalıştırma
GO

-- App_Viewer: Sadece VIEW'leri okuma yetkisi
DENY SELECT ON Bolumler        TO App_Viewer;
DENY SELECT ON Sinavlar        TO App_Viewer;
DENY SELECT ON Gozetmen_Atamalari TO App_Viewer;
DENY SELECT ON Sistem_Log      TO App_Viewer;
GO

-- Viewer için özel VIEW schema izni verilecek (03_Views.sql'den sonra)
PRINT 'Güvenlik ayarları tamamlandı.';
GO
