# IoT MQTT-QuestDB-Grafana Monitoring System

Real-time IoT monitoring system untuk sensor suhu dan kelembapan menggunakan MQTT, QuestDB, dan Grafana.

![Dashboard Preview](grafana_dashboard.png)

## Overview

Project ini adalah sistem monitoring IoT yang mengintegrasikan:
- **MQTT Broker** (Mosquitto) - Message broker untuk komunikasi sensor
- **QuestDB** - Time-series database untuk penyimpanan data
- **Grafana** - Dashboard visualisasi real-time
- **Python Bridge** - Menghubungkan MQTT ke QuestDB
- **Simulator** - Mensimulasikan data sensor DHT22

## Arsitektur Sistem

```
ESP32/Sensor → MQTT Broker → Python Bridge → QuestDB → Grafana Dashboard
                  ↓                                          ↑
            (Publish)                                   (Query)
```

## Quick Start

### Prerequisites

- Docker & Docker Compose
- Python 3.8+
- Git

### Installation

1. **Clone repository**
   ```bash
   git clone https://github.com/ken968/MQTT-Python-Questdb-Grafana-ESP32-DHT22.git
   cd MQTT-Python-Questdb-Grafana-ESP32-DHT22
   ```

2. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```

3. **Start Docker containers**
   ```bash
   docker-compose up -d
   ```

4. **Jalankan Python bridge**
   ```bash
   python app.py
   ```

## Components

### 1. MQTT Broker (Mosquitto)
- **Port**: 1883
- **Topic**: `sensor/dht22`
- Menerima data dari sensor dalam format JSON

### 2. QuestDB
- **HTTP Port**: 9000 (Web Console)
- **PostgreSQL Port**: 8812
- **InfluxDB Line Protocol Port**: 9009
- **Credentials**: 
  - Username: `admin`
  - Password: `quest`

### 3. Grafana
- **Port**: 3000
- **Default Login**:
  - Username: `admin`
  - Password: `admin`

### 4. Python Bridge (`app.py`)
- Subscribe ke MQTT topic `sensor/dht22`
- Parse JSON data
- Insert ke QuestDB
- Simulasi data sensor (untuk testing)

## Database Schema

```sql
CREATE TABLE sensor_data (
    timestamp TIMESTAMP,
    suhu DOUBLE,
    kelembapan DOUBLE
) TIMESTAMP(timestamp) PARTITION BY DAY;
```

## Features

- Real-time data monitoring
- Time-series data storage
- Interactive Grafana dashboard
- MQTT message broker
- Data simulator untuk testing
- Docker containerization
- PostgreSQL wire protocol support

## Configuration

### MQTT Settings
Edit `app.py`:
```python
MQTT_BROKER = "localhost"
MQTT_TOPIC = "sensor/dht22"
```

### QuestDB Settings
Edit `app.py`:
```python
QUESTDB_URL = "http://localhost:9000/exec"
```

## Grafana Dashboard

Dashboard menampilkan:
- **Gauge**: Suhu dan Kelembapan real-time
- **Time Series Graph**: Trend suhu dan kelembapan
- **Auto-refresh**: Setiap 5 detik

Import dashboard dari: `Grafana_Setup/dashboard.json`

## Troubleshooting

### MQTT Connection Failed
```bash
# Cek status container
docker ps | grep mqtt

# Restart container
docker restart mqttx-web
```

### QuestDB Connection Error
```bash
# Cek logs
docker logs questdb

# Test koneksi
curl http://localhost:9000/exec?query=SELECT%201
```

### Grafana Data Source Error
- Pastikan QuestDB authentication sudah enabled
- Username: `admin`, Password: `quest`
- Server: `host.docker.internal:8812`

## Data Format

MQTT payload (JSON):
```json
{
  "suhu": 26.5,
  "kelembapan": 65.3
}
```

## Security Notes

**PENTING**: Konfigurasi default ini untuk development saja!

Untuk production:
- Ganti password default
- Enable TLS/SSL untuk MQTT
- Gunakan environment variables untuk credentials
- Setup firewall rules

## Tech Stack

- **Python 3.x**
- **MQTT** (Mosquitto)
- **QuestDB** (Time-series database)
- **Grafana** (Visualization)
- **Docker** & **Docker Compose**

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Author

Dibuat dengan untuk monitoring IoT

## Acknowledgments

- QuestDB Team
- Grafana Labs
- Eclipse Mosquitto
- Python Community

---

**Happy Monitoring!**
