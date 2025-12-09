% figures manuscript for fatigue project
% FT figure 1,2 (Manuscript figure 2,3)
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
    PATH_QUEST = '/Users/catharinazich/Library/CloudStorage/OneDrive-SharedLibraries-Nexus365/Neuroscience - CZich - Fatigue Data - Fatigue Data/Questionnaires/';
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
f1 = figure('units','normalized','outerposition',[0 0 0.7 0.6],'DefaultAxesFontSize',16);
cd(PATH_ANA);

% var 1
[dat_5 dat_50 dat_75] = csvimport('Force_Fat.csv', 'columns', {'Fat_5', 'Fat_50', 'Fat_75'});
clear dat-figure
dat_figure = [dat_5 dat_50 dat_75];

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,25,1,cmap,x_tits,{'Slope of Force (kgf)','accross contractions'});

sb_1.YLim = ([-3 0.5]);
subplot(sb_1)
plot([1.1 1.9],[0.1 0.1],'k');scatter(1.45,0.1,'k*');scatter(1.55,0.1,'k*');
plot([2.1 2.9],[0.1 0.1],'k');scatter(2.45,0.1,'k*');scatter(2.55,0.1,'k*');
plot([1.1 2.9],[0.3 0.3],'k');scatter(2,0.3,'k*');scatter(1.9,0.3,'k*');scatter(2.1,0.3,'k*');

annotation('line',[0.215 0.35],[0.93 0.83],'LineStyle','--');
annotation('line',[0.215 0.35],[0.59 0.733],'LineStyle','--');

% var 2
[flex_5 flex_50 flex_75 ex_5 ex_50 ex_75] = csvimport('EMG_Fat.csv', 'columns', {'R_flex_Fat_5', 'R_flex_Fat_50', 'R_flex_Fat_75','R_ex_Fat_5','R_ex_Fat_50','R_ex_Fat_75'});
clear dat_figure
dat_figure(:,:,1) = [flex_5 flex_50 flex_75];
dat_figure(:,:,2) = [ex_5 ex_50 ex_75];

ldg.title = 'Muscle Group';
ldg.items = {'FCR','ECR'};
ldg.loc = 'SouthWest';

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,25,2,cmap,x_tits,{'Slope of EMG activity (mV)','accross contractions'},ldg);

sb_1.YLim = ([-1500 300]);
subplot(sb_1);
plot([1.1 2.9],[200 200],'k');scatter(2,200,'k*');
plot([3.4 3.4],[-1050 -450],'k');scatter(3.4,-750,'k*');scatter(3.4,-700,'k*');scatter(3.4,-800,'k*');

annotation('line',[0.215 0.35],[0.453 0.352],'LineStyle','--');
annotation('line',[0.215 0.35],[0.115 0.263],'LineStyle','--');


annotation('textbox',[0.05 0.98 0.02 0.02],'String','a','Fontsize',22,'FontWeight','bold','Linestyle','none');
annotation('textbox',[0.05 0.5 0.02 0.02],'String','b','Fontsize',22,'FontWeight','bold','Linestyle','none');
print([PATH_FIG 'Fig_2_FT'],'-dtiff');
%%
f1 = figure('units','normalized','outerposition',[0 0 0.7 0.6],'DefaultAxesFontSize',16);
cd(PATH_ANA);

% var 1
[dat_5 dat_50 dat_75] = csvimport('Force_Fat.csv', 'columns', {'MVC_1_5', 'MVC_1_50', 'MVC_1_75'});
clear dat_figure
dat_figure = [dat_5 dat_50 dat_75];

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,[],1,cmap,x_tits,'MVC (kgf)');

sb_1.YLim = ([35 59]);
subplot(sb_1);
plot([1.1 1.9],[56 56],'k');scatter(1.5,56,'k*');scatter(1.4,56,'k*');scatter(1.6,56,'k*');
plot([1.1 2.9],[57 57],'k');scatter(2,57,'k*');scatter(1.9,57,'k*');scatter(2.1,57,'k*');

annotation('line',[0.215 0.35],[0.93 0.787],'LineStyle','--');
annotation('line',[0.215 0.35],[0.59 0.707],'LineStyle','--');


% var 2
cd(PATH_QUEST)
[dat_5 dat_50 dat_75] = csvimport('BORG_ana.csv', 'columns', {'Borg_5', 'Borg_50', 'Borg_75'});
dat_figure = [dat_5 dat_50 dat_75];

[sb_1,sb_2] = util_Fatigue_Fig_layout(dat_figure,20,2,cmap,x_tits,'BORG CR10');
sb_1.YLim = ([1.8 5.3]);
subplot(sb_1);
plot([1.1 1.9],[4.95 4.95],'k');scatter(1.5,4.95,'ko','MarkerFaceColor','w');
plot([2.1 2.9],[4.95 4.95],'k');scatter(2.5,4.95,'k*');
plot([1.1 2.9],[5.1 5.1],'k');scatter(2,5.1,'k*');scatter(1.9,5.1,'k*');scatter(2.1,5.1,'k*');

annotation('line',[0.215 0.35],[0.453 0.262],'LineStyle','--');
annotation('line',[0.215 0.35],[0.115 0.16],'LineStyle','--');

annotation('textbox',[0.05 0.98 0.02 0.02],'String','a','Fontsize',22,'FontWeight','bold','Linestyle','none');
annotation('textbox',[0.05 0.5 0.02 0.02],'String','b','Fontsize',22,'FontWeight','bold','Linestyle','none');
print([PATH_FIG 'Fig_3_FT'],'-dtiff');
