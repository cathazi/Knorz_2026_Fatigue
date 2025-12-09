% calculate ball miss and hit (if hit calculate which arm was used to hit
% the ball) for Kinarm Standard task: object hit and object hit and avoid
% currently (04/03/24) only tested for object hit (not object hit and
% avoid)

% Any hit (i.e., touch of the ball with the padel) is counted as hit.
% This is different to the Kinarm implementation of the standard tasks.
% Kinarm only counts hits if the ball is pushed out through the top of the
% screen after a certain time (i.e., ball needs to be hit with a specific
% velocity)

% Catharina Zich, University of Oxford, catharina.zich@ndcn.ox.ac.uk
% v02 - 05/03/2024

function [hit_sort,unique_ball_start_xpos,cmap] = util_KINARM_object_hit(KIN,vis,PATH_SUBJ)

%% get ball drop info
clear ball_* hit
drop_thresh = 0.5995;
miss_thresh = 0.01;
ball_idx = 0;
cols = [166,97,26;1,133,113]./255;

% ball position is coded across 16 channels (e.g., CH_3_x,CH_3_y)
for c = 1:16 % channels
    for i = 1:length(KIN.c3d.(['CH',num2str(c),'_x']))-1 % frames = samples
        % find frame where ball crossed the drop threshold (y-axis)
        % ball y-position is larger than drop in current frame and
        % lower than drop threshold in next frame (i.e. frame before drop
        % threshold was crossed)
        if KIN.c3d.(['CH',num2str(c),'_y'])(i)>=drop_thresh && KIN.c3d.(['CH',num2str(c),'_y'])(i+1)<drop_thresh
            ball_idx = ball_idx + 1;
            ball_start_frame(ball_idx) = (i);
            ball_ch(ball_idx) = (c);
            ball_start_xpos(ball_idx) = KIN.c3d.(['CH',num2str(c),'_x'])(i);
        end
    end % i - frame
end % c - channel

%% sort balls based on frames (time of occurance) rather than channels
[ball_start_frame,ball_sort_idx] = sort(ball_start_frame);
ball_ch = ball_ch(ball_sort_idx);
ball_start_xpos = ball_start_xpos(ball_sort_idx);

%% get ball hit/miss info
vis_pad_val = 0; % padded for visulaisation
clear ball_hit_frame
srate_difference = KIN.c3d.ANALOG.RATE/200-1;

for ball_idx = 1:length(ball_start_xpos)
    % find frame before ball alters trajectory from x position
    % get data from ball start frame to end
    ball_xpos_temp = KIN.c3d.(['CH',num2str(ball_ch(ball_idx)),'_x'])(ball_start_frame(ball_idx):end); 
    % find index when ball deviates from drop line (go one frame back -
    % account for differences in sampling rate) and add ball_start_frame
    
    ball_hit_frame(ball_idx) = find((ball_xpos_temp ~= ball_start_xpos(ball_idx)),1,'first')-srate_difference+ball_start_frame(ball_idx);

    % ball position
    clear ball_pos_pad ball_pos_at_ball_hit
    % ball position for visualisation
    ball_pos_pad(1,:) = KIN.c3d.(['CH',num2str(ball_ch(ball_idx)),'_x'])(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    ball_pos_pad(2,:) = KIN.c3d.(['CH',num2str(ball_ch(ball_idx)),'_y'])(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    % ball position at hit
    ball_pos_at_ball_hit = [ball_pos_pad(1,end-vis_pad_val),ball_pos_pad(2,end-vis_pad_val)];

    % hand position
    clear hand*
    % hand position for visualisation
    hand_R_pos_pad(1,:) = KIN.c3d.Right_HandX(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    hand_R_pos_pad(2,:) = KIN.c3d.Right_HandY(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    hand_L_pos_pad(1,:) = KIN.c3d.Left_HandX(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    hand_L_pos_pad(2,:) = KIN.c3d.Left_HandY(ball_start_frame(ball_idx):ball_hit_frame(ball_idx)+vis_pad_val);
    % hand position at hit
    hand_R_pos_at_ball_hit = [hand_R_pos_pad(1,end-vis_pad_val) hand_R_pos_pad(2,end-vis_pad_val)];
    hand_L_pos_at_ball_hit = [hand_L_pos_pad(1,end-vis_pad_val) hand_L_pos_pad(2,end-vis_pad_val)];

    % Distance between ball position to position of Left and
    % Right hand at hit
    dist_ball_hand_R = pdist([ball_pos_at_ball_hit;hand_R_pos_at_ball_hit]);
    dist_ball_hand_L = pdist([ball_pos_at_ball_hit;hand_L_pos_at_ball_hit]);

    % classification of miss/hit (hit with Left or Right hand)
    if ball_pos_at_ball_hit(2) < miss_thresh %ball_pos_at_ball_hit(1)==-1000
        % if ball is missed the ball drops on x position at start down to
        % -1000 = miss
        hit(ball_idx) = 0;
    else
        % if ball x position at hit is not -1000 the ball has been struck
        if dist_ball_hand_R<dist_ball_hand_L
            hit(ball_idx) = 1; % Right hand hit
        else
            hit(ball_idx) = 2; % Left hand hit
        end
    end

    %% visualise singel ball hits
    if vis
        mkdir([PATH_SUBJ 'balls/']);

        f1=figure;hold on;
        plot([-0.5 0.5],[miss_thresh miss_thresh],'k--');
        plot(hand_R_pos_pad(1,:),hand_R_pos_pad(2,:),'k','Linewidth',2);
        plot(hand_L_pos_pad(1,:),hand_L_pos_pad(2,:),'r','Linewidth',2);
        plot(ball_pos_pad(1,:),ball_pos_pad(2,:),'g','Linewidth',2);
        plot(ball_pos_at_ball_hit(1),ball_pos_at_ball_hit(2),'bo','Linewidth',2);
        xlim([-0.5 0.5]);
        xlabel('x position');ylabel('y position');
        title({['Ball ',num2str(ball_idx),', xpos: ',num2str(ball_start_xpos(ball_idx)),', hit: ',num2str(hit(ball_idx))],['Left distace ',num2str(dist_ball_hand_L),', Right distance ',num2str(dist_ball_hand_R)]});

        saveas(f1,[PATH_SUBJ 'balls/Ball_',num2str(ball_idx,'%03.f'),'new'],'png');
        keyboard;
        close(f1)
    end % if vis
end % b - ball

%% sort outcome by drop bins
ball_start_xpos = round(ball_start_xpos,2);
unique_ball_start_xpos = sort(unique(ball_start_xpos));
hit_sort = NaN(KIN.c3d.TP_TABLE.Targets_per_Bin(1),length(unique_ball_start_xpos));

for u = 1:length(unique_ball_start_xpos)
    temp = [];
    unique_ball_start_xpos(u);
    for i = 1:length(ball_start_xpos)
        if unique_ball_start_xpos(u) == ball_start_xpos(i)
            ball_start_xpos(i);
            temp(end+1) = hit(i);
        end
    end
    hit_sort(1:length(temp),u) = temp;
end

if sum(isnan(hit_sort),'all')>0
    hit_sort(isnan(hit_sort))=-1;
    cmap = [0.7 0.7 0.7;1 1 1;cols];
else
    cmap = [1 1 1;cols];
end

