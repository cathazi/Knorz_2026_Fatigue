% extract fatigue force gripper data during fatigue task
% version 3
% 29/04/24
% add stats extraction to text file
% Catharina Zich
% University of Oxford
% catharina.zich@ndcn.ox.ac.uk

clear all; clc;close all

%% PATHs
if ispc
    PATH_SOFT = '';
    PATH_MAIN = 'C:\Users\yqv951_admin\Desktop\Fatigue\';
    PATH_DATA = '';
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
% path for colours
addpath(genpath([PATH_SOFT 'cbrewer/']));

%% PARAMETERs
Fat_tw_add_sec = [0 1]; % window in seconds around Fatigue squeezes
MVC_tw_add_sec = 1; % window in seconds around MVC squeezes

Fat_method = 1; % 1 = AUC; 2 = same as MVC; 3 = nanmedian across window

Fat_to_remove = [1:10]; % N of Fatigue squeezes to remove 
%% VISUALSIATION PARAMETERs
vis = 0; % general visualsiation
vis_Fat = 0; % visualisation of single Fatigue squeezes (only for testing)
vis_MVC = 0; % visualisation of single MVC squeezes

Fat_cols = cbrewer('seq','YlOrRd',100,'pchip'); % colour for Fatique squeezes
MVC_cols = [0.8 0.8 0.8;0.6 0.6 0.6;0.4 0.4 0.4;0.79 0.58 0.78]; % colour for MVC squeezes

fig_N_row = 3;
fig_N_col = 4;
sb_idx = [1:fig_N_col:12];

MVC_xpos = [1 2 3 5];
rect_width = 0.8;
        
%% Load Order sheet
[X,TXT,RAW] = xlsread("/Users/catharinazich/Library/CloudStorage/OneDrive-Nexus365/Kinarm Fatigue - Adrian/Participants/Order sheet.xlsx");

%%
cd(PATH_ANA);
fid = fopen( 'Force_Fat.csv', 'w' );
fprintf( fid, '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n','Subj','Order','Fat_5','Fat_50','Fat_75','MVC_3_calib','MVC_3_5','MVC_3_50','MVC_3_75','MVC_3_1st','MVC_2nd','MVC_3rd','MVC_1_5','MVC_1_50','MVC_1_75');

cd(PATH_DATA);
subj = dir('S*'); % get all subject folders in directiory
subj([5 24]) = []; % excluded subjects

for s = 1:length(subj)
    % loop through subjects
    PATH_SUBJ = [PATH_DATA subj(s).name '/'];
    cd(PATH_SUBJ)

    % get xdf & mat files for subject in order 5-50-75
    file_xdf(1) = dir('*Fat*_5.xdf');
    file_xdf(2) = dir('*Fat*_50.xdf');
    file_xdf(3) = dir('*Fat*_75.xdf');

    file_mat(1) = dir('*Fat*_5.mat');
    file_mat(2) = dir('*Fat*_50.mat');
    file_mat(3) = dir('*Fat*_75.mat');

    % load original MVC for calibration
    MVC_cal = load([subj(s).name '_calibration_MVC_3.mat'],'MVC');

    f1 = figure('units','normalized','outerposition',[0 0 1 1],'defaultAxesFontSize',14);
    for f = 1:length(file_xdf)
        % loop through files within subject
        [streams,fileheader] = load_xdf(file_xdf(f).name); % load xdf file
        load(file_mat(f).name,'force_offset'); % load mat file

        % clear variables
        clear Fat_off_times_sec Fat_on_times_sec Fat_force MVC_force
        Fat_on_counter = 0;Fat_off_counter = 0;
        MVC_on_counter = 0;MVC_off_counter = 0;
        Fat_force_all = NaN(270,100);
        MVC_force_all = NaN(4,100);

        %% get time windows for Fat and MVC from experimental condition stream
        % same as in Fatigue_FT_EMG_vXX. m
        for x = 1:length(streams)
            % lopp through streams within file and find stream with
            % Experimental conditions
            if strcmp(streams{x}.info.name,'ExpCond') 
                for t = 1:length(streams{x}.time_series)-1
                    % loop through samples and find on- & offset for
                    % Fatigue squeeze (first and last 13) and MVC squeeze
                    % (first and last 3) in samples
                    if streams{x}.time_series(t)~=13 && streams{x}.time_series(t+1)==13
                        % Fat onset
                        Fat_on_counter = Fat_on_counter + 1;
                        Fat_on_times_sec(Fat_on_counter) = streams{x}.time_stamps(t+1);
                    elseif streams{x}.time_series(t)==13 && streams{x}.time_series(t+1)~=13
                        % Fat offset
                        Fat_off_counter = Fat_off_counter + 1;
                        Fat_off_times_sec(Fat_off_counter) = streams{x}.time_stamps(t);
                    elseif streams{x}.time_series(t)~=3 && streams{x}.time_series(t+1)==3
                        % MVC onset
                        MVC_on_counter = MVC_on_counter + 1;
                        MVC_on_times_sec(MVC_on_counter) = streams{x}.time_stamps(t+1);
                    elseif streams{x}.time_series(t)==3 && streams{x}.time_series(t+1)~=3
                        MVC_off_counter = MVC_off_counter + 1;
                        MVC_off_times_sec(MVC_off_counter) = streams{x}.time_stamps(t);
                    end
                end % t - time
            end % if for stream identification
        end % x - streams

        % visualise Experimental condition and on-/offset detection
        if vis
            f2=figure;hold on;
            plot(streams{x}.time_stamps,streams{x}.time_series);
            for i=1:length(Fat_off_times_sec)
                plot([Fat_on_times_sec(i) Fat_on_times_sec(i)],[0 15],'g');
                plot([Fat_off_times_sec(i) Fat_off_times_sec(i)],[0 15],'r');
            end
            for i=1:length(MVC_off_times_sec)
                plot([MVC_on_times_sec(i) MVC_on_times_sec(i)],[0 15],'g:');
                plot([MVC_off_times_sec(i) MVC_off_times_sec(i)],[0 15],'r:');
            end
        end

        %% get force values during squeeze
        for x = 1:length(streams)
            % lopp through streams within file and find stream with
            % Fore data
            if strcmp(streams{x}.info.name,'BioPac')
                % do force offset correction
                force = streams{x}.time_series;
                force = force - force_offset;
               
                % loop through Fatigue squeezes
                for t = 1:length(Fat_on_times_sec)
                    % get onset in samples - timewindow
                    [~, Fat_on_times_idx] = min(abs(streams{x}.time_stamps-(Fat_on_times_sec(t)-Fat_tw_add_sec(1))));
                    % get onset in samples + timewindow
                    [~, Fat_off_times_idx] = min(abs(streams{x}.time_stamps-(Fat_off_times_sec(t)+Fat_tw_add_sec(2))));
                    % hand over individual squeeze to matrix for
                    % visualisation
                    Fat_force_all(t,1:length(force(Fat_on_times_idx:Fat_off_times_idx))) = force(Fat_on_times_idx:Fat_off_times_idx);

                    % quantify force
                    force_temp = force(Fat_on_times_idx:Fat_off_times_idx);
                    % quantification method
                    if Fat_method == 1 % Area under the curve (as Justin)
                        Fat_force(t) = sum(force_temp);
                    elseif Fat_method == 2 % same method as MVC
                        Fat_force(t) = util_Fatigue_MVC(force_temp)
                    elseif Fat_method == 3 % nanmedian
                        Fat_force(t) = nanmedian(force_temp);
                    end
                    
                    % visualisation of single Fatigue squeezes (only for testing)
                    if vis_Fat
                        f3=figure;hold on;
                        plot(streams{1}.time_series);
                        plot([Fat_on_times_idx Fat_on_times_idx],[-10 50],'g');
                        plot([Fat_off_times_idx Fat_off_times_idx],[-10 50],'r');
                        xlim([Fat_on_times_idx-20 Fat_off_times_idx+20])
                        keyboard;
                        close(f3)
                    end % if for vis
                end % t - squeezes
                
                % remove first X Fatigue squeesez
                Fat_force_all(Fat_to_remove,:) = [];
                Fat_force(Fat_to_remove) = [];

                % loop through MVC squeezes
                for t = 1:length(MVC_off_times_sec)
                    % get onset in samples - timewindow
                    [~, MVC_on_times_idx] = min(abs(streams{x}.time_stamps-(MVC_on_times_sec(t)-MVC_tw_add_sec)));
                    % get onset in samples + timewindow
                    [~, MVC_off_times_idx] = min(abs(streams{x}.time_stamps-(MVC_off_times_sec(t)+MVC_tw_add_sec)));
                    % hand over individual squeeze to matrix for
                    % visualisation
                    MVC_force_all(t,1:length(force(MVC_on_times_idx:MVC_off_times_idx))) = force(MVC_on_times_idx:MVC_off_times_idx);

                    % quantify force
                    force_temp = force(MVC_on_times_idx:MVC_off_times_idx); 
                    % same method as online to get MVC
                    MVC_force(t) = util_Fatigue_MVC(force_temp);

                    % visualisation of single MVC squeezes
                    if vis_MVC
                        f4=figure;hold on;
                        plot(force_temp,'k');
                        axis tight;
                        plot([loc_FWHM(1) loc_FWHM(1)],[0 70],'g');
                        plot([loc_FWHM(2) loc_FWHM(2)],[0 70],'g');
                        plot([loc_FWHM(1) loc_FWHM(2)],[MVC_force(t) MVC_force(t)],'r');
                        title(['MVC = ',num2str(round(MVC_force(t)))]);
                        xlabel('Time (a.u.)');ylabel('Force (a.u.)');
                        keyboard;
                        close(f4)
                    end % if for vis
                end % t - squeezes
            end % if for stream identification
        end % x - streams

        figure(f1);
        % Fatigue data qualitative
        parts = strsplit(file_xdf(f).name,'.');
        sb(sb_idx(f)) = subplot(fig_N_row,fig_N_col,sb_idx(f));hold on;
        imagesc(Fat_force_all);
        colormap(Fat_cols);c = colorbar;c.Title.String = 'Force (N)';
        axis tight;
        xlabel('Time (sample)');ylabel('Trial (idx)');
        title([parts{1},{'Fatigue'}],'interp','none');

        % Fatigue data quantitative
        sb(sb_idx(f)+1) = subplot(fig_N_row,fig_N_col,sb_idx(f)+1);hold on;
        scatter([1:length(Fat_force)],Fat_force,30,'k','filled');
        plot([1:length(Fat_force)],Fat_force,'ko');
        h=lsline;set(h,'color','r','Linewidth',1.5);
        p = polyfit([1:length(Fat_force)],Fat_force,1);
        axis tight;xlim([1 270]);
        xlabel('Trial (idx)');ylabel('Force (N) quantified');
        title(['Beta val = ',num2str(round(p(1),3))],'interp','none');
        
        % MVC data qualitative
        sb(sb_idx(f)+2) = subplot(fig_N_row,fig_N_col,sb_idx(f)+2);hold on;
        for t = 1:size(MVC_force_all,1)
            plot([1:size(MVC_force_all,2)],MVC_force_all(t,:),'color',MVC_cols(t,:),'Linewidth',1.25);
        end
        axis tight;
        ylabel('Force (N)');xlabel('Time (samples)');
        title('MVC');

        % MVC data quantitative
        sb(sb_idx(f)+3) = subplot(fig_N_row,fig_N_col,sb_idx(f)+3);hold on;
        plot([0 7],[MVC_cal.MVC MVC_cal.MVC],'k--');
        for t = 1:length(MVC_force)
            rectangle('Position',[MVC_xpos(t) 0 rect_width MVC_force(t)],'Facecolor',MVC_cols(t,:));
        end
        xticks([MVC_xpos+rect_width/2]);xticklabels({'Pre 1','Pre 2','Pre 3','Post'});
        xlim([0 6.8]);
        ylabel('Force (N) quantified');
        title('MVC');

        % save for stats csv outpout
        Fat_slope(f) = round(p(1),3);
        
        MVC_3_max(f) = max(MVC_force(1:3));
        
        parts = strsplit(file_xdf(f).name,{'Fat_T','_'});
        order_position = str2num(parts{2});
        MVC_3_order_max(order_position) = max(MVC_force(1:3));

        MVC_1(f) = MVC_force(4);
    end % f - files
    
    % same y axis for some subplots  for better comparison
    linkaxes(sb([3 7 11]), 'y');
    linkaxes(sb([3 7 11]+1), 'y');

    % save figure
    parts = strsplit(file_mat(f).name,'_');
    saveas(gcf,[parts{1},'_Fatigue'],'png');

    % write to csv
    subj_temp = strsplit(parts{1},'S');subj_temp = str2num(subj_temp{2});
    for o = 1:size(RAW,1)
        if strcmp(RAW{o,1},parts{1})
            group = RAW{o,2};
        end
    end
    fprintf(fid, '%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d\n',[subj_temp,group,Fat_slope,MVC_cal.MVC,MVC_3_max,MVC_3_order_max,MVC_1]);

    close all
end % s-subj
fclose(fid);

