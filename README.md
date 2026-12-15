# 🐾 Smart-Pati: IoT Destekli Otonom Hayvan Besleme İstasyonu Veritabanı

**Smart-Pati**, şehir genelindeki otonom sokak hayvanı besleme istasyonlarının mama/su doluluk oranlarını, güneş enerjili pil seviyelerini, sensör tetiklemeli besleme hareketlerini, gönüllü bağışlarını ve teknik bakım süreçlerini yönetmek üzere **MySQL 8.0+** üzerinde geliştirilmiş **3. Normal Form (3NF)** uyumlu ilişkisel veritabanı projesidir.

---

## 🎯 Projenin Amacı ve Yenilikçi Yönü
Klasik stok veya kütüphane otomasyonlarından farklı olarak **Akıllı Şehir (Smart City) ve IoT** senaryosuna odaklanır. İstasyonlardan gelen anlık telemetri verileri (doluluk, pil, sensör tetiklemesi) üzerinden kritik seviyeye düşen üniteleri otomatik tespit eder, teknisyenlere öncelikli bakım görevleri oluşturur ve gönüllü bağışlarını şeffaf biçimde raporlar.

---

## 🗂️ Klasör Yapısı

    SmartPati_Veritabani_Projesi/
    ├── sql/
    │   ├── 01_ddl_tablo_kurulumu.sql       # 3NF uyumlu 7 tablo, PK/FK, UNIQUE ve CHECK kısıtlamaları
    │   ├── 02_dml_veri_yonetimi.sql        # INSERT örnek verileri, UPDATE/DELETE senaryoları ve birim testleri
    │   ├── 03_ileri_sql_sorgulari.sql      # Çoklu JOIN, GROUP BY, HAVING ve alt sorgular (Subqueries)
    │   └── 04_guvenlik_yetkilendirme.sql   # VIEW ile veri gizleme, rol bazlı GRANT ve REVOKE işlemleri
    ├── diyagram_ve_gorseller/
    │   ├── smart_pati_eer_diyagrami.mwb    # MySQL Workbench düzenlenebilir model dosyası
    │   ├── 04_eer_diyagrami.png            # İlişkisel EER diyagramı çıktısı
    │   ├── 01_birim_testi_hata_engelleme.png
    │   ├── 02_ileri_sql_sonuc.png
    │   └── 03_guvenlik_yetkilendirme.png
    └── README.md

---

## 🧩 Veritabanı Mimarisi ve EER Diyagramı

Sistem, veri tekrarlarını ve ekleme/silme/güncelleme anormalliklerini önlemek için **1NF → 2NF → 3NF** adımları uygulanarak **7 ilişkili tabloya** ayrıştırılmıştır:

| Tablo Adı | Görevi | Temel Kısıtlamalar |
| :--- | :--- | :--- |
| `ilceler` | Şehir-ilçe geçişli bağımlılığını ayırır (3NF) | `PK`, `UNIQUE` |
| `mama_turleri` | Mama maliyeti ve kalori bilgisini merkezileştirir (3NF) | `PK`, `UNIQUE`, `CHECK (> 0)` |
| `kullanicilar` | Gönüllü, Teknisyen ve Yönetici profillerini tutar | `PK`, `UNIQUE (eposta, telefon)`, `ENUM` |
| `istasyonlar` | IoT ünitelerinin konum, stok, su ve pil durumu | `PK`, `FK`, `CHECK (0-100, kapasite)` |
| `besleme_kayitlari` | Sensör, zamanlayıcı ve uzaktan bağış besleme logları | `PK`, `FK`, `CHECK (10-2000g)` |
| `bagislar` | Gönüllülerin istasyon bazlı mama destek kayıtları | `PK`, `FK`, `CHECK (> 0)` |
| `bakim_ve_ariza_kayitlari` | Teknisyen müdahale ve öncelikli arıza takibi | `PK`, `FK`, `ENUM`, `BOOLEAN` |

![Smart-Pati EER Diyagramı](diyagram_ve_gorseller/04_eer_diyagrami.png)

---

## 🔒 Güvenlik ve Veri Bütünlüğü Önlemleri
* **Veri Bütünlüğü:** `FOREIGN KEY (ON DELETE RESTRICT)` ile ilişkili verilerin yanlışlıkla silinmesi engellenir; `CHECK` kısıtlamaları ile %100 üzeri pil veya kapasite üstü mama girişi (Error 3819) durdurulur.
* **Hassas Veri Gizleme:** `vw_istasyon_genel_durum` görünümü (`VIEW`) sayesinde raporlama kullanıcıları kişisel e-posta ve telefon verilerine erişemez.
* **En Az Yetki Prensibi (Least Privilege):** `smartpati_rapor` (yalnızca VIEW okuma), `smartpati_teknisyen` (silme yetkisi olmadan güncelleme) ve `smartpati_yonetici` (`REVOKE DROP` ile tablo silme korumalı) olmak üzere 3 ayrı rol tanımlanmıştır.

---

## 🚀 Kurulum ve Çalıştırma
1. **MySQL Workbench** üzerinden yerel MySQL 8.0+ sunucusuna bağlanın.
2. `sql/` klasöründeki dosyaları sırasıyla çalıştırın:
   * `01_ddl_tablo_kurulumu.sql`
   * `02_dml_veri_yonetimi.sql`
   * `03_ileri_sql_sorgulari.sql`
   * `04_guvenlik_yetkilendirme.sql`
3. Veritabanı yedeği almak için terminalden aşağıdaki komutu çalıştırabilirsiniz:

    mysqldump -u root -p smart_pati_db > smart_pati_yedek.sql