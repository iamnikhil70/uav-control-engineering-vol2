% Run startup_volume2 first. Predict altitude and velocity at 6 s.
[p,c,h,stop] = volume2_case(8);
y = simulate_vertical(p,c,h,stop); b = max(y.t_s-1,0);
exactZ = 0.4*b.^2/(2*p.m); exactV = 0.4*b/p.m;
A = [0 1;0 0]; B = [0;1/p.m]; plant = ss(A,B,eye(2),zeros(2,1));
state = lsim(plant,y.ff_N,y.t_s,[0;0],'zoh');
residual = [max(abs(y.z_m-exactZ)),max(abs(y.v_mps-exactV)), ...
    max(abs(state(:,1)-exactZ)),max(abs(state(:,2)-exactV))];
disp(residual); assert(all(residual<1e-7),'Ideal motion check failed.');
writetable(y,fullfile(result_dir,'day08.csv'));
trace_plot(y.t_s,[y.z_m exactZ],{'ODE','Constant-acceleration law'}, ...
    'Altitude (m)','Day 8 | Delayed thrust step',fullfile(figure_dir,'day08.png'));
