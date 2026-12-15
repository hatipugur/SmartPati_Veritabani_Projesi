-- =====================================================================
-- PROJE: Smart-Pati - IoT Destekli Otonom Hayvan Besleme Istasyonu
-- DOSYA: 01_ddl_tablo_kurulumu.sql (DDL - 3NF Tablo Yapisi)
-- MOTOR: MySQL 8.0+ (InnoDB)
-- =====================================================================

DROP DATABASE IF EXISTS smart_pati_db;
CREATE DATABASE smart_pati_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_turkish_ci;

USE smart_pati_db;

-- 1. ILCELER TABLOSU (3NF: Sehir-Ilce gecisli bagimliligini onler)
CREATE TABLE ilceler (
    ilce_id INT AUTO_INCREMENT PRIMARY KEY,
    ilce_adi VARCHAR(50) NOT NULL UNIQUE,
    sehir VARCHAR(50) NOT NULL DEFAULT 'İstanbul'
) ENGINE=InnoDB;

-- 2. MAMA TURLERI TABLOSU (3NF: Maliyet ve kalori tekrarini onler)
CREATE TABLE mama_turleri (
    mama_turu_id INT AUTO_INCREMENT PRIMARY KEY,
    mama_adi VARCHAR(80) NOT NULL UNIQUE,
    hedef_hayvan ENUM('Kedi', 'Kopek', 'Karma') NOT NULL,
    birim_maliyet_tl DECIMAL(8,2) NOT NULL,
    kalori_100g INT NOT NULL,
    CONSTRAINT chk_mama_maliyet CHECK (birim_maliyet_tl > 0),
    CONSTRAINT chk_mama_kalori CHECK (kalori_100g > 0)
) ENGINE=InnoDB;

-- 3. KULLANICILAR TABLOSU (Gonullu, Teknisyen ve Yoneticiler)
CREATE TABLE kullanicilar (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    ad_soyad VARCHAR(100) NOT NULL,
    eposta VARCHAR(120) NOT NULL UNIQUE,
    telefon VARCHAR(15) NOT NULL UNIQUE,
    rol ENUM('Gonullu', 'Teknisyen', 'Yonetici') NOT NULL DEFAULT 'Gonullu',
    kayit_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 4. ISTASYONLAR TABLOSU (IoT Besleme Uniteleri)
CREATE TABLE istasyonlar (
    istasyon_id INT AUTO_INCREMENT PRIMARY KEY,
    istasyon_kodu VARCHAR(20) NOT NULL UNIQUE,
    istasyon_adi VARCHAR(100) NOT NULL,
    ilce_id INT NOT NULL,
    adres_detay VARCHAR(255) NOT NULL,
    mama_kapasite_kg DECIMAL(5,2) NOT NULL,
    mevcut_mama_kg DECIMAL(5,2) NOT NULL,
    su_seviyesi_yuzde TINYINT NOT NULL,
    pil_yuzdesi TINYINT NOT NULL,
    durum ENUM('Aktif', 'Bakimda', 'Pasif') NOT NULL DEFAULT 'Aktif',
    kurulum_tarihi DATE NOT NULL,
    CONSTRAINT fk_istasyon_ilce
        FOREIGN KEY (ilce_id) REFERENCES ilceler(ilce_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_kapasite_pozitif CHECK (mama_kapasite_kg > 0),
    CONSTRAINT chk_mevcut_mama CHECK (mevcut_mama_kg >= 0 AND mevcut_mama_kg <= mama_kapasite_kg),
    CONSTRAINT chk_su_seviyesi CHECK (su_seviyesi_yuzde BETWEEN 0 AND 100),
    CONSTRAINT chk_pil_yuzdesi CHECK (pil_yuzdesi BETWEEN 0 AND 100)
) ENGINE=InnoDB;

-- 5. BESLEME KAYITLARI TABLOSU (IoT Sensor ve Zamanlayici Hareketleri)
CREATE TABLE besleme_kayitlari (
    besleme_id INT AUTO_INCREMENT PRIMARY KEY,
    istasyon_id INT NOT NULL,
    mama_turu_id INT NOT NULL,
    verilen_miktar_gram INT NOT NULL,
    tetikleme_tipi ENUM('Otomatik_Sensor', 'Zamanlayici', 'Uzaktan_Bagis') NOT NULL,
    besleme_zamani DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_besleme_istasyon
        FOREIGN KEY (istasyon_id) REFERENCES istasyonlar(istasyon_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_besleme_mama
        FOREIGN KEY (mama_turu_id) REFERENCES mama_turleri(mama_turu_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_verilen_miktar CHECK (verilen_miktar_gram BETWEEN 10 AND 2000)
) ENGINE=InnoDB;

-- 6. BAGISLAR TABLOSU (Gonullu Mama Destekleri)
CREATE TABLE bagislar (
    bagis_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NOT NULL,
    istasyon_id INT NOT NULL,
    mama_turu_id INT NOT NULL,
    miktar_kg DECIMAL(5,2) NOT NULL,
    tutar_tl DECIMAL(10,2) NOT NULL,
    bagis_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bagis_kullanici
        FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bagis_istasyon
        FOREIGN KEY (istasyon_id) REFERENCES istasyonlar(istasyon_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bagis_mama
        FOREIGN KEY (mama_turu_id) REFERENCES mama_turleri(mama_turu_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_bagis_miktar CHECK (miktar_kg > 0),
    CONSTRAINT chk_bagis_tutar CHECK (tutar_tl > 0)
) ENGINE=InnoDB;

-- 7. BAKIM VE ARIZA KAYITLARI TABLOSU (IoT Alarm ve Teknisyen Takibi)
CREATE TABLE bakim_ve_ariza_kayitlari (
    bakim_id INT AUTO_INCREMENT PRIMARY KEY,
    istasyon_id INT NOT NULL,
    teknisyen_id INT NOT NULL,
    ariza_turu ENUM('Mama_Bitti', 'Sensor_Hatasi', 'Pil_Kritik', 'Su_Valfi_Ariza', 'Periyodik_Temizlik') NOT NULL,
    oncelik ENUM('Dusuk', 'Orta', 'Kritik') NOT NULL DEFAULT 'Orta',
    aciklama VARCHAR(255) NOT NULL,
    cozuldu_mu BOOLEAN NOT NULL DEFAULT FALSE,
    bildirim_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cozum_tarihi DATETIME NULL,
    CONSTRAINT fk_bakim_istasyon
        FOREIGN KEY (istasyon_id) REFERENCES istasyonlar(istasyon_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bakim_teknisyen
        FOREIGN KEY (teknisyen_id) REFERENCES kullanicilar(kullanici_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;