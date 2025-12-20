import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

# Veri dosyasını yükle
data = pd.read_csv('final_proje_verisi.csv')

# Verinin ilk birkaç satırını kontrol et
print("Veri Önizlemesi:")
print(data.head())

# Sadece sayısal sütunları seç
numeric_data = data.select_dtypes(include=['number'])

# Korelasyon matrisini hesapla
correlation_matrix = numeric_data.corr()

# Seçilen sütunları kontrol et
print("Kullanılan sayısal sütunlar:")
print(numeric_data.columns)

# Korelasyon matrisini görselleştir
plt.figure(figsize=(10, 8))
sns.heatmap(correlation_matrix, annot=True, fmt='.2f', cmap='coolwarm')
plt.title('Korelasyon Matrisi')
plt.show()

# Korelasyon matrisini kaydet
correlation_matrix.to_csv('korelasyon_matrisi.csv', index=True)
print("Korelasyon analizi tamamlandı ve korelasyon_matrisi.csv dosyasına kaydedildi.")

# Korelasyon matrisini görsel olarak kaydet
plt.figure(figsize=(10, 8))
sns.heatmap(correlation_matrix, annot=True, fmt='.2f', cmap='coolwarm')
plt.title('Korelasyon Matrisi')
plt.savefig('korelasyon_matrisi_gorsel.png')
plt.show()

print("Korelasyon matrisi görsel olarak korelasyon_matrisi_gorsel.png dosyasına kaydedildi.")