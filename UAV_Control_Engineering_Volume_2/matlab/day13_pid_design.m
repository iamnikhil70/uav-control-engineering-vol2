% Test the coefficient-matched controller across models and gain scales.
[p,c,h,stop] = volume2_case(13); scales = [0.75 1 1.35]; records = [];
for j=1:2
    plantP=p;
    if j==1, plantP.drag=0; plantP.tau=0; end
    s=tf('s'); G=1/(plantP.m*s^2+plantP.drag*s);
    if plantP.tau>0, G=G/(plantP.tau*s+1); end
    for k=1:numel(scales)
        c=controller_parameters(p.m,scales(k));
        % C_y acts on measured output; C_r acts on reference (no kick).
        Cy=pid(c.kp,c.ki,c.kv,c.Tf); Cr=pid(c.kp,c.ki);
        % Reduce common algebraic factors before pole/step evaluation.
        Tr=minreal(Cr*feedback(G,Cy),1e-7);
        internalPoles = pole(feedback(G*Cy,1));
        assert(all(real(internalPoles)<0),'Unstable linear design.');
        y=simulate_vertical(plantP,c,h,stop);
        zTF=lsim(Tr,y.r_m,y.t_s,'zoh');
        assert(max(abs(zTF-y.z_m))<1e-5);
        records(end+1,:)=[j scales(k) c.kp c.ki c.kv max(real(internalPoles)) ...
            100*max(0,max(y.z_m)-1) max(abs(y.uc_N))]; %#ok<SAGROW>
        if k==1, heights=zeros(height(y),3); end
        heights(:,k)=y.z_m;
        writetable(y,fullfile(result_dir,sprintf('day13_plant%d_scale%g.csv',j,scales(k))));
    end
    names={'Ideal plant','Refined linear plant'};
    trace_plot(y.t_s,[y.r_m heights],{'Reference','0.75 scale','1.00 scale','1.35 scale'}, ...
        'Altitude (m)',['Day 13 | ' names{j}],fullfile(figure_dir,sprintf('day13_plant%d.png',j)));
end
designs=array2table(records,'VariableNames',{'plant_id','scale','Kp','Ki','Kd', ...
    'rightmost_pole_per_s','overshoot_pct','peak_request_N'});
disp(designs); writetable(designs,fullfile(result_dir,'day13_gain_record.csv'));
