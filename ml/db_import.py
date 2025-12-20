import pandas as pd
import mysql.connector

# --- AYARLAR ---
CSV_DOSYA_ADI = "final_proje_verisi.csv"
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '1907',  # MySQL Şifren (Workbench'teki ile aynı olmalı)
    'database': 'EnerjiProjeDB'
}

def import_data_to_mysql():
    print("🚀 Veri Aktarımı Başlıyor...")
    
    # 1. CSV Dosyasını Oku
    try:
        df = pd.read_csv(CSV_DOSYA_ADI)
        print(f"📄 CSV Okundu. Toplam {len(df)} satır veri var.")
    except Exception as e:
        print(f"❌ CSV Hatası: {e}")
        return

    # 2. Veritabanına Bağlan
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        print("✅ MySQL Bağlantısı Başarılı.")
    except Exception as e:
        print(f"❌ DB Bağlantı Hatası: {e}")
        return

    # 3. Verileri Döngüyle Ekle
    print("⏳ Veriler yükleniyor (Biraz sürebilir)...")
    
    # Önce tabloyu temizleyelim mi? (Çift kayıt olmasın diye)
    cursor.execute("TRUNCATE TABLE EnerjiVerileri")
    
    basarili_sayisi = 0
    
    for index, row in df.iterrows():
        try:
            # CSV'deki sütun isimleri ile DB eşleşmesi
            # CSV: TarihSaat, Fiyat, Sicaklik, Nem, RuzgarHizi, Basinc
            sql = """INSERT INTO EnerjiVerileri 
                     (tarih_saat, fiyat_tl_mwh, sicaklik, nem, ruzgar_hizi, basinc) 
                     VALUES (%s, %s, %s, %s, %s, %s)"""
            
            val = (
                row['TarihSaat'], 
                row['Fiyat'], 
                row['Sicaklik'], 
                row['Nem'], 
                row['RuzgarHizi'], 
                row['Basinc']
            )
            
            cursor.execute(sql, val)
            basarili_sayisi += 1
            
        except Exception as e:
            print(f"Satır {index} hatası: {e}")

    # 4. Değişiklikleri Kaydet
    conn.commit()
    cursor.close()
    conn.close()
    
    print(f"\n🎉 İŞLEM TAMAM! Toplam {basarili_sayisi} satır veritabanına yüklendi.")
    print("Artık arayüzden otomatik veri çekebilirsin.")

if __name__ == "__main__":
    import_data_to_mysql()