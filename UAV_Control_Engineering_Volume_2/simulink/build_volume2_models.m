function build_volume2_models(days)
% Generate independent daily models. No existing or open model is replaced.
% Run startup_volume2 first. Each saved model has its own parameter workspace.
if nargin==0, days=8:14; end
folder=fullfile(fileparts(mfilename('fullpath')),'models');
load_system('simulink');
for day=days
    name=sprintf('v2_day%02d',day); file=fullfile(folder,[name '.slx']);
    if isfile(file) || bdIsLoaded(name)
        fprintf('Skipped existing or open model %s\n',name); continue
    end
    [p,c,h,stop]=volume2_case(day); new_system(name);
    try
        mw=get_param(name,'ModelWorkspace');
        assignin(mw,'p',p); assignin(mw,'c',c);
        assignin(mw,'events',h);
        set_param(name,'SolverType','Variable-step','Solver','ode45','StopTime',num2str(stop), ...
            'MaxStep','0.01','RelTol','1e-8','AbsTol','1e-10','ReturnWorkspaceOutputs','on');
        make_circuit(name,day,p,h);
        Simulink.BlockDiagram.arrangeSystem(name);
        save_system(name,file);
    catch problem
        close_system(name,0); rethrow(problem);
    end
    close_system(name,0); fprintf('Wrote %s\n',file);
end
end

function make_circuit(model,day,p,h)
% Assemble the physical loops using scalar blocks and named, logged signals.
ref=source('Reference',2); loadForce=source('Load',3); ff=source('Feed',4);
z=block('Continuous/Integrator','Altitude','InitialCondition','p.z0');
v=block('Continuous/Integrator','Velocity','InitialCondition','p.v0');
link(v,z,1);
if day<=10
    raw=ff;
else
    e=summer('Error','+-',{ref,z});
    prop=gain('Proportion','c.kp',e);
    if day==12
        raw=summer('Request','++',{ff,prop});
    else
        I=block('Continuous/Integrator','IntegralForce','InitialCondition','0');
        q=block('Continuous/Integrator','FilteredAltitude','InitialCondition','p.z0');
        difference=summer('FilterError','+-',{z,q});
        slope=gain('FilteredSlope','1/c.Tf',difference); link(slope,q,1);
        der=gain('DerivativeForce','c.kv',slope);
        raw=summer('Request','+++-',{ff,prop,I,der});
        logsignal(I,'I_N');
        if day==13
            % Same measured trajectory in all three controller evaluations.
            pid1=block('Continuous/PID Controller','PID_on_error','P','c.kp', ...
                'I','c.ki','D','c.kv','N','1/c.Tf','Form','Parallel');
            link(e,pid1,1); logsignal(pid1,'uc_on_error_N');
            pid2=block('Continuous/PID Controller (2DOF)','PID_on_measurement', ...
                'P','c.kp','I','c.ki','D','c.kv','N','1/c.Tf', ...
                'b','1','c','0','Form','Parallel');
            link(ref,pid2,1); link(z,pid2,2); logsignal(pid2,'uc_2dof_N');
        end
    end
end
limited=raw;
if p.limit
    limited=block('Discontinuities/Saturation','ForceLimit', ...
        'LowerLimit','p.Tmin-p.m*p.g','UpperLimit','p.Tmax-p.m*p.g');
    link(raw,limited,1);
end
if ismember(day,[11 13 14])
    mismatch=summer('MissedForce','+-',{limited,raw});
    correction=gain('BackCalculation','c.kaw',mismatch);
    drive=gain('IntegralDrive','c.ki',e);
    iRate=summer('IntegralRate','++',{drive,correction}); link(iRate,I,1);
end
actual=limited;
if p.tau>0
    actual=block('Continuous/Integrator','ActualIncrement','InitialCondition','p.u0');
    lagError=summer('ActuatorError','+-',{limited,actual});
    lagRate=gain('ThrustRate','(p.tau>0)/(p.tau+(p.tau==0))',lagError); link(lagRate,actual,1);
    % At tau=0 the idle integrator is frozen and the direct path is selected.
    choice=block('Sources/Constant','TimeConstant','Value','p.tau');
    output=block('Signal Routing/Switch','ActuatorOutput','Criteria','u2 > Threshold','Threshold','0');
    link(actual,output,1); link(choice,output,2); link(limited,output,3); actual=output;
end
drag=gain('Drag','p.drag',v);
net=summer('NetForce','++-',{actual,loadForce,drag});
acc=gain('Acceleration','1/p.m',net); link(acc,v,1);
weight=block('Sources/Constant','Weight','Value','p.m*p.g');
total=summer('TotalThrust','++',{weight,actual});
logsignal(ref,'r_m'); logsignal(loadForce,'d_N'); logsignal(z,'z_m'); logsignal(v,'v_mps');
logsignal(raw,'uc_N'); logsignal(limited,'ul_N'); logsignal(actual,'u_N'); logsignal(total,'T_N');

    function id=source(id,column)
        % Include every event, even where the default jump is zero. The
        % model workspace can then override event levels without rebuilding.
        start=block('Sources/Constant',[id 'Start'],'Value',sprintf('events(1,%d)',column));
        inputs={start};
        for j=2:size(h,1)
            st=block('Sources/Step',sprintf('%sStep%d',id,j));
            dp=get_param([model '/' st],'DialogParameters');
            if isfield(dp,'InitialValue'), a='InitialValue'; b='FinalValue';
            else, a='Before'; b='After'; end
            set_param([model '/' st],'Time',sprintf('events(%d,1)',j),a,'0', ...
                b,sprintf('events(%d,%d)-events(%d,%d)',j,column,j-1,column),'SampleTime','0');
            inputs{end+1}=st; %#ok<AGROW>
        end
        id=summer(id,repmat('+',1,numel(inputs)),inputs);
    end
    function id=block(library,id,varargin)
        add_block(['simulink/' library],[model '/' id],varargin{:});
    end
    function link(from,to,port)
        add_line(model,[from '/1'],sprintf('%s/%d',to,port),'autorouting','on');
    end
    function id=gain(id,factor,from)
        block('Math Operations/Gain',id,'Gain',factor); link(from,id,1);
    end
    function id=summer(id,signs,inputs)
        block('Math Operations/Sum',id,'Inputs',signs);
        for n=1:numel(inputs), link(inputs{n},id,n); end
    end
    function logsignal(from,var)
        id=block('Sinks/To Workspace',['log_' var],'VariableName',var, ...
            'SaveFormat','Timeseries','MaxDataPoints','inf','Decimation','1','SampleTime','-1');
        link(from,id,1);
    end
end
