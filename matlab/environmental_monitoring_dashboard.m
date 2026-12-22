
%% ============================================================
% ENVIRONMENTAL MONITORING DASHBOARD
% Project: STM32 Environmental Monitoring System
% Data Source: ThingSpeak Channel 3517501
%
% Fields:
% 1 - Temperature
% 2 - Humidity
% 3 - Atmospheric Pressure
% 4 - Altitude
% 5 - Rain Level
% 6 - Air Quality (project indicator, not official AQI)
%% ============================================================

clc;
clear;
close all;

%% THINGSPEAK CONFIGURATION

channelID = 3517501;

% Replace with your ThingSpeak Read API Key.
readAPIKey = 'YOUR_READ_API_KEY';

%% READ LATEST SENSOR DATA

try

    data = thingSpeakRead(channelID, ...
        'Fields', [1 2 3 4 5 6], ...
        'NumPoints', 1, ...
        'ReadKey', readAPIKey, ...
        'OutputFormat', 'table');

catch ME

    fprintf('ThingSpeak read error:\n');
    fprintf('%s\n', ME.message);
    return;

end

if isempty(data) || height(data) < 1

    fprintf('No sensor data available.\n');
    return;

end

%% EXTRACT SENSOR VALUES

temperature = data{1,1};
humidity = data{1,2};
pressure = data{1,3};
altitude = data{1,4};
rain = data{1,5};
airQuality = data{1,6};

%% DISPLAY SENSOR VALUES

fprintf('\n========================================\n');
fprintf('ENVIRONMENTAL MONITORING DASHBOARD\n');
fprintf('========================================\n');

fprintf('Temperature       : %.2f C\n', temperature);
fprintf('Humidity          : %.2f %%\n', humidity);
fprintf('Atmospheric Pressure: %.2f hPa\n', pressure);
fprintf('Altitude          : %.2f m\n', altitude);
fprintf('Rain Level        : %.2f\n', rain);
fprintf('Air Quality Index : %d (project indicator)\n', round(airQuality));

%% CREATE DASHBOARD

figure('Name', 'Environmental Monitoring Dashboard', ...
       'NumberTitle', 'off', ...
       'Color', [0.95 0.96 0.98], ...
       'Position', [100 100 1000 650]);

sgtitle('ENVIRONMENTAL MONITORING DASHBOARD', ...
    'FontSize', 17, ...
    'FontWeight', 'bold');

%% PARAMETER 1 - TEMPERATURE

subplot(2,3,1);

bar(temperature);

title('Temperature');
ylabel('Degree Celsius');
grid on;

%% PARAMETER 2 - HUMIDITY

subplot(2,3,2);

bar(humidity);

title('Humidity');
ylabel('Percentage (%)');
ylim([0 100]);
grid on;

%% PARAMETER 3 - PRESSURE

subplot(2,3,3);

bar(pressure);

title('Atmospheric Pressure');
ylabel('Pressure (hPa)');
grid on;

%% PARAMETER 4 - ALTITUDE

subplot(2,3,4);

bar(altitude);

title('Altitude');
ylabel('Altitude (m)');
grid on;

%% PARAMETER 5 - RAIN LEVEL

subplot(2,3,5);

bar(rain);

title('Rain Level');
ylabel('Sensor Reading');
grid on;

%% PARAMETER 6 - AIR QUALITY INDICATOR

subplot(2,3,6);

bar(airQuality);

title('Air Quality Indicator');
ylabel('Project Indicator');
ylim([0 100]);
grid on;

%% SHOW LAST UPDATE TIME

annotation('textbox', [0.25 0.01 0.5 0.04], ...
    'String', ['Last Updated: ' char(datetime('now', ...
    'Format', 'dd-MMM-yyyy HH:mm:ss'))], ...
    'EdgeColor', 'none', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 10);

fprintf('\nDashboard created successfully.\n');
