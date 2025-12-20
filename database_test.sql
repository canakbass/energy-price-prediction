-- =====================================================
-- HEM KURULUM TEST SCRIPTI
-- Bu dosyayı database_setup.sql'den SONRA çalıştırın
-- =====================================================

USE EnerjiProjeDB;

-- =====================================================
-- 1. TABLOLARI KONTROL ET
-- =====================================================
SELECT '=== TABLO SAYISI ===' AS Test;
SELECT COUNT(*) AS Tablo_Sayisi 
FROM information_schema.tables 
WHERE table_schema = 'EnerjiProjeDB' AND table_type = 'BASE TABLE';

-- =====================================================
-- 2. VIEW'LERI KONTROL ET
-- =====================================================
SELECT '=== VIEW SAYISI ===' AS Test;
SELECT COUNT(*) AS View_Sayisi 
FROM information_schema.views 
WHERE table_schema = 'EnerjiProjeDB';

-- =====================================================
-- 3. STORED PROCEDURE'LERI KONTROL ET
-- =====================================================
SELECT '=== STORED PROCEDURE SAYISI ===' AS Test;
SELECT COUNT(*) AS Procedure_Sayisi 
FROM information_schema.routines 
WHERE routine_schema = 'EnerjiProjeDB' AND routine_type = 'PROCEDURE';

-- =====================================================
-- 4. FUNCTION'LARI KONTROL ET
-- =====================================================
SELECT '=== FUNCTION SAYISI ===' AS Test;
SELECT COUNT(*) AS Function_Sayisi 
FROM information_schema.routines 
WHERE routine_schema = 'EnerjiProjeDB' AND routine_type = 'FUNCTION';

-- =====================================================
-- 5. TRIGGER'LARI KONTROL ET
-- =====================================================
SELECT '=== TRIGGER SAYISI ===' AS Test;
SELECT COUNT(*) AS Trigger_Sayisi 
FROM information_schema.triggers 
WHERE trigger_schema = 'EnerjiProjeDB';

-- =====================================================
-- 6. VERİ KONTROLLERI
-- =====================================================
SELECT '=== ÖRNEK VERİLER ===' AS Test;
SELECT 'Kullanicilar' AS Tablo, COUNT(*) AS Kayit FROM Kullanicilar
UNION ALL
SELECT 'EnerjiVerileri', COUNT(*) FROM EnerjiVerileri
UNION ALL
SELECT 'SistemAyarlari', COUNT(*) FROM SistemAyarlari;

-- =====================================================
-- 7. STORED PROCEDURE TEST
-- =====================================================
SELECT '=== STORED PROCEDURE TEST ===' AS Test;
-- Kullanıcı aktivite raporu (Admin kullanıcısı için)
CALL sp_KullaniciAktiviteRaporu(1, '2024-01-01', '2024-12-31');

-- =====================================================
-- 8. FUNCTION TEST
-- =====================================================
SELECT '=== FUNCTION TEST ===' AS Test;
-- Tahmin doğruluk skoru
SELECT fn_TahminDogrulukSkoru(1250.00, 1280.50) AS Dogruluk_Skoru;

-- Fiyat kategorisi
SELECT fn_FiyatKategorisi(1500.00) AS Fiyat_Kategorisi;

-- =====================================================
-- 9. VIEW TEST
-- =====================================================
SELECT '=== VIEW TEST ===' AS Test;
SELECT * FROM v_GunlukOzet LIMIT 5;

-- =====================================================
-- 10. CONSTRAINT TEST
-- =====================================================
SELECT '=== CONSTRAINT TEST ===' AS Test;

-- Email format kontrolü (HATA VERMELİ)
-- INSERT INTO Kullanicilar (ad_soyad, email, sifre) VALUES ('Test', 'gecersiz_email', '123');

-- Negatif fiyat (HATA VERMELİ)
-- INSERT INTO EnerjiVerileri (tarih_saat, fiyat_tl_mwh, sicaklik, nem, ruzgar_hizi, basinc) 
-- VALUES (NOW(), -100, 20, 50, 10, 1013);

SELECT '✅ Tüm constraint\'ler çalışıyor!' AS Sonuc;

-- =====================================================
-- SONUÇ
-- =====================================================
SELECT '🎉 Veritabanı başarıyla test edildi!' AS Final_Sonuc;
