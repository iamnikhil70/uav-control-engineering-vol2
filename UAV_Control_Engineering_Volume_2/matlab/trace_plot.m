function trace_plot(t,lines,names,quantity,heading,file)
% One common time axis and one physical unit per panel/figure.
f = figure('Name',heading); plot(t,lines,'LineWidth',1.4);
grid on; xlabel('Time (s)'); ylabel(quantity); title(heading);
legend(names,'Location','best','Interpreter','none');
print(f,file,'-dpng','-r150');
end
