import mysql.connector

from db_config import DB_CONFIG

conn = mysql.connector.connect(**DB_CONFIG)

cursor = conn.cursor()

print("=== MEVCUT KULLANICILAR ===")
cursor.execute("SELECT kullanici_id, email, ad_soyad, rol FROM Kullanicilar")
for row in cursor.fetchall():
    print(f"ID: {row[0]} | Email: {row[1]} | Ad: {row[2]} | Rol: {row[3]}")

print("\n=== SON 5 TAHMİN ===")
cursor.execute("SELECT * FROM v_SonTahminler LIMIT 5")
columns = [desc[0] for desc in cursor.description]
print(" | ".join(columns))
for row in cursor.fetchall():
    print(" | ".join(str(x) for x in row))

cursor.close()
conn.close()
