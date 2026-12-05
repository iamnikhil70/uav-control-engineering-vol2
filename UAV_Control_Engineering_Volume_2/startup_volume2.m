% Start in the extracted project root. Safe to rerun between labs.
project_root = fileparts(mfilename('fullpath'));
addpath(project_root,fullfile(project_root,'config'),fullfile(project_root,'matlab'), ...
    fullfile(project_root,'simulink'),fullfile(project_root,'simulink','models'), ...
    fullfile(project_root,'experiments'));
figure_dir = fullfile(project_root,'figures','student');
result_dir = fullfile(project_root,'results','student');
if ~isfolder(result_dir), mkdir(result_dir); end
if ~isfolder(figure_dir), mkdir(figure_dir); end
fprintf('Volume 2 | MATLAB %s | %s\n',version,project_root);
ver
