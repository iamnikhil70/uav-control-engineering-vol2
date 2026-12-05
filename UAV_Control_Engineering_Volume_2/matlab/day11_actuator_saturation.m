% First isolate the limiter on a held 5 N request. Then use a supplied PID
% fixture to reveal windup; derive the gains on Day 13.
[p,c,h,stop] = volume2_case(11); openC = c;
openC.kp=0; openC.ki=0; openC.kv=0; openC.kaw=0;
bench = simulate_vertical(p,openC,[0 0 0 0;1 0 0 5],4);
hi = p.Tmax-p.m*p.g;
assert(max(abs(bench.u_N+hi*expm1(-max(bench.t_s-1,0)/p.tau)))<1e-7);
writetable(bench,fullfile(result_dir,'day11_actuator.csv'));
trace_plot(bench.t_s,[bench.uc_N bench.ul_N bench.u_N],{'Requested','Limited','Actual'}, ...
    'Thrust increment (N)','Day 11 | Command clipping',fullfile(figure_dir,'day11_clip.png'));
aw = simulate_vertical(p,c,h,stop); c.kaw = 0;
wind = simulate_vertical(p,c,h,stop); p.limit = false;
free = simulate_vertical(p,c,h,stop);
assert(any(wind.clipped) && any(aw.clipped) && ~any(free.clipped));
writetable(aw,fullfile(result_dir,'day11_aw.csv'));
writetable(wind,fullfile(result_dir,'day11_windup.csv'));
writetable(free,fullfile(result_dir,'day11_free.csv'));
trace_plot(aw.t_s,[aw.r_m wind.z_m aw.z_m free.z_m], ...
    {'Reference','Limited, no AW','Back-calculation','Unlimited'},'Altitude (m)', ...
    'Day 11 | Four-metre demand and release',fullfile(figure_dir,'day11_z.png'));
trace_plot(aw.t_s,[wind.I_N aw.I_N],{'No anti-windup','Back-calculation'}, ...
    'Integral contribution (N)','Day 11 | Integrator memory',fullfile(figure_dir,'day11_I.png'));
