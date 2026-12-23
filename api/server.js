const express = require('express');
const mysql = require('mysql2');
const axios = require('axios');
const grpc = require('@grpc/grpc-js');
const protoLoader = require('@grpc/proto-loader');
const cors = require('cors');
const path = require('path');

// Ayarlar proje kökündeki .env dosyasından okunur (örnek: .env.example)
try {
    process.loadEnvFile(path.join(__dirname, '../.env'));
} catch (e) {
    console.log('⚠️ .env okunamadı, varsayılan ayarlar kullanılıyor.');
}
const API_KEY = process.env.OPENWEATHER_API_KEY;
const PORT = Number(process.env.PORT) || 3000;
// Admin uçlarında oturum denetimi olmadığı için varsayılan olarak yalnız bu bilgisayardan erişilir
const HOST = process.env.HOST || 'localhost';

const app = express();
app.use(express.json());
app.use(cors());

// --- 1. VERİTABANI BAĞLANTISI ---
const db = mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'EnerjiProjeDB',
    // Gövdede nesne gelirse SQL parçasına dönüşmesin (parola denetimi atlatılabiliyordu)
    stringifyObjects: true
});

db.connect(err => {
    if (err) console.error('❌ DB Hatası:', err.message || err.code);
    else console.log('✅ MySQL Bağlantısı Başarılı (Yeni Yapı)');
});

// Bağlantı koparsa süreç çökmesin
db.on('error', err => console.error('❌ DB Hatası:', err.message || err.code));

// --- 2. gRPC BAĞLANTISI ---
const PROTO_PATH = path.join(__dirname, '../ml/energy_model.proto');
let client;
try {
    const packageDefinition = protoLoader.loadSync(PROTO_PATH, { keepCase: true, longs: String, enums: String, defaults: true, oneofs: true });
    const energyProto = grpc.loadPackageDefinition(packageDefinition).energy;
    client = new energyProto.EnergyPredictor('localhost:50051', grpc.credentials.createInsecure());
} catch (e) { console.log("⚠️ gRPC Proto hatası (Python servisi açık mı?)"); }

// ================= AUTH (GİRİŞ/KAYIT) =================
app.post('/register', (req, res) => {
    const { adsoyad, email, password } = req.body;
    
    // Email zaten var mı kontrol et
    db.query("SELECT email FROM Kullanicilar WHERE email = ?", [email], (checkErr, checkResult) => {
        if (checkResult && checkResult.length > 0) {
            return res.json({ success: false, message: "Bu email zaten kullanılıyor. Başka bir email deneyin." });
        }
        
        // Yeni kullanıcı ekle
        const sql = "INSERT INTO Kullanicilar (ad_soyad, email, sifre) VALUES (?, ?, ?)";
        db.query(sql, [adsoyad, email, password], (err, result) => {
            if (err) {
                console.error("Kayıt Hatası:", err);
                
                // Constraint hataları için kullanıcı dostu mesajlar
                if (err.code === 'ER_DUP_ENTRY') {
                    return res.json({ success: false, message: "Bu email zaten kayıtlı!" });
                }
                if (err.code === 'ER_CHECK_CONSTRAINT_VIOLATED') {
                    if (err.sqlMessage.includes('chk_sifre_uzunluk')) {
                        return res.json({ success: false, message: "Şifre en az 3 karakter olmalı!" });
                    }
                    if (err.sqlMessage.includes('chk_email_format')) {
                        return res.json({ success: false, message: "Geçerli bir email adresi girin!" });
                    }
                    if (err.sqlMessage.includes('chk_ad_soyad')) {
                        return res.json({ success: false, message: "Ad soyad en az 3 karakter olmalı!" });
                    }
                    return res.json({ success: false, message: "Girdiğiniz bilgiler geçersiz!" });
                }
                return res.json({ success: false, message: "Kayıt hatası: " + err.message });
            }
            res.json({ success: true, message: "Kayıt başarılı! Giriş yapabilirsiniz." });
        });
    });
});

app.post('/login', (req, res) => {
    const { email, password } = req.body;
    const sql = "SELECT * FROM Kullanicilar WHERE email = ? AND sifre = ?";
    db.query(sql, [email, password], (err, results) => {
        if (err) return res.status(500).json({ success: false, message: "Veritabanı hatası." });
        if (results.length === 0) return res.json({ success: false, message: "Hatalı giriş bilgileri." });
        
        const user = results[0];
        
        // LOG EKLİYORUZ (Yeni Tabloya Uygun: aksiyon, detay)
        const logSql = "INSERT INTO SistemLoglari (kullanici_id, aksiyon, detay) VALUES (?, 'LOGIN', 'Kullanıcı giriş yaptı')";
        db.query(logSql, [user.kullanici_id]);

        res.json({ success: true, user: { id: user.kullanici_id, name: user.ad_soyad, role: user.rol } });
    });
});

// ================= AKILLI VERİ ÇEKME =================
app.post('/hava-getir', (req, res) => {
    const { date, hour } = req.body;
    const formattedHour = hour.toString().padStart(2, '0');
    const fullDate = `${date} ${formattedHour}:00:00`;

    // 1. DB KONTROL
    const sqlCheck = "SELECT sicaklik, nem, ruzgar_hizi, basinc FROM EnerjiVerileri WHERE tarih_saat = ?";
    db.query(sqlCheck, [fullDate], async (err, results) => {
        if (!err && results.length > 0) {
            return res.json({ found: true, source: "DB (Yerel)", data: results[0] });
        }

        // 2. API ÇAĞRISI (DB'de yoksa)
        if (!API_KEY) {
            return res.json({ found: false, message: "Bu saat veritabanında yok ve OPENWEATHER_API_KEY tanımlı değil. Değerleri elle girin." });
        }
        try {
            const url = `https://api.openweathermap.org/data/2.5/forecast?q=Istanbul&appid=${API_KEY}&units=metric`;
            
            const baslangic = Date.now();
            const apiRes = await axios.get(url, { timeout: 5000 });
            const sureMs = Date.now() - baslangic;

            // API yalnız önümüzdeki 5 günü 3 saatlik adımlarla verir: istenen saate en yakın kaydı seç
            const hedef = new Date(`${date}T${formattedHour}:00:00+03:00`).getTime();
            const uzaklik = k => Math.abs(k.dt * 1000 - hedef);
            const weatherData = apiRes.data.list.reduce((a, b) => uzaklik(b) < uzaklik(a) ? b : a);

            // API LOGLAMA (Yeni Tablo: API_Cagrilari)
            db.query("INSERT INTO API_Cagrilari (kaynak, durum, detay, yanit_suresi_ms) VALUES (?, ?, ?, ?)", 
                ['OpenWeatherMap', 'Basarili', `Tarih: ${fullDate}`, sureMs]);

            if (!(uzaklik(weatherData) <= 3 * 3600 * 1000)) {
                return res.json({ found: false, message: "Bu tarih için hava verisi yok (yalnız önümüzdeki 5 gün). Değerleri elle girin." });
            }

            res.json({
                found: true,
                source: "API (Live)",
                data: {
                    sicaklik: weatherData.main.temp,
                    nem: weatherData.main.humidity,
                    ruzgar_hizi: +(weatherData.wind.speed * 3.6).toFixed(1), // m/s -> km/h (model km/h ile eğitildi)
                    basinc: weatherData.main.pressure
                }
            });

        } catch (apiErr) {
            // HATA LOGLAMA
            db.query("INSERT INTO API_Cagrilari (kaynak, durum, detay) VALUES (?, ?, ?)", 
                ['OpenWeatherMap', 'Hata', apiErr.message]);
            res.json({ found: false, message: "Hava durumu servisine ulaşılamadı. Değerleri elle girin." });
        }
    });
});

// ================= TAHMİN ETME =================
app.post('/tahmin-et', async (req, res) => {
    const { userId, date, hour, temp, humidity, wind, pressure } = req.body;
    const formattedHour = hour.toString().padStart(2, '0');
    const fullDate = `${date} ${formattedHour}:00:00`;

    let gercekFiyat = null;
    db.query("SELECT fiyat_tl_mwh FROM EnerjiVerileri WHERE tarih_saat = ?", [fullDate], (err, realRes) => {
        if (!err && realRes.length > 0) gercekFiyat = realRes[0].fiyat_tl_mwh;

        client.Predict({ hour: hour, temp: temp, humidity: humidity, wind_speed: wind, pressure: pressure }, async (err, response) => {
            if (err) return res.status(500).json({ error: "ML Servis Hatası" });

            const tahminTL = response.predicted_price;
            
            // SOAP Dolar Çeviri
            let dolarVal = "0";
            try {
                const soapRes = await axios.post('http://localhost:8000', `<tl_amount>${tahminTL}</tl_amount>`, { headers: {'Content-Type': 'text/xml'} });
                const match = soapRes.data.match(/<usd_result>(.*?)<\/usd_result>/);
                if (match) dolarVal = match[1];
            } catch (e) {}

            // TAHMİN KAYDETME (kullanici_id DAHİL)
            const sqlInsert = `INSERT INTO Tahminler (kullanici_id, hedef_tarih, sicaklik, nem, ruzgar, basinc, tahmin_fiyat_tl, gercek_fiyat_tl, model_adi) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`;
            
            db.query(sqlInsert, [userId, fullDate, temp, humidity, wind, pressure, tahminTL, gercekFiyat, response.model_name], (dbErr) => {
                if(dbErr) console.error("Tahmin Kayıt Hatası:", dbErr);
            });

            res.json({
                fiyat_tl: tahminTL.toFixed(2),
                fiyat_usd: dolarVal,
                gercek_fiyat: gercekFiyat,
                tarih: fullDate
            });
        });
    });
});

// ================= ADMIN VIEW ENDPOINTS =================
app.get('/admin/view/:viewName', (req, res) => {
    const viewName = req.params.viewName;
    const allowedViews = ['v_SonTahminler', 'v_PahaliEnerjiSaatleri', 'v_YuksekFiyatlar', 'v_GunlukOzet', 'v_XGBoostTahminleri', 'v_GunlukLoglar'];
    
    if (!allowedViews.includes(viewName)) return res.status(400).json({ error: "Geçersiz View" });

    db.query(`SELECT * FROM ${viewName} LIMIT 50`, (err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(results);
    });
});

app.get('/admin/stats', (req, res) => {
    const sql1 = "SELECT COUNT(*) as userCount FROM Kullanicilar";
    const sql2 = "SELECT COUNT(*) as predictionCount FROM Tahminler";
    db.query(sql1, (err, res1) => {
        if (err) return res.status(500).json({ error: err.message });
        db.query(sql2, (err2, res2) => {
            if (err2) return res.status(500).json({ error: err2.message });
            res.json({ userCount: res1[0].userCount, predictionCount: res2[0].predictionCount });
        });
    });
});

app.listen(PORT, HOST, () => console.log(`🚀 API Hazır: http://${HOST}:${PORT}`));
