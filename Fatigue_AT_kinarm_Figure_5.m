% figures manuscript for fatigue project
% AT figure 2 (Manuscript figure 5)
% version 1
% 09/10/24
% Catharina Zich
% University of Oxford
% catharina.zich@ndcn.ox.ac.uk

%close all;
clear all; clc;

if ispc
    PSYCHTOOLBOX_PATH='C:\Users\yqv951_admin\Desktop\Software\Psychtoolbox\';
    PATH_MAIN = 'C:\Users\yqv951_admin\Desktop\Fatigue\';
    PATH_SCRIPT = [PATH_MAIN 'scripts\'];addpath(PATH_SCRIPT);
elseif ismac
    PATH_SOFT = '/Users/catharinazich/Desktop/Software/';
    PATH_MAIN = '/Users/catharinazich/Desktop/OX_FatigueKinarm/';
    PATH_DATA = '/Users/catharinazich/Library/CloudStorage/OneDrive-SharedLibraries-Nexus365/Neuroscience - CZich - Fatigue Data - Fatigue Data/Rawdata/Study/';
    PATH_ANA = '/Users/catharinazich/Library/CloudStorage/OneDrive-SharedLibraries-Nexus365/Neuroscience - CZich - Fatigue Data - Fatigue Data/Ana/'; mkdir(PATH_ANA);
    PATH_FIG = '/Users/catharinazich/Library/CloudStorage/OneDrive-SharedLibraries-Nexus365/Neuroscience - CZich - Fatigue Data - Fatigue Data/Figures/'; 
    PATH_SCRIPT = [PATH_MAIN '/scripts_ana/'];addpath(PATH_SCRIPT);
end

addpath(genpath(PATH_SCRIPT));
% paths for kinarm
PATH_KINARM = [PATH_SOFT 'ReadC3D_3.1.2/'];
addpath(genpath(PATH_KINARM));
addpath(genpath([PATH_SOFT 'permutest.m/']));
addpath(genpath([PATH_SOFT 'cbrewer/']));
addpath(genpath([PATH_SOFT 'csvimport/']));

cmap = [1 0.25 0.4;0.7490 0.6745 0.2000; 0.3020 0.3020 0.9020];
x_tits = {'5%','50%','75%'};
%%
cd(PATH_ANA);
f1 = figure('units','normalized','outerposition',[0 0 0.7 0.6],'DefaultAxesFontSize',16);

% var 1
[R_5 R_50 R_75 L_5 L_50 L_75] = csvimport('Kinarm_time_window_1.csv', 'columns', {'Vel_R_hand_5', 'Vel_R_hand_50', 'Vel_R_hand_75','Vel_L_hand_5', 'Vel_L_hand_50', 'Vel_L_hand_75'});
clear dat_figure
dat_figure(:,:,1) = [R_5 R_50 R_75];
dat_figure(:,:,2) = [L_5 L_50 L_75];

ldg.title = 'Hand';
ldg.items = {'Right','Left'};
ldg.loc = 'NorthWest';

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,15,1,cmap,x_tits,'Velocity (cm/s)',ldg);

sb_1.YLim = ([2.15 2.7]*10^-4);
annotation('line',[0.215 0.35],[0.93 0.78],'LineStyle','--');
annotation('line',[0.215 0.35],[0.59 0.717],'LineStyle','--');


% var 2
[R_5 R_50 R_75 L_5 L_50 L_75] = csvimport('Kinarm_time_window_1.csv', 'columns', {'Acc_R_hand_5', 'Acc_R_hand_50', 'Acc_R_hand_75','Acc_L_hand_5', 'Acc_L_hand_50', 'Acc_L_hand_75'});
clear dat_figure
dat_figure(:,:,1) = [R_5 R_50 R_75];
dat_figure(:,:,2) = [L_5 L_50 L_75];

ldg.title = 'Hand';
ldg.items = {'Right','Left'};
ldg.loc = 'NorthWest';

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,15,2,cmap,x_tits,'Acceleration (cm/s^{2})',ldg);

sb_1.YLim = ([6.2 7.4]*10^-6);
annotation('line',[0.215 0.35],[0.453 0.37],'LineStyle','--');
annotation('line',[0.215 0.35],[0.115 0.2],'LineStyle','--');

annotation('textbox',[0.05 0.98 0.02 0.02],'String','a','Fontsize',22,'FontWeight','bold','Linestyle','none');
annotation('textbox',[0.05 0.5 0.02 0.02],'String','b','Fontsize',22,'FontWeight','bold','Linestyle','none');
print([PATH_FIG 'Fig_5ab_AT'],'-dtiff');

%%
cd(PATH_ANA);
f1 = figure('units','normalized','outerposition',[0 0 0.7 0.6],'DefaultAxesFontSize',16);

% var 1
[flex_5 flex_50 flex_75 ex_5 ex_50 ex_75] = csvimport('EMG_Fat_AT.csv', 'columns', {'R_flex_Fat_5', 'R_flex_Fat_50', 'R_flex_Fat_75','R_ex_Fat_5','R_ex_Fat_50','R_ex_Fat_75'});
clear dat_figure
dat_figure(:,:,1) = [flex_5 flex_50 flex_75];
dat_figure(:,:,2) = [ex_5 ex_50 ex_75];
dat_figure(20,:,:) = [];

ldg.title = 'Muscle Group';
ldg.items = {'FCR','ECR'};
ldg.loc = 'SouthWest';

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,15,2,cmap,x_tits,'EMG activity (mV)',ldg);
sb_1.YLim = ([4 25]);
subplot(sb_1);
plot([1.1 1.9],[23 23],'k');scatter(1.5,23,'ko','MarkerFaceColor','w');
plot([1.1 2.9],[24 24],'k');scatter(2,24,'k*');

annotation('line',[0.215 0.35],[0.453 0.25],'LineStyle','--');
annotation('line',[0.215 0.35],[0.115 0.14],'LineStyle','--');

annotation('textbox',[0.05 0.5 0.02 0.02],'String','c','Fontsize',22,'FontWeight','bold','Linestyle','none');
print([PATH_FIG 'Fig_5c_AT'],'-dtiff');

