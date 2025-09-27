What about this esp8266
#include <PZEM004Tv30.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <ArduinoJson.h>

LiquidCrystal_I2C lcd(0x27, 20, 4);
PZEM004Tv30 pzem(D5, D6);

const char* ssid = "Zohaib";
const char* password = "Zohaib123";
const char* serverUrl = "http://192.168.0.9:5000/api/TestSeeder/reading"; 

void setup() {
  Wire.begin(D2, D1);
  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("Smart Energy Monitor");

  Serial.begin(9600);

  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWiFi connected!");
  delay(1000);
}

void loop() {
  float voltage = pzem.voltage();
  float current = pzem.current();
  float power   = pzem.power();
  float energy  = pzem.energy();
  float frequency = pzem.frequency();
  float pf = pzem.pf();

  lcd.clear();
  lcd.print("Smart Energy Monitor");
  lcd.setCursor(0, 1);
  lcd.print("V:"); lcd.print(voltage); lcd.print("V");
  lcd.setCursor(11, 1);
  lcd.print("f:"); lcd.print(frequency); lcd.print("Hz");

  lcd.setCursor(0, 2);
  lcd.print("I:"); lcd.print(current); lcd.print("A");
  lcd.setCursor(11, 2);
  lcd.print("E:"); lcd.print(energy); lcd.print("kWh");

  lcd.setCursor(0, 3);
  lcd.print("P:"); lcd.print(power); lcd.print("W");
  lcd.setCursor(11, 3);
  lcd.print("PF:"); lcd.print(pf);

  if (WiFi.status() == WL_CONNECTED) {
  WiFiClient client;
  HTTPClient http;
  http.begin(client, serverUrl); 
  http.addHeader("Content-Type", "application/json");

  StaticJsonDocument<256> doc;
  doc["voltage"] = voltage;
  doc["current"] = current;
  doc["power"] = power;
  doc["energy"] = energy;
  doc["frequency"] = frequency;
  doc["pf"] = pf;

  String json;
  serializeJson(doc, json);

  int httpCode = http.POST(json);
  String response = http.getString();

  Serial.println("POST code: " + String(httpCode));
  Serial.println("Response: " + response);

  http.end();
}


  delay(2000);
}
