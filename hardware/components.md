
# Hardware Components

This project uses multiple environmental sensors, an STM32 microcontroller, a Wi-Fi module, and output devices.

## Components and Functions

| Component | Function |
|---|---|
| STM32 Blue Pill (STM32F103C8T6) | Main controller for sensor acquisition and processing |
| BMP280 | Measures temperature and atmospheric pressure |
| DHT11 | Measures temperature and relative humidity |
| Rain Sensor | Detects water on the sensor plate |
| MQ-135 | Gas sensing for a project-level air-quality indicator |
| SSD1306 OLED | Displays environmental readings |
| ESP8266 NodeMCU ESP-12E | Provides Wi-Fi connectivity |
| Active Buzzer | Provides audible alerts |
| ST-Link V2 | Programs the STM32 board |

## Communication Interfaces

- I2C: STM32 to BMP280 and OLED.
- UART: STM32 to ESP8266.
- Wi-Fi: ESP8266 to internet.
- HTTP: ESP8266 to ThingSpeak.

## Output Features

1. Local sensor monitoring through OLED.
2. Two short beeps when a new rain event is detected.
3. Continuous buzzer alarm when the configured air-quality danger condition is reached.
4. Cloud-based environmental data visualization.
5. MATLAB-based short-term weather estimation.

## Important Notes

The MQ-135 indicator is a project-level normalized value and is not an official AQI measurement.

The rain percentage is a normalized analog sensor reading, not rainfall in mm/hour.
