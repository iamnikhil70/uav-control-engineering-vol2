function c = controller_parameters(m,scale)
% Coefficient matching on the ideal plant. scale changes all target pole rates.
if nargin < 2, scale = 1; end
wn = 1.2*scale; zeta = 0.85; alpha = 0.4*scale;
c.kp = m*(wn^2 + 2*zeta*wn*alpha);  % N/m
c.ki = m*alpha*wn^2;                 % N/(m s)
c.kv = m*(2*zeta*wn + alpha);        % N s/m, derivative gain Kd
c.Tf = 0.06;                        % s, measurement filter
c.kaw = 1/0.5;                      % 1/s, back-calculation
end
