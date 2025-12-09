% analyse fatigue kinarm cluster stats location
% version 1
% 24/09/24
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
    PATH_SCRIPT = [PATH_MAIN '/scripts_ana/'];addpath(PATH_SCRIPT);
end

addpath(genpath(PATH_SCRIPT));
% paths for kinarm
PATH_KINARM = [PATH_SOFT 'ReadC3D_3.1.2/'];
addpath(genpath(PATH_KINARM));
addpath(genpath([PATH_SOFT 'permutest.m/']));
addpath(genpath([PATH_SOFT 'cbrewer/']));

vis = 0;
%% Prep stats
% Load Order sheet
[X,TXT,RAW] = xlsread("/Users/catharinazich/Library/CloudStorage/OneDrive-Nexus365/Kinarm Fatigue - Adrian/Participants/Order sheet.xlsx");

%%
cd(PATH_DATA);
subj = dir('S*'); % get all subject folders in directiory
subj([5 24]) = []; % excluded subjects
time_window = 1;

for s = 1:length(subj)
    % loop through subjects
    PATH_SUBJ = [PATH_DATA subj(s).name '/'];
    cd(PATH_SUBJ)

    clear file_kin stat_*
    
    file_kin(1) = dir('*Kin*_Base*.kinarm');
    file_kin(2) = dir('*Kin*_5.kinarm');
    file_kin(3) = dir('*Kin*_50.kinarm');
    file_kin(4) = dir('*Kin*_75.kinarm');
    
    %%
    for f = 1:length(file_kin)
        % KIN: load corresponding data
        KIN = zip_load([PATH_SUBJ file_kin(f).name]);

        % KIN: add Hand velocity and acceleration calculated from Hand x,y position
        KIN = util_KINARM_add_hand_from_xy(KIN);

        if time_window == 1
            time_samples = [1:length(KIN.c3d.Right_HandX)];
        elseif time_window == 2
            time_samples = [1:round(length(KIN.c3d.Right_HandX)/2)];
        elseif time_window == 3
            time_samples = [1:round(length(KIN.c3d.Right_HandX)/3)];
        end

        XEDGES = [-0.5:0.02:0.5];
        YEDGES = [0:0.02:0.4];
        [Right_count(s,f,:,:), XEDGES,YEDGES] = histcounts2(KIN.c3d.Right_HandX(time_samples),KIN.c3d.Right_HandY(time_samples), XEDGES,YEDGES,'Normalization','pdf');
        [Left_count(s,f,:,:), XEDGES,YEDGES] = histcounts2(KIN.c3d.Left_HandX(time_samples),KIN.c3d.Left_HandY(time_samples), XEDGES,YEDGES,'Normalization','pdf');
        
        if vis
            figure;
            subplot(1,2,1);hold on;
            imagesc(XEDGES, YEDGES, Right_count');
            plot(KIN.c3d.Right_HandX,KIN.c3d.Right_HandY,'k');
            axis equal
            colormap(flip(hot));colorbar('Location','SouthOutside');

            subplot(1,2,2);hold on;
            imagesc(XEDGES, YEDGES, Left_count');
            plot(KIN.c3d.Left_HandX,KIN.c3d.Left_HandY,'k');
            axis equal
            colormap(flip(hot));colorbar('Location','SouthOutside');
        end
        
    end % f - files
end % s - subj

%% Grand average plot
tit_cond = {'Baseline','5%','50%','75%'};
figure('units','normalized','outerposition',[0 0 1 1]);
for f = 2:4
    subplot(2,4,f);hold on;
    imagesc(XEDGES, YEDGES, squeeze(mean(Right_count(:,f,:,:),1))');
    colormap(flip(hot));colorbar('Location','SouthOutside');clim([0 27]);
    xlim([-0.5 0.5]);ylim([0 0.4]);axis square;
    xticks([-0.5:0.25:0.5]);yticks([0:0.1:0.4]);
    plot([-0.25 -0.25],[0 0.4],'k:');plot([0 0],[0 0.4],'k:');plot([0.25 0.25],[0 0.4],'k:');
    plot([-0.5 0.5],[0.1 0.1],'k:');plot([-0.5 0.5],[0.2 0.2],'k:');plot([-0.5 0.5],[0.3 0.3],'k:');
    title(['Right Hand ',tit_cond{f}]);xlabel('x position');ylabel('y position');

    subplot(2,4,4+f);hold on;
    imagesc(XEDGES, YEDGES,squeeze(mean(Left_count(:,f,:,:),1))');
    colormap(flip(hot));colorbar('Location','SouthOutside');clim([0 27]);
    xlim([-0.5 0.5]);ylim([0 0.4]);axis square;
    xticks([-0.5:0.25:0.5]);yticks([0:0.1:0.4]);
    plot([-0.25 -0.25],[0 0.4],'k:');plot([0 0],[0 0.4],'k:');plot([0.25 0.25],[0 0.4],'k:');
    plot([-0.5 0.5],[0.1 0.1],'k:');plot([-0.5 0.5],[0.2 0.2],'k:');plot([-0.5 0.5],[0.3 0.3],'k:');
    title(['Left Hand ',tit_cond{f}]);xlabel('x position');ylabel('y position');
end
keyboard;
%% Stats
cond_1_idx = 3;
cond_2_idx = 4;
sb_idx = [0 3];
tit_hand = {'Right Hand ','Left Hand '};

figure('units','normalized','outerposition',[0 0 1 1]);
for h = 1:2
    if h==1
        cond_1_stats = squeeze(Right_count(:,cond_1_idx,:,:));
        cond_2_stats = squeeze(Right_count(:,cond_2_idx,:,:));
    else
        cond_1_stats = squeeze(Left_count(:,cond_1_idx,:,:));
        cond_2_stats = squeeze(Left_count(:,cond_2_idx,:,:));
    end
    cond_1_stats = permute(cond_1_stats,[2 3 1]);
    cond_2_stats = permute(cond_2_stats,[2 3 1]);

    [clusters, p_values, t_sums, permutation_distribution] = permutest(cond_1_stats,cond_2_stats,1,0.01,5000,1,[]);
    stats = zeros(size(cond_1_stats(:,:,1)));

    for c = 1:length(clusters)
        if length(clusters{c})>1
            [clu_x,clu_y] = ind2sub(size(cond_1_stats(:,:,1)),clusters{c});
            stats(clu_x,clu_y) = 1;
        end
    end
    
    if h==2
        stats = zeros(size(cond_1_stats(:,:,1)));
    end

    sb1 = subplot(2,3,sb_idx(h)+1);
    imagesc(XEDGES, YEDGES, mean(cond_1_stats,3)');
    set(gca,'YDir','normal');
    xlim([-0.5 0.5]);ylim([0 0.4]);axis square;yticks([0 0.2 0.4]);
    colormap(sb1,flip(hot));colorbar('Location','SouthOutside');clim([0 30]);
    title([tit_hand{h},tit_cond{cond_1_idx}]);xlabel('x position');ylabel('y position');

    sb2 = subplot(2,3,sb_idx(h)+2);
    imagesc(XEDGES, YEDGES, mean(cond_2_stats,3)');
    set(gca,'YDir','normal');
    xlim([-0.5 0.5]);ylim([0 0.4]);axis square;yticks([0 0.2 0.4]);
    colormap(sb2,flip(hot));colorbar('Location','SouthOutside');clim([0 30]);
    title([tit_hand{h},tit_cond{cond_2_idx}]);xlabel('x position');ylabel('y position');

    sb3 = subplot(2,3,sb_idx(h)+3);hold on;
    %imagesc(XEDGES, YEDGES, mean(cond_1_stats,3)'-mean(cond_2_stats,3)');
    imagesc(mean(cond_1_stats,3)'-mean(cond_2_stats,3)');
    set(gca,'YDir','normal');axis tight;
    xlim([1 50]);ylim([1 20]);
    axis square;
    cmap = cbrewer('div', 'RdBu', 100, 'pchip')
    colormap(sb3,flip(cmap));c=colorbar('Location','SouthOutside');
    clim([max(abs(c.Limits))*-1 max(abs(c.Limits))]);
    [contour_c,contour_h] = contour(stats',1,'k','Linewidth',2);
    title([tit_hand{h},tit_cond{cond_1_idx},' - ',tit_cond{cond_2_idx}]);xlabel('x position');ylabel('y position');
    yticks([1 10.5 20]);yticklabels({'0','0.2','0.4'});
    xticks([1 24.5 50]);xticklabels({'-0.5','0','0.5'});
end



