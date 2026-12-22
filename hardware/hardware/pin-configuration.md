
# STM32 Blue Pill Pin Configuration

## Sensor Connections

| Component | Signal | STM32 Pin |
|---|---|---|
| BMP280 | SDA | PB7 |
| BMP280 | SCL | PB6 |
| OLED SSD1306 | SDA | PB7 |
| OLED SSD1306 | SCL | PB6 |
| DHT11 | DATA | PA1 |
| Rain Sensor | Analog Output (AO) | PB0 |
| Rain Sensor | Digital Output (DO) | PB1 |
| MQ-135 | Analog Output (AO) | PA0 |
| Buzzer | Control | PB10 |

## ESP8266 UART Connections

| STM32 Blue Pill | ESP8266 NodeMCU |
|---|---|
| PA9 (USART1 TX) | RX |
| PA10 (USART1 RX) | TX |
| GND | GND |

UART Baud Rate: 115200

## I2C Configuration

| Device | Address |
|---|---|
| OLED SSD1306 | 0x3C |
| BMP280 | 0x76 or 0x77 |

I2C pins:
- SDA: PB7
- SCL: PB6

## Electrical Safety

- Connect common GND between the connected modules.
- STM32 analog inputs must not exceed their permitted voltage.
- Use an appropriate voltage divider for MQ-135 analog output where required.
- ESP8266 operates using 3.3V logic.
- Use a transistor driver for buzzers that exceed safe STM32 GPIO current limits.
