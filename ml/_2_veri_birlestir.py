import pandas as pd
import numpy as np

# --- DOSYA ADLARI ---
# İndirdiğin dosyanın tam adını buraya yazdım
EPIAS_DOSYA_ADI = "Piyasa_Takas_Fiyati-01112024-30112024.csv"
HAVA_DOSYA_ADI = "gercek_veri_seti_istanbul.csv"

def clean_currency(x):
    """
    Türk Lirası formatını (2.578,46) Python float formatına (2578.46) çevirir.
    """
    if isinstance(x, str):
        # Önce binlik ayracı olan noktayı kaldır (2.578 -> 2578)
        x = x.replace(".", "")
        # Sonra ondalık ayracı olan virgülü noktaya çevir (46 -> .46)
        x = x.replace(",", ".")
    return float(x)

def merge_datasets():
    print("--- Veri Birleştirme ve Temizleme Başlıyor ---")
    
    # 1. Hava Durumu Verisini Oku
    print(f"1. {HAVA_DOSYA_ADI} okunuyor...")
    df_weather = pd.read_csv(HAVA_DOSYA_ADI)
    df_weather['TarihSaat'] = pd.to_datetime(df_weather['TarihSaat'])
    
    # 2. EPİAŞ Verisini Oku (HATA BURADAYDI, DÜZELTİLDİ)
    print(f"2. {EPIAS_DOSYA_ADI} okunuyor...")
    
    # sep=';' parametresi eklendi çünkü EPİAŞ CSV'leri noktalı virgül kullanır
    df_energy = pd.read_csv(EPIAS_DOSYA_ADI, sep=';')

    # 3. Sütunları Düzenle
    print("   Sütunlar düzenleniyor...")
    
    # EPİAŞ dosyasındaki sütun isimleri: 'Tarih', 'Saat', 'PTF (TL/MWh)'
    # Bunları alıp standart isimler veriyoruz
    df_energy = df_energy[['Tarih', 'Saat', 'PTF (TL/MWh)']]
    df_energy.columns = ['Tarih', 'Saat', 'Fiyat']
    
    # Tarih ve Saati birleştirip Timestamp yapalım
    # Format: 01.11.2024 ve 00:00
    df_energy['TarihSaatStr'] = df_energy['Tarih'] + ' ' + df_energy['Saat']
    df_energy['TarihSaat'] = pd.to_datetime(df_energy['TarihSaatStr'], format='%d.%m.%Y %H:%M')

    # Fiyat sütununu sayıya çevir
    df_energy['Fiyat'] = df_energy['Fiyat'].apply(clean_currency)

    # 4. BİRLEŞTİRME (MERGE)
    print("3. İki veri seti zaman damgası üzerinden birleştiriliyor...")
    # 'outer' join yaparak eksik saatleri görmemizi sağlıyoruz
    df_final = pd.merge(df_energy, df_weather, on='TarihSaat', how='outer')
    
    # 5. EKSİK VERİ DOLDURMA (Interpolation)
    print(f"   Eksik veri sayısı (Doldurulmadan önce):\n{df_final.isnull().sum()}")
    
    df_final = df_final.sort_values('TarihSaat')
    
    # Sadece sayısal sütunlarda doldurma yap (Tarih gibi sütunları bozmasın)
    cols_to_interpolate = ['Fiyat', 'Sicaklik', 'Nem', 'RuzgarHizi', 'Basinc']
    df_final[cols_to_interpolate] = df_final[cols_to_interpolate].interpolate(method='linear', limit_direction='both')
    
    # 6. Temizle ve Kaydet
    final_columns = ['TarihSaat', 'Fiyat', 'Sicaklik', 'Nem', 'RuzgarHizi', 'Basinc']
    df_final = df_final[final_columns]
    
    output_name = "final_proje_verisi.csv"
    df_final.to_csv(output_name, index=False)
    
    print(f"\n✅ İŞLEM TAMAM! Proje için hazır veri seti: {output_name}")
    print(f"Toplam Satır: {len(df_final)}")
    print("İlk 5 satır:")
    print(df_final.head())

if __name__ == "__main__":
    merge_datasets()