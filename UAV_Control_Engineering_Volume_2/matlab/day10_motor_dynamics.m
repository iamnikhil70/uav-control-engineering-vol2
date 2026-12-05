% A first-order actuator driven by a force-equivalent command.
[p,c,h,stop] = volume2_case(10); U = h(end,4);
for k = 1:3
    candidates = [0 0.15 0.30]; p.tau = candidates(k);
    y = simulate_vertical(p,c,h,stop); t = y.t_s;
    if p.tau>0
        uExact = -U*expm1(-max(t-1,0)/p.tau);
    else
        uExact = y.ff_N;
    end
    assert(max(abs(y.u_N-uExact))<1e-7);
    Gv = tf(1,[p.m p.drag 0]); G = Gv;
    if p.tau>0, G = tf(1,[p.tau 1])*Gv; end
    zTF = lsim(G,y.ff_N,t,'zoh');
    assert(max(abs(zTF-y.z_m))<1e-6);
    if k==1, force=zeros(height(y),3); altitude=force; end
    force(:,k)=y.u_N; altitude(:,k)=y.z_m;
    writetable(y,fullfile(result_dir,sprintf('day10_tau_%g.csv',p.tau)));
end
labels = {'Direct','0.15 s lag','0.30 s lag'};
trace_plot(t,force,labels,'Actual increment (N)','Day 10 | Thrust buildup',fullfile(figure_dir,'day10_force.png'));
trace_plot(t,altitude,labels,'Altitude (m)','Day 10 | Actuator and drag in series',fullfile(figure_dir,'day10_z.png'));
