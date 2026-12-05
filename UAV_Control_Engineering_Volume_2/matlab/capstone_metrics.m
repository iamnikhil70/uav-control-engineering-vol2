function m = capstone_metrics(y,clean)
% Day 14 only. Sample-based thresholds; NaN means unresolved in this window.
t = y.t_s; z = y.z_m; track = t>=1 & t<12;
tt = t(track)-1; zz = z(track);  % reference step is exactly +1 m
t10 = first(tt,zz>=0.1); t90 = first(tt,zz>=0.9);
rise = t90-t10;
settle = stay(tt,abs(1-zz)<=0.02,1);
overshoot = 100*max(0,max(zz)-1);
preError = mean(y.e_m(t>=11 & t<12));
finalError = mean(y.e_m(t>=29));
delta = z-clean.z_m; post = t>=16;
peakLoad = max(abs(delta(t>=12)));
recover = stay(t(post)-16,abs(delta(post))<=0.02,1);
satTime = sum(diff(t).*double(y.clipped(1:end-1)));
m = table(rise,settle,overshoot,preError,finalError,max(abs(y.uc_N)), ...
    max(abs(y.ul_N)),max(abs(y.u_N)),max(y.T_N),satTime,peakLoad,recover, ...
    'VariableNames',{'rise_s','settle_s','overshoot_pct','pre_error_m', ...
    'final_error_m','peak_request_N','peak_limited_N','peak_actual_delta_N', ...
    'peak_total_N','sat_s','load_peak_m','recovery_s'});
end
function value = first(t,mask)
idx = find(mask,1); value = NaN;
if ~isempty(idx), value=t(idx); end
end
function value = stay(t,inside,dwell)
lastBad = find(~inside,1,'last');
if isempty(lastBad), idx = 1; else, idx = lastBad+1; end
value = NaN;
if idx<=numel(t) && t(end)-t(idx)>=dwell, value=t(idx); end
end
