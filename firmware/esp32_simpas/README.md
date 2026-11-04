# Firmware ESP32 SIMPAS UMKM

Firmware ini disiapkan untuk ESP32 DevKit, SHT31, dan HX711/load cell. Data dikirim langsung ke broker MQTT SIMPAS dengan QoS 1.

## Mapping yang harus dibuat di website

Sebelum ESP32 dinyalakan, buat data berikut melalui menu IoT:

| Jenis | Kode | Mapping |
| --- | --- | --- |
| Perangkat | `ESP32-GD001` | Gudang tujuan |
| Sensor suhu | `TEMP-001` | SHT31 / Suhu |
| Sensor kelembapan | `HUM-001` | SHT31 / Kelembapan |
| Sensor berat | `WEIGHT-001` | Berat + produk yang ditimbang |

Topik yang dipublikasikan:

```text
iotumkm/ESP32-GD001/heartbeat
iotumkm/ESP32-GD001/TEMP-001
iotumkm/ESP32-GD001/HUM-001
iotumkm/ESP32-GD001/WEIGHT-001
```

Payload sensor:

```json
{"value": 24.75, "source": "IOT"}
```

Pembacaan berat juga membawa nilai mentah untuk diagnosis:

```json
{"value": 1.002, "raw_value": 184523.0, "source": "IOT"}
```

Heartbeat retained QoS 1 melaporkan versi firmware, alasan boot, kondisi tiap
sensor, dan metadata kalibrasi. LWT retained membuat status `OFFLINE` diterima
backend segera ketika koneksi terputus tidak normal. Timestamp resmi tetap
dibuat oleh server saat pesan diterima; waktu ESP32 tidak dipercaya sebagai
waktu database.

## Wiring awal

| Modul | Pin modul | ESP32 DevKit |
| --- | --- | --- |
| SHT31 | VIN | 3V3 |
| SHT31 | GND | GND |
| SHT31 | SDA | GPIO 21 |
| SHT31 | SCL | GPIO 22 |
| HX711 | VCC | 3V3 |
| HX711 | GND | GND |
| HX711 | DT / DOUT | GPIO 19 |
| HX711 | SCK / CLK | GPIO 18 |

Warna kabel load cell ke `E+`, `E-`, `A+`, dan `A-` berbeda antar
produsen. Ikuti datasheet load cell yang digunakan dan jangan menebak hanya
dari warna kabel.

## Konfigurasi dan upload

1. Buka `include/device_config.h`.
2. Isi Wi-Fi, IP komputer broker MQTT, pin aktual, versi firmware, kode
   perangkat/sensor, referensi kalibrasi, dan operator kalibrasi.
3. Jalankan provisioning check melalui API dengan kode yang sama persis:

```text
GET http://localhost:8000/iot/provisioning-check/ESP32-GD001?sensor_codes=TEMP-001&sensor_codes=HUM-001&sensor_codes=WEIGHT-001
```

Respons `ready: true` wajib diperoleh sebelum firmware dipasang.

4. Dari folder firmware jalankan:

```powershell
pio run
pio run --target upload
pio device monitor
```

IP broker harus merupakan IP komputer yang menjalankan Docker. Jangan memakai `localhost`, karena dari ESP32 alamat itu menunjuk ke ESP32 sendiri.

## Kalibrasi HX711

`WEIGHT-001` tidak akan dipublikasikan selama calibration factor masih nol.

1. Pastikan timbangan kosong.
2. Buka serial monitor pada `115200` baud.
3. Ketik `tare`.
4. Letakkan beban yang diketahui, misalnya 1 kg.
5. Ketik `calibrate 1.0`.
6. Ketik `status` untuk melihat factor dan offset.

Factor dan offset disimpan di NVS ESP32, sehingga tetap tersedia setelah restart. Perintah yang tersedia:

```text
tare
raw
calibrate <berat_kg>
status
```

## Aturan keselamatan data

- Firmware tidak pernah menulis pergerakan stok.
- Pembacaan berat hanya menjadi stok fisik IoT untuk dibandingkan dengan stok sistem.
- Penyesuaian stok tetap harus dikonfirmasi pengguna melalui website.
- Jika heartbeat berhenti melewati batas waktu, watchdog backend mengubah perangkat menjadi `OFFLINE`.
- SHT31/HX711 yang gagal tidak pernah mengirim angka `0` sebagai data valid;
  status kesalahan dikirim melalui heartbeat.
- Device atau kode sensor yang tidak terdaftar ditolak consumer dan dicatat
  jelas di log backend.
