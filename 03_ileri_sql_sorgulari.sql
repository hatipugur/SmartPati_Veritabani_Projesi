-- =====================================================================
-- PROJE: Smart-Pati - IoT Destekli Otonom Hayvan Besleme Istasyonu
-- DOSYA: 03_ileri_sql_sorgulari.sql (JOIN, GROUP BY, HAVING, Subqueries)
-- =====================================================================

USE smart_pati_db;

-- ---------------------------------------------------------------------
-- SORGU 1: Stoktaki Kritik Istasyonlar (INNER JOIN + Doluluk Hesabi)
-- Amac: Mama dolulugu %20 altinda veya pili %25 altinda olan istasyonlari bulur.
-- ---------------------------------------------------------------------
SELECT 
    i.istasyon_kodu,
    i.istasyon_adi,
    il.ilce_adi,
    i.mevcut_mama_kg,
    i.mama_kapasite_kg,
    ROUND((i.mevcut_mama_kg / i.mama_kapasite_kg) * 100, 1) AS mama_doluluk_yuzde,
    i.pil_yuzdesi,
    i.durum
FROM istasyonlar i
INNER JOIN ilceler il ON i.ilce_id = il.ilce_id
WHERE (i.mevcut_mama_kg / i.mama_kapasite_kg) * 100 < 20
   OR i.pil_yuzdesi < 25
ORDER BY mama_doluluk_yuzde ASC;

-- ---------------------------------------------------------------------
-- SORGU 2: En Cok Bagis Yapan Gonulluler (JOIN + GROUP BY + HAVING)
-- Amac: Toplam 1.000 TL ve uzeri mama bagisi yapan en aktif kullanicilari siralar.
-- ---------------------------------------------------------------------
SELECT 
    k.ad_soyad,
    k.eposta,
    COUNT(b.bagis_id) AS toplam_bagis_adedi,
    SUM(b.miktar_kg) AS toplam_mama_kg,
    SUM(b.tutar_tl) AS toplam_tutar_tl
FROM kullanicilar k
INNER JOIN bagislar b ON k.kullanici_id = b.kullanici_id
GROUP BY k.kullanici_id, k.ad_soyad, k.eposta
HAVING SUM(b.tutar_tl) >= 1000
ORDER BY toplam_tutar_tl DESC;

-- ---------------------------------------------------------------------
-- SORGU 3: Ilcelere Gore Besleme ve Kalori Raporu (4 Tablolu Coklu JOIN)
-- Amac: Her ilcede verilen toplam mama gramajini ve toplam enerjiyi (kcal) hesaplar.
-- ---------------------------------------------------------------------
SELECT 
    il.ilce_adi,
    COUNT(bk.besleme_id) AS besleme_sayisi,
    SUM(bk.verilen_miktar_gram) AS toplam_verilen_gram,
    ROUND(SUM((bk.verilen_miktar_gram / 100.0) * mt.kalori_100g), 0) AS toplam_kalori_kcal
FROM besleme_kayitlari bk
INNER JOIN istasyonlar i ON bk.istasyon_id = i.istasyon_id
INNER JOIN ilceler il ON i.ilce_id = il.ilce_id
INNER JOIN mama_turleri mt ON bk.mama_turu_id = mt.mama_turu_id
GROUP BY il.ilce_id, il.ilce_adi
ORDER BY toplam_verilen_gram DESC;

-- ---------------------------------------------------------------------
-- SORGU 4: Ortalama Uzerinde Bagis Yapan Islemler (Alt Sorgu / Subquery)
-- Amac: Tum bagislarin ortalamasini asan yuksek tutarli destekleri listeler.
-- ---------------------------------------------------------------------
SELECT 
    b.bagis_id,
    k.ad_soyad AS gonullu_adi,
    i.istasyon_adi,
    mt.mama_adi,
    b.miktar_kg,
    b.tutar_tl,
    (SELECT ROUND(AVG(tutar_tl), 2) FROM bagislar) AS genel_ortalama_tl
FROM bagislar b
INNER JOIN kullanicilar k ON b.kullanici_id = k.kullanici_id
INNER JOIN istasyonlar i ON b.istasyon_id = i.istasyon_id
INNER JOIN mama_turleri mt ON b.mama_turu_id = mt.mama_turu_id
WHERE b.tutar_tl > (SELECT AVG(tutar_tl) FROM bagislar)
ORDER BY b.tutar_tl DESC;

-- ---------------------------------------------------------------------
-- SORGU 5: Cozulmemis Acil Arizalar ve Sorumlu Teknisyenler (Coklu JOIN)
-- Amac: Sahada mudahale bekleyen arizalari oncelik sirasina gore raporlar.
-- ---------------------------------------------------------------------
SELECT 
    ba.bakim_id,
    i.istasyon_kodu,
    i.istasyon_adi,
    il.ilce_adi,
    ba.ariza_turu,
    ba.oncelik,
    k.ad_soyad AS sorumlu_teknisyen,
    ba.bildirim_tarihi,
    ba.aciklama
FROM bakim_ve_ariza_kayitlari ba
INNER JOIN istasyonlar i ON ba.istasyon_id = i.istasyon_id
INNER JOIN ilceler il ON i.ilce_id = il.ilce_id
INNER JOIN kullanicilar k ON ba.teknisyen_id = k.kullanici_id
WHERE ba.cozuldu_mu = FALSE
ORDER BY FIELD(ba.oncelik, 'Kritik', 'Orta', 'Dusuk'), ba.bildirim_tarihi ASC;

-- ---------------------------------------------------------------------
-- SORGU 6: Hic Ariza Kaydi Olusmamis Sorunsuz Istasyonlar (NOT IN Alt Sorgu)
-- Amac: Kuruldugundan beri bakim veya ariza kaydi acilmamis istasyonlari bulur.
-- ---------------------------------------------------------------------
SELECT 
    i.istasyon_kodu,
    i.istasyon_adi,
    il.ilce_adi,
    i.pil_yuzdesi,
    i.durum
FROM istasyonlar i
INNER JOIN ilceler il ON i.ilce_id = il.ilce_id
WHERE i.istasyon_id NOT IN (
    SELECT DISTINCT istasyon_id FROM bakim_ve_ariza_kayitlari
);

-- ---------------------------------------------------------------------
-- SORGU 7: IoT Tetikleme Tipine Gore Kullanim Dagilimi (GROUP BY + Alt Sorgu)
-- Amac: Sensor, zamanlayici ve uzaktan bagis tetiklemelerinin yuzdelik payini bulur.
-- ---------------------------------------------------------------------
SELECT 
    tetikleme_tipi,
    COUNT(*) AS islem_sayisi,
    ROUND(AVG(verilen_miktar_gram), 1) AS ortalama_gram,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM besleme_kayitlari), 1) AS pay_yuzde
FROM besleme_kayitlari
GROUP BY tetikleme_tipi
ORDER BY islem_sayisi DESC;