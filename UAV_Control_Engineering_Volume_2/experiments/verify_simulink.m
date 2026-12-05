function summary=verify_simulink()
% Run startup_volume2, then build_volume2_models. Compare continuous signals
% at logged times. Every default case is included; reference CSV checks are
% additional to these within-platform comparisons.
root=fileparts(fileparts(mfilename('fullpath')));
records={};
for day=8:14
    model=sprintf('v2_day%02d',day); path=fullfile(root,'simulink','models',[model '.slx']);
    assert(isfile(path),'Missing model %s. Run build_volume2_models.',model);
    load_system(path);
    [p,c,h,stop]=volume2_case(day); p.dt=0.001;
    fine=simulate_vertical(p,c,h,stop);
    out=sim(Simulink.SimulationInput(model));
    for name={'z_m','v_mps','u_N'}
        key=name{1}; log=out.get(key); t=log.Time(:); values=log.Data(:);
        assert(all(isfinite(t)) && all(isfinite(values)) && abs(t(1))<1e-9 ...
            && abs(t(end)-stop)<1e-8,'Incomplete Simulink log.');
        if strcmp(key,'u_N') && day<=9
            ref=interp1(h(:,1),h(:,4),t,'previous','extrap');
        elseif strcmp(key,'u_N') && day==12
            r=interp1(h(:,1),h(:,2),t,'previous','extrap');
            ref=c.kp*(r-interp1(fine.t_s,fine.z_m,t,'linear'));
        else
            ref=interp1(fine.t_s,fine.(key),t,'linear');
        end
        % A major-step logger may include both sides of a direct-feedthrough jump.
        use=true(size(t));
        if strcmp(key,'u_N') && p.tau==0
            for j=2:size(h,1), use=use & abs(t-h(j,1))>1e-9; end
        end
        tol=5e-5; if strcmp(key,'u_N'), tol=3e-4; end
        err=max(abs(values(use)-ref(use))); assert(isfinite(err) && err<tol);
        records(end+1,:)={day,key,err,tol}; %#ok<AGROW>
    end
    if day==13
        a=out.get('uc_2dof_N'); b=out.get('uc_N');
        assert(isequal(a.Time,b.Time) && max(abs(a.Data(:)-b.Data(:)))<1e-6, ...
            'Check parallel form, N, b=1, c=0 and zero integrator IC.');
    end
end
summary=cell2table(records,'VariableNames',{'day','signal','max_abs_error','limit'});
disp(summary); writetable(summary,fullfile(root,'results','student','simulink_checks.csv'));
end
