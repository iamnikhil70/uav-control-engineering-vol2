function [p,c,events,stop] = volume2_case(day)
% Rows are [start_s reference_m disturbance_N feedforward_increment_N].
% A row specifies levels, held at and after its time until the next row.
p = volume2_parameters(); c = controller_parameters(p.m);
events = [0 0 0 0; 1 0 0 0.4]; stop = 6;
if day <= 10
    c.kp = 0; c.ki = 0; c.kv = 0; c.kaw = 0; p.limit = false;
end
switch day
    case 8
        p.tau = 0; p.drag = 0;
    case 9
        p.tau = 0;
    case 10
        % Nominal drag and actuator; unconstrained step.
    case 11
        events = [0 0 0 0; 1 4 0 0; 5 0 0 0]; stop = 24;
    case 12
        c.kp = 2; c.ki = 0; c.kv = 0; c.kaw = 0;
        p.tau = 0; p.limit = false;
        events = [0 0 0 0; 1 1 0 0; 2 1 0 0; 20 1 -0.4 0]; stop = 45;
    case 13
        p.limit = false; events = [0 0 0 0; 1 1 0 0]; stop = 18;
    case 14
        events = [0 0 0 0; 1 1 0 0; 12 1 -1 0; 16 1 0 0]; stop = 30;
    otherwise
        error('Choose a day from 8 through 14.');
end
end
