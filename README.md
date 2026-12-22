# STM32-Environmental-Monitoring-Weather-Prediction
IoT-Based Environmental Monitoring and Short-Term Weather Prediction Using STM32, ESP8266, ThingSpeak and MATLAB

An IoT-based environmental monitoring prototype that collects environmental sensor readings, displays real-time conditions, provides local alerts, and estimates short-term weather conditions using historical data analysis.

## Overview

This project integrates embedded systems, environmental sensors, IoT connectivity, cloud storage, and MATLAB-based data analysis.

An STM32 Blue Pill collects measurements from multiple sensors. An ESP8266 Wi-Fi module transfers the readings to ThingSpeak, where MATLAB analyses historical pressure and humidity trends to estimate short-term weather conditions.

## Features

- Multi-parameter environmental monitoring.
- Temperature, humidity, atmospheric pressure, and altitude measurements.
- Rain detection using analog and digital sensor outputs.
- Project-level air-quality indicator using the MQ-135.
- Three-page OLED monitoring interface.
- Two-beep notification when a new rain event is detected.
- Continuous buzzer alert when the air-quality indicator enters the configured danger range.
- Wireless sensor-data upload using ESP8266.
- ThingSpeak cloud storage and visualization.
- MATLAB-based rule-driven short-term weather estimation.
- Environmental monitoring and historical trend dashboards.

## System Architecture

```text
        ENVIRONMENT
             |
      Environmental Sensors
             |
             v
       STM32 BLUE PILL
       (Data Processing)
             |
       +-----+------+
       |            |
    OLED Display   Buzzer
             |
             | UART
             v
         ESP8266
             |
          Wi-Fi
             |
             v
       ThingSpeak Cloud
             |
           MATLAB
             |
      Historical Analysis
             |
      Weather Estimation
             |
             v
       ThingSpeak Field 8
             |
             v
       Dashboard
```

## Hardware Components

| Component | Function |
|---|---|
| STM32 Blue Pill (STM32F103C8T6) | Main microcontroller and sensor processing |
| BMP280 | Temperature and atmospheric pressure measurement |
| DHT11 | Temperature and relative humidity measurement |
| Rain sensor module | Rain-surface detection and analog response |
| MQ-135 | Gas sensing for a project-level air-quality indicator |
| SSD1306 OLED (0.96 inch) | Local sensor-data display |
| ESP8266 NodeMCU ESP-12E | Wi-Fi connectivity and cloud upload |
| Active buzzer | Local audible alerts |
| ST-Link V2 | STM32 programming and debugging |

## Software and Technologies

- Arduino IDE
- STM32 Arduino Core
- ESP8266 Arduino Core
- C/C++
- MATLAB
- ThingSpeak
- I2C
- UART
- HTTP over Wi-Fi

## Hardware Connections

### STM32 Pin Configuration

| Device | Signal | STM32 Pin |
|---|---|---|
| BMP280 | SDA | PB7 |
| BMP280 | SCL | PB6 |
| OLED | SDA | PB7 |
| OLED | SCL | PB6 |
| DHT11 | DATA | PA1 |
| Rain sensor | AO | PB0 |
| Rain sensor | DO | PB1 |
| MQ-135 | AO | PA0 |
| ESP8266 | STM32 TX / USART1 TX | PA9 |
| ESP8266 | STM32 RX / USART1 RX | PA10 |
| Buzzer | Control | PB10 |

**Electrical safety:** The STM32 analog input must not receive a voltage above its permitted input range. Use an appropriate voltage divider for the MQ-135 analog output where required. The ESP8266 uses 3.3 V logic. Use a transistor driver for a buzzer that exceeds safe GPIO current limits.

## Working Principle

### 1. Environmental Data Collection

The sensors measure environmental parameters:

- BMP280: temperature and atmospheric pressure.
- DHT11: relative humidity.
- Rain sensor: water detection and analog sensor response.
- MQ-135: gas-sensitive analog response.

### 2. Data Processing Using STM32

The STM32 reads the sensors, calculates project-level indicators, determines the current weather condition, and updates the OLED display.

### 3. Local Alerts

The buzzer provides two types of alerts:

- Rain detection: two short beeps when a new rain event begins.
- Air-quality warning: continuous sound while the configured danger condition persists.

### 4. IoT Data Transmission

The STM32 transfers sensor readings to the ESP8266 through UART. The ESP8266 connects to Wi-Fi and uploads the readings to ThingSpeak using HTTP requests.

### 5. Cloud Storage

ThingSpeak stores the measurements in separate channel fields.

| Field | Parameter |
|---|---|
| Field 1 | Temperature |
| Field 2 | Humidity |
| Field 3 | Atmospheric Pressure |
| Field 4 | Altitude |
| Field 5 | Rain Level |
| Field 6 | Air-Quality Indicator |
| Field 7 | Current Weather |
| Field 8 | Predicted Weather |

### 6. Short-Term Weather Estimation Using MATLAB

MATLAB retrieves historical sensor readings from ThingSpeak and analyses approximately one hour of data.

The current rule-based algorithm examines:

- Atmospheric pressure changes.
- Humidity changes.
- Recent humidity values.

Based on predefined conditions, the algorithm estimates one of the following categories:

| Code | Predicted condition |
|---|---|
| 0 | STABLE |
| 1 | CLOUDY |
| 2 | POSSIBLE RAIN |
| 3 | RAIN LIKELY |

The predicted code is written to ThingSpeak Field 8.

**Note:** The current implementation is a rule-based prediction algorithm, not a trained machine-learning model. Prediction accuracy requires validation against actual observed weather.

## Current Weather Codes

| Code | Current condition |
|---|---|
| 0 | STABLE |
| 1 | CLOUDY |
| 3 | RAIN DETECTED |

Current weather detection and future weather estimation are separate processes.

## Repository Structure

```text
firmware/
    stm32/
    esp8266/
matlab/
docs/
hardware/
demo/
```

Refer to the corresponding folders for firmware, MATLAB scripts, hardware documentation, and demonstration material.

## Setup and Installation

### Requirements

- STM32 Blue Pill board
- ESP8266 NodeMCU ESP-12E
- BMP280 sensor
- DHT11 sensor
- MQ-135 sensor
- Rain sensor module
- SSD1306 OLED display
- Active buzzer and suitable driver if required
- Arduino IDE
- STM32 Arduino Core
- ESP8266 Arduino Core
- Required Arduino libraries
- MATLAB
- ThingSpeak channel

### Step 1: Configure STM32

1. Install the STM32 Arduino Core in Arduino IDE.
2. Install the required sensor and OLED libraries.
3. Open `firmware/stm32/Environmental_Monitoring_STM32.ino`.
4. Select the correct STM32 board and upload method.
5. Verify the sensor connections and upload the firmware.

### Step 2: Configure ESP8266

1. Install the ESP8266 Arduino Core.
2. Open `firmware/esp8266/ThingSpeak_Upload_ESP8266.ino`.
3. Configure your Wi-Fi credentials and ThingSpeak write key locally.
4. Select the correct NodeMCU ESP-12E board and COM port.
5. Upload the ESP8266 firmware.

### Step 3: Configure ThingSpeak

1. Create a ThingSpeak channel.
2. Add the eight fields listed above.
3. Configure the channel credentials.
4. Update the ESP8266 and MATLAB configuration with the appropriate credentials.
5. Verify that sensor readings are arriving in the channel.

### Step 4: Run MATLAB Analysis

1. Configure the MATLAB ThingSpeak channel access.
2. Open the scripts in the `matlab/` folder.
3. Set the prediction script to run at the intended interval.
4. Verify that Field 8 receives prediction values.
5. Open the MATLAB dashboards to view current readings and historical trends.

## Important Notes and Limitations

- MQ-135 readings require appropriate warm-up, calibration, and validation. The project's normalized 0–100 value is not an official AQI.
- Rain sensor percentages are project-level normalized readings, not rainfall measurements in mm/hour.
- The BMP280 altitude is an estimate based on reference atmospheric pressure.
- The current weather rules are simplified and are not a substitute for meteorological forecasting.
- Prediction performance should be evaluated using actual weather observations.
- Wi-Fi connectivity is required for cloud uploads and cloud-based analysis.
- Keep Wi-Fi passwords and ThingSpeak API keys private. Never commit them to a public repository.

## Future Enhancements

- Improved sensor calibration and data filtering.
- Validation using actual weather observations.
- Larger historical datasets.
- Evaluation of machine-learning-based forecasting.
- Improved remote monitoring and alerting.
- Additional environmental sensors.

## Applications

- Educational IoT projects.
- Local environmental monitoring.
- Embedded systems demonstrations.
- Weather trend observation.
- IoT and cloud-computing learning.

## Demonstration

- Project demonstration video: [Add your video link here]
- System architecture: `docs/images/system-block-diagram.png`
- Hardware setup: `docs/images/hardware-setup.jpg`

## Contributors

Add the names and GitHub profiles of your project team members here.

## Acknowledgements

- STM32 Arduino Core community.
- Adafruit sensor and display libraries.
- ThingSpeak IoT platform.
- MathWorks MATLAB.

---
## Circuit Diagram

![STM32 Weather Station Circuit Diagram](images/circuit-diagram.png)


---

## 📁 Repository Structure

```text
STM32-Environmental-Monitoring-Weather-Prediction/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── docs/
│   ├── system-architecture.md
│   ├── hardware-connections.md
│   ├── working-principle.md
│   ├── testing-and-limitations.md
│   └── images/
│       └── circuit-diagram.png
│
├── firmware/
│   ├── stm32/
│   │   └── Environmental_Monitoring_STM32.ino
│   └── esp8266/
│       └── ThingSpeak_Upload_ESP8266.ino
│
├── matlab/
│   ├── short_term_weather_prediction.m
│   ├── weather_prediction_status.m
│   ├── environmental_monitoring_dashboard.m
│   └── environmental_trends.m
│
├── hardware/
│   ├── components.md
│   └── pin-configuration.md
│
└── demo/
    └── demo-video-link.md
```

## 📚 Documentation

- [System Architecture](docs/system-architecture.md)
- [Hardware Connections](docs/hardware-connections.md)
- [Working Principle](docs/working-principle.md)
- [Testing and Limitations](docs/testing-and-limitations.md)
- [Hardware Components](hardware/components.md)
- [Pin Configuration](hardware/pin-configuration.md)

## 💻 Source Code

### STM32 Firmware
[Environmental Monitoring STM32 Firmware](firmware/stm32/Environmental_Monitoring_STM32.ino)

### ESP8266 Firmware
[ThingSpeak Upload Firmware](firmware/esp8266/ThingSpeak_Upload_ESP8266.ino)

### MATLAB Scripts
- [Short-Term Weather Prediction](matlab/short_term_weather_prediction.m)
- [Weather Prediction Status](matlab/weather_prediction_status.m)
- [Environmental Monitoring Dashboard](matlab/environmental_monitoring_dashboard.m)
- [Environmental Trends](matlab/environmental_trends.m)

## 🔌 Circuit Diagram

![STM32 Weather Station Circuit Diagram](docs/images/circuit-diagram.png)

## 🎥 Project Demonstration

See [Demo Video](demo/demo-video-link.md).

## ⚠️ Disclaimer

This is an academic prototype. Sensor readings and weather predictions are experimental. The MQ-135 indicator is not an official AQI measurement, and the rain sensor does not provide calibrated rainfall measurements.


**Built as an academic embedded systems and IoT project.**
