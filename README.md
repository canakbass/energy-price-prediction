<div align="center">

# ⚡ Enerji Fiyat Tahmin Sistemi ⚡

[![Python](https://img.shields.io/badge/Python-3.10+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![Node.js](https://img.shields.io/badge/Node.js-18+-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![MySQL](https://img.shields.io/badge/MySQL-8.0+-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://mysql.com)
[![XGBoost](https://img.shields.io/badge/XGBoost-ML-FF6600?style=for-the-badge&logo=xgboost&logoColor=white)](https://xgboost.ai)

**Makine öğrenmesi, servis odaklı mimari ve veritabanı teknolojilerini kullanan kapsamlı bir enerji fiyat tahmin uygulaması.**

[🚀 Başlangıç](#-kurulum) · [📖 Dokümantasyon](#-api-dokümantasyonu) · [🐛 Sorun Giderme](#-sorun-giderme)

</div>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 📋 İçindekiler

<details>
<summary>📑 Tıkla ve Gör</summary>

- [🎯 Proje Hakkında](#-proje-hakkında)
- [🛠 Teknolojiler](#-teknolojiler)
- [📦 Kurulum](#-kurulum)
- [🚀 Kullanım](#-kullanım)
- [📁 Proje Yapısı](#-proje-yapısı)
- [✨ Özellikler](#-özellikler)
- [📡 API Dokümantasyonu](#-api-dokümantasyonu)

</details>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🎯 Proje Hakkında

Bu proje, elektrik enerjisi fiyatlarını makine öğrenmesi algoritmaları kullanarak tahmin eden, servis odaklı mimari (SOA) prensiplerine uygun olarak geliştirilmiş bir sistemdir.

### Proje Bileşenleri

1. **Makine Öğrenmesi**: XGBoost modeli ile fiyat tahmini
2. **Servis Odaklı Mimari (SOA)**: 
   - gRPC servisi (ML tahmin)
   - SOAP servisi (Döviz çevirme)
   - REST API (Node.js/Express)
3. **Veritabanı**: MySQL ile normalize edilmiş veri yapısı
4. **Web Arayüzü**: Kullanıcı dostu HTML/CSS/JavaScript arayüz

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🛠 Teknolojiler

<table>
<tr>
<td>

### Backend
| Teknoloji | Versiyon | Kullanım |
|-----------|----------|----------|
| Python | 3.10+ | ML & Veri İşleme |
| Node.js | 18+ | REST API |
| MySQL | 8.0+ | Veritabanı |

</td>
<td>

### Kütüphaneler
| Kategori | Teknolojiler |
|----------|--------------|
| ML | XGBoost, scikit-learn, pandas |
| Web | Express.js, Axios, CORS |
| SOA | gRPC, SOAP |

</td>
</tr>
</table>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 📦 Kurulum

### 1️⃣ Gereksinimler

> **Not:** Aşağıdaki yazılımların sisteminizde kurulu olması gerekmektedir.

| Yazılım | Minimum Versiyon |
|---------|------------------|
| Python | 3.10+ |
| Node.js | 18+ |
| MySQL | 8.0+ |

### 2️⃣ Python Bağımlılıkları

```bash
cd ml
pip install -r ../requirements.txt
```

### 3️⃣ Node.js Bağımlılıkları

```bash
cd api
npm install
```

### 4️⃣ Veritabanı Kurulumu

```bash
# MySQL'e bağlan
mysql -u root -p

# SQL scriptini çalıştır
source database_setup.sql
```

**Veya MySQL Workbench kullanarak:**
1. `database_setup.sql` dosyasını aç
2. Execute tuşuna bas
3. Tablolar, view'ler, stored procedure'ler otomatik oluşturulacak

### 5️⃣ Veritabanı Bağlantı Ayarları

<details>
<summary>🐍 Python Ayarları</summary>

**`ml/db_import.py` ve `ml/grpc_server.py`:**
```python
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'MYSQL_ŞİFRENİZ',  # ⚠️ Kendi şifrenizi girin
    'database': 'EnerjiProjeDB'
}
```
</details>

<details>
<summary>🟢 Node.js Ayarları</summary>

**`api/server.js`:**
```javascript
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'MYSQL_ŞİFRENİZ',  // ⚠️ Kendi şifrenizi girin
    database: 'EnerjiProjeDB'
});
```
</details>

### 6️⃣ Veri İçe Aktarma (Opsiyonel)

```bash
cd ml
python db_import.py
```

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🚀 Kullanım

### Sistemi Başlatma (3 Terminal Gerekli)

<table>
<tr>
<th>Terminal 1 - gRPC</th>
<th>Terminal 2 - SOAP</th>
<th>Terminal 3 - REST</th>
</tr>
<tr>
<td>

```bash
cd ml
python grpc_server.py
```
✅ Port: 50051

</td>
<td>

```bash
cd ml
python soap_server.py
```
✅ Port: 8000

</td>
<td>

```bash
cd api
node server.js
```
✅ Port: 3000

</td>
</tr>
</table>

### 🌐 Web Arayüzünü Açma

1. `api/index.html` dosyasını tarayıcıda aç
2. Giriş yapın:

| Alan | Değer |
|------|-------|
| Email | `admin@proje.com` |
| Şifre | `123` |

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 📁 Proje Yapısı

```
📦 4ders_proje_baslangıc/
├── 📂 api/                          # Node.js REST API
│   ├── 📄 index.html               # Web arayüzü
│   ├── 📄 server.js                # Express API sunucusu
│   └── 📄 package.json             # Node.js bağımlılıkları
│
├── 📂 ml/                           # Python ML ve Servisler
│   ├── 🐍 _1_Scraping.py           # Veri toplama
│   ├── 🐍 _2_veri_birlestir.py     # Veri birleştirme
│   ├── 🐍 _3_model_egitimi.py      # Model eğitimi
│   ├── 🐍 _4_xgboost_tuning.py     # Hiperparametre optimizasyonu
│   ├── 🐍 grpc_server.py           # gRPC ML tahmin servisi
│   ├── 🐍 soap_server.py           # SOAP döviz servisi
│   ├── 🐍 db_import.py             # Veri içe aktarma
│   ├── 📄 energy_model.proto       # gRPC protokol tanımı
│   ├── 🤖 en_iyi_enerji_modeli.pkl # Eğitilmiş model
│   └── 📊 final_proje_verisi.csv   # Veri seti
│
├── 🗃️ database_setup.sql           # DB kurulum scripti
├── 📋 requirements.txt              # Python bağımlılıkları
└── 📖 README.md                     # Bu dosya
```

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## ✨ Özellikler

<table>
<tr>
<td width="50%">

### 🤖 Makine Öğrenmesi
- ✅ 8 farklı ML algoritması karşılaştırması
- ✅ XGBoost ile optimize edilmiş tahmin
- ✅ MAE ve MAPE metrikleri
- ✅ Model performans grafikleri

### 🌐 Servis Odaklı Mimari (SOA)
- ✅ **gRPC**: ML tahmin servisi
- ✅ **SOAP**: TL/USD döviz çevirme
- ✅ **REST API**: Frontend iletişimi
- ✅ **Hazır API**: OpenWeatherMap entegrasyonu

</td>
<td width="50%">

### 💾 Veritabanı
- ✅ 6 normalize edilmiş tablo
- ✅ 9 view (raporlama için)
- ✅ 2 stored procedure
- ✅ 2 user-defined function
- ✅ 3 trigger (otomatik işlemler)

### 🖥 Web Arayüzü
- ✅ Kullanıcı girişi/kaydı
- ✅ Otomatik veri getirme
- ✅ Gerçek zamanlı tahmin
- ✅ Admin paneli
- ✅ Responsive tasarım

</td>
</tr>
</table>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 📡 API Dokümantasyonu

### REST API Endpoints

<details>
<summary><b>👤 1. Kullanıcı İşlemleri</b></summary>
<br>

#### Kayıt Ol
```http
POST /register
Content-Type: application/json

{
  "adsoyad": "Ahmet Yılmaz",
  "email": "ahmet@example.com",
  "password": "123456"
}
```

#### Giriş Yap
```http
POST /login
Content-Type: application/json

{
  "email": "ahmet@example.com",
  "password": "123456"
}
```
</details>

<details>
<summary><b>📊 2. Veri İşlemleri</b></summary>
<br>

#### Hava Durumu Getir
```http
POST /hava-getir
Content-Type: application/json

{
  "date": "2024-11-15",
  "hour": 14
}
```

**Yanıt:**
```json
{
  "found": true,
  "source": "DB (Yerel Geçmiş)",
  "data": {
    "sicaklik": 18.5,
    "nem": 65,
    "ruzgar_hizi": 12.3,
    "basinc": 1013.2
  }
}
```

#### Tahmin Yap
```http
POST /tahmin-et
Content-Type: application/json

{
  "date": "2024-11-15",
  "hour": 14,
  "temp": 18.5,
  "humidity": 65,
  "wind": 12.3,
  "pressure": 1013.2
}
```

**Yanıt:**
```json
{
  "fiyat_tl": "1250.75",
  "fiyat_usd": "36.25",
  "gercek_fiyat": 1280.50,
  "tarih": "2024-11-15 14:00:00"
}
```
</details>

<details>
<summary><b>🔐 3. Admin İşlemleri</b></summary>
<br>

#### View Verilerini Getir
```http
GET /admin/view/:viewName
```

**İzin Verilen View'ler:**
| View Adı | Açıklama |
|----------|----------|
| `v_SonTahminler` | Son tahminler |
| `v_PahaliEnerjiSaatleri` | Pahalı saatler |
| `v_GunlukOzet` | Günlük özet |
| `v_XGBoostTahminleri` | Model tahminleri |
| `v_GunlukLoglar` | Sistem logları |

</details>

<br>

<details>
<summary><b>🔌 gRPC API</b></summary>
<br>

**Servis**: `EnergyPredictor` | **Method**: `Predict` | **Port**: 50051

**Request:**
```protobuf
message EnergyRequest {
  int32 hour = 1;
  float temp = 2;
  float humidity = 3;
  float wind_speed = 4;
  float pressure = 5;
}
```

**Response:**
```protobuf
message EnergyResponse {
  float predicted_price = 1;
  string model_name = 2;
}
```
</details>

<details>
<summary><b>🧼 SOAP API</b></summary>
<br>

**Endpoint**: `http://localhost:8000` | **Method**: POST | **Content-Type**: text/xml

**Request:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<tl_amount>1000</tl_amount>
```

**Response:**
```xml
<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <ConvertResponse>
      <usd_result>28.99</usd_result>
    </ConvertResponse>
  </soap:Body>
</soap:Envelope>
```
</details>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 📊 Veritabanı Yapısı

### Tablolar

| Tablo | Açıklama | Kayıt Türü |
|:------|:---------|:-----------|
| `Kullanicilar` | Kullanıcı bilgileri | Ana tablo |
| `EnerjiVerileri` | Geçmiş enerji verileri | Zaman serisi |
| `Tahminler` | ML tahmin kayıtları | İşlem tablosu |
| `API_Cagrilari` | API log kayıtları | Log tablosu |
| `SistemAyarlari` | Uygulama ayarları | Yapılandırma |
| `SistemLoglari` | Sistem olayları | Log tablosu |

<details>
<summary><b>📜 Stored Procedure'ler</b></summary>

```sql
-- Kullanıcı aktivite raporu
CALL sp_KullaniciAktiviteRaporu(1, '2024-01-01', '2024-12-31');

-- Tahmin doğruluğunu güncelle
CALL sp_TahminDogrulukGuncelle();
```
</details>

<details>
<summary><b>🔧 User-Defined Functions</b></summary>

```sql
-- Tahmin doğruluk skoru (0-100)
SELECT fn_TahminDogrulukSkoru(1250.00, 1280.50);

-- Fiyat kategorisi
SELECT fn_FiyatKategorisi(1500.00); -- 'YÜKSEK'
```
</details>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🔒 Güvenlik

> ⚠️ **ÖNEMLİ**: Production ortamında mutlaka değiştirin!

| Önlem | Açıklama |
|-------|----------|
| 🔐 `.env` | Şifreleri environment dosyasında saklayın |
| 🔑 Bcrypt | Kullanıcı şifrelerini hash'leyin |
| 🛡️ Parameterized Queries | SQL Injection koruması |
| 🌐 CORS | Sıkı CORS ayarları |
| 🔒 HTTPS | SSL sertifikası kullanın |

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🎓 Proje İsterleri Karşılama Durumu

<table>
<tr>
<td>

### ✅ Veritabanı (100/100)
- ✅ 6 tablo
- ✅ Normalizasyon (3NF)
- ✅ Foreign key, primary key, unique, check, not null
- ✅ Index optimizasyonları
- ✅ 9 view
- ✅ 2 stored procedure
- ✅ 2 user-defined function
- ✅ 3 trigger

</td>
<td>

### ✅ SOA (100/100)
- ✅ gRPC servisi
- ✅ SOAP servisi
- ✅ REST API (Node.js/Express)
- ✅ Hazır API (OpenWeatherMap)
- ✅ 6 katmanlı mimari

### ✅ Makine Öğrenmesi (100/100)
- ✅ Veri toplama (scraping + API)
- ✅ Detaylı EDA
- ✅ 8 model karşılaştırma
- ✅ XGBoost seçimi
- ✅ gRPC entegrasyonu

</td>
</tr>
</table>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 🐛 Sorun Giderme

<details>
<summary><b>❌ MySQL Bağlantı Hatası</b></summary>

```
Error: ER_ACCESS_DENIED_ERROR
```
**Çözüm**: `server.js` ve Python dosyalarında MySQL şifrenizi kontrol edin.
</details>

<details>
<summary><b>❌ gRPC Proto Hatası</b></summary>

```
ModuleNotFoundError: No module named 'energy_model_pb2'
```
**Çözüm**:
```bash
cd ml
python -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. energy_model.proto
```
</details>

<details>
<summary><b>❌ Port Zaten Kullanımda</b></summary>

```
Error: listen EADDRINUSE: address already in use :::3000
```
**Çözüm**:
```bash
# Windows
taskkill /F /IM node.exe

# Linux/Mac
killall node
```
</details>

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<br>

## 👨‍💻 Geliştirici

<div align="center">

| 👤 **Proje Sahibi** |
|:---:|
| [Can Akbas] |
| 01.12.2025 |
  
</div>

<br>

| 📝 **Lisans** | 🙏 **Teşekkürler** |
|:---:|:---:|
| Bu proje eğitim amaçlı geliştirilmiştir. | XGBoost • OpenWeatherMap • Node.js & Python |

<br>

<img src="https://user-images.githubusercontent.com/73097560/115834477-dbab4500-a447-11eb-908a-139a6edaec5c.gif">

<div align="center">

### ⚡ İyi Çalışmalar! ⚡

**Made with ❤️ for Energy Price Prediction**

[![GitHub](https://img.shields.io/badge/GitHub-Repository-181717?style=for-the-badge&logo=github)](https://github.com)

</div>
