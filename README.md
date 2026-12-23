# Elektrik Fiyatı Tahmin Sistemi

Saat ve hava durumundan (sıcaklık, nem, rüzgâr, basınç) elektrik piyasa takas fiyatını (PTF, TL/MWh) tahmin eden bir ders projesi. Amaç, servis odaklı mimariyi, ilişkisel veritabanını ve makine öğrenmesini tek uygulamada birleştirmek.

```
Tarayıcı (api/index.html)
      │ REST
Node.js / Express :3000 ──► MySQL
      ├── gRPC :50051 ──► Python, XGBoost fiyat tahmini
      ├── XML  :8000  ──► Python, TL → USD çevirme
      └── OpenWeatherMap (isteğe bağlı)
```

## Kurulum

Gerekenler: Python 3.10+, Node.js 20.12+, MySQL 8.0.16+.

```bash
# 1. Python paketleri (sanal ortam önerilir)
pip install -r requirements.txt

# 2. Node paketleri
cd api && npm install && cd ..

# 3. Ayarlar: .env içine MySQL kullanıcı adı ve parolasını yazın
cp .env.example .env

# 4. Veritabanı (DİKKAT: varsa EnerjiProjeDB'yi silip yeniden kurar)
mysql -u root -p < database_setup.sql

# 5. Kasım 2024 verisini yükle (720 saat)
cd ml && python db_import.py
```

`db_import.py` tabloyu boşalttığı için `root` ya da `admin_kullanici` gibi tam yetkili bir kullanıcı ister.

## Çalıştırma

Üç ayrı uçbirimde:

```bash
cd ml && python grpc_server.py   # 50051
cd ml && python soap_server.py   # 8000
cd api && npm start              # 3000
```

Sonra `api/index.html` dosyasını tarayıcıda açın. Örnek hesap: `admin@proje.com` / `123`. Windows için adım adım anlatım `baslatmak_icin_adımlar.txt` dosyasında.

## REST uçları

| Uç | İş |
|---|---|
| `POST /register` | Kayıt: `adsoyad`, `email`, `password` |
| `POST /login` | Giriş: `email`, `password` |
| `POST /hava-getir` | `date`, `hour` için hava verisi; önce veritabanı, yoksa OpenWeatherMap (önümüzdeki 5 gün) |
| `POST /tahmin-et` | `date`, `hour`, `temp`, `humidity`, `wind` (km/h), `pressure`, `userId` → TL ve USD fiyat |
| `GET /admin/view/:ad` | Veritabanı görünümünün ilk 50 satırı |
| `GET /admin/stats` | Kullanıcı ve tahmin sayısı |

## Veri ve model

- Fiyat: EPİAŞ Şeffaflık Platformu'ndan elle indirilen Kasım 2024 PTF verisi. Hava: Meteostat, İstanbul.
- Sekiz model denendi (`ml/_3_model_egitimi.py`), rastgele %20 test ayrımı:

| Model | MAE (TL) | MAPE (%) | R² |
|---|---|---|---|
| XGBoost | 221,0 | 12,3 | 0,63 |
| Random Forest | 232,8 | 14,2 | 0,63 |
| Gradient Boosting | 243,3 | 14,0 | 0,60 |
| KNN | 276,9 | 17,0 | 0,54 |
| Karar ağacı | 284,0 | 15,1 | 0,39 |
| Doğrusal regresyon | 355,6 | 25,2 | 0,28 |
| Ridge | 355,7 | 25,2 | 0,28 |
| SVR | 431,1 | 30,3 | 0,02 |

Serviste kullanılan model, ızgara aramasıyla ayarlanmış XGBoost'tur (`ml/_4_xgboost_tuning.py`): MAE 225,4 TL, MAPE %12,3. Ayarlama belirgin bir kazanç sağlamadı; MAE az da olsa yükseldi.

## Klasörler

```
api/                  Express sunucusu ve tek sayfalık arayüz
ml/_1_ … _4_*.py      Veri toplama, birleştirme, model karşılaştırma, ayarlama
ml/grpc_server.py     Tahmin servisi
ml/soap_server.py     Döviz servisi
ml/db_import.py       CSV verisini MySQL'e yükler
database_setup.sql    6 tablo, 9 görünüm, 2 yordam, 2 fonksiyon, 4 tetikleyici
database_test.sql     Kurulum denetimi
```

## Sınırlar

- Yalnız bir aylık veriyle eğitildi. Test saatleri rastgele seçildiği için komşu saatler eğitimde kalıyor; gerçek ileri tarih başarısı tablodakinden düşük olabilir. Başka ay ve yıllar için güvenilir değildir.
- Hava verisi 30 Kasım 00:00'da bitiyor; o günün kalan 23 saati son değerle dolduruldu.
- EPİAŞ verisini otomatik çeken kod yok (`scrape_epias_data` bir taslaktır).
- Döviz kuru sabit (34,50). "SOAP" servisi SOAP zarfı döndürür ama WSDL'i yoktur, istekte yalnız `<tl_amount>` etiketini okur.
- Yalnız yerel gösterim içindir: kullanıcı parolaları düz metin saklanır, `/admin` uçlarında oturum denetimi yoktur, `database_setup.sql` örnek parolalar içerir. İnternete açmayın.
