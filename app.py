import sys

# Cek library yang diperlukan
try:
    import paho.mqtt.client as mqtt
except ImportError:
    print("ERROR: Library paho-mqtt belum terinstall!")
    print("Jalankan: pip install paho-mqtt")
    sys.exit(1)

try:
    import requests
except ImportError:
    print("ERROR: Library requests belum terinstall!")
    print("Jalankan: pip install requests")
    sys.exit(1)

import json
import time
import random

# Konfigurasi
MQTT_BROKER = "localhost"
MQTT_TOPIC = "sensor/dht22"
QUESTDB_URL = "http://localhost:9000/exec"

# --- FUNGSI BRIDGE (Simpan ke DB) ---
def on_message(client, userdata, msg):
    try:
        payload = json.loads(msg.payload.decode())
        suhu = payload.get('suhu', 0)
        kelembapan = payload.get('kelembapan', 0)
        
        # Query SQL untuk insert data
        query = f"INSERT INTO sensor_data VALUES(now(), {suhu}, {kelembapan});"
        try:
            r = requests.get(QUESTDB_URL, params={'query': query}, timeout=5)
            if r.status_code == 200:
                print(f"✓ Data Berhasil Disimpan: Suhu {suhu}°C, Kelembapan {kelembapan}%")
            else:
                print(f"✗ Error dari QuestDB: {r.text}")
        except requests.exceptions.ConnectionError:
            print(f"✗ Tidak bisa koneksi ke QuestDB di {QUESTDB_URL}")
            print("  Pastikan QuestDB sudah berjalan!")
        except Exception as e:
            print(f"✗ Error simpan ke DB: {e}")
    except json.JSONDecodeError:
        print(f"✗ Error: Data bukan format JSON yang valid")
    except Exception as e:
        print(f"✗ Error on_message: {e}")

def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print(f"✓ Terhubung ke MQTT Broker: {MQTT_BROKER}")
        client.subscribe(MQTT_TOPIC)
        print(f"✓ Subscribe ke topic: {MQTT_TOPIC}")
    else:
        print(f"✗ Gagal terhubung ke MQTT Broker, kode: {rc}")

def on_disconnect(client, userdata, rc):
    if rc != 0:
        print(f"✗ Terputus dari MQTT Broker secara tidak terduga")

# Setup MQTT Client
print("=" * 50)
print("MQTT to QuestDB Bridge & Simulator")
print("=" * 50)

client = mqtt.Client()
client.on_connect = on_connect
client.on_message = on_message
client.on_disconnect = on_disconnect

try:
    print(f"Mencoba koneksi ke MQTT Broker: {MQTT_BROKER}:1883...")
    client.connect(MQTT_BROKER, 1883, 60)
    client.loop_start()
except Exception as e:
    print(f"✗ ERROR: Tidak bisa terhubung ke MQTT Broker!")
    print(f"  Detail: {e}")
    print("\nPastikan MQTT Broker (Mosquitto) sudah berjalan!")
    print("Jika menggunakan Docker, jalankan:")
    print("  docker run -d -p 1883:1883 eclipse-mosquitto")
    sys.exit(1)

# Tunggu sebentar untuk koneksi
time.sleep(2)

# --- FUNGSI SIMULATOR (Kirim data palsu) ---
print("\n" + "=" * 50)
print("Memulai simulasi data sensor...")
print("Tekan Ctrl+C untuk berhenti")
print("=" * 50 + "\n")

try:
    counter = 0
    while True:
        counter += 1
        data_palsu = {
            "suhu": round(random.uniform(25.0, 32.0), 2),
            "kelembapan": round(random.uniform(50.0, 80.0), 2)
        }
        
        result = client.publish(MQTT_TOPIC, json.dumps(data_palsu))
        if result.rc == 0:
            print(f"[{counter}] → Mengirim: Suhu {data_palsu['suhu']}°C, Kelembapan {data_palsu['kelembapan']}%")
        else:
            print(f"[{counter}] ✗ Gagal publish data")
        
        time.sleep(5)  # Kirim tiap 5 detik
        
except KeyboardInterrupt:
    print("\n\n" + "=" * 50)
    print("Menghentikan simulasi...")
    print("=" * 50)
    client.loop_stop()
    client.disconnect()
    print("✓ Selesai!")
    sys.exit(0)