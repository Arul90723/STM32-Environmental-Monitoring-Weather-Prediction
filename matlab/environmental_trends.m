
%% ============================================================
% ENVIRONMENTAL TRENDS - LAST 1 HOUR
% Project: STM32 Environmental Monitoring System
% Data Source: ThingSpeak Channel 3517501
%
% Field 1 - Temperature
% Field 2 - Humidity
% Field 3 - Atmospheric Pressure
% Field 5 - Rain Level
%% ============================================================

clc;
clear;
close all;

%% THINGSPEAK CONFIGURATION

channelID = 3517501;

% Replace with your ThingSpeak Read API Key.
readAPIKey = 'YOUR_READ_API_KEY';

%% CONFIGURATION

analysisWindowMinutes = 60;
numberOfPoints = 200;

%% READ HISTORICAL DATA

fprintf('\nReading historical ThingSpeak data...\n');

try

    data = thingSpeakRead(channelID, ...
        'Fields', [1 2 3 5], ...
        'NumPoints', numberOfPoints, ...
        'ReadKey', readAPIKey, ...
        'OutputFormat', 'table');

catch ME

    fprintf('ThingSpeak read error:\n');
    fprintf('%s\n', ME.message);
    return;

end

%% CHECK DATA

if isempty(data) || height(data) < 2

    fprintf('Insufficient historical data.\n');
    return;

end

%% EXTRACT VALUES

timestamps = data.Timestamps;

temperature = data{:,1};
humidity = data{:,2};
pressure = data{:,3};
rain = data{:,4};

%% REMOVE INVALID READINGS

validRows = ~isnat(timestamps) & ...
    isfinite(temperature) & ...
    isfinite(humidity) & ...
    isfinite(pressure) & ...
    isfinite(rain);

timestamps = timestamps(validRows);
temperature = temperature(validRows);
humidity = humidity(validRows);
pressure = pressure(validRows);
rain = rain(validRows);

%% FILTER LAST ONE HOUR

cutoffTime = datetime('now') - minutes(analysisWindowMinutes);

recentRows = timestamps >= cutoffTime;

timestamps = timestamps(recentRows);
temperature = temperature(recentRows);
humidity = humidity(recentRows);
pressure = pressure(recentRows);
rain = rain(recentRows);

if length(timestamps) < 2

    fprintf('Not enough readings in the last hour.\n');
    return;

end

%% DISPLAY SUMMARY

fprintf('\n========================================\n');
fprintf('ENVIRONMENTAL TRENDS - LAST 1 HOUR\n');
fprintf('========================================\n');

fprintf('Number of readings: %d\n', length(timestamps));

fprintf('Average Temperature: %.2f C\n', mean(temperature));

fprintf('Average Humidity: %.2f %%\n', mean(humidity));

fprintf('Average Pressure: %.2f hPa\n', mean(pressure));

fprintf('Average Rain Level: %.2f\n', mean(rain));

%% CREATE TREND DASHBOARD

figure('Name', 'Environmental Trends - Last 1 Hour', ...
       'NumberTitle', 'off', ...
       'Color', [0.95 0.96 0.98], ...
       'Position', [100 100 1100 700]);

sgtitle('ENVIRONMENTAL TRENDS - LAST 1 HOUR', ...
    'FontSize', 17, ...
    'FontWeight', 'bold');

%% TEMPERATURE TREND

subplot(2,2,1);

plot(timestamps, temperature, '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 4);

title('Temperature Trend');
ylabel('Temperature (C)');
xlabel('Time');
grid on;
xtickformat('HH:mm');

%% HUMIDITY TREND

subplot(2,2,2);

plot(timestamps, humidity, '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 4);

title('Humidity Trend');
ylabel('Humidity (%)');
xlabel('Time');
grid on;
xtickformat('HH:mm');

%% PRESSURE TREND

subplot(2,2,3);

plot(timestamps, pressure, '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 4);

title('Atmospheric Pressure Trend');
ylabel('Pressure (hPa)');
xlabel('Time');
grid on;
xtickformat('HH:mm');

%% RAIN SENSOR TREND

subplot(2,2,4);

plot(timestamps, rain, '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 4);

title('Rain Sensor Trend');
ylabel('Rain Sensor Reading');
xlabel('Time');
grid on;
xtickformat('HH:mm');

%% DISPLAY UPDATE TIME

annotation('textbox', [0.25 0.01 0.5 0.04], ...
    'String', ['Generated: ' char(datetime('now', ...
    'Format', 'dd-MMM-yyyy HH:mm:ss'))], ...
    'EdgeColor', 'none', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 10);

fprintf('\nEnvironmental trend graphs created successfully.\n');
