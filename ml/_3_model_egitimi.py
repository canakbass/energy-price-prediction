import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, r2_score, mean_absolute_error, mean_absolute_percentage_error

# Modeller
from sklearn.linear_model import LinearRegression, Ridge
from sklearn.neighbors import KNeighborsRegressor
from sklearn.svm import SVR
from sklearn.tree import DecisionTreeRegressor
from sklearn.ensemble import RandomForestRegressor, GradientBoostingRegressor
try:
    import xgboost as xgb
except ImportError:
    print("XGBoost yüklü değil, 'pip install xgboost' yapmalısın. Şimdilik geçiliyor.")
    xgb = None

# --- AYARLAR ---
DOSYA_ADI = "final_proje_verisi.csv"

def train_and_evaluate():
    print("🚀 Model Eğitimi Başlıyor (MAE ve MAPE Odaklı)...")
    
    # 1. Veriyi Oku
    df = pd.read_csv(DOSYA_ADI)
    
    # 2. Feature Engineering
    df['TarihSaat'] = pd.to_datetime(df['TarihSaat'])
    df['Saat'] = df['TarihSaat'].dt.hour
    
    # Hedef ve Girdiler
    feature_cols = ['Saat', 'Sicaklik', 'Nem', 'RuzgarHizi', 'Basinc']
    target_col = 'Fiyat'
    
    X = df[feature_cols]
    y = df[target_col]
    
    # 3. Eğitim/Test Ayrımı (%80 - %20)
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    # 4. Scaling
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # 5. Modeller
    models = {
        "Linear Regression": LinearRegression(),
        "Ridge Regression": Ridge(),
        "K-Neighbors (KNN)": KNeighborsRegressor(n_neighbors=5),
        "Support Vector (SVR)": SVR(kernel='rbf'),
        "Decision Tree": DecisionTreeRegressor(random_state=42),
        "Random Forest": RandomForestRegressor(n_estimators=100, random_state=42),
        "Gradient Boosting": GradientBoostingRegressor(random_state=42)
    }
    
    if xgb:
        models["XGBoost"] = xgb.XGBRegressor(objective='reg:squarederror', random_state=42)

    results = []
    
    print(f"\n📊 Test Seti Boyutu: {len(y_test)} satır")
    print("🏋️‍♂️ Modeller MAE ve MAPE için yarışıyor...\n")
    
    best_model_name = ""
    min_mae = 999999 # En düşük hatayı bulmak için başlangıç değeri
    best_predictions = []
    
    for name, model in models.items():
        # Eğit
        model.fit(X_train_scaled, y_train)
        
        # Tahmin Et
        y_pred = model.predict(X_test_scaled)
        
        # --- METRİKLER (Hocanın İstediği Kısım) ---
        mae = mean_absolute_error(y_test, y_pred)            # Ortalama Mutlak Hata (TL)
        mape = mean_absolute_percentage_error(y_test, y_pred) * 100 # Yüzde Hata (%)
        r2 = r2_score(y_test, y_pred)                        # Destekleyici Metrik
        rmse = np.sqrt(mean_squared_error(y_test, y_pred))   # Karekök Hata
        
        results.append({
            "Model": name,
            "MAE (Ortalama Hata TL)": mae,
            "MAPE (Hata Oranı %)": mape,
            "R2 Score (Destek)": r2,
            "RMSE": rmse
        })
        
        print(f"   --> {name.ljust(20)} | MAE: {mae:.2f} TL | MAPE: %{mape:.2f} | R2: {r2:.3f}")
        
        # En iyi modeli seç (En Düşük MAE'ye göre)
        if mae < min_mae:
            min_mae = mae
            best_model_name = name
            best_predictions = y_pred

    # 6. Sonuçları Tabloya Dök ve SIRALA (En Düşük MAE en üstte)
    results_df = pd.DataFrame(results).sort_values(by="MAE (Ortalama Hata TL)", ascending=True)
    
    print("\n🏆 --- LİDERLİK TABLOSU (HATA ORANINA GÖRE) --- 🏆")
    # Okunabilirlik için sütun sırasını düzenle
    cols = ["Model", "MAE (Ortalama Hata TL)", "MAPE (Hata Oranı %)", "R2 Score (Destek)", "RMSE"]
    print(results_df[cols].to_string(index=False))
    
    # CSV Kaydet
    results_df.to_csv("model_performans_raporu_mae_mape.csv", index=False)

    # 7. Grafikler
    plt.figure(figsize=(14, 6))
    
    # Grafik 1: MAE Karşılaştırması (Daha düşük çubuk daha iyi)
    plt.subplot(1, 2, 1)
    sns.barplot(x="MAE (Ortalama Hata TL)", y="Model", data=results_df, palette="magma")
    plt.title("Modellerin Hata Karşılaştırması (MAE - Düşük Olan İyidir)")
    plt.xlabel("Ortalama Hata (TL)")
    
    # Grafik 2: En İyi Modelin Tahmin Performansı
    plt.subplot(1, 2, 2)
    plt.scatter(y_test, best_predictions, alpha=0.6, color='dodgerblue', label='Tahminler')
    # İdeal çizgiyi çiz (y=x)
    min_val = min(y_test.min(), min(best_predictions))
    max_val = max(y_test.max(), max(best_predictions))
    plt.plot([min_val, max_val], [min_val, max_val], 'r--', lw=2, label='Mükemmel Doğru')
    
    plt.xlabel("Gerçek Fiyatlar (TL)")
    plt.ylabel("Tahmin Edilen Fiyatlar (TL)")
    plt.title(f"Kazanan Model: {best_model_name}\n(Hata Payı: %{results_df.iloc[0]['MAPE (Hata Oranı %)']:.2f})")
    plt.legend()
    
    plt.tight_layout()
    plt.savefig("model_basari_grafigi_mae.png")
    
    print(f"\n✅ Grafikler kaydedildi: model_basari_grafigi_mae.png")
    print(f"🥇 ŞAMPİYON MODEL: {best_model_name}")
    print(f"   Ortalama sadece {min_mae:.2f} TL yanılıyor.")
    
    return best_model_name

if __name__ == "__main__":
    train_and_evaluate()