%% FINAL EXAM HOMEWORK - SETUP AND RUN SCRIPT
% This script sets up the parameters, creates the required Simulink model
% (if it doesn't exist), runs the simulation, and plots the results.

clear;
close all;
clc;

%% Create the Simulink model by calling the creation script
% This will only run on the first time. If the .slx file exists, it will skip.
try
    create_simulink_model;
catch ME
    fprintf('Could not create or find the Simulink model generation script.\n');
    fprintf('Please ensure "create_simulink_model.m" is in the same directory.\n');
    fprintf('Error: %s\n', ME.message);
    return;
end

%% Parameters
% Student number dependent parameter
a = 89; 

% Gravitational acceleration (m/s^2)
g = 9.81;
model_name = 'homework_model';

%% Structure Parameters
m = a * 1000;  % Mass of the structure (kg)
omega_s_hz = 1 + (a/100); % Natural frequency of the structure (Hz)
xi_s = (1 + a/10) / 100; % Damping ratio of the structure

omega_n_rad_s = omega_s_hz * 2 * pi; % Natural angular frequency (rad/s)
k = m * omega_n_rad_s^2; % Stiffness of the structure (N/m)
c = 2 * xi_s * m * omega_n_rad_s; % Damping of the structure (N.s/m)

%% Tuned Mass Damper (TMD) Parameters
m_d = (0.1 + a/10) * 1000; % Mass of the TMD (kg)

% Optimal TMD parameters based on Den Hartog's formulas
mu = m_d / m; % Mass ratio
f_opt = 1 / (1 + mu); % Optimal frequency ratio
omega_d = f_opt * omega_n_rad_s; % TMD natural frequency (rad/s)
k_d = m_d * omega_d^2; % TMD stiffness (N/m)

xi_d_opt = sqrt(3*mu / (8 * (1+mu)^3)); % Optimal TMD damping ratio
c_d = 2 * xi_d_opt * m_d * omega_d; % TMD damping (N.s/m)

fprintf('--- System Parameters ---\n');
fprintf('Structure Mass (m): %.2f kg\n', m);
fprintf('TMD Mass (md): %.2f kg\n', m_d);
fprintf('-------------------------\n\n');

%% Load and Process Earthquake Data
filename = 'Earthquakes 2.xlsx';
eq_record_index = round(a/4);

fprintf('Loading earthquake data from "%s" (Record #%d)...\n', filename, eq_record_index);
try
    data = readmatrix(filename);
    time_col_raw = data(:, 1);
    g_acc_raw = data(:, eq_record_index + 1);
catch ME
    fprintf('Error reading the Excel file: %s\n', ME.message);
    return;
end

dt = time_col_raw(1);
valid_indices = ~isnan(g_acc_raw);
g_acc = g_acc_raw(valid_indices);
num_points = length(g_acc);
t_eq = (0:num_points-1)' * dt;

if length(t_eq) < 2
    fprintf('Error: Not enough valid data points found.\n');
    return;
end

g_acc_ms2 = g_acc * g;
ground_motion = [t_eq, g_acc_ms2]; % Prepare data for Simulink

fprintf('Earthquake data processed successfully. Duration: %.2f s\n', t_eq(end));

%% Run Simulink Simulation
fprintf('Running Simulink simulation...\n');

% Assign all required variables to the base workspace for Simulink to use
assignin('base', 'm', m);
assignin('base', 'c', c);
assignin('base', 'k', k);
assignin('base', 'm_d', m_d);
assignin('base', 'c_d', c_d);
assignin('base', 'k_d', k_d);
assignin('base', 'ground_motion', ground_motion);

try
    stop_time = t_eq(end);
    % The 'sim' command returns a Simulink.SimulationOutput object
    sim_out = sim(model_name, 'StopTime', num2str(stop_time));
    fprintf('Simulation complete.\n');
catch ME
    fprintf('Error running the Simulink simulation: %s\n', ME.message);
    fprintf('Please ensure the model "%s.slx" exists and can be run.\n', model_name);
    return;
end

%% Process and Plot Results from Simulation
fprintf('Plotting results...\n');

% Extract data from the simulation output object
t_sol = sim_out.sim_x1.Time;
x1 = sim_out.sim_x1.Data;
abs_acc_x1 = sim_out.sim_abs_acc.Data;

% Plot 1: Structure Displacement
figure('Name', 'Structure Displacement (Simulink)', 'NumberTitle', 'off');
plot(t_sol, x1, 'b-');
title(sprintf('Structure Displacement (Earthquake #%d)', eq_record_index));
xlabel('Time (s)');
ylabel('Displacement (m)');
grid on;
legend('Structure (m)');

% Plot 2: Structure Absolute Acceleration
figure('Name', 'Structure Absolute Acceleration (Simulink)', 'NumberTitle', 'off');
plot(t_sol, abs_acc_x1, 'r-');
title(sprintf('Structure Absolute Acceleration (Earthquake #%d)', eq_record_index));
xlabel('Time (s)');
ylabel('Acceleration (m/s^2)');
grid on;
legend('Structure (m)');

fprintf('Done. Ödev tamamlandı.\n'); 