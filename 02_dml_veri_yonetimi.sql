-- =====================================================================
-- PROJE: Smart-Pati - IoT Destekli Otonom Hayvan Besleme Istasyonu
-- DOSYA: 02_dml_veri_yonetimi.sql (DML - INSERT, UPDATE, DELETE ve Testler)
-- =====================================================================

USE smart_pati_db;

-- ---------------------------------------------------------------------
-- 1. INSERT ISLEMLERI (Ornek Verilerin Eklenmesi)
-- ---------------------------------------------------------------------

-- Ilceler (ID: 1-5)
INSERT INTO ilceler (ilce_adi, sehir) VALUES
('Kadıköy', 'İstanbul'),
('Beşiktaş', 'İstanbul'),
('Üsküdar', 'İstanbul'),
('Kartal', 'İstanbul'),
('Maltepe', 'İstanbul');

-- Mama Turleri (ID: 1-5)
INSERT INTO mama_turleri (mama_adi, hedef_hayvan, birim_maliyet_tl, kalori_100g) VALUES
('Yetişkin Somonlu Kedi Maması', 'Kedi', 145.00, 380),
('Yavru Tavuklu Kedi Maması', 'Kedi', 165.50, 410),
('Yetişkin Kuzulu Köpek Maması', 'Kopek', 120.00, 360),
('Yavru Sığır Etli Köpek Maması', 'Kopek', 140.00, 395),
('Kışlık Yüksek Enerjili Karma Mama', 'Karma', 135.00, 420);

-- Kullanicilar (ID: 1-5 Gonullu, 6-7 Teknisyen, 8 Yonetici)
INSERT INTO kullanicilar (ad_soyad, eposta, telefon, rol) VALUES
('Ahmet Yılmaz', 'ahmet.yilmaz@mail.com', '05321112233', 'Gonullu'),
('Zeynep Kaya', 'zeynep.kaya@mail.com', '05332223344', 'Gonullu'),
('Mehmet Demir', 'mehmet.demir@mail.com', '05343334455', 'Gonullu'),
('Elif Şahin', 'elif.sahin@mail.com', '05354445566', 'Gonullu'),
('Caner Aydın', 'caner.aydin@mail.com', '05365556677', 'Gonullu'),
('Burak Çelik', 'burak.celik@smartpati.com', '05376667788', 'Teknisyen'),
('Selin Arslan', 'selin.arslan@smartpati.com', '05387778899', 'Teknisyen'),
('Merve Öztürk', 'merve.ozturk@smartpati.com', '05398889900', 'Yonetici');

-- Istasyonlar (ID: 1-6)
INSERT INTO istasyonlar (
    istasyon_kodu, istasyon_adi, ilce_id, adres_detay,
    mama_kapasite_kg, mevcut_mama_kg, su_seviyesi_yuzde, pil_yuzdesi, durum, kurulum_tarihi
) VALUES
('SP-KDK-01', 'Moda Sahil İstasyonu', 1, 'Moda Caddesi Sahil Parkı Girişi', 25.00, 18.50, 82, 91, 'Aktif', '2026-03-10'),
('SP-BSK-01', 'Abbasağa Parkı İstasyonu', 2, 'Abbasağa Mahallesi Park İçi Kuzey Kapısı', 20.00, 2.40, 35, 64, 'Aktif', '2026-04-05'),
('SP-USK-01', 'Kuzguncuk Bostan İstasyonu', 3, 'İcadiye Caddesi Bostan Yanı', 20.00, 0.80, 20, 14, 'Bakimda', '2026-05-18'),
('SP-KRT-01', 'Kartal Sahil İstasyonu', 4, 'Turgut Özal Bulvarı Yürüyüş Yolu', 30.00, 22.00, 90, 88, 'Aktif', '2026-06-22'),
('SP-MLT-01', 'Maltepe Orhangazi İstasyonu', 5, 'Orhangazi Şehir Parkı Güney Alanı', 25.00, 3.10, 48, 76, 'Aktif', '2026-07-14'),
('SP-KDK-02', 'Yoğurtçu Parkı İstasyonu', 1, 'Yoğurtçu Parkı Caddesi Dere Kenarı', 20.00, 15.20, 75, 95, 'Aktif', '2026-08-01');

-- Besleme Kayitlari (IoT Hareketleri)
INSERT INTO besleme_kayitlari (istasyon_id, mama_turu_id, verilen_miktar_gram, tetikleme_tipi, besleme_zamani) VALUES
(1, 1, 150, 'Otomatik_Sensor', '2026-12-10 08:15:00'),
(1, 2, 120, 'Zamanlayici',     '2026-12-10 18:00:00'),
(2, 3, 300, 'Otomatik_Sensor', '2026-12-11 09:30:00'),
(2, 1, 180, 'Uzaktan_Bagis',   '2026-12-11 14:20:00'),
(3, 2, 100, 'Zamanlayici',     '2026-12-11 19:00:00'),
(4, 5, 250, 'Otomatik_Sensor', '2026-12-12 07:45:00'),
(4, 4, 280, 'Uzaktan_Bagis',   '2026-12-12 16:10:00'),
(5, 3, 350, 'Otomatik_Sensor', '2026-12-13 10:05:00'),
(5, 5, 220, 'Zamanlayici',     '2026-12-13 20:00:00'),
(6, 1, 160, 'Otomatik_Sensor', '2026-12-14 08:50:00'),
(1, 1, 200, 'Uzaktan_Bagis',   '2026-12-14 17:30:00'),
(4, 5, 300, 'Otomatik_Sensor', '2026-12-15 09:10:00');

-- Bagislar (Gonullu Destekleri)
INSERT INTO bagislar (kullanici_id, istasyon_id, mama_turu_id, miktar_kg, tutar_tl, bagis_tarihi) VALUES
(1, 1, 1,  5.00,  725.00, '2026-12-01 11:20:00'),
(2, 2, 3, 10.00, 1200.00, '2026-12-02 15:40:00'),
(1, 4, 5,  4.00,  540.00, '2026-12-04 09:15:00'),
(3, 3, 2,  3.00,  496.50, '2026-12-05 13:50:00'),
(2, 5, 3,  8.00,  960.00, '2026-12-07 18:10:00'),
(4, 6, 1,  6.00,  870.00, '2026-12-09 10:05:00'),
(1, 2, 1,  5.00,  725.00, '2026-12-11 14:15:00'),
(5, 4, 4,  5.00,  700.00, '2026-12-12 16:00:00'),
(2, 1, 2,  4.00,  662.00, '2026-12-13 12:30:00'),
(3, 5, 5,  6.00,  810.00, '2026-12-14 19:25:00');

-- Bakim ve Ariza Kayitlari
INSERT INTO bakim_ve_ariza_kayitlari (
    istasyon_id, teknisyen_id, ariza_turu, oncelik, aciklama, cozuldu_mu, bildirim_tarihi, cozum_tarihi
) VALUES
(1, 6, 'Periyodik_Temizlik', 'Dusuk',  'Aylık mama haznesi ve su kabı dezenfeksiyonu yapıldı.', TRUE,  '2026-12-05 09:00:00', '2026-12-05 11:30:00'),
(3, 6, 'Pil_Kritik',         'Kritik', 'Güneş paneli şarj devresi arızalı, pil %14 seviyesine düştü.', FALSE, '2026-12-13 16:40:00', NULL),
(2, 7, 'Mama_Bitti',         'Kritik', 'Mama seviyesi %15 altına indi, acil takviye bekleniyor.', FALSE, '2026-12-14 11:15:00', NULL),
(6, 7, 'Periyodik_Temizlik', 'Orta',   'Sensör lensi temizliği ve su filtresi değişimi planlandı.', FALSE, '2026-12-14 13:00:00', NULL),
(5, 6, 'Su_Valfi_Ariza',     'Orta',   'Su dolum valfinde sızıntı tespit edildi, parça bekleniyor.', FALSE, '2026-12-15 08:20:00', NULL);

-- ---------------------------------------------------------------------
-- 2. UPDATE ISLEMLERI (Veri Guncelleme Senaryolari)
-- ---------------------------------------------------------------------

-- Senaryo 1: Yogurtcu Parki Istasyonuna (ID=6) su ve mama takviyesi yapildi
UPDATE istasyonlar
SET mevcut_mama_kg = 17.50,
    su_seviyesi_yuzde = 95
WHERE istasyon_id = 6;

-- Senaryo 2: ID=4 numarali periyodik temizlik kaydi tamamlandi olarak isaretlendi
UPDATE bakim_ve_ariza_kayitlari
SET cozuldu_mu = TRUE,
    cozum_tarihi = '2026-12-15 15:00:00'
WHERE bakim_id = 4;

-- ---------------------------------------------------------------------
-- 3. DELETE ISLEMI (Gecici Test Kaydinin Guvenli Silinmesi)
-- ---------------------------------------------------------------------

INSERT INTO besleme_kayitlari (istasyon_id, mama_turu_id, verilen_miktar_gram, tetikleme_tipi)
VALUES (1, 1, 50, 'Zamanlayici');

SET @silinecek_test_id = LAST_INSERT_ID();

DELETE FROM besleme_kayitlari
WHERE besleme_id = @silinecek_test_id;

-- ---------------------------------------------------------------------
-- 4. BIRIM TESTLERI - KASITLI HATALI VERI GIRISLERI (Rapor Kaniti Icin)
-- ---------------------------------------------------------------------

-- TEST 1 (CHECK Kisitlamasi): Pil yuzdesi 100'den buyuk girilirse (Error 3819)
-- INSERT INTO istasyonlar (istasyon_kodu, istasyon_adi, ilce_id, adres_detay, mama_kapasite_kg, mevcut_mama_kg, su_seviyesi_yuzde, pil_yuzdesi, kurulum_tarihi)
-- VALUES ('SP-TEST-01', 'Hatalı Pil Testi', 1, 'Test Adresi', 20.00, 10.00, 50, 150, '2026-12-15');

-- TEST 2 (FOREIGN KEY Kisitlamasi): Olmayan bir ilce_id (999) ile istasyon eklenirse (Error 1452)
-- INSERT INTO istasyonlar (istasyon_kodu, istasyon_adi, ilce_id, adres_detay, mama_kapasite_kg, mevcut_mama_kg, su_seviyesi_yuzde, pil_yuzdesi, kurulum_tarihi)
-- VALUES ('SP-TEST-02', 'Hatalı İlçe Testi', 999, 'Test Adresi', 20.00, 10.00, 50, 80, '2026-12-15');

-- TEST 3 (UNIQUE Kisitlamasi): Ayni e-posta ile ikinci kullanici eklenirse (Error 1062)
-- INSERT INTO kullanicilar (ad_soyad, eposta, telefon, rol)
-- VALUES ('Sahte Kayıt', 'ahmet.yilmaz@mail.com', '05390001122', 'Gonullu');