function y = simulate_vertical(p,c,events,stop)
% Continuous model, with held inputs and a fresh ode45 solve at each edge.
% x = [altitude; velocity; lag thrust increment; integral force; filtered altitude].
assert(p.m>0 && p.tau>=0 && p.drag>=0 && c.Tf>0 && p.dt>0);
assert(events(1,1)==0 && all(diff([events(:,1);stop])>0));
assert(all(abs([events(:,1);stop]/p.dt-round([events(:,1);stop]/p.dt))<1e-8), ...
    'For these labs place all input events on the output grid.');
hover = p.m*p.g; lo = p.Tmin-hover; hi = p.Tmax-hover;
assert(~p.limit || (lo<=0 && hi>=0 && p.u0>=lo && p.u0<=hi), ...
    'The chosen hover and initial thrust must be feasible.');
t = (0:round(stop/p.dt))'*p.dt;
X = zeros(numel(t),5); input = zeros(numel(t),3);
x0 = [p.z0;p.v0;p.u0;0;p.z0];
opts = odeset('RelTol',p.relTol,'AbsTol',p.absTol,'MaxStep',p.maxStep);
edge = round([events(:,1);stop]/p.dt)+1;
for j = 1:size(events,1)
    idx = edge(j):edge(j+1); holdValues = events(j,2:4);
    sol = ode45(@(~,x) rhs(x,holdValues),[t(idx(1)) t(idx(end))],x0,opts);
    X(idx,:) = deval(sol,t(idx)).';
    input(idx,:) = repmat(holdValues,numel(idx),1);
    x0 = X(idx(end),:).';
end
z = X(:,1); v = X(:,2); integral = X(:,4); q = X(:,5);
r = input(:,1); d = input(:,2); ff = input(:,3); e = r-z;
raw = ff+c.kp*e+integral-c.kv*(z-q)/c.Tf;
limited = raw;
if p.limit, limited = min(hi,max(lo,raw)); end
u = X(:,3);
if p.tau==0, u = limited; end
total = hover+u;
clipped = abs(raw-limited)>1e-9;
y = table(t,r,d,ff,z,v,e,integral,q,raw,limited,u,total,clipped, ...
    'VariableNames',{'t_s','r_m','d_N','ff_N','z_m','v_mps','e_m','I_N', ...
    'q_m','uc_N','ul_N','u_N','T_N','clipped'});
    function dx = rhs(x,h)
        error_m = h(1)-x(1);
        request = h(3)+c.kp*error_m+x(4)-c.kv*(x(1)-x(5))/c.Tf;
        target = request;
        if p.limit, target = min(hi,max(lo,request)); end
        thrust = target; du = 0;
        if p.tau>0
            thrust = x(3); du = (target-thrust)/p.tau;
        end
        dx = [x(2); (thrust+h(2)-p.drag*x(2))/p.m; du; ...
            c.ki*error_m+c.kaw*(target-request); (x(1)-x(5))/c.Tf];
    end
end
