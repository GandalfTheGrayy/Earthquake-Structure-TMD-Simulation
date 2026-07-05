function create_simulink_model()
% This function creates the Simulink model required for the homework.
% It models a 2-DOF system (structure + TMD) subjected to base excitation.
% Run this function once to generate the 'homework_model.slx' file.

model_name = 'homework_model';
model_file = [model_name, '.slx'];

% --- Start with a clean slate ---
% Close the model if it's already open
if bdIsLoaded(model_name)
    close_system(model_name, 0);
end
% Delete the old file to prevent corruption issues
if isfile(model_file)
    fprintf('Deleting existing model file "%s" to ensure a clean build.\n', model_file);
    delete(model_file);
end

fprintf('Creating new Simulink model "%s.slx"...\n', model_name);

%% Create a new blank model and configure it
new_system(model_name);
open_system(model_name);
set_param(model_name, 'Solver', 'ode45', 'StopTime', 'inf', 'SaveFormat', 'StructureWithTime', 'LimitDataPoints', 'off');

%% Add top-level blocks
add_block('simulink/Sources/From Workspace', [model_name '/Ground Motion'], 'VariableName', 'ground_motion', 'Position', [20, 158, 100, 182]);
add_block('simulink/Ports & Subsystems/Subsystem', [model_name '/Equations of Motion'], 'Position', [150, 70, 280, 270]);
add_block('simulink/Continuous/Integrator', [model_name '/Vel_Struct'], 'Position', [330, 80, 360, 110]);
add_block('simulink/Continuous/Integrator', [model_name '/Disp_Struct'], 'Position', [410, 80, 440, 110]);
add_block('simulink/Continuous/Integrator', [model_name '/Vel_TMD'], 'Position', [330, 195, 360, 225]);
add_block('simulink/Continuous/Integrator', [model_name '/Disp_TMD'], 'Position', [410, 195, 440, 225]);
add_block('simulink/Sinks/To Workspace', [model_name '/Structure Displacement'], 'VariableName', 'sim_x1', 'Position', [500, 85, 560, 105]);
add_block('simulink/Sinks/To Workspace', [model_name '/Absolute Acceleration'], 'VariableName', 'sim_abs_acc', 'Position', [500, 20, 560, 40]);
add_block('simulink/Math Operations/Add', [model_name '/Sum Abs Acc'], 'Inputs', '++', 'Position', [435, 20, 465, 50]);

%% Build the "Equations of Motion" Subsystem's Content FIRST
subsys_path = [model_name '/Equations of Motion'];
delete_block([subsys_path '/In1']); % remove default blocks
delete_block([subsys_path '/Out1']);

% Add Input ports
add_block('simulink/Sources/In1', [subsys_path '/xg_ddot'], 'Port', '1', 'Position', [-450, 20, -420, 40]);
add_block('simulink/Sources/In1', [subsys_path '/x1'], 'Port', '2', 'Position', [-450, 70, -420, 90]);
add_block('simulink/Sources/In1', [subsys_path '/x1_dot'], 'Port', '3', 'Position', [-450, 120, -420, 140]);
add_block('simulink/Sources/In1', [subsys_path '/x2'], 'Port', '4', 'Position', [-450, 170, -420, 190]);
add_block('simulink/Sources/In1', [subsys_path '/x2_dot'], 'Port', '5', 'Position', [-450, 220, -420, 240]);

% Add Output ports
add_block('simulink/Sinks/Out1', [subsys_path '/x1_ddot'], 'Port', '1', 'Position', [300, 77, 330, 93]);
add_block('simulink/Sinks/Out1', [subsys_path '/x2_ddot'], 'Port', '2', 'Position', [300, 177, 330, 193]);

% --- Implement TMD Force Calculation ---
% F_tmd = k_d*(x2-x1) + c_d*(x2_dot - x1_dot)
add_block('simulink/Math Operations/Sum', [subsys_path '/rel_disp'], 'Inputs', '-+', 'Position', [-300, 170, -280, 190]);
add_block('simulink/Math Operations/Sum', [subsys_path '/rel_vel'], 'Inputs', '-+', 'Position', [-300, 220, -280, 240]);
add_block('simulink/Math Operations/Gain', [subsys_path '/gain_kd'], 'Gain', 'k_d', 'Position', [-200, 170, -150, 190]);
add_block('simulink/Math Operations/Gain', [subsys_path '/gain_cd'], 'Gain', 'c_d', 'Position', [-200, 220, -150, 240]);
add_block('simulink/Math Operations/Sum', [subsys_path '/F_tmd'], 'Inputs', '++', 'Position', [-50, 180, -30, 210]);

% --- Implement Equation for Main Mass (x1_ddot) ---
% x1_ddot = (1/m) * ( -m*xg_ddot - k*x1 - c*x1_dot + F_tmd )
add_block('simulink/Math Operations/Gain', [subsys_path '/force_g1'], 'Gain', '-m', 'Position', [-200, 20, -150, 40]);
add_block('simulink/Math Operations/Gain', [subsys_path '/force_k1'], 'Gain', '-k', 'Position', [-200, 70, -150, 90]);
add_block('simulink/Math Operations/Gain', [subsys_path '/force_c1'], 'Gain', '-c', 'Position', [-200, 120, -150, 140]);
add_block('simulink/Math Operations/Sum', [subsys_path '/sum1'], 'Inputs', '++++', 'Position', [50, 70, 80, 110]);
add_block('simulink/Math Operations/Gain', [subsys_path '/inv_m'], 'Gain', '1/m', 'Position', [150, 75, 200, 95]);

% --- Implement Equation for TMD Mass (x2_ddot) ---
% x2_ddot = (1/m_d) * ( -m_d*xg_ddot - F_tmd )
add_block('simulink/Math Operations/Gain', [subsys_path '/force_g2'], 'Gain', '-m_d', 'Position', [-200, 270, -150, 290]);
add_block('simulink/Math Operations/Sum', [subsys_path '/sum2'], 'Inputs', '+-', 'Position', [50, 170, 80, 200]);
add_block('simulink/Math Operations/Gain', [subsys_path '/inv_md'], 'Gain', '1/m_d', 'Position', [150, 175, 200, 195]);

% --- Connect Blocks Inside Subsystem ---
% Connect TMD Force parts
add_line(subsys_path, 'x2/1', 'rel_disp/2'); add_line(subsys_path, 'x1/1', 'rel_disp/1');
add_line(subsys_path, 'x2_dot/1', 'rel_vel/2'); add_line(subsys_path, 'x1_dot/1', 'rel_vel/1');
add_line(subsys_path, 'rel_disp/1', 'gain_kd/1');
add_line(subsys_path, 'rel_vel/1', 'gain_cd/1');
add_line(subsys_path, 'gain_kd/1', 'F_tmd/1');
add_line(subsys_path, 'gain_cd/1', 'F_tmd/2');

% Connect Main Mass Equation parts
add_line(subsys_path, 'xg_ddot/1', 'force_g1/1');
add_line(subsys_path, 'x1/1', 'force_k1/1');
add_line(subsys_path, 'x1_dot/1', 'force_c1/1');
add_line(subsys_path, 'force_g1/1', 'sum1/1');
add_line(subsys_path, 'force_k1/1', 'sum1/2');
add_line(subsys_path, 'force_c1/1', 'sum1/3');
add_line(subsys_path, 'F_tmd/1', 'sum1/4');
add_line(subsys_path, 'sum1/1', 'inv_m/1');
add_line(subsys_path, 'inv_m/1', 'x1_ddot/1');

% Connect TMD Mass Equation parts
add_line(subsys_path, 'xg_ddot/1', 'force_g2/1', 'autorouting', 'on');
add_line(subsys_path, 'force_g2/1', 'sum2/1');
add_line(subsys_path, 'F_tmd/1', 'sum2/2');
add_line(subsys_path, 'sum2/1', 'inv_md/1');
add_line(subsys_path, 'inv_md/1', 'x2_ddot/1');

%% Connect top-level blocks AFTER subsystem is built
add_line(model_name, 'Equations of Motion/1', 'Vel_Struct/1');
add_line(model_name, 'Vel_Struct/1', 'Disp_Struct/1');
add_line(model_name, 'Equations of Motion/2', 'Vel_TMD/1');
add_line(model_name, 'Vel_TMD/1', 'Disp_TMD/1');
add_line(model_name, 'Ground Motion/1', 'Equations of Motion/1');
add_line(model_name, 'Disp_Struct/1', 'Equations of Motion/2');
add_line(model_name, 'Vel_Struct/1', 'Equations of Motion/3');
add_line(model_name, 'Disp_TMD/1', 'Equations of Motion/4');
add_line(model_name, 'Vel_TMD/1', 'Equations of Motion/5');
add_line(model_name, 'Disp_Struct/1', 'Structure Displacement/1');
add_line(model_name, 'Equations of Motion/1', 'Sum Abs Acc/2');
add_line(model_name, 'Ground Motion/1', 'Sum Abs Acc/1');
add_line(model_name, 'Sum Abs Acc/1', 'Absolute Acceleration/1');

%% Finalize
Simulink.BlockDiagram.arrangeSystem(model_name);
save_system(model_name);
close_system(model_name);

fprintf('Successfully created "%s.slx".\n', model_name);
fprintf('You can now use "run_homework.m" to run the simulation.\n');

end 