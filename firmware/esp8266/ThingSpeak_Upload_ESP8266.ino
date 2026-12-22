
#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>

// =====================================================
// Wi-Fi credentials — replace with your own
// =====================================================
const char* ssid = "YOUR_WIFI_SSID";
const char* password = "YOUR_WIFI_PASSWORD";

// =====================================================
// ThingSpeak — use a regenerated Write API Key
// =====================================================
const char* writeAPIKey = "YOUR_NEW_THINGSPEAK_WRITE_API_KEY";

const char* thingSpeakURL = "http://api.thingspeak.com/update";

// =====================================================
// Latest sensor values
// =====================================================
float temperature = 0;
float humidity = 0;
float pressure = 0;
float altitude = 0;

int rain = 0;
int airQuality = 0;
int weatherCode = 0;

bool validSensorData = false;

// =====================================================
// Upload timing
// =====================================================
unsigned long lastUpload = 0;
const unsigned long uploadInterval = 30000;

// =====================================================
// Extract value from STM32 serial data
// Example: TEMP=28.5,HUM=65.0,PRESS=1008.2,...
// =====================================================
String getValue(String data, String key) {
  int start = data.indexOf(key);

  if (start == -1) {
    return "";
  }

  start += key.length();

  int end = data.indexOf(',', start);

  if (end == -1) {
    end = data.length();
  }

  return data.substring(start, end);
}

// =====================================================
// Connect Wi-Fi
// =====================================================
void connectWiFi() {
  if (WiFi.status() == WL_CONNECTED) {
    return;
  }

  Serial.println();
  Serial.println("Connecting to WiFi...");

  WiFi.begin(ssid, password);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println();
  Serial.println("WiFi Connected!");

  Serial.print("IP Address: ");
  Serial.println(WiFi.localIP());
}

// =====================================================
// Parse STM32 data
// =====================================================
bool parseSensorData(String data) {
  String tempValue = getValue(data, "TEMP=");
  String humValue = getValue(data, "HUM=");
  String pressValue = getValue(data, "PRESS=");
  String altValue = getValue(data, "ALT=");
  String rainValue = getValue(data, "RAIN=");
  String airValue = getValue(data, "AIR=");
  String weatherValue = getValue(data, "WEATHER=");

  // Require all seven fields before accepting a line.
  if (tempValue.length() == 0 ||
      humValue.length() == 0 ||
      pressValue.length() == 0 ||
      altValue.length() == 0 ||
      rainValue.length() == 0 ||
      airValue.length() == 0 ||
      weatherValue.length() == 0) {
    Serial.println("Invalid or incomplete STM32 data.");
    return false;
  }

  temperature = tempValue.toFloat();
  humidity = humValue.toFloat();
  pressure = pressValue.toFloat();
  altitude = altValue.toFloat();

  rain = rainValue.toInt();
  airQuality = airValue.toInt();
  weatherCode = weatherValue.toInt();

  validSensorData = true;

  Serial.println();
  Serial.println("Current Sensor Data:");

  Serial.print("Temperature: ");
  Serial.println(temperature);

  Serial.print("Humidity: ");
  Serial.println(humidity);

  Serial.print("Pressure: ");
  Serial.println(pressure);

  Serial.print("Altitude: ");
  Serial.println(altitude);

  Serial.print("Rain: ");
  Serial.println(rain);

  Serial.print("Air Quality: ");
  Serial.println(airQuality);

  Serial.print("Weather Code: ");
  Serial.println(weatherCode);

  return true;
}

// =====================================================
// Upload data to ThingSpeak
// =====================================================
void uploadToThingSpeak() {
  if (!validSensorData) {
    Serial.println("Waiting for valid STM32 sensor data...");
    return;
  }

  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi disconnected. Reconnecting...");
    connectWiFi();
  }

  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi connection unavailable.");
    return;
  }

  WiFiClient client;
  HTTPClient http;

  if (!http.begin(client, thingSpeakURL)) {
    Serial.println("HTTP connection initialization failed.");
    return;
  }

  http.addHeader(
    "Content-Type",
    "application/x-www-form-urlencoded"
  );

  String postData = "api_key=";
  postData += writeAPIKey;

  postData += "&field1=" + String(temperature, 1);
  postData += "&field2=" + String(humidity, 1);
  postData += "&field3=" + String(pressure, 1);
  postData += "&field4=" + String(altitude, 1);
  postData += "&field5=" + String(rain);
  postData += "&field6=" + String(airQuality);
  postData += "&field7=" + String(weatherCode);

  Serial.println();
  Serial.println("Sending data to ThingSpeak...");

  int httpCode = http.POST(postData);

  if (httpCode > 0) {
    String response = http.getString();
    response.trim();

    Serial.print("HTTP Code: ");
    Serial.println(httpCode);

    Serial.print("ThingSpeak Response: ");
    Serial.println(response);

    long entryID = response.toInt();

    if (httpCode == HTTP_CODE_OK && entryID > 0) {
      Serial.println("ThingSpeak update SUCCESS!");
    } else {
      Serial.println("ThingSpeak update FAILED!");
    }
  } else {
    Serial.print("HTTP Error: ");
    Serial.println(http.errorToString(httpCode));
  }

  http.end();
}

// =====================================================
// SETUP
// =====================================================
void setup() {
  Serial.begin(115200);
  Serial.setTimeout(1000);

  delay(1000);

  Serial.println();
  Serial.println("================================");
  Serial.println("ESP8266 WEATHER STATION");
  Serial.println("================================");

  connectWiFi();
}

// =====================================================
// LOOP
// =====================================================
void loop() {
  // Receive data from STM32
  if (Serial.available()) {
    String data = Serial.readStringUntil('\n');
    data.trim();

    if (data.length() > 0) {
      Serial.println();
      Serial.println("Received from STM32:");
      Serial.println(data);

      parseSensorData(data);
    }
  }

  // Upload only after valid sensor data is received
  if (validSensorData &&
      millis() - lastUpload >= uploadInterval) {

    lastUpload = millis();
    uploadToThingSpeak();
  }
}
