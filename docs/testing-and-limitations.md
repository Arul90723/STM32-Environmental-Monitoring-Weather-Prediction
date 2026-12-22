
# Testing and Limitations

## 1. Testing Overview

The STM32-based environmental monitoring system integrates multiple sensors, an OLED display, an ESP8266 Wi-Fi module, ThingSpeak cloud storage, and MATLAB-based weather trend analysis.

The following tests are relevant to the project.

## 2. Hardware Testing

| Component | Testing |
|---|---|
| BMP280 | Verify temperature and atmospheric pressure readings |
| DHT11 | Verify humidity readings |
| MQ-135 | Observe changes in the analog air-quality indicator |
| Rain Sensor | Verify analog readings and digital rain detection |
| OLED SSD1306 | Verify sensor values and status display |
| Buzzer | Verify rain notification and air-quality alert |
| ESP8266 | Verify Wi-Fi connection and UART data reception |

## 3. Communication Testing

### STM32 to ESP8266

The STM32 sends sensor values through UART Serial1.

Example data format:

    TEMP=28.5,HUM=65.0,PRESS=1008.2,ALT=45.0,RAIN=20,AIR=84,WEATHER=0

### ESP8266 to ThingSpeak

The ESP8266 sends sensor data using HTTP POST requests over Wi-Fi.

| ThingSpeak Field | Parameter |
|---|---|
| Field 1 | Temperature |
| Field 2 | Humidity |
| Field 3 | Atmospheric Pressure |
| Field 4 | Altitude |
| Field 5 | Rain Level |
| Field 6 | Air Quality Indicator |
| Field 7 | Current Weather |
| Field 8 | Predicted Weather |

## 4. MATLAB Prediction Testing

MATLAB reads approximately one hour of historical sensor data and evaluates pressure and humidity trends.

The prediction uses predefined rules:

| Prediction Code | Status |
|---|---|
| 0 | Stable |
| 1 | Cloudy |
| 2 | Possible Rain |
| 3 | Rain Likely |

The predicted status is uploaded to ThingSpeak Field 8.

The algorithm is rule-based and is not a trained machine-learning model.

## 5. Known Limitations

1. DHT11 has limited measurement accuracy compared with professional humidity sensors.
2. MQ-135 requires warm-up and calibration. Its normalized indicator is not an official Air Quality Index.
3. The rain sensor detects water on its sensing plate; it does not measure rainfall in mm/hr.
4. Weather predictions depend on the available sensor readings and predefined thresholds.
5. Predictions have not been validated against an authoritative meteorological dataset.
6. Wi-Fi or internet failure can interrupt cloud uploads.
7. The system is a prototype and is not intended to replace professional weather stations.

## 6. Future Improvements

- Calibrate sensors using reference instruments.
- Add longer-term data collection and analysis.
- Validate predictions against meteorological observations.
- Explore machine-learning-based forecasting.
- Improve enclosure design for outdoor operation.
- Add mobile notifications and remote monitoring.

## 7. Conclusion

The project demonstrates an integrated IoT-based environmental monitoring prototype using STM32, ESP8266, ThingSpeak, and MATLAB. It combines real-time sensor monitoring, local alerts, cloud-based data storage, and rule-based short-term weather trend estimation.
