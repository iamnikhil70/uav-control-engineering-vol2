% Predict the terminal speed for each coefficient before running.
[p,c,h,stop] = volume2_case(9); coeff = [0 0.4 0.8 1.6];
for k = 1:numel(coeff)
    p.drag = coeff(k); y = simulate_vertical(p,c,h,stop);
    t = y.t_s; a = max(t-1,0); U = h(end,4);
    if p.drag == 0
        vExact = U*a/p.m; zExact = U*a.^2/(2*p.m);
    else
        tv = p.m/p.drag;
        vExact = -(U/p.drag)*expm1(-a/tv);
        zExact = (U/p.drag)*(a+tv*expm1(-a/tv));
    end
    assert(max(abs(y.v_mps-vExact))<1e-7 && max(abs(y.z_m-zExact))<1e-7);
    if k==1, speed=zeros(height(y),numel(coeff)); altitude=speed; end
    speed(:,k)=y.v_mps; altitude(:,k)=y.z_m;
    writetable(y,fullfile(result_dir,sprintf('day09_drag_%g.csv',p.drag)));
end
labels = compose('k_d = %g N s/m',coeff);
trace_plot(t,speed,labels,'Velocity (m/s)','Day 9 | Drag sensitivity',fullfile(figure_dir,'day09_v.png'));
trace_plot(t,altitude,labels,'Altitude (m)','Day 9 | Position accumulation',fullfile(figure_dir,'day09_z.png'));
