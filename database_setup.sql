-- =====================================================
-- ENERJİ TAHMİN SİSTEMİ - VERİTABANI KURULUM SCRİPTİ
-- =====================================================
-- Proje: Enerji Fiyat Tahmin Sistemi
-- Veritabanı: MySQL 8.0+
-- Tarih: 2025-12-10
-- =====================================================

-- Veritabanını Oluştur ve Kullan
DROP DATABASE IF EXISTS EnerjiProjeDB;
CREATE DATABASE EnerjiProjeDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE EnerjiProjeDB;

-- =====================================================
-- 1. TABLOLAR (6 ADET)
-- =====================================================

-- =====================================================
-- TABLO 1: Kullanicilar (Users)
-- Kullanıcı bilgilerini saklar
-- =====================================================
CREATE TABLE Kullanicilar (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    ad_soyad VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    sifre VARCHAR(255) NOT NULL,
    rol ENUM('Admin', 'User', 'Analyst') NOT NULL DEFAULT 'User',
    aktif BOOLEAN DEFAULT TRUE,
    kayit_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    son_giris DATETIME NULL,
    
    -- CONSTRAINT'LER (Kısıtlar)
    CONSTRAINT chk_email_format CHECK (email LIKE '%@%.%'),
    CONSTRAINT chk_sifre_uzunluk CHECK (LENGTH(sifre) >= 3),
    CONSTRAINT chk_ad_soyad CHECK (LENGTH(ad_soyad) >= 3)
) ENGINE=InnoDB;

-- Index: Performans için email üzerinde index
CREATE INDEX idx_kullanici_email ON Kullanicilar(email);
CREATE INDEX idx_kullanici_rol ON Kullanicilar(rol);

-- =====================================================
-- TABLO 2: EnerjiVerileri (Energy Data)
-- Geçmiş enerji verileri (API veya manuel)
-- =====================================================
CREATE TABLE EnerjiVerileri (
    veri_id INT AUTO_INCREMENT PRIMARY KEY,
    tarih_saat DATETIME NOT NULL UNIQUE,
    fiyat_tl_mwh DECIMAL(10, 2) NOT NULL,
    sicaklik DECIMAL(5, 2) NOT NULL,
    nem INT NOT NULL,
    ruzgar_hizi DECIMAL(5, 2) NOT NULL,
    basinc DECIMAL(7, 2) NOT NULL,
    veri_kaynagi ENUM('API', 'Manuel', 'Scraping') DEFAULT 'Manuel',
    ekleme_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- CONSTRAINT'LER
    CONSTRAINT chk_fiyat_pozitif CHECK (fiyat_tl_mwh >= 0),
    CONSTRAINT chk_sicaklik_aralik CHECK (sicaklik BETWEEN -50 AND 60),
    CONSTRAINT chk_nem_aralik CHECK (nem BETWEEN 0 AND 100),
    CONSTRAINT chk_ruzgar_pozitif CHECK (ruzgar_hizi >= 0),
    CONSTRAINT chk_basinc_aralik CHECK (basinc BETWEEN 900 AND 1100)
) ENGINE=InnoDB;

-- Index: Tarih aramaları için
CREATE INDEX idx_enerji_tarih ON EnerjiVerileri(tarih_saat);
CREATE INDEX idx_enerji_fiyat ON EnerjiVerileri(fiyat_tl_mwh);

-- =====================================================
-- TABLO 3: Tahminler (Predictions)
-- ML modelinin yaptığı tahminler
-- =====================================================
CREATE TABLE Tahminler (
    tahmin_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NULL,
    hedef_tarih DATETIME NOT NULL,
    sicaklik DECIMAL(5, 2) NOT NULL,
    nem INT NOT NULL,
    ruzgar DECIMAL(5, 2) NOT NULL,
    basinc DECIMAL(7, 2) NOT NULL,
    tahmin_fiyat_tl DECIMAL(10, 2) NOT NULL,
    gercek_fiyat_tl DECIMAL(10, 2) NULL,
    hata_orani DECIMAL(5, 2) NULL,
    model_adi VARCHAR(50) DEFAULT 'XGBoost',
    tahmin_zamani DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key
    CONSTRAINT fk_tahmin_kullanici FOREIGN KEY (kullanici_id) 
        REFERENCES Kullanicilar(kullanici_id) 
        ON DELETE SET NULL ON UPDATE CASCADE,
    
    -- CONSTRAINT'LER
    CONSTRAINT chk_tahmin_fiyat_pozitif CHECK (tahmin_fiyat_tl >= 0)
) ENGINE=InnoDB;

-- Index: Hızlı sorgular için
CREATE INDEX idx_tahmin_tarih ON Tahminler(hedef_tarih);
CREATE INDEX idx_tahmin_kullanici ON Tahminler(kullanici_id);
CREATE INDEX idx_tahmin_model ON Tahminler(model_adi);

-- =====================================================
-- TABLO 4: API_Cagrilari (API Call Logs)
-- Dış API çağrılarını loglar
-- =====================================================
CREATE TABLE API_Cagrilari (
    api_id INT AUTO_INCREMENT PRIMARY KEY,
    kaynak VARCHAR(100) NOT NULL,
    durum ENUM('Basarili', 'Hata', 'Timeout') NOT NULL,
    detay TEXT NULL,
    yanit_suresi_ms INT NULL,
    cagri_zamani DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    -- CONSTRAINT'LER
    CONSTRAINT chk_yanit_suresi CHECK (yanit_suresi_ms >= 0)
) ENGINE=InnoDB;

-- Index: Tarih ve durum sorguları için
CREATE INDEX idx_api_zaman ON API_Cagrilari(cagri_zamani);
CREATE INDEX idx_api_durum ON API_Cagrilari(durum);

-- =====================================================
-- TABLO 5: SistemAyarlari (System Settings)
-- Uygulama ayarları
-- =====================================================
CREATE TABLE SistemAyarlari (
    ayar_id INT AUTO_INCREMENT PRIMARY KEY,
    ayar_anahtar VARCHAR(50) NOT NULL UNIQUE,
    ayar_deger VARCHAR(255) NOT NULL,
    aciklama TEXT NULL,
    guncelleme_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- CONSTRAINT
    CONSTRAINT chk_ayar_anahtar CHECK (LENGTH(ayar_anahtar) >= 3)
) ENGINE=InnoDB;

-- Index
CREATE INDEX idx_ayar_anahtar ON SistemAyarlari(ayar_anahtar);

-- =====================================================
-- TABLO 6: SistemLoglari (System Logs)
-- Sistem olaylarını loglar
-- =====================================================
CREATE TABLE SistemLoglari (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NULL,
    aksiyon VARCHAR(100) NOT NULL,
    detay TEXT NULL,
    seviye ENUM('INFO', 'WARNING', 'ERROR', 'CRITICAL') DEFAULT 'INFO',
    log_zamani DATETIME DEFAULT CURRENT_TIMESTAMP,
    ip_adresi VARCHAR(45) NULL,
    
    -- Foreign Key
    CONSTRAINT fk_log_kullanici FOREIGN KEY (kullanici_id) 
        REFERENCES Kullanicilar(kullanici_id) 
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Index
CREATE INDEX idx_log_zaman ON SistemLoglari(log_zamani);
CREATE INDEX idx_log_seviye ON SistemLoglari(seviye);
CREATE INDEX idx_log_kullanici ON SistemLoglari(kullanici_id);

-- =====================================================
-- 2. VERİ BÜTÜNLÜĞÜ İÇİN TRIGGER'LAR
-- =====================================================

-- TRIGGER 1: Tahmin sonrası hata oranını otomatik hesapla (ekleme ve güncellemede)
DELIMITER //
CREATE TRIGGER trg_tahmin_hata_orani_ekle
BEFORE INSERT ON Tahminler
FOR EACH ROW
BEGIN
    IF NEW.gercek_fiyat_tl > 0 THEN
        SET NEW.hata_orani = LEAST(ABS(NEW.gercek_fiyat_tl - NEW.tahmin_fiyat_tl) / NEW.gercek_fiyat_tl * 100, 999.99);
    END IF;
END//

CREATE TRIGGER trg_tahmin_hata_orani
BEFORE UPDATE ON Tahminler
FOR EACH ROW
BEGIN
    IF NEW.gercek_fiyat_tl > 0 THEN
        SET NEW.hata_orani = LEAST(ABS(NEW.gercek_fiyat_tl - NEW.tahmin_fiyat_tl) / NEW.gercek_fiyat_tl * 100, 999.99);
    END IF;
END//

-- TRIGGER 2: Kullanıcı giriş zamanını otomatik güncelle
CREATE TRIGGER trg_kullanici_son_giris
AFTER INSERT ON SistemLoglari
FOR EACH ROW
BEGIN
    IF NEW.aksiyon = 'LOGIN' AND NEW.kullanici_id IS NOT NULL THEN
        UPDATE Kullanicilar 
        SET son_giris = NEW.log_zamani 
        WHERE kullanici_id = NEW.kullanici_id;
    END IF;
END//

-- TRIGGER 3: Yeni tahmin kaydı oluşturulduğunda log ekle
CREATE TRIGGER trg_tahmin_log
AFTER INSERT ON Tahminler
FOR EACH ROW
BEGIN
    INSERT INTO SistemLoglari (kullanici_id, aksiyon, detay, seviye)
    VALUES (NEW.kullanici_id, 'YENİ_TAHMİN', 
            CONCAT('Tahmin: ', NEW.tahmin_fiyat_tl, ' TL, Model: ', NEW.model_adi), 
            'INFO');
END//
DELIMITER ;

-- =====================================================
-- 3. VIEW'LER (9 ADET - İSTER: EN AZ 5)
-- =====================================================

-- VIEW 1: Son Tahminler
CREATE OR REPLACE VIEW v_SonTahminler AS
SELECT 
    t.tahmin_id,
    k.ad_soyad,
    t.hedef_tarih,
    t.tahmin_fiyat_tl,
    t.gercek_fiyat_tl,
    t.hata_orani,
    t.model_adi,
    t.tahmin_zamani
FROM Tahminler t
LEFT JOIN Kullanicilar k ON t.kullanici_id = k.kullanici_id
ORDER BY t.tahmin_zamani DESC
LIMIT 50;

-- VIEW 2: Pahalı Enerji Saatleri
CREATE OR REPLACE VIEW v_PahaliEnerjiSaatleri AS
SELECT 
    tarih_saat,
    fiyat_tl_mwh,
    sicaklik,
    nem,
    ruzgar_hizi,
    veri_kaynagi
FROM EnerjiVerileri
WHERE fiyat_tl_mwh > (SELECT AVG(fiyat_tl_mwh) * 1.2 FROM EnerjiVerileri)
ORDER BY fiyat_tl_mwh DESC;

-- VIEW 3: Günlük Özet
CREATE OR REPLACE VIEW v_GunlukOzet AS
SELECT 
    DATE(tarih_saat) AS tarih,
    COUNT(*) AS kayit_sayisi,
    AVG(fiyat_tl_mwh) AS ortalama_fiyat,
    MIN(fiyat_tl_mwh) AS min_fiyat,
    MAX(fiyat_tl_mwh) AS max_fiyat,
    AVG(sicaklik) AS ortalama_sicaklik,
    AVG(nem) AS ortalama_nem
FROM EnerjiVerileri
GROUP BY DATE(tarih_saat)
ORDER BY tarih DESC;

-- VIEW 4: XGBoost Tahminleri
CREATE OR REPLACE VIEW v_XGBoostTahminleri AS
SELECT 
    tahmin_id,
    hedef_tarih,
    tahmin_fiyat_tl,
    gercek_fiyat_tl,
    hata_orani,
    tahmin_zamani
FROM Tahminler
WHERE model_adi LIKE 'XGBoost%'
ORDER BY tahmin_zamani DESC;

-- VIEW 5: Günlük Loglar
CREATE OR REPLACE VIEW v_GunlukLoglar AS
SELECT 
    l.log_id,
    k.ad_soyad,
    l.aksiyon,
    l.seviye,
    l.detay,
    l.log_zamani
FROM SistemLoglari l
LEFT JOIN Kullanicilar k ON l.kullanici_id = k.kullanici_id
WHERE DATE(l.log_zamani) = CURDATE()
ORDER BY l.log_zamani DESC;

-- VIEW 6: Log İzleme (Hata Odaklı)
CREATE OR REPLACE VIEW v_LogIzleme AS
SELECT 
    seviye,
    COUNT(*) AS adet,
    DATE(log_zamani) AS tarih
FROM SistemLoglari
GROUP BY seviye, DATE(log_zamani)
ORDER BY tarih DESC, seviye;

-- VIEW 7: Son 24 Saat Verileri
CREATE OR REPLACE VIEW v_Son24Saat AS
SELECT 
    tarih_saat,
    fiyat_tl_mwh,
    sicaklik,
    nem,
    ruzgar_hizi,
    basinc
FROM EnerjiVerileri
WHERE tarih_saat >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
ORDER BY tarih_saat DESC;

-- VIEW 8: Tahmin Raporu (Model Performansı)
CREATE OR REPLACE VIEW v_TahminRaporu AS
SELECT 
    model_adi,
    COUNT(*) AS toplam_tahmin,
    AVG(hata_orani) AS ortalama_hata,
    MIN(hata_orani) AS min_hata,
    MAX(hata_orani) AS max_hata,
    COUNT(CASE WHEN hata_orani < 5 THEN 1 END) AS basarili_tahmin_sayisi
FROM Tahminler
WHERE gercek_fiyat_tl IS NOT NULL
GROUP BY model_adi;

-- VIEW 9: Yüksek Fiyatlar (Anomali Tespiti)
CREATE OR REPLACE VIEW v_YuksekFiyatlar AS
SELECT 
    tarih_saat,
    fiyat_tl_mwh,
    sicaklik,
    nem,
    (SELECT AVG(fiyat_tl_mwh) FROM EnerjiVerileri) AS ortalama_fiyat,
    fiyat_tl_mwh - (SELECT AVG(fiyat_tl_mwh) FROM EnerjiVerileri) AS fark
FROM EnerjiVerileri
WHERE fiyat_tl_mwh > (SELECT AVG(fiyat_tl_mwh) + 2 * STDDEV(fiyat_tl_mwh) FROM EnerjiVerileri)
ORDER BY fiyat_tl_mwh DESC;

-- =====================================================
-- 4. STORED PROCEDURE'LER (2 ADET - İSTER GEREĞİ)
-- =====================================================

-- PROCEDURE 1: Kullanıcı Aktivite Raporu
DELIMITER //
CREATE PROCEDURE sp_KullaniciAktiviteRaporu(
    IN p_kullanici_id INT,
    IN p_baslangic_tarih DATE,
    IN p_bitis_tarih DATE
)
BEGIN
    -- Kullanıcının belirtilen tarih aralığındaki aktivitelerini raporlar
    SELECT 
        k.ad_soyad,
        k.email,
        COUNT(DISTINCT t.tahmin_id) AS toplam_tahmin,
        AVG(t.hata_orani) AS ortalama_hata,
        COUNT(DISTINCT l.log_id) AS toplam_islem,
        MIN(l.log_zamani) AS ilk_islem,
        MAX(l.log_zamani) AS son_islem
    FROM Kullanicilar k
    LEFT JOIN Tahminler t ON k.kullanici_id = t.kullanici_id 
        AND DATE(t.tahmin_zamani) BETWEEN p_baslangic_tarih AND p_bitis_tarih
    LEFT JOIN SistemLoglari l ON k.kullanici_id = l.kullanici_id 
        AND DATE(l.log_zamani) BETWEEN p_baslangic_tarih AND p_bitis_tarih
    WHERE k.kullanici_id = p_kullanici_id
    GROUP BY k.kullanici_id, k.ad_soyad, k.email;
END//

-- PROCEDURE 2: Tahmin Doğruluk Güncelleme (Gerçek Verilerle Karşılaştırma)
CREATE PROCEDURE sp_TahminDogrulukGuncelle()
BEGIN
    -- Tahminlerin gerçek verilerle eşleştirilmesi ve hata oranı hesaplama
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_tahmin_id INT;
    DECLARE v_hedef_tarih DATETIME;
    DECLARE v_tahmin_fiyat DECIMAL(10,2);
    DECLARE v_gercek_fiyat DECIMAL(10,2);
    DECLARE v_guncellenen INT DEFAULT 0;
    
    DECLARE cur CURSOR FOR 
        SELECT tahmin_id, hedef_tarih, tahmin_fiyat_tl 
        FROM Tahminler 
        WHERE gercek_fiyat_tl IS NULL;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN cur;
    
    read_loop: LOOP
        FETCH cur INTO v_tahmin_id, v_hedef_tarih, v_tahmin_fiyat;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Gerçek fiyatı bul (önceki satırın değeri kalmasın)
        SET v_gercek_fiyat = NULL;
        SELECT fiyat_tl_mwh INTO v_gercek_fiyat
        FROM EnerjiVerileri
        WHERE tarih_saat = v_hedef_tarih
        LIMIT 1;
        
        -- Fiyat bulunamazsa NOT FOUND tetiklenir; döngü erken bitmesin
        SET done = FALSE;
        
        -- Eğer gerçek fiyat varsa güncelle
        IF v_gercek_fiyat IS NOT NULL THEN
            UPDATE Tahminler
            SET gercek_fiyat_tl = v_gercek_fiyat
            WHERE tahmin_id = v_tahmin_id;
            SET v_guncellenen = v_guncellenen + 1;
        END IF;
    END LOOP;
    
    CLOSE cur;
    
    SELECT CONCAT('Güncellenen tahmin sayısı: ', v_guncellenen) AS sonuc;
END//
DELIMITER ;

-- =====================================================
-- 5. KULLANICI TANIMLI FONKSİYONLAR (2 ADET - İSTER)
-- =====================================================

-- FUNCTION 1: Tahmin Doğruluk Skoru Hesapla
DELIMITER //
CREATE FUNCTION fn_TahminDogrulukSkoru(
    p_tahmin_fiyat DECIMAL(10,2),
    p_gercek_fiyat DECIMAL(10,2)
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    DECLARE hata_orani DECIMAL(5,2);
    DECLARE skor DECIMAL(5,2);
    
    IF p_gercek_fiyat = 0 OR p_gercek_fiyat IS NULL THEN
        RETURN 0;
    END IF;
    
    SET hata_orani = ABS(p_gercek_fiyat - p_tahmin_fiyat) / p_gercek_fiyat * 100;
    
    -- Skor hesaplama: Hata oranı düşükse skor yüksek
    IF hata_orani < 5 THEN
        SET skor = 100;
    ELSEIF hata_orani < 10 THEN
        SET skor = 90;
    ELSEIF hata_orani < 15 THEN
        SET skor = 80;
    ELSEIF hata_orani < 20 THEN
        SET skor = 70;
    ELSE
        SET skor = 50;
    END IF;
    
    RETURN skor;
END//

-- FUNCTION 2: Fiyat Kategorisi Belirle
CREATE FUNCTION fn_FiyatKategorisi(
    p_fiyat DECIMAL(10,2)
)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE ortalama_fiyat DECIMAL(10,2);
    
    SELECT AVG(fiyat_tl_mwh) INTO ortalama_fiyat FROM EnerjiVerileri;
    
    IF p_fiyat < ortalama_fiyat * 0.8 THEN
        RETURN 'DÜŞÜK';
    ELSEIF p_fiyat < ortalama_fiyat * 1.2 THEN
        RETURN 'NORMAL';
    ELSEIF p_fiyat < ortalama_fiyat * 1.5 THEN
        RETURN 'YÜKSEK';
    ELSE
        RETURN 'ÇOK YÜKSEK';
    END IF;
END//
DELIMITER ;

-- =====================================================
-- 6. ÖRNEK VERİLER (Test İçin)
-- =====================================================

-- Kullanıcılar
INSERT INTO Kullanicilar (ad_soyad, email, sifre, rol) VALUES
('Admin User', 'admin@proje.com', '123', 'Admin'),
('Test User', 'test@proje.com', '123', 'User'),
('Analyst User', 'analyst@proje.com', '123', 'Analyst');

-- Sistem Ayarları
INSERT INTO SistemAyarlari (ayar_anahtar, ayar_deger, aciklama) VALUES
('USD_KURU', '34.50', 'Dolar kuru TL'),
('MODEL_VERSIYONU', 'XGBoost_v1', 'Aktif ML model versiyonu'),
('API_TIMEOUT', '5000', 'API timeout süresi (ms)'),
('MAX_TAHMIN_GUN', '7', 'Maksimum tahmin yapılabilecek gün sayısı');

-- Örnek Enerji Verisi (Son 7 gün)
INSERT INTO EnerjiVerileri (tarih_saat, fiyat_tl_mwh, sicaklik, nem, ruzgar_hizi, basinc, veri_kaynagi) VALUES
('2024-11-15 14:00:00', 1250.50, 18.5, 65, 12.3, 1013.2, 'API'),
('2024-11-15 15:00:00', 1280.75, 19.2, 63, 13.1, 1012.8, 'API'),
('2024-11-16 10:00:00', 1180.30, 16.8, 70, 10.5, 1015.1, 'API');

-- =====================================================
-- 7. YETKİLENDİRME VE GÜVENLİK
-- =====================================================

-- Uygulama kullanıcısı oluştur (Güvenlik için)
-- Not: Production'da farklı şifreler kullanın!
CREATE USER IF NOT EXISTS 'enerji_app'@'localhost' IDENTIFIED BY 'enerji_app_password_2024';

-- Sadece gerekli yetkileri ver (Principle of Least Privilege)
GRANT SELECT, INSERT, UPDATE ON EnerjiProjeDB.EnerjiVerileri TO 'enerji_app'@'localhost';
GRANT SELECT, INSERT, UPDATE ON EnerjiProjeDB.Tahminler TO 'enerji_app'@'localhost';
GRANT SELECT, INSERT ON EnerjiProjeDB.API_Cagrilari TO 'enerji_app'@'localhost';
GRANT SELECT, INSERT ON EnerjiProjeDB.SistemLoglari TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.Kullanicilar TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.SistemAyarlari TO 'enerji_app'@'localhost';

-- View'lere erişim
GRANT SELECT ON EnerjiProjeDB.v_SonTahminler TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_PahaliEnerjiSaatleri TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukOzet TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_XGBoostTahminleri TO 'enerji_app'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukLoglar TO 'enerji_app'@'localhost';

-- Stored Procedure'leri çalıştırma yetkisi
GRANT EXECUTE ON PROCEDURE EnerjiProjeDB.sp_KullaniciAktiviteRaporu TO 'enerji_app'@'localhost';
GRANT EXECUTE ON PROCEDURE EnerjiProjeDB.sp_TahminDogrulukGuncelle TO 'enerji_app'@'localhost';

-- Function'ları kullanma yetkisi
GRANT EXECUTE ON FUNCTION EnerjiProjeDB.fn_TahminDogrulukSkoru TO 'enerji_app'@'localhost';
GRANT EXECUTE ON FUNCTION EnerjiProjeDB.fn_FiyatKategorisi TO 'enerji_app'@'localhost';

FLUSH PRIVILEGES;

-- =====================================================
-- 8. PERFORMANS İYİLEŞTİRMELERİ
-- =====================================================

-- Tablo optimize edilmesi
OPTIMIZE TABLE Kullanicilar;
OPTIMIZE TABLE EnerjiVerileri;
OPTIMIZE TABLE Tahminler;
OPTIMIZE TABLE API_Cagrilari;
OPTIMIZE TABLE SistemLoglari;

-- Analyze table (İstatistik güncelleme)
ANALYZE TABLE EnerjiVerileri;
ANALYZE TABLE Tahminler;

-- =====================================================
-- KURULUM TAMAMLANDI!
-- =====================================================

SELECT '✅ Veritabanı başarıyla oluşturuldu!' AS Durum;
SELECT 'Toplam Tablo: 6' AS Info;
SELECT 'Toplam View: 9' AS Info;
SELECT 'Toplam Stored Procedure: 2' AS Info;
SELECT 'Toplam Function: 2' AS Info;
SELECT 'Toplam Trigger: 4' AS Info;

-- Tablo sayıları kontrolü
SELECT 
    'Kullanicilar' AS Tablo, 
    COUNT(*) AS Kayit_Sayisi 
FROM Kullanicilar
UNION ALL
SELECT 'EnerjiVerileri', COUNT(*) FROM EnerjiVerileri
UNION ALL
SELECT 'SistemAyarlari', COUNT(*) FROM SistemAyarlari;

-- =====================================================
-- 8. KULLANICI YETKİLENDİRME (10 PUAN - EKSİK OLAN)
-- =====================================================
-- Not: Bu bölüm veritabanı güvenliği ve yetkilendirme isterini karşılar

-- Eski kullanıcıları temizle (varsa)
DROP USER IF EXISTS 'rapor_kullanici'@'localhost';
DROP USER IF EXISTS 'admin_kullanici'@'localhost';
DROP USER IF EXISTS 'app_kullanici'@'localhost';

-- 1. RAPOR KULLANICISI (Sadece Okuma Yetkisi - View'lara Erişim)
CREATE USER 'rapor_kullanici'@'localhost' IDENTIFIED BY 'rapor123';
GRANT SELECT ON EnerjiProjeDB.v_SonTahminler TO 'rapor_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukOzet TO 'rapor_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_PahaliEnerjiSaatleri TO 'rapor_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_XGBoostTahminleri TO 'rapor_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukLoglar TO 'rapor_kullanici'@'localhost';

-- 2. ADMIN KULLANICISI (Tam Yetki)
CREATE USER 'admin_kullanici'@'localhost' IDENTIFIED BY 'admin123';
GRANT ALL PRIVILEGES ON EnerjiProjeDB.* TO 'admin_kullanici'@'localhost';

-- 3. UYGULAMA KULLANICISI (Node.js API İçin - Sınırlı Yetki)
CREATE USER 'app_kullanici'@'localhost' IDENTIFIED BY 'app123';
GRANT SELECT, INSERT, UPDATE ON EnerjiProjeDB.Kullanicilar TO 'app_kullanici'@'localhost';
GRANT SELECT, INSERT ON EnerjiProjeDB.Tahminler TO 'app_kullanici'@'localhost';
GRANT SELECT, INSERT ON EnerjiProjeDB.API_Cagrilari TO 'app_kullanici'@'localhost';
GRANT SELECT, INSERT ON EnerjiProjeDB.SistemLoglari TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.EnerjiVerileri TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_SonTahminler TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_PahaliEnerjiSaatleri TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_YuksekFiyatlar TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukOzet TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_XGBoostTahminleri TO 'app_kullanici'@'localhost';
GRANT SELECT ON EnerjiProjeDB.v_GunlukLoglar TO 'app_kullanici'@'localhost';
GRANT EXECUTE ON PROCEDURE EnerjiProjeDB.sp_KullaniciAktiviteRaporu TO 'app_kullanici'@'localhost';
GRANT EXECUTE ON FUNCTION EnerjiProjeDB.fn_TahminDogrulukSkoru TO 'app_kullanici'@'localhost';
GRANT EXECUTE ON FUNCTION EnerjiProjeDB.fn_FiyatKategorisi TO 'app_kullanici'@'localhost';

FLUSH PRIVILEGES;

SELECT '✅ KULLANICI YETKİLENDİRME TAMAMLANDI!' AS Durum;
SELECT 'Oluşturulan Kullanıcılar:' AS Info;
SELECT User, Host FROM mysql.user WHERE User IN ('rapor_kullanici', 'admin_kullanici', 'app_kullanici');
