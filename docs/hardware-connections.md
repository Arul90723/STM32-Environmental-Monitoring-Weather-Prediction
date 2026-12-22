
# Hardware Connections

## 1. Microcontroller

The STM32 Blue Pill (STM32F103C8T6) is the main controller. It collects sensor readings, processes environmental data, controls the OLED and buzzer, and communicates with the ESP8266.

## 2. Sensor Connections

| Component | STM32 Pin | Interface |
|---|---|---|
| BMP280 SDA | PB7 | I2C |
| BMP280 SCL | PB6 | I2C |
| OLED SDA | PB7 | I2C |
| OLED SCL | PB6 | I2C |
| DHT11 DATA | PA1 | Digital |
| MQ-135 AO | PA0 | Analog |
| Rain Sensor AO | PB0 | Analog |
| Rain Sensor DO | PB1 | Digital |
| Buzzer Control | PB10 | Digital |

## 3. ESP8266 Communication

The ESP8266 NodeMCU communicates with the STM32 through UART Serial1.

| STM32 | ESP8266 |
|---|---|
| PA9 (TX) | RX (GPIO3) |
| PA10 (RX) | TX (GPIO1) |
| GND | GND |

The ESP8266 connects to Wi-Fi and uploads sensor readings to ThingSpeak using HTTP requests.

## 4. I2C Communication

The BMP280 and SSD1306 OLED share the same I2C bus.

- SDA: PB7
- SCL: PB6
- OLED address: Usually 0x3C
- BMP280 address: Usually 0x76 or 0x77

Check the actual module addresses before operation.

## 5. Power and Safety

- STM32 Blue Pill: USB 5 V input or a suitable regulated supply.
- ESP8266: Stable 3.3 V supply with sufficient current capacity.
- Ensure a common ground between connected modules.
- Do not apply 5 V directly to STM32 GPIO or ADC inputs.
- Check sensor module output voltage before connecting analog signals.
- Use a transistor driver if the buzzer requires more current than a GPIO can safely provide.

## 6. Circuit Diagram

![STM32 Weather Station Circuit Diagram](images/circuit-diagram.png)

## 7. Important Notes

- Verify the actual sensor module pin labels and voltage requirements.
- Confirm rain sensor digital output polarity experimentally.
- MQ-135 readings require warm-up and calibration.
- The MQ-135 project indicator is not a certified AQI measurement.
- Rain sensor readings are not calibrated rainfall measurements.
