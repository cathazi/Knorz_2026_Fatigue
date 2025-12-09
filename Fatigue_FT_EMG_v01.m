% extract fatigue EMG data during fatigue task
% version 1
% 03/05/24
% Catharina Zich
% University of Oxford
% catharina.zich@ndcn.ox.ac.uk

clear all; clc;%close all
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

[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;

%% PARAMETERs
EMG_LP = 10;
EMG_HP = 500;

Fat_tw_add_sec = [0 1]; % window in seconds around Fatigue squeezes
MVC_tw_add_sec = 1; % window in seconds around MVC squeezes

Fat_method = 1; % 1 = AUC; 2 = same as MVC; 3 = nanmedian across window

Fat_to_remove = [1:10]; % N of Fatigue squeezes to remove

Data_type = 'EMG';%'Force','EMG'

if strcmp(Data_type,'Force')
    stream_type = 'Force';
elseif strcmp(Data_type,'EMG')
    stream_type = 'TMSi';
end
%% VISUALSIATION PARAMETERs
vis = 0; % general visualsiation
vis_Fat = 0; % visualisation of single Fatigue squeezes (only for testing)
vis_MVC = 0; % visualisation of single MVC squeezes

Fat_cols = cbrewer('seq','YlOrRd',100,'pchip'); % colour for Fatique squeezes
MVC_cols = [0.8 0.8 0.8;0.6 0.6 0.6;0.4 0.4 0.4;0.79 0.58 0.78]; % colour for MVC squeezes
Chan_cols = cbrewer('qual','Set1',4,'pchip');

fig_N_row = 3;
fig_N_col = 4;
sb_idx = [1:fig_N_col:12];

MVC_xpos = [1 2 3 5];
rect_width = 0.8;

%% Load Order sheet
[X,TXT,RAW] = xlsread("/Users/catharinazich/Library/CloudStorage/OneDrive-Nexus365/Kinarm Fatigue - Adrian/Participants/Order sheet.xlsx");

%%
cd(PATH_ANA);
fid = fopen( 'EMG_Fat.csv', 'w' );
fprintf( fid, strcat(repmat('%s,', 1, 3*4),'%s,%s\n'),'Subj','Order','R_flex_Fat_5','R_flex_Fat_50','R_flex_Fat_75','R_ex_Fat_5','R_ex_Fat_50','R_ex_Fat_75',...
    'L_flex_Fat_5','L_flex_Fat_50','L_flex_Fat_75','L_ex_Fat_5','L_ex_Fat_50','L_ex_Fat_75');

%%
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
        % load xdf data for conditions
        [streams,fileheader] = load_xdf(file_xdf(f).name);

        % clear variables
        clear Fat_off_times_sec Fat_on_times_sec Fat_data MVC_data
        Fat_on_counter = 0;Fat_off_counter = 0;
        MVC_on_counter = 0;MVC_off_counter = 0;
        Fat_data_all = NaN(4,270,100);
        MVC_data_all = NaN(4,4,100);

        %% get time windows for Fat and MVC from experimental condition stream
        % same as in Fatigue_FT_force_vXX. m
        for x = 1:length(streams)
            % lopp through streams within file and find stream with
            % Experimental conditions
            if strcmp(streams{x}.info.type,'Time')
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

        %% get EMG values during squeeze

        % EMG preproc
        % load EMG data in eeglab
        EEG = pop_loadxdf(file_xdf(f).name,'streamtype','TMSi');

        % low-pass filter
        EEG = pop_eegfiltnew(EEG, 'locutoff',EMG_LP,'plotfreqz',0);
        EEG = pop_eegfiltnew(EEG, 'hicutoff',EMG_HP,'plotfreqz',0);

        data = EEG.data;
        for c = 1:size(data,1)
            data(c,:) = envelope(data(c,:));
        end

        for x = 1:length(streams)
            % lopp through streams within file and find stream with
            % Fore data
            if strcmp(streams{x}.info.type,'TMSi')

                % loop through Fatigue squeezes
                for t = 1:length(Fat_on_times_sec)
                    % get onset in samples - timewindow
                    [~, Fat_on_times_idx] = min(abs(streams{x}.time_stamps-(Fat_on_times_sec(t)-Fat_tw_add_sec(1))));
                    % get onset in samples + timewindow
                    [~, Fat_off_times_idx] = min(abs(streams{x}.time_stamps-(Fat_off_times_sec(t)+Fat_tw_add_sec(2))));
                    % hand over individual squeeze to matrix for
                    % visualisation
                    Fat_data_all(:,t,1:length(data(Fat_on_times_idx:Fat_off_times_idx))) = data(:,Fat_on_times_idx:Fat_off_times_idx);

                    % quantify
                    % quantification method
                    for c = 1:size(data,1)
                        data_temp = data(c,Fat_on_times_idx:Fat_off_times_idx);
                        if Fat_method == 1 % Area under the curve (as Justin)
                            Fat_data(c,t) = sum(data_temp);
                        elseif Fat_method == 2 % same method as MVC
                            Fat_data(c,t) = util_Fatigue_MVC(data_temp)
                        elseif Fat_method == 3 % nanmedian
                            Fat_data(c,t) = nanmedian(data_temp);
                        end
                    end

                    % visualisation of single Fatigue squeezes (only for testing)
                    if vis_Fat
                        f3=figure;hold on;
                        plot(streams{x}.time_stamps,data');
                        plot([Fat_on_times_sec(t) Fat_on_times_sec(t)],[-100 200],'g');
                        plot([Fat_off_times_sec(t) Fat_off_times_sec(t)],[-100 200],'r');
                        xlim([Fat_on_times_sec(t)-2 Fat_off_times_sec(t)+2])
                        keyboard;
                        close(f3)
                    end % if for vis
                end % t - squeezes

                % remove first X Fatigue squeesez
                Fat_data_all(:,Fat_to_remove,:) = [];
                Fat_data(:,Fat_to_remove) = [];

                % loop through MVC squeezes
                for t = 1:length(MVC_off_times_sec)
                    % get onset in samples - timewindow
                    [~, MVC_on_times_idx] = min(abs(streams{x}.time_stamps-(MVC_on_times_sec(t)-MVC_tw_add_sec)));
                    % get onset in samples + timewindow
                    [~, MVC_off_times_idx] = min(abs(streams{x}.time_stamps-(MVC_off_times_sec(t)+MVC_tw_add_sec)));
                    % hand over individual squeeze to matrix for
                    % visualisation
                    MVC_data_all(:,t,1:length(data(MVC_on_times_idx:MVC_off_times_idx))) = data(:,MVC_on_times_idx:MVC_off_times_idx);

                    % quantify
                    for c = 1:size(data,1)
                        data_temp = data(c,MVC_on_times_idx:MVC_off_times_idx);
                        if Fat_method == 1 % Area under the curve (as Justin)
                            MVC_data(c,t) = sum(data_temp);
                        elseif Fat_method == 2 % same method as MVC
                            MVC_data(c,t) = util_Fatigue_MVC(data_temp)
                        elseif Fat_method == 3 % nanmedian
                            MVC_data(c,t) = nanmedian(data_temp);
                        end
                    end

                    % visualisation of single MVC squeezes
                    if vis_MVC
                        f4=figure;hold on;
                        plot(data_temp,'k');
                        axis tight;
                        %plot([loc_FWHM(1) loc_FWHM(1)],[0 70],'g');
                        %plot([loc_FWHM(2) loc_FWHM(2)],[0 70],'g');
                        plot([1 length(data_temp)],[MVC_data(t) MVC_data(t)],'r');
                        title(['MVC = ',num2str(round(MVC_data(t)))]);
                        xlabel('Time (a.u.)');ylabel('Force (a.u.)');
                        keyboard;
                        close(f4)
                    end % if for vis
                end % t - squeezes
            end % if for stream identification
        end % x - streams

        figure(f1)
        % Fatigue data qualitative
        parts = strsplit(file_xdf(f).name,'.');
        sb(sb_idx(f)) = subplot(fig_N_row,fig_N_col,sb_idx(f));hold on;
        for c = 1:size(Fat_data,1)
            plot([1:size(Fat_data,2)],Fat_data(c,:),'ko','MarkerFaceColor',Chan_cols(c,:));
            plot(Fat_data(c,:),'color',Chan_cols(c,:));
        end
        axis tight;
        xlabel('Time (sample)');ylabel('Trial (idx)');
        title([parts{1},{'Fatigue'}],'interp','none');

        % Fatigue data quantitative
        sb(sb_idx(f)+1) = subplot(fig_N_row,fig_N_col,sb_idx(f)+1);hold on;
        for c = 1:size(Fat_data,1)
            p = polyfit([1:size(Fat_data,2)],Fat_data(c,:),1);
            y = polyval(p,[1:size(Fat_data,2)]);
            plot([1:size(Fat_data,2)],y,'color',Chan_cols(c,:),'Linewidth',1.5);

            % save for stats csv outpout
            Fat_slope(f,c) = round(p(1),3);
        end
        axis tight;
        xlabel('Trial (idx)');ylabel('EMG');title(['Red beta val: ',num2str(Fat_slope(f,1))]);
        legend({'R flex','R ex','L flex','L ex'});
        %title(['Beta val = ',num2str(round(p(1),3))],'interp','none');

        % MVC data qualitative
        sb(sb_idx(f)+2) = subplot(fig_N_row,fig_N_col,sb_idx(f)+2);hold on;
        c=1;
        data_temp = squeeze(MVC_data_all(c,1,:));
        plot(data_temp,'color',Chan_cols(c,:),'Linewidth',1.5);
        axis tight;
        ylabel('EMG');xlabel('Time (samples)');
        title('MVC (example)');

        % MVC data quantitative
        sb(sb_idx(f)+3) = subplot(fig_N_row,fig_N_col,sb_idx(f)+3);hold on;
        for c = 1:size(MVC_data,1)
            scatter([1 2 3 5],[MVC_data(c,:)],'ko','MarkerFaceColor',Chan_cols(c,:));
            plot([1 2 3 5],[MVC_data(c,:)],'color',Chan_cols(c,:));
        end
        xticks([1 2 3 5]);xticklabels({'Pre 1','Pre 2','Pre 3','Post'});
        xlim([0 6]);
        ylabel('EMG quantified');
        title('MVC');


    end % f - files
    % same y axis for some subplots  for better comparison
    linkaxes(sb([3 7 11]-2), 'y');
    linkaxes(sb([3 7 11]-1), 'y');
    linkaxes(sb([3 7 11]), 'y');
    linkaxes(sb([3 7 11]+1), 'y');

    % save figure
    parts = strsplit(file_mat(f).name,'_');
    %saveas(gcf,[parts{1},'_Fatigue_',Data_type],'png');

    % write to csv
    subj_temp = strsplit(parts{1},'S');subj_temp = str2num(subj_temp{2});
    for o = 1:size(RAW,1)
        if strcmp(RAW{o,1},parts{1})
            group = RAW{o,2};
        end
    end
    fprintf(fid, strcat(repmat('%d,', 1, 3*4),'%d,%d\n') ,[subj_temp,group,Fat_slope(:,1)',Fat_slope(:,2)',Fat_slope(:,3)',Fat_slope(:,4)']);

    close all
end % s-subj



