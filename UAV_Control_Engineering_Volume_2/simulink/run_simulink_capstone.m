function metrics=run_simulink_capstone()
% Run startup_volume2 and build_volume2_models(14) first. Generate all eight
% native records on the same 0.01 s grid used by capstone_metrics.
root=fileparts(fileparts(mfilename('fullpath')));
model='v2_day14'; load_system(fullfile(root,'simulink','models',[model '.slx']));
[p,c,events,stop]=volume2_case(14);
names={'ideal','drag','lag_drag','limited'}; rows=cell(4,1);
for j=1:4
    params=p; params.limit=(j==4);
    if j<4, params.Tmin=-inf; params.Tmax=inf; end
    if j<3, params.tau=0; end
    if j==1, params.drag=0; end
    for trial=1:2
        h=events; if trial==2, h(:,3)=0; end
        in=Simulink.SimulationInput(model);
        in=in.setVariable('p',params,'Workspace',model);
        in=in.setVariable('c',c,'Workspace',model);
        in=in.setVariable('events',h,'Workspace',model);
        fields={'r_m','d_N','z_m','v_mps','uc_N','ul_N','u_N','T_N','I_N'};
        for k=1:numel(fields)
            in=in.setBlockParameter([model '/log_' fields{k}],'SampleTime',num2str(p.dt));
        end
        out=sim(in); record=table((0:round(stop/p.dt))'*p.dt,'VariableNames',{'t_s'});
        for k=1:numel(fields)
            log=out.get(fields{k}); values=log.Data(:);
            assert(numel(values)==height(record) && max(abs(log.Time(:)-record.t_s))<1e-9);
            assert(all(isfinite(values))); record.(fields{k})=values;
        end
        record.e_m=record.r_m-record.z_m;
        record.clipped=abs(record.uc_N-record.ul_N)>1e-9;
        ode=simulate_vertical(params,c,h,stop);
        assert(max(abs(record.z_m-ode.z_m))<5e-5,'Native altitude residual exceeded.');
        suffix=''; if trial==2, suffix='_clean'; end
        writetable(record,fullfile(root,'results','student',['sl14_' names{j} suffix '.csv']));
        if trial==1, loaded=record; end
    end
    rows{j}=capstone_metrics(loaded,record);
end
metrics=vertcat(rows{:}); metrics.model=names(:); disp(metrics);
writetable(metrics,fullfile(root,'results','student','sl14_metrics.csv'));
end
