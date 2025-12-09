% figures manuscript for fatigue project
% AT figure 1 (Manuscript figure 4)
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


figure('units','normalized','outerposition',[0 0 1 1],'DefaultAxesFontSize',16);
%% AT Hits
cd(PATH_ANA);
time_window = 1;
load(['Kinarm_hits_time_window_',num2str(time_window),'.mat']);
load('unique_ball_start_xpos.mat');

cmap = [1 0.25 0.4;0.7490 0.6745 0.2000; 0.3020 0.3020 0.9020];
subplot(2,3,1);hold on;
for i = 1:16
    plot([i i],[0 100],'k:');
end

for i = 2:4
    hit_sort_temp = hit_sort_all==1;
    hit_sort_temp = hit_sort_temp*100;
    xconf = [1:size(hit_sort_temp,4) flip(1:size(hit_sort_temp,4))];
    yconf = [squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))+std(squeeze(mean(hit_sort_temp(:,i,:,:),3)))';flip(squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))-std(squeeze(mean(hit_sort_temp(:,i,:,:),[3])))')]';
    fill(xconf,yconf,cmap(i-1,:),'EdgeColor','none','FaceAlpha',0.2);
    p(i) = plot(squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))','color',cmap(i-1,:),'Linewidth',2);
end
for i = 2:4
    hit_sort_temp = hit_sort_all==2;
    hit_sort_temp = hit_sort_temp*100;
    xconf = [1:size(hit_sort_temp,4) flip(1:size(hit_sort_temp,4))];
    yconf = [squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))+std(squeeze(mean(hit_sort_temp(:,i,:,:),3)))';flip(squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))-std(squeeze(mean(hit_sort_temp(:,i,:,:),[3])))')]';
    fill(xconf,yconf,cmap(i-1,:),'EdgeColor','none','FaceAlpha',0.2);
    plot(squeeze(mean(hit_sort_temp(:,i,:,:),[1 3]))','color',cmap(i-1,:),'Linewidth',2);
end
xlim([1 16]);
xlabel('x position of bin');ylabel('Ball hit (%)');
xticks([1:length(unique_ball_start_xpos)]);
xticklabels(round(unique_ball_start_xpos,2));

l = legend([p(2) p(3) p(4)],{'5%','50%','75%'},'Position',[0.285 0.7 0.01 0.01],'Fontsize',12);
title(l,'Force level in FT');
ylim([0 100]);

%% AT Space covered

cd(PATH_ANA);
time_window = 1;
load('AT_kinarm_2DclusterStats_time_window_1.mat')
tit_cond = {'Baseline','5%','50%','75%'};

subplot(2,3,3);hold on;
imagesc(XEDGES, YEDGES, squeeze(mean(Right_count(:,2:4,:,:),[1 2]))');

colormap(flip(hot));
c=colorbar('Position',[0.738 0.67 0.01 0.17]);
c.Label.String = 'Probability (pdf)';
clim([0 27]);

axis square;
xlim([-0.5 0.5]);ylim([0 0.4]);
xticks([-0.5:0.25:0.5]);yticks([0:0.1:0.4]);
plot([-0.25 -0.25],[0 0.4],'k:');plot([0 0],[0 0.4],'k:');plot([0.25 0.25],[0 0.4],'k:');
plot([-0.5 0.5],[0.1 0.1],'k:');plot([-0.5 0.5],[0.2 0.2],'k:');plot([-0.5 0.5],[0.3 0.3],'k:');
xlabel('x position');ylabel('y position');


subplot(2,3,2);hold on;
imagesc(XEDGES, YEDGES,squeeze(mean(Left_count(:,2:4,:,:),[1 2]))');

colormap(flip(hot));
c=colorbar('Position',[0.567 0.67 0.01 0.17]);
c.Label.String = 'Probability (pdf)';
clim([0 27]);

axis square;
xlim([-0.5 0.5]);ylim([0 0.4]);
xticks([-0.5:0.25:0.5]);yticks([0:0.1:0.4]);
plot([-0.25 -0.25],[0 0.4],'k:');plot([0 0],[0 0.4],'k:');plot([0.25 0.25],[0 0.4],'k:');
plot([-0.5 0.5],[0.1 0.1],'k:');plot([-0.5 0.5],[0.2 0.2],'k:');plot([-0.5 0.5],[0.3 0.3],'k:');
xlabel('x position');ylabel('y position');


%%
annotation('textbox',[0.09 0.95 0.02 0.02],'String','a','Fontsize',30,'FontWeight','bold','Linestyle','none')
annotation('textbox',[0.38 0.95 0.02 0.02],'String','b','Fontsize',30,'FontWeight','bold','Linestyle','none')

print([PATH_FIG 'Fig_4_AT'],'-dtiff');
