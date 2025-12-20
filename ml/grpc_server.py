import grpc
from concurrent import futures
import time
import joblib
import pandas as pd
import numpy as np

# Az önce oluşturulan dosyalar (Hata verirse Adım 3'ü yapmamışsındır)
import energy_model_pb2
import energy_model_pb2_grpc

# Modeli ve Scaler'ı Yükle
print("⏳ Model ve Scaler yükleniyor...")
try:
    model = joblib.load("en_iyi_enerji_modeli.pkl")
    scaler = joblib.load("scaler.pkl")
    print("✅ Model Başarıyla Yüklendi!")
except Exception as e:
    print(f"❌ HATA: Model dosyaları bulunamadı! {e}")
    print("Lütfen 'en_iyi_enerji_modeli.pkl' ve 'scaler.pkl' dosyalarının bu klasörde olduğundan emin ol.")
    exit()

class EnergyPredictorServicer(energy_model_pb2_grpc.EnergyPredictorServicer):
    def Predict(self, request, context):
        print(f"📩 İstek Geldi -> Saat: {request.hour}, Sıcaklık: {request.temp}")
        
        # 1. Gelen veriyi DataFrame'e çevir
        input_data = pd.DataFrame({
            'Saat': [request.hour],
            'Sicaklik': [request.temp],
            'Nem': [request.humidity],
            'RuzgarHizi': [request.wind_speed],
            'Basinc': [request.pressure]
        })
        
        # 2. Scale Et (Çünkü modeli eğitirken scale etmiştik)
        try:
            input_scaled = scaler.transform(input_data)
        except Exception as e:
            # Sütun sırası hatası olursa garanti yöntem:
            # Scaler'ın beklediği sütun sırasına zorla
            print(f"Uyarı: {e}. Manuel array oluşturuluyor.")
            arr = np.array([[request.hour, request.temp, request.humidity, request.wind_speed, request.pressure]])
            input_scaled = scaler.transform(arr)

        # 3. Tahmin Yap
        prediction = model.predict(input_scaled)[0]
        
        # 4. Cevabı Paketle
        return energy_model_pb2.EnergyResponse(
            predicted_price=float(prediction),
            model_name="XGBoost_Optimized_v1"
        )

def serve():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
    energy_model_pb2_grpc.add_EnergyPredictorServicer_to_server(EnergyPredictorServicer(), server)
    
    # 50051 portunu dinle
    server.add_insecure_port('[::]:50051')
    print("🚀 gRPC Sunucusu Başlatıldı! Port: 50051")
    print("Bekleniyor...")
    server.start()
    try:
        while True:
            time.sleep(86400) # Sonsuz döngü
    except KeyboardInterrupt:
        server.stop(0)

if __name__ == '__main__':
    serve()