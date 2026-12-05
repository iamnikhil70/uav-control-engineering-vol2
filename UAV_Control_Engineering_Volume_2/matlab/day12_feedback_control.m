% The open-loop force pulse delivers impulse k_d * requested displacement.
[p,c,h,stop] = volume2_case(12); y = simulate_vertical(p,c,h,stop);
G = tf(1,[p.m p.drag 0]); Tr = feedback(c.kp*G,1); Td = feedback(G,c.kp);
zTF = lsim(Tr,y.r_m,y.t_s,'zoh')+lsim(Td,y.d_N,y.t_s,'zoh');
assert(max(abs(zTF-y.z_m))<1e-6);
% Independent damped-oscillator solution, including both input onsets.
wd=sqrt(0.96);
response=@(b) 1-exp(-0.2*max(0,b)).*(cos(wd*max(0,b))+0.2/wd*sin(wd*max(0,b)));
zExact=response(y.t_s-1)-0.2*response(y.t_s-20);
assert(max(abs(y.z_m-zExact))<1e-7,'Forced oscillator check failed.');
pulse = [0 0 0 0; 1 1 0 p.drag; 2 1 0 0; 20 1 -0.4 0];
openC=c; openC.kp=0; feed = simulate_vertical(p,openC,pulse,stop);
writetable(y,fullfile(result_dir,'day12_closed.csv'));
writetable(feed,fullfile(result_dir,'day12_open.csv'));
disp(pole(Tr)); disp([y.z_m(end),feed.v_mps(end)]);
trace_plot(y.t_s,[y.r_m feed.z_m y.z_m],{'Reference','Predetermined pulse','P feedback'}, ...
    'Altitude (m)','Day 12 | Unknown load at 20 s',fullfile(figure_dir,'day12.png'));
