function dataOut = util_KINARM_add_hand_from_xy(dataIn)

% calculate velocity and acceleration from hand X, hand Y. 
% the velocity and acceleration in the .kinarm structure is estimated for
% lower and upper arm

% Catharina Zich
% Matlab 2022a
% version 1 29/09/23

dataOut = dataIn;

% loop ofer kinarm files in structure
% if there are several kinarm files in the structure use parallel pool to process them in parallel
parfor i = 1:length(dataIn) 
    for e = 1:size(dataIn(i).c3d,2) % loop ofer trials in each file

        % calculate Right hand, if available
        if isfield(dataIn(i).c3d,'Right_HandX')
            t = [1:1:length(dataIn(i).c3d(e).Right_HandX)]'; % 1000 samples per second = ms
            % velocity in x direction
            v_x = diff(dataIn(i).c3d(e).Right_HandX)./diff(t);
            % velocity in y direction
            v_y = diff(dataIn(i).c3d(e).Right_HandY)./diff(t);
            % magnitude
            v = sqrt(v_x.^2 + v_y.^2);
            % acceleration
            a = diff(v)./diff(t(1:end-1));
    
            dataOut(i).c3d(e).Right_HandVel = v;
            dataOut(i).c3d(e).Right_HandAcc = a;
        end

        % calculate Left hand, if available
        if isfield(dataIn(i).c3d,'Left_HandX')
            t = [1:1:length(dataIn(i).c3d(e).Left_HandX)]'; % 1000 samples per second = ms
            % velocity in x direction
            v_x = diff(dataIn(i).c3d(e).Left_HandX)./diff(t);
            % velocity in y direction
            v_y = diff(dataIn(i).c3d(e).Left_HandY)./diff(t);
            % magnitude
            v = sqrt(v_x.^2 + v_y.^2);
            % acceleration
            a = diff(v)./diff(t(1:end-1));
    
            dataOut(i).c3d(e).Left_HandVel = v;
            dataOut(i).c3d(e).Left_HandAcc = a;
        end

        % test visualisation during implementation (might be useful in the
        % future)
%             figure;
%             subplot(321);hold on;
%             plot(data_kin.c3d(e).Right_HandX);
%             plot(data_kin.c3d(e).Right_HandY,'r');
%             axis tight;
%         
%             subplot(323);hold on;
%             plot(v_x);
%             plot(v_y,'r');axis tight;
%         
%             subplot(322);
%             plot(data_kin.c3d(e).Right_HandX,data_kin.c3d(e).Right_HandY);axis tight;
%         
%             subplot(324);
%             plot(v);axis tight;
%         
%             subplot(326);
%             plot(a);axis tight;
        %
        %     keyboard;
        %     close all

    end
end