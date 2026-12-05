% Common reference and disturbance on every plant; each has a no-load twin.
[p,c,h,stop] = volume2_case(14); quiet=h; quiet(:,3)=0;
cases={'ideal','drag','lag_drag','limited'}; rows=cell(numel(cases),1);
for j=1:numel(cases)
    plantP=p; plantP.limit=(j==4);
    if j<3, plantP.tau=0; end
    if j==1, plantP.drag=0; end
    y=simulate_vertical(plantP,c,h,stop);
    clean=simulate_vertical(plantP,c,quiet,stop);
    rows{j}=capstone_metrics(y,clean);
    if j==1, traces=zeros(height(y),numel(cases)); end
    traces(:,j)=y.z_m;
    writetable(y,fullfile(result_dir,['day14_' cases{j} '.csv']));
    writetable(clean,fullfile(result_dir,['day14_' cases{j} '_clean.csv']));
    save(fullfile(result_dir,['day14_' cases{j} '.mat']),'plantP','c','h','quiet','y','clean');
end
metrics=vertcat(rows{:}); metrics.model=cases(:);
disp(metrics); writetable(metrics,fullfile(result_dir,'day14_metrics.csv'));
trace_plot(y.t_s,[y.r_m traces],[{'Reference'} cases], ...
    'Altitude (m)','Day 14 | Cumulative plant refinements',fullfile(figure_dir,'day14_z.png'));
trace_plot(y.t_s,[y.uc_N y.ul_N y.u_N y.d_N],{'Requested','Limited','Actual','External load'}, ...
    'Force (N)','Day 14 | Force history',fullfile(figure_dir,'day14_force.png'));
trace_plot(y.t_s,[y.z_m-clean.z_m y.e_m],{'Loaded minus clean altitude','Tracking error'}, ...
    'Displacement (m)','Day 14 | Load response and tracking',fullfile(figure_dir,'day14_load.png'));
verification_checks;
