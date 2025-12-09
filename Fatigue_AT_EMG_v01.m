% extract EMG data during AT
% version 1
% 09/10/24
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

Data_type = 'EMG';
stream_type = 'TMSi';

%% Load Order sheet
[X,TXT,RAW] = xlsread("/Users/catharinazich/Library/CloudStorage/OneDrive-Nexus365/Kinarm Fatigue - Adrian/Participants/Order sheet.xlsx");

%%
cd(PATH_ANA);
fid = fopen( 'EMG_Fat_AT.csv', 'w' );
fprintf( fid, strcat(repmat('%s,', 1, 3*4),'%s,%s\n'),'Subj','Order','R_flex_Fat_5','R_flex_Fat_50','R_flex_Fat_75','R_ex_Fat_5','R_ex_Fat_50','R_ex_Fat_75',...
    'L_flex_Fat_5','L_flex_Fat_50','L_flex_Fat_75','L_ex_Fat_5','L_ex_Fat_50','L_ex_Fat_75');

%%
cd(PATH_DATA);
subj = dir('S*'); % get all subject folders in directiory
subj([1 5 24]) = []; % excluded subjects

for s = 1:length(subj)
    % loop through subjects
    PATH_SUBJ = [PATH_DATA subj(s).name '/'];
    cd(PATH_SUBJ)

    clear file_xdf stat_*
    
    %file_xdf(1) = dir('*Kin*_Base*.xdf');
    file_xdf(1) = dir('*Kin*_5.xdf');
    file_xdf(2) = dir('*Kin*_50.xdf');
    file_xdf(3) = dir('*Kin*_75.xdf');

    for f = 1:length(file_xdf)
        % loop through files within subject
        % load xdf data for conditions
        [streams,fileheader] = load_xdf(file_xdf(f).name);        

        % EMG preproc
        % load EMG data in eeglab
        EEG = pop_loadxdf(file_xdf(f).name,'streamtype','TMSi');

        % low-pass filter
        EEG = pop_eegfiltnew(EEG, 'locutoff',EMG_LP,'plotfreqz',0);
        EEG = pop_eegfiltnew(EEG, 'hicutoff',EMG_HP,'plotfreqz',0);

        data = EEG.data;
        for c = 1:size(data,1)
            stat(f,c) = nanmedian(envelope(data(c,:)));
        end
    end % f - files
    
    % write to csv
    parts = strsplit(file_xdf(f).name,'.');
    subj_temp = strsplit(parts{1},{'S','_'});subj_temp = str2num(subj_temp{2});
    for o = 1:size(RAW,1)
        if strcmp(RAW{o,1},['S',num2str(subj_temp)])
            group = RAW{o,2};
        end
    end
   
    fprintf(fid, strcat(repmat('%d,', 1, 3*4),'%d,%d\n') ,[subj_temp,group,stat(:,1)',stat(:,2)',stat(:,3)',stat(:,4)']);

    close all
end % s-subj



