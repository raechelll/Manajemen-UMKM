#include <DHT.h>
#include <Arduino.h>
#include <ArduinoMqttClient.h>
#include <HX711.h>
#include <Preferences.h>
#include <WiFi.h>
#include <Wire.h>
#include <cmath>
#include <esp_system.h>

#include "device_config.h"

namespace {
WiFiClient networkClient;
MqttClient mqttClient(networkClient);
constexpr uint8_t DHT_PIN = 4;
constexpr uint8_t DHT_TYPE = DHT22;

DHT dht(DHT_PIN, DHT_TYPE);
HX711 scale;
Preferences preferences;

bool dhtReady = false;
bool scaleReady = false;
float calibrationFactor = 0.0F;
unsigned long lastSensorPublish = 0;
unsigned long lastHeartbeat = 0;
unsigned long lastReconnectAttempt = 0;
String dhtStatus = "DISCONNECTED";
String hxStatus = "DISCONNECTED";

String topicFor(const char* sensorCode) {
  return "iotumkm/" + String(DEVICE_CODE) + "/" + sensorCode;
}

String jsonEscape(String value) {
  value.replace("\\", "\\\\");
  value.replace("\"", "\\\"");
  value.replace("\n", "\\n");
  value.replace("\r", "\\r");
  return value;
}

const char* resetReasonText() {
  switch (esp_reset_reason()) {
    case ESP_RST_POWERON: return "POWER_ON";
    case ESP_RST_EXT: return "EXTERNAL_RESET";
    case ESP_RST_SW: return "SOFTWARE_RESET";
    case ESP_RST_PANIC: return "PANIC";
    case ESP_RST_INT_WDT: return "INTERRUPT_WATCHDOG";
    case ESP_RST_TASK_WDT: return "TASK_WATCHDOG";
    case ESP_RST_WDT: return "WATCHDOG";
    case ESP_RST_DEEPSLEEP: return "DEEP_SLEEP";
    case ESP_RST_BROWNOUT: return "BROWNOUT";
    default: return "UNKNOWN";
  }
}

String heartbeatPayload(const char* status) {
  String payload = "{\"status\":\"" + String(status) +
      "\",\"source\":\"IOT\",\"firmware_version\":\"" +
      jsonEscape(FIRMWARE_VERSION) + "\",\"boot_reason\":\"" +
      resetReasonText() + "\",\"sensor_status\":{\"" +
      jsonEscape(TEMP_SENSOR_CODE) + "\":\"" + dhtStatus + "\",\"" +
      jsonEscape(HUM_SENSOR_CODE) + "\":\"" + dhtStatus + "\",\"" +
      jsonEscape(WEIGHT_SENSOR_CODE) + "\":\"" + hxStatus + "\"}";
  if (std::abs(calibrationFactor) > 0.000001F) {
    payload += ",\"calibration\":{\"sensor_code\":\"" +
        jsonEscape(WEIGHT_SENSOR_CODE) + "\",\"factor\":" +
        String(calibrationFactor, 8) + ",\"reference\":\"" +
        jsonEscape(CALIBRATION_REFERENCE) + "\",\"operator\":\"" +
        jsonEscape(CALIBRATION_OPERATOR) + "\"}";
  }
  payload += "}";
  return payload;
}

bool publishPayload(const String& topic, const String& payload, bool retained = false) {
  if (!mqttClient.connected()) return false;
  mqttClient.beginMessage(topic, payload.length(), retained, 1);
  mqttClient.print(payload);
  const int result = mqttClient.endMessage();
  if (result != 1) {
    Serial.printf("Publish gagal: %s (%d)\n", topic.c_str(), result);
    return false;
  }
  return true;
}

bool publishReading(const char* sensorCode, float value, float rawValue = NAN) {
  if (!std::isfinite(value)) return false;
  String payload = "{\"value\":" + String(value, 3) + ",\"source\":\"IOT\"}";
  if (std::isfinite(rawValue)) {
    payload = "{\"value\":" + String(value, 3) +
        ",\"raw_value\":" + String(rawValue, 1) +
        ",\"source\":\"IOT\"}";
  }
  return publishPayload(topicFor(sensorCode), payload);
}

void connectWiFi() {
  if (WiFi.status() == WL_CONNECTED) return;
  Serial.printf("Menghubungkan Wi-Fi %s", WIFI_SSID);
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  const unsigned long started = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - started < 20000) {
    delay(400);
    Serial.print('.');
  }
  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf(" terhubung, IP %s\n", WiFi.localIP().toString().c_str());
  } else {
    Serial.println(" gagal; mencoba lagi tanpa memblokir pembacaan sensor");
  }
}

void connectMqtt() {
  if (WiFi.status() != WL_CONNECTED || mqttClient.connected()) return;
  const unsigned long now = millis();
  if (now - lastReconnectAttempt < RECONNECT_INTERVAL_MS) return;
  lastReconnectAttempt = now;

  mqttClient.setId(DEVICE_CODE);
  mqttClient.setConnectionTimeout(10 * 1000L);
  mqttClient.setKeepAliveInterval(30 * 1000L);
  if (strlen(MQTT_USERNAME) > 0) {
    mqttClient.setUsernamePassword(MQTT_USERNAME, MQTT_PASSWORD);
  }
  const String heartbeatTopic = topicFor("heartbeat");
  const String offlinePayload = heartbeatPayload("OFFLINE");
  mqttClient.beginWill(
      heartbeatTopic.c_str(), offlinePayload.length(), true, 1);
  mqttClient.print(offlinePayload);
  mqttClient.endWill();
  Serial.printf("Menghubungkan MQTT %s:%u... ", MQTT_HOST, MQTT_PORT);
  if (mqttClient.connect(MQTT_HOST, MQTT_PORT)) {
    Serial.println("terhubung");
    publishPayload(topicFor("heartbeat"), heartbeatPayload("ONLINE"), true);
  } else {
    Serial.printf("gagal (%d)\n", mqttClient.connectError());
  }
}

void publishHeartbeat() {
  if (publishPayload(topicFor("heartbeat"), heartbeatPayload("ONLINE"), true)) {
    Serial.println("Heartbeat terkirim");
  }
}

void publishSensors() {
  // DHT22 - suhu dan kelembapan
  if (dhtReady) {
    const float temperature = dht.readTemperature();
    const float humidity = dht.readHumidity();

    if (!std::isfinite(temperature) || !std::isfinite(humidity)) {
      dhtStatus = "ERROR";
      Serial.println("DHT22 gagal dibaca; nilai tidak dikirim");
    } else {
      dhtStatus = "OK";

      if (publishReading(TEMP_SENSOR_CODE, temperature)) {
        Serial.printf("%s = %.2f C\n", TEMP_SENSOR_CODE, temperature);
      }

      if (publishReading(HUM_SENSOR_CODE, humidity)) {
        Serial.printf("%s = %.2f %%\n", HUM_SENSOR_CODE, humidity);
      }
    }
  }

  // HX711 - berat
  if (!scaleReady || !scale.is_ready()) {
    hxStatus = "ERROR";
    Serial.println("HX711 gagal dibaca; nilai 0 tidak dikirim");
  } else if (std::abs(calibrationFactor) <= 0.000001F) {
    hxStatus = "UNCALIBRATED";
  } else {
    const float rawValue = static_cast<float>(scale.get_value(5));
    const float weightKg = rawValue / calibrationFactor;

    hxStatus = std::isfinite(weightKg) ? "OK" : "ERROR";

    if (publishReading(WEIGHT_SENSOR_CODE, weightKg, rawValue)) {
      Serial.printf("%s = %.3f kg\n", WEIGHT_SENSOR_CODE, weightKg);
    }
  }
}

void saveScaleCalibration() {
  preferences.putFloat("hx_factor", calibrationFactor);
  preferences.putLong64("hx_offset", static_cast<int64_t>(scale.get_offset()));
}

void showScaleStatus() {
  Serial.printf(
      "HX711 ready=%s factor=%.6f offset=%lld\n",
      scale.is_ready() ? "ya" : "tidak",
      calibrationFactor,
      static_cast<long long>(scale.get_offset()));
}

void handleSerialCommand() {
  if (!Serial.available()) return;
  String command = Serial.readStringUntil('\n');
  command.trim();
  command.toLowerCase();

  if (command == "tare") {
    if (!scale.is_ready()) {
      Serial.println("HX711 belum siap");
      return;
    }
    scale.tare(20);
    saveScaleCalibration();
    Serial.println("Tare selesai dan offset disimpan");
  } else if (command.startsWith("calibrate ")) {
    const float knownKg = command.substring(10).toFloat();
    if (knownKg <= 0 || !scale.is_ready()) {
      Serial.println("Gunakan: calibrate 1.0 setelah beban diketahui dipasang");
      return;
    }
    calibrationFactor = static_cast<float>(scale.get_value(20)) / knownKg;
    scale.set_scale(calibrationFactor);
    hxStatus = "OK";
    saveScaleCalibration();
    Serial.printf("Faktor kalibrasi tersimpan: %.6f\n", calibrationFactor);
  } else if (command == "raw") {
    if (scale.is_ready()) {
      Serial.printf("HX711 raw average: %.0f\n", scale.read_average(20));
    }
  } else if (command == "status") {
    showScaleStatus();
  } else {
    Serial.println("Perintah: tare | raw | calibrate <kg> | status");
  }
}
}  // namespace

void setup() {
  Serial.begin(115200);
  Serial.setTimeout(250);
  delay(300);
  Serial.printf("SIMPAS ESP32 boot: %s\n", DEVICE_CODE);

  dht.begin();
delay(2000);

const float testTemperature = dht.readTemperature();
const float testHumidity = dht.readHumidity();

dhtReady =
    std::isfinite(testTemperature) &&
    std::isfinite(testHumidity);

dhtStatus = dhtReady ? "OK" : "DISCONNECTED";

Serial.printf(
    "DHT22: %s\n",
    dhtReady ? "siap" : "belum terdeteksi");

  scale.begin(HX711_DOUT_PIN, HX711_SCK_PIN);
  preferences.begin("simpas-hx711", false);
  calibrationFactor = preferences.getFloat(
      "hx_factor", HX711_DEFAULT_CALIBRATION_FACTOR);
  const int64_t savedOffset = preferences.getLong64("hx_offset", 0);
  scale.set_offset(static_cast<long>(savedOffset));
  scale.set_scale(calibrationFactor == 0.0F ? 1.0F : calibrationFactor);
  scaleReady = scale.wait_ready_timeout(1500);
  hxStatus = !scaleReady
      ? "DISCONNECTED"
      : (std::abs(calibrationFactor) > 0.000001F ? "OK" : "UNCALIBRATED");
  showScaleStatus();
  if (calibrationFactor == 0.0F) {
    Serial.println("WEIGHT-001 dinonaktifkan sampai kalibrasi selesai");
  }

  mqttClient.setTxPayloadSize(768);

  connectWiFi();
  connectMqtt();
}

void loop() {
  handleSerialCommand();
  if (WiFi.status() != WL_CONNECTED) connectWiFi();
  connectMqtt();

  if (mqttClient.connected()) {
    mqttClient.poll();
    const unsigned long now = millis();
    if (now - lastHeartbeat >= HEARTBEAT_INTERVAL_MS) {
      lastHeartbeat = now;
      publishHeartbeat();
    }
    if (now - lastSensorPublish >= SENSOR_INTERVAL_MS) {
      lastSensorPublish = now;
      publishSensors();
    }
  }
  delay(10);
}
