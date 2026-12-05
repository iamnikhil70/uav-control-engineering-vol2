function summary=verification_checks()
% Re-execute analytical, limiting-case, refinement and external CSV checks.
root=fileparts(fileparts(mfilename('fullpath')));
rows={};
[p,c,h,stop]=volume2_case(8); a=simulate_vertical(p,c,h,stop); b=max(a.t_s-1,0);
check('ideal altitude',a.z_m-.1*b.^2,1e-7,'m');
check('ideal velocity',a.v_mps-.2*b,1e-7,'m/s');
p.z0=1; home=simulate_vertical(p,c,[0 0 0 0],2);
check('hover balance',home.z_m-1,1e-7,'m');
[p,c,h,stop]=volume2_case(9); drag=simulate_vertical(p,c,h,stop);
check('drag velocity',drag.v_mps+.5*expm1(-b/2.5),1e-7,'m/s');
check('drag altitude',drag.z_m-.5*(b+2.5*expm1(-b/2.5)),1e-7,'m');
p.drag=0; zero=simulate_vertical(p,c,h,stop);
check('zero drag returns ideal',zero.z_m-a.z_m,1e-7,'m');
[p,c,h,stop]=volume2_case(10); lag=simulate_vertical(p,c,h,stop);
check('lag exponential',lag.u_N+.4*expm1(-b/p.tau),1e-7,'N');
p.limit=true; inactive=simulate_vertical(p,c,h,stop);
check('inactive limit',inactive.u_N-lag.u_N,1e-7,'N');
p.tau=2*p.tau; slow=simulate_vertical(p,c,h,stop);
assert(slow.u_N(116)<lag.u_N(116),'Thrust at 1.15 s should fall with slower motor.');
[p,c,h,stop]=volume2_case(14); y=simulate_vertical(p,c,h,stop);
ref=readtable(fullfile(root,'results','reference','capstone_limited.csv'));
assert(height(y)==height(ref)); check('time grid',y.t_s-ref.t_s,1e-10,'s');
check('Python altitude',y.z_m-ref.z_m,2e-5,'m');
check('Python velocity',y.v_mps-ref.v_mps,2e-5,'m/s');
check('Python actual increment',y.u_N-ref.u_N,2e-4,'N');
check('Python raw command',y.uc_N-ref.uc_N,2e-4,'N');
check('bounds',max([y.T_N-p.Tmax,p.Tmin-y.T_N,zeros(height(y),1)],[],2),1e-8,'N');
p.maxStep=p.maxStep/2; p.relTol=p.relTol/10; p.absTol=p.absTol/10;
tight=simulate_vertical(p,c,h,stop); check('refined ode45',tight.z_m-y.z_m,2e-5,'m');
momentum=p.m*(y.v_mps-y.v_mps(1));
impulse=cumtrapz(y.t_s,y.u_N-p.drag*y.v_mps)+[0;cumsum(diff(y.t_s).*y.d_N(1:end-1))];
check('momentum balance',momentum-impulse,3e-4,'N s');
check('final mean error',mean(y.e_m(y.t_s>=29)),.01,'m');
summary=cell2table(rows,'VariableNames',{'test','max_abs_residual','threshold','unit'});
disp(summary); writetable(summary,fullfile(root,'results','student','verification.csv'));
    function check(name,residual,tol,unit)
        err=max(abs(residual(:)));
        assert(all(isfinite(residual(:))) && err<=tol,'Failed %s: %.5g %s',name,err,unit);
        rows(end+1,:)={name,err,tol,unit};
    end
end
