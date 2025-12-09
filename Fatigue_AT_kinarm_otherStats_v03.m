% extract fatigue kinarm data
% version 3
% 01/05/24
% add stats extraction to text file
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

%% Prep stats
% Load Order sheet
[X,TXT,RAW] = xlsread("/Users/catharinazich/Library/CloudStorage/OneDrive-Nexus365/Kinarm Fatigue - Adrian/Participants/Order sheet.xlsx");

time_window = 1;

cd(PATH_ANA);
fid = fopen( ['Kinarm_time_window_',num2str(time_window),'.csv'], 'w' );
fprintf( fid, strcat(repmat('%s,', 1, 48),'%s,%s\n'),'Subj','Order',...
    'Vel_R_hand_B','Vel_R_hand_5','Vel_R_hand_50','Vel_R_hand_75','Vel_L_hand_B','Vel_L_hand_5','Vel_L_hand_50','Vel_L_hand_75',...
    'Acc_R_hand_B','Acc_R_hand_5','Acc_R_hand_50','Acc_R_hand_75','Acc_L_hand_B','Acc_L_hand_5','Acc_L_hand_50','Acc_L_hand_75',...
    'Hit_R_hand_B','Hit_R_hand_5','Hit_R_hand_50','Hit_R_hand_75','Hit_L_hand_B','Hit_L_hand_5','Hit_L_hand_50','Hit_L_hand_75',...
    'Hit_R_half_B','Hit_R_half_5','Hit_R_half_50','Hit_R_half_75','Hit_L_half_B','Hit_L_half_5','Hit_L_half_50','Hit_L_half_75',...
    'Hit_R_half_R_hand_B','Hit_R_half_R_hand_5','Hit_R_half_R_hand_50','Hit_R_half_R_hand_75','Hit_R_half_L_hand_B','Hit_R_half_L_hand_5','Hit_R_half_L_hand_50','Hit_R_half_L_hand_75',...
    'Hit_L_half_R_hand_B','Hit_L_half_R_hand_5','Hit_L_half_R_hand_50','Hit_L_half_R_hand_75','Hit_L_half_L_hand_B','Hit_L_half_L_hand_5','Hit_L_half_L_hand_50','Hit_L_half_L_hand_75');

%%
cd(PATH_DATA);
subj = dir('S*'); % get all subject folders in directiory
subj([5 24]) = []; % excluded subjects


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

        % get hits
        [hit_sort,unique_ball_start_xpos,cmap] = util_KINARM_object_hit(KIN,0,PATH_SUBJ);
        
        % reduce time window if needed
        if time_window == 1
            time_samples = [1:length(KIN.c3d.Left_HandAcc)];
        elseif time_window == 2
            time_samples = [1:round(length(KIN.c3d.Left_HandAcc)/2)];
            hit_sort = hit_sort(1:15,:);
        elseif time_window == 3
            time_samples = [1:round(length(KIN.c3d.Left_HandAcc)/3)];
            hit_sort = hit_sort(1:10,:);
        end

        %%
        figure('units','normalized','outerposition',[0 0 1 1],'defaultAxesFontSize',14);
        cols = [166,97,26;1,133,113]./255;

        % ------- PLOT VELOCITY AND ACCELERATION FOR LEFT AND RIGHT HAND -------
        subplot(3,4,8);hold on;
        temp = [];
        temp{1} = KIN.c3d.Right_HandVel;
        temp{2} = KIN.c3d.Left_HandVel;
        cz_raincloud(temp,cols);yticks([]);
        xlabel('Velocity');
        title('Velocity');
        %stats
        stat_vel_R(f) = nanmedian(KIN.c3d.Right_HandVel(time_samples));
        stat_vel_L(f) = nanmedian(KIN.c3d.Left_HandVel(time_samples));

        subplot(3,4,7);hold on;
        temp = [];
        temp{1} = abs(KIN.c3d.Right_HandAcc);
        temp{2} = abs(KIN.c3d.Left_HandAcc);
        cz_raincloud(temp,cols);yticks([]);
        xlabel('Acceleration');
        title('Acceleration');
        %stats
        stat_acc_R(f) = nanmedian(abs(KIN.c3d.Right_HandAcc(time_samples)));
        stat_acc_L(f) = nanmedian(abs(KIN.c3d.Left_HandAcc(time_samples)));

        % ------- PLOT HITS/MISSES ACROSS SPACE -------
        subplot(3,4,[9 10]);hold on;
        imagesc(hit_sort);
        colormap(cmap);
        plot([(length(unique_ball_start_xpos)+1)/2 (length(unique_ball_start_xpos)+1)/2],[0 size(hit_sort,1)],'k','Linewidth',2);
        axis tight;set(gca, 'YDir','reverse');
        xlabel('x position of bin');ylabel('N of ball per bin');
        xticks([1:length(unique_ball_start_xpos)]);xticklabels(round(unique_ball_start_xpos,2));
        title('Ball hits/misses');

        % ------- PLOT HITS FOR LEFT & RIGHT SIDE OF SPACE -------
        subplot(3,4,11);hold on;
        temp_L_half = hit_sort(:,unique_ball_start_xpos<0); % Left side of space
        rectangle('Position',[0.8 0 0.4 sum(temp_L_half==2,'all')],'FaceColor',cols(2,:)); % Left hand
        rectangle('Position',[1.8 0 0.4 sum(temp_L_half==1,'all')],'FaceColor',cols(1,:)); % Right hand

        temp_R_half = hit_sort(:,unique_ball_start_xpos>0); % Right side of space
        rectangle('Position',[2.8 0 0.4 sum(temp_R_half==1,'all')],'FaceColor',cols(1,:)); % Right hand
        rectangle('Position',[3.8 0 0.4 sum(temp_R_half==2,'all')],'FaceColor',cols(2,:)); % Left hand

        xlim([0.5 4.5]);ylim([0 200]);
        xticks([1 2 3 4]);xticklabels({'Left Side - Left Hand','Left Side - Right Hand','Right Side - Right Hand','Right Side - Left Hand'})
        yticks([0:20:200]);grid on;
        title({'Ball hits per hand'});
        %stats
        stat_hit_R_hand(f) = sum(temp_L_half==1,'all')+sum(temp_R_half==1,'all');
        stat_hit_L_hand(f) = sum(temp_L_half==2,'all')+sum(temp_R_half==2,'all');
        stat_hit_R_half_R_hand(f) = sum(temp_R_half==1,'all');
        stat_hit_R_half_L_hand(f) = sum(temp_R_half==2,'all');
        stat_hit_L_half_R_hand(f) = sum(temp_L_half==1,'all');
        stat_hit_L_half_L_hand(f) = sum(temp_L_half==2,'all');

        % ------- PLOT MISSES FOR LEFT & RIGHT SIDE OF SPACE -------
        subplot(3,4,12);hold on;
        rectangle('Position',[0.8 0 0.4 sum(temp_L_half==0,'all')],'FaceColor',[0.5 0.5 0.5]);
        rectangle('Position',[1.8 0 0.4 sum(temp_R_half==0,'all')],'FaceColor',[0.5 0.5 0.5]);
        xlim([0.5 2.5]);
        xticks([1 2]);xticklabels({'Left Half','Right Half'});
        title('Total misses per half');
        ylim([0 100]);
        yticks([0:20:100]);
        grid on
        %stats
        stat_hit_R_half(f) = sum(temp_R_half~=0,'all');
        stat_hit_L_half(f) = sum(temp_L_half~=0,'all');
        stat_miss_R_half(f) = sum(temp_R_half==0,'all');
        stat_miss_L_half(f) = sum(temp_L_half==0,'all');

        % save figure
        parts = strsplit(file_kin(f).name,'.');
        %saveas(gcf,parts{1},'png');

        hit_sort_all(s,f,:,:) = hit_sort;
    end % f - files

    % write to csv
    subj_temp = strsplit(parts{1},{'S','_'});subj_temp = str2num(subj_temp{2});
    for o = 1:size(RAW,1)
        if strcmp(RAW{o,1},['S',num2str(subj_temp)])
            group = RAW{o,2};
        end
    end

    fprintf(fid, strcat(repmat('%d,', 1, 48),'%d,%d\n'),[subj_temp,group,stat_vel_R,stat_vel_L,stat_acc_R,stat_acc_L,...
        stat_hit_R_hand,stat_hit_L_hand,stat_hit_R_half,stat_hit_L_half,stat_hit_R_half_R_hand,stat_hit_R_half_L_hand,stat_hit_L_half_R_hand,stat_hit_L_half_L_hand]);
    close all    
    cd(PATH_ANA);
    save(['Kinarm_hits_time_window_',num2str(time_window),'.mat'],'hit_sort_all');
    
end % s - subj










