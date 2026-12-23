import pandas as pd
import time
from datetime import datetime
from meteostat import Point, Hourly

# --- AYARLAR ---
START_DATE_STR = "2024-11-01" 
END_DATE_STR = "2024-11-30"

# İstanbul Koordinatları (Meteostat için)
LAT = 41.0082
LON = 28.9784

def get_real_weather_data(start, end):
    """
    Meteostat kütüphanesi ile İstanbul'daki gerçek istasyon verilerini çekiyor.
    Bu veriler simülasyon değil, havaalanı/istasyon ölçümleri.
    """
    print(f"🌍 Hava durumu verisi çekiliyor: {start.date()} - {end.date()} arası...")
    
    location = Point(LAT, LON)
    # Hourly: Saatlik veriyi çeker
    data = Hourly(location, start, end)
    data = data.fetch()
    
    # Veri temizleme
    df_weather = data[['temp', 'rhum', 'wspd', 'pres']].reset_index()
    df_weather.columns = ['TarihSaat', 'Sicaklik', 'Nem', 'RuzgarHizi', 'Basinc']
    
    print(f"✅ Hava durumu tamam: {len(df_weather)} satır veri çekildi.")
    return df_weather

def scrape_epias_data(start_str, end_str):
    """
    TASLAK, kullanılmıyor: sayfayı açar ama fiyat okumaz ve None döndürür.
    Fiyatlar EPİAŞ Şeffaflık Platformu'ndan CSV olarak elle indirildi.
    Çalıştırmak için ayrıca: pip install selenium webdriver-manager
    """
    from selenium import webdriver
    from selenium.webdriver.chrome.service import Service
    from webdriver_manager.chrome import ChromeDriverManager

    print("⚡ EPİAŞ Enerji Fiyatları kazınmaya başlıyor (Bu işlem zaman alabilir)...")
    
    # Tarih listesi oluştur
    date_range = pd.date_range(start=start_str, end=end_str, freq='D')
    
    all_prices = []
    
    # Tarayıcıyı başlat
    options = webdriver.ChromeOptions()
    # options.add_argument("--headless") # Arka planda çalışsın istersen bunu aç
    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)
    
    base_url = "https://seffaflik.epias.com.tr/transparency/piyasalar/gop/ptf.xhtml"
    
    try:
        driver.get(base_url)
        time.sleep(3) # Sitenin yüklenmesini bekle
        
        for single_date in date_range:
            date_fmt = single_date.strftime('%d.%m.%Y')
            iso_date = single_date.strftime('%Y-%m-%d')
            print(f"   >> {date_fmt} verisi okunuyor...")
            
            try:
                pass  # tablo okuma yazılmadı
            except Exception as e:
                print(f"Hata ({date_fmt}): {e}")

    finally:
        driver.quit()
    return None

def merge_real_data():
    """
    1. Meteostat'tan gerçek hava durumunu çeker.
    2. Hava verisini CSV olarak kaydeder.
    EPİAŞ fiyatlarıyla birleştirme _2_veri_birlestir.py içindedir.
    """
    
    # 1. Tarihleri ayarla
    start = datetime.strptime(START_DATE_STR, "%Y-%m-%d")
    end = datetime.strptime(END_DATE_STR, "%Y-%m-%d")
    
    # 2. Hava Durumu Çek
    df_weather = get_real_weather_data(start, end)
    
    file_name = "gercek_veri_seti_istanbul.csv"
    df_weather.to_csv(file_name, index=False)
    print(f"\n✅ Veri seti (Sadece Hava) kaydedildi: {file_name}")
    print("Sonraki adım: python _2_veri_birlestir.py")

if __name__ == "__main__":
    merge_real_data()
