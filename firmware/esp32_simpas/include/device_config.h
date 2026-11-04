#pragma once

#include <Arduino.h>

// Ganti sebelum upload. Jangan commit kredensial produksi ke repository publik.
inline constexpr char WIFI_SSID[] = "GANTI_NAMA_WIFI";
inline constexpr char WIFI_PASSWORD[] = "GANTI_PASSWORD_WIFI";

// Gunakan IP komputer yang menjalankan Docker, bukan localhost dari ESP32.
inline constexpr char MQTT_HOST[] = "192.168.1.10";
inline constexpr uint16_t MQTT_PORT = 1883;
inline constexpr char MQTT_USERNAME[] = "";
inline constexpr char MQTT_PASSWORD[] = "";

inline constexpr char DEVICE_CODE[] = "ESP32-GD001";
inline constexpr char FIRMWARE_VERSION[] = "1.0.0";
inline constexpr char TEMP_SENSOR_CODE[] = "TEMP-001";
inline constexpr char HUM_SENSOR_CODE[] = "HUM-001";
inline constexpr char WEIGHT_SENSOR_CODE[] = "WEIGHT-001";

// Metadata ini ikut heartbeat setelah load cell berhasil dikalibrasi.
inline constexpr char CALIBRATION_REFERENCE[] = "Beban referensi 1 kg";
inline constexpr char CALIBRATION_OPERATOR[] = "";

// Nilai default ESP32 DevKit. Sesuaikan setelah wiring final.
inline constexpr uint8_t I2C_SDA_PIN = 21;
inline constexpr uint8_t I2C_SCL_PIN = 22;
inline constexpr uint8_t SHT31_ADDRESS = 0x44;
inline constexpr uint8_t HX711_DOUT_PIN = 19;
inline constexpr uint8_t HX711_SCK_PIN = 18;

inline constexpr unsigned long SENSOR_INTERVAL_MS = 30000;
inline constexpr unsigned long HEARTBEAT_INTERVAL_MS = 20000;
inline constexpr unsigned long RECONNECT_INTERVAL_MS = 5000;

// Nol berarti WEIGHT-001 tidak dipublikasikan sampai kalibrasi selesai.
// Faktor hasil perintah serial `calibrate 1.0` disimpan otomatis ke NVS ESP32.
inline constexpr float HX711_DEFAULT_CALIBRATION_FACTOR = 0.0F;
