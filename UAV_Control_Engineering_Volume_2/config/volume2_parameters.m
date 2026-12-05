function p = volume2_parameters()
% All values illustrative. Total thrust is the sum over rotors.
p.m = 2;                 % kg, from Volume 1
p.g = 9.81;              % m/s^2, positive magnitude
p.drag = 0.8;            % N s/m, effective linear damping
p.tau = 0.15;            % s; zero selects direct thrust algebraically
p.Tmin = 0; p.Tmax = 22; % N, absolute limits
p.limit = true;
p.z0 = 0; p.v0 = 0; p.u0 = 0;  % m, m/s, N relative to hover
p.dt = 0.01;             % s, output spacing
p.maxStep = 0.01;        % s, ode45 internal ceiling
p.relTol = 1e-8; p.absTol = 1e-10;
end
