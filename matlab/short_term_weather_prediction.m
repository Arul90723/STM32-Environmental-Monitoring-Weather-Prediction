
%% ============================================================
% STM32 ENVIRONMENTAL MONITORING SYSTEM
% SHORT-TERM WEATHER PREDICTION
%
% Platform: MATLAB + ThingSpeak
% Algorithm: Rule-based trend analysis
% Input: ThingSpeak Fields 1, 2, 3 and 5
% Output: ThingSpeak Field 8
% Analysis window: Approximately 1 hour
% Prediction interval: 5 minutes
%% ============================================================

clc;

%% THINGSPEAK CONFIGURATION

channelID = 3517501;

% Replace with your ThingSpeak Read API Key.
readAPIKey = 'YOUR_READ_API_KEY';

% Replace with your ThingSpeak Write API Key.
writeAPIKey = 'YOUR_WRITE_API_KEY';

%% CONFIGURATION

analysisWindowMinutes = 60;
predictionIntervalMinutes = 5;

numberOfPoints = 200;
comparisonPoints = 10;

% ThingSpeak free-plan minimum update interval.
minimumUploadInterval = 16;

%% TRACK LAST UPLOAD

persistent lastUploadTime

if isempty(lastUploadTime)
    lastUploadTime = datetime(2000,1,1);
end

%% READ SENSOR DATA FROM THINGSPEAK

fprintf('\n========================================\n');
fprintf('SHORT-TERM WEATHER PREDICTION SYSTEM\n');
fprintf('========================================\n');

try

    data = thingSpeakRead(channelID, ...
        'Fields', [1 2 3 5], ...
        'NumPoints', numberOfPoints, ...
        'ReadKey', readAPIKey, ...
        'OutputFormat', 'table');

catch ME

    fprintf('Error reading ThingSpeak data:\n');
    fprintf('%s\n', ME.message);
    return;

end

%% CHECK AVAILABLE DATA

if isempty(data) || height(data) < comparisonPoints * 2

    fprintf('Insufficient sensor data for prediction.\n');
    return;

end

%% EXTRACT SENSOR VALUES

temperature = data{:,1};
humidity = data{:,2};
pressure = data{:,3};
rain = data{:,4};

%% REMOVE INVALID VALUES

validRows = isfinite(temperature) & ...
            isfinite(humidity) & ...
            isfinite(pressure) & ...
            isfinite(rain);

temperature = temperature(validRows);
humidity = humidity(validRows);
pressure = pressure(validRows);
rain = rain(validRows);

if length(pressure) < comparisonPoints * 2

    fprintf('Insufficient valid sensor readings.\n');
    return;

end

%% ANALYSE APPROXIMATELY LAST ONE HOUR

% ThingSpeak data is normally timestamped.
% Select readings from the requested time window.

timestamps = data.Timestamps(validRows);

cutoffTime = datetime('now') - ...
    minutes(analysisWindowMinutes);

recentRows = timestamps >= cutoffTime;

temperature = temperature(recentRows);
humidity = humidity(recentRows);
pressure = pressure(recentRows);
rain = rain(recentRows);

if length(pressure) < comparisonPoints * 2

    fprintf('Not enough readings in the last hour.\n');
    return;

end

%% COMPARE FIRST 10 AND LAST 10 READINGS

oldHumidity = mean(humidity(1:comparisonPoints));
recentHumidity = mean(humidity(end-comparisonPoints+1:end));

oldPressure = mean(pressure(1:comparisonPoints));
recentPressure = mean(pressure(end-comparisonPoints+1:end));

oldTemperature = mean(temperature(1:comparisonPoints));
recentTemperature = mean(temperature(end-comparisonPoints+1:end));

%% CALCULATE CHANGES

pressureChange = recentPressure - oldPressure;

humidityChange = recentHumidity - oldHumidity;

temperatureChange = recentTemperature - oldTemperature;

%% RECENT RAIN INFORMATION

recentRain = mean(rain(end-comparisonPoints+1:end));

%% DISPLAY SENSOR TRENDS

fprintf('\n----------- SENSOR TRENDS -----------\n');

fprintf('Recent Temperature: %.2f C\n', recentTemperature);

fprintf('Recent Humidity: %.2f %%\n', recentHumidity);

fprintf('Recent Pressure: %.2f hPa\n', recentPressure);

fprintf('Pressure Change: %.2f hPa\n', pressureChange);

fprintf('Humidity Change: %.2f %%\n', humidityChange);

fprintf('Temperature Change: %.2f C\n', temperatureChange);

fprintf('Recent Rain Level: %.2f\n', recentRain);

%% RULE-BASED WEATHER PREDICTION

% Prediction codes:
% 0 = STABLE
% 1 = CLOUDY
% 2 = POSSIBLE RAIN
% 3 = RAIN LIKELY

predictedWeather = 0;

if pressureChange <= -2.5 && ...
        recentHumidity >= 80 && ...
        humidityChange >= 3

    predictedWeather = 3;

elseif pressureChange <= -1.5 && ...
        recentHumidity >= 75

    predictedWeather = 2;

elseif pressureChange <= -1.5 && ...
        humidityChange >= 3

    predictedWeather = 2;

elseif pressureChange <= -1.0

    predictedWeather = 1;

elseif recentHumidity >= 80

    predictedWeather = 1;

else

    predictedWeather = 0;

end

%% CONVERT CODE TO WEATHER DESCRIPTION

switch predictedWeather

    case 0
        weatherDescription = 'STABLE';

    case 1
        weatherDescription = 'CLOUDY';

    case 2
        weatherDescription = 'POSSIBLE RAIN';

    case 3
        weatherDescription = 'RAIN LIKELY';

end

%% DISPLAY PREDICTION

fprintf('\n----------- PREDICTION -----------\n');

fprintf('Predicted Weather: %s\n', weatherDescription);

fprintf('Prediction Code: %d\n', predictedWeather);

fprintf('Analysis Window: %d minutes\n', analysisWindowMinutes);

%% UPLOAD PREDICTION TO THINGSPEAK FIELD 8

currentTime = datetime('now');

elapsedSeconds = seconds(currentTime - lastUploadTime);

if elapsedSeconds < minimumUploadInterval

    fprintf('\nUpload skipped: ThingSpeak rate limit protection.\n');

    return;

end

try

    response = thingSpeakWrite(channelID, ...
        predictedWeather, ...
        'Fields', 8, ...
        'WriteKey', writeAPIKey);

    if ~isempty(response)

        fprintf('\nPrediction uploaded successfully!\n');

        fprintf('ThingSpeak Entry ID: %d\n', response);

        lastUploadTime = currentTime;

    else

        fprintf('\nThingSpeak upload returned no entry ID.\n');

    end

catch ME

    fprintf('\nThingSpeak upload failed:\n');

    fprintf('%s\n', ME.message);

end

fprintf('\n========================================\n');
fprintf('PREDICTION PROCESS COMPLETED\n');
fprintf('========================================\n');
