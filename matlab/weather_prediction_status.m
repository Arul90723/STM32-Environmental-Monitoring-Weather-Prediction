
%% ============================================================
% SHORT-TERM WEATHER PREDICTION STATUS
% Project: STM32 Environmental Monitoring System
% Source: ThingSpeak Field 8
%
% Prediction codes:
% 0 = STABLE
% 1 = CLOUDY
% 2 = POSSIBLE RAIN
% 3 = RAIN LIKELY
%% ============================================================

clc;
clear;
close all;

%% THINGSPEAK CONFIGURATION

channelID = 3517501;

% Replace with your ThingSpeak Read API Key.
readAPIKey = 'YOUR_READ_API_KEY';

%% READ LATEST PREDICTION

try

    predictedWeather = thingSpeakRead(channelID, ...
        'Fields', 8, ...
        'NumPoints', 1, ...
        'ReadKey', readAPIKey);

catch ME

    fprintf('Unable to read ThingSpeak prediction.\n');
    fprintf('%s\n', ME.message);
    return;

end

if isempty(predictedWeather) || ~isfinite(predictedWeather(1))

    fprintf('No valid prediction available.\n');
    return;

end

predictedWeather = round(predictedWeather(1));

%% INTERPRET PREDICTION

switch predictedWeather

    case 0
        weatherStatus = 'STABLE';
        statusColor = [0.20 0.70 0.35];

    case 1
        weatherStatus = 'CLOUDY';
        statusColor = [0.50 0.55 0.65];

    case 2
        weatherStatus = 'POSSIBLE RAIN';
        statusColor = [0.95 0.65 0.15];

    case 3
        weatherStatus = 'RAIN LIKELY';
        statusColor = [0.90 0.20 0.20];

    otherwise
        weatherStatus = 'UNKNOWN';
        statusColor = [0.50 0.50 0.50];

end

%% DISPLAY IN COMMAND WINDOW

fprintf('\n====================================\n');
fprintf('SHORT-TERM WEATHER PREDICTION\n');
fprintf('====================================\n');

fprintf('Prediction Code : %d\n', predictedWeather);
fprintf('Weather Status  : %s\n', weatherStatus);
fprintf('Updated At      : %s\n', char(datetime('now')));

%% CREATE VISUALIZATION

figure('Name', 'Short-Term Weather Prediction Status', ...
       'NumberTitle', 'off', ...
       'Color', [0.94 0.96 0.98], ...
       'Position', [300 200 750 450]);

axes('Position', [0 0 1 1]);
axis off;

%% TITLE

text(0.5, 0.88, 'SHORT-TERM WEATHER PREDICTION', ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 19, ...
    'FontWeight', 'bold', ...
    'Color', [0.10 0.15 0.25]);

text(0.5, 0.80, 'ThingSpeak Environmental Monitoring System', ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 11, ...
    'Color', [0.35 0.40 0.48]);

%% WEATHER STATUS INDICATOR

rectangle('Position', [0.22 0.35 0.56 0.32], ...
    'Curvature', 0.08, ...
    'FaceColor', statusColor, ...
    'EdgeColor', 'none');

text(0.5, 0.54, weatherStatus, ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 25, ...
    'FontWeight', 'bold', ...
    'Color', [1 1 1]);

text(0.5, 0.43, sprintf('Prediction Code: %d', predictedWeather), ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 13, ...
    'Color', [1 1 1]);

%% UPDATE TIME

text(0.5, 0.24, ...
    ['Last Checked: ' char(datetime('now', ...
    'Format', 'dd-MMM-yyyy HH:mm:ss'))], ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 11, ...
    'Color', [0.25 0.30 0.38]);

%% FOOTER

text(0.5, 0.10, 'Rule-Based Weather Trend Analysis', ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'center', ...
    'FontSize', 10, ...
    'Color', [0.40 0.45 0.52]);

fprintf('\nVisualization created successfully.\n');
