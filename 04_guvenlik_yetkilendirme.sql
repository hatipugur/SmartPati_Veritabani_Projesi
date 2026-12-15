-- =====================================================================
-- PROJE: Smart-Pati - IoT Destekli Otonom Hayvan Besleme Istasyonu
-- DOSYA: 04_guvenlik_yetkilendirme.sql (Guvenlik, VIEW, GRANT, REVOKE)
-- =====================================================================

USE smart_pati_db;

-- ---------------------------------------------------------------------
-- 1. HASSAS VERI GIZLEME (VIEW OLUSTURMA)
-- Amac: Raporlama kullanicisinin kullanici e-posta ve telefonlarina
-- erismeden sadece istasyon doluluk durumunu gormesini saglar.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_istasyon_genel_durum AS
SELECT 
    i.istasyon_kodu,
    i.istasyon_adi,
    il.ilce_adi,
    ROUND((i.mevcut_mama_kg / i.mama_kapasite_kg) * 100, 1) AS mama_doluluk_yuzde,
    i.su_seviyesi_yuzde,
    i.pil_yuzdesi,
    i.durum
FROM istasyonlar i
INNER JOIN ilceler il ON i.ilce_id = il.ilce_id;

-- ---------------------------------------------------------------------
-- 2. ROL BAZLI KULLANICI TANIMLAMA (EN AZ YETKI PRENSIBI)
-- ---------------------------------------------------------------------
DROP USER IF EXISTS 'smartpati_rapor'@'localhost';
DROP USER IF EXISTS 'smartpati_teknisyen'@'localhost';
DROP USER IF EXISTS 'smartpati_yonetici'@'localhost';

CREATE USER 'smartpati_rapor'@'localhost' IDENTIFIED BY 'Rapor2026!';
CREATE USER 'smartpati_teknisyen'@'localhost' IDENTIFIED BY 'Teknisyen2026!';
CREATE USER 'smartpati_yonetici'@'localhost' IDENTIFIED BY 'Yonetici2026!';

-- A) Raporlama Kullanicisi: Sadece gorunum (VIEW) uzerinden okuma yetkisi
GRANT SELECT ON smart_pati_db.vw_istasyon_genel_durum TO 'smartpati_rapor'@'localhost';

-- B) Teknisyen Kullanicisi: Istasyon ve bakim tablolarinda okuma/guncelleme (DELETE YOK)
GRANT SELECT, UPDATE ON smart_pati_db.istasyonlar TO 'smartpati_teknisyen'@'localhost';
GRANT SELECT, INSERT, UPDATE ON smart_pati_db.bakim_ve_ariza_kayitlari TO 'smartpati_teknisyen'@'localhost';

-- C) Yonetici Kullanicisi: Veritabaninda tam yonetim yetkisi
GRANT ALL PRIVILEGES ON smart_pati_db.* TO 'smartpati_yonetici'@'localhost';

-- ---------------------------------------------------------------------
-- 3. YETKI GERI ALMA (REVOKE) ORNEGI
-- Ornek: Yoneticinin yanlislikla tablo silmesini (DROP) onlemek icin DROP yetkisi alinir.
-- ---------------------------------------------------------------------
REVOKE DROP ON smart_pati_db.* FROM 'smartpati_yonetici'@'localhost';

FLUSH PRIVILEGES;

-- ---------------------------------------------------------------------
-- 4. YETKILERI DOGRULAMA (Rapor ve Savunma Kaniti)
-- ---------------------------------------------------------------------
SHOW GRANTS FOR 'smartpati_rapor'@'localhost';
SHOW GRANTS FOR 'smartpati_teknisyen'@'localhost';
SHOW GRANTS FOR 'smartpati_yonetici'@'localhost';

-- ---------------------------------------------------------------------
-- 5. YEDEKLEME (BACKUP) KOMUTU NOTU (Terminal / CMD uzerinden calistirilir)
-- mysqldump -u root -p smart_pati_db > smart_pati_yedek.sql
-- ---------------------------------------------------------------------