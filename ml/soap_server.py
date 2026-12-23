from http.server import BaseHTTPRequestHandler, HTTPServer
import time

# --- AYARLAR ---
PORT = 8000
USD_KURU = 34.50
EUR_KURU = 37.20

class SoapHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        """WSDL isteği gelirse veya tarayıcıdan girilirse bilgi ver"""
        self.send_response(200)
        self.send_header('Content-type', 'text/html')
        self.end_headers()
        self.wfile.write(b"<h1>SOAP Servisi Calisiyor</h1><p>POST istegi ile XML gonderiniz.</p>")

    def do_POST(self):
        """SOAP İsteğini Karşıla"""
        try:
            # 1. Gelen verinin boyutunu al
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length).decode('utf-8')
            
            # 2. XML içinden sayıyı cımbızla çek (Basit String İşlemi)
            # Gelen XML şuna benzeyecek: <tl_amount>1000</tl_amount>
            if "<tl_amount>" in post_data:
                start = post_data.find("<tl_amount>") + len("<tl_amount>")
                end = post_data.find("</tl_amount>")
                tl_amount = float(post_data[start:end])
                
                # Çevirme İşlemi
                usd_val = tl_amount / USD_KURU
                print(f"💰 İstek Geldi: {tl_amount} TL -> {usd_val:.2f} USD")
                
                # 3. SOAP Cevabını XML Olarak Oluştur
                response_xml = f"""<?xml version="1.0" encoding="utf-8"?>
                <soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
                  <soap:Body>
                    <ConvertResponse>
                      <usd_result>{usd_val:.2f}</usd_result>
                    </ConvertResponse>
                  </soap:Body>
                </soap:Envelope>"""
                
                # 4. Cevabı Gönder
                self.send_response(200)
                self.send_header('Content-type', 'text/xml')
                self.end_headers()
                self.wfile.write(response_xml.encode('utf-8'))
            
            else:
                # XML Hatalıysa
                self.send_response(400)
                self.end_headers()
                self.wfile.write(b"Hatali XML formati")

        except Exception as e:
            print("Hata:", e)
            self.send_response(500)
            self.end_headers()

def run():
    print(f"🌍 Manuel SOAP Servisi Başlatıldı! Port: {PORT}")
    print("Bekleniyor...")
    server = HTTPServer(('localhost', PORT), SoapHandler)
    server.serve_forever()

if __name__ == '__main__':
    run()
