import pandas as pd
import numpy as np
import xgboost as xgb
import joblib
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_absolute_error, mean_absolute_percentage_error, r2_score

# --- AYARLAR ---
DOSYA_ADI = "final_proje_verisi.csv"

def compare_default_vs_tuned():
    print("🚀 XGBoost: Default vs Tuned (İnce Ayarlı) Karşılaştırması Başlıyor...")
    
    # 1. Veriyi Hazırla
    df = pd.read_csv(DOSYA_ADI)
    df['TarihSaat'] = pd.to_datetime(df['TarihSaat'])
    df['Saat'] = df['TarihSaat'].dt.hour
    
    feature_cols = ['Saat', 'Sicaklik', 'Nem', 'RuzgarHizi', 'Basinc']
    target_col = 'Fiyat'
    
    X = df[feature_cols]
    y = df[target_col]
    
    # Eğitim/Test Ayrımı
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
    
    # Scaling
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # --- MODEL 1: DEFAULT (VARSAYILAN) XGBOOST ---
    print("\n1️⃣ Default Model Eğitiliyor (Hiç ayar yapılmadan)...")
    default_model = xgb.XGBRegressor(objective='reg:squarederror', random_state=42)
    default_model.fit(X_train_scaled, y_train)
    
    y_pred_def = default_model.predict(X_test_scaled)
    mae_def = mean_absolute_error(y_test, y_pred_def)
    mape_def = mean_absolute_percentage_error(y_test, y_pred_def) * 100
    
    print(f"   Default Durum -> Hata: {mae_def:.2f} TL (%{mape_def:.2f})")

    # --- MODEL 2: TUNED (OPTİMİZE) XGBOOST ---
    print("\n2️⃣ Hiperparametre Optimizasyonu (GridSearch) Yapılıyor...")
    # Denenecek kombinasyonlar
    param_grid = {
        'n_estimators': [100, 300, 500],
        'learning_rate': [0.01, 0.05, 0.1],
        'max_depth': [3, 5, 7],
        'subsample': [0.8, 1.0]
    }
    
    grid_search = GridSearchCV(
        estimator=xgb.XGBRegressor(objective='reg:squarederror', random_state=42),
        param_grid=param_grid,
        cv=3,
        scoring='neg_mean_absolute_error',
        n_jobs=-1,
        verbose=1
    )
    
    grid_search.fit(X_train_scaled, y_train)
    
    best_model = grid_search.best_estimator_
    best_params = grid_search.best_params_
    
    y_pred_tuned = best_model.predict(X_test_scaled)
    mae_tuned = mean_absolute_error(y_test, y_pred_tuned)
    mape_tuned = mean_absolute_percentage_error(y_test, y_pred_tuned) * 100
    r2_tuned = r2_score(y_test, y_pred_tuned)
    
    # --- KARŞILAŞTIRMA TABLOSU OLUŞTURMA ---
    results = [
        {
            "Durum": "Önce (Default)",
            "MAE (Hata TL)": mae_def,
            "MAPE (Hata %)": mape_def,
            "Parametreler": "Varsayılan (Default)"
        },
        {
            "Durum": "Sonra (Tuned)",
            "MAE (Hata TL)": mae_tuned,
            "MAPE (Hata %)": mape_tuned,
            "Parametreler": str(best_params)
        }
    ]
    
    results_df = pd.DataFrame(results)
    
    # İyileşme miktarını hesapla
    improvement = mape_def - mape_tuned
    
    print("\n🏆 --- KARŞILAŞTIRMA TABLOSU --- 🏆")
    print(results_df.to_string(index=False))

    print(f"\"Modelin varsayılan parametreleriyle %{mape_def:.2f} olan hata oranımız, "
          f"Grid Search ile bulunan optimal parametreler {best_params} kullanılarak "
          f"%{improvement:.2f} puanlık bir iyileşmeyle %{mape_tuned:.2f} seviyesine düşürülmüştür.\"")

    # Modeli Kaydet
    joblib.dump(best_model, "en_iyi_enerji_modeli.pkl")
    joblib.dump(scaler, "scaler.pkl")
    print("\n💾 Final Model 'en_iyi_enerji_modeli.pkl' olarak kaydedildi.")

if __name__ == "__main__":
    compare_default_vs_tuned()