%% raincloud_plot - plots a combination of half-violin, boxplot,  and raw
% own version 

% Based on https://micahallen.org/2018/03/15/introducing-raincloud-plots/
% Inspired by https://m.xkcd.com/1967/
% Main part from https://github.com/RainCloudPlots/RainCloudPlots

function [h, u] = cz_raincloud(X, varargin)

% ---------------------------- INPUT ----------------------------
%
% X - data as cell or matrix.
%
% --------------------- OPTIONAL ARGUMENTS ----------------------
%
% color             - color vector for rainclouds (default gray, i.e. = [.5 .5 .5])
% band_width         - band_width of smoothing kernel (default = 1)
% alpha             - scalar positive value to increase cloud alpha (defalut = 1)
%
% ---------------------------- OUTPUT ----------------------------
% h - figure handle to change more stuff
% u - parameter from kernel density estimate
%

% matrix to cell
if isnumeric(X)
    X_temp = cell(1,size(X,1));
    for i = 1:size(X_temp,2)
        X_temp{1,i} = X(i,1:end);
    end
    X = X_temp; clear dat_new
end

%% check all the inputs and if they do not exist then revert to default settings
% input parsing settings
p = inputParser;
p.CaseSensitive = true;
p.Parameters;
p.Results;
p.KeepUnmatched = true;
validScalarPosNum = @(x) isnumeric(x) && isscalar(x) && (x > 0);

% set the desired and optional input arguments
addRequired(p, 'X', @iscell);
addOptional(p, 'color', [228,26,28;55,126,184;255,127,0;77,175,74;152,78,163]./255, @isnumeric)
addOptional(p, 'band_width', [])
addOptional(p, 'alpha', 1, validScalarPosNum)

% parse the input
parse(p,X,varargin{:});
% then set/get all the inputs out of this structure
X                   = p.Results.X;
color               = p.Results.color;
alpha               = p.Results.alpha;
band_width          = p.Results.band_width;

if length(X) > 1
    alpha = 0.5;
    data_y = 0.3;
end
line_width = 1;
cloud_edge_col = [0 0 0];


% DENSITY FUNCTION
for i = 1:length(X)
    if length(X{i})>3
        % compute ks density
        [f, Xi, u] = ksdensity(X{i});

        % plot ks density
        h{1} = area(Xi, f); hold on
        set(h{1}, 'FaceColor', color(i,:));
        set(h{1}, 'EdgeColor', cloud_edge_col);
        set(h{1}, 'LineWidth', line_width);
        set(h{1}, 'FaceAlpha', alpha);
    end
end

% make some space under the density plot for the boxplot and raindrops
yl = get(gca, 'YLim');
set(gca, 'YLim', [-yl(2) yl(2)]);

% DATA AND BOXPLOTS
% width of data band & box plot
wdth = yl(2) * 1/5;
drop = yl(2)/(length(X));
data_y = [drop/5:drop:yl(2)]*-1;

for i = 1:length(X)
    % jitter for raindrops
    jit = (rand(size(X{i})) - 0.7) * wdth;
    
    % info for making boxplot
    quartiles   = quantile(X{i}, [0.25 0.75 0.5]);
    iqr         = quartiles(2) - quartiles(1);
    Xs          = sort(X{i});
    whiskers(1) = min(Xs(Xs > (quartiles(1) - (1.5 * iqr))));
    whiskers(2) = max(Xs(Xs < (quartiles(2) + (1.5 * iqr))));
    Y           = [quartiles whiskers];
    
    % data
    drops_pos = (jit * 0.6) + data_y(i);
    
    h{2} = scatter(X{i}, drops_pos);
    h{2}.SizeData = 20;
    h{2}.MarkerFaceColor = color(i,:);
    h{2}.MarkerEdgeColor = 'k';
    
    % boxplots
    box_y = data_y(i)-drop/2;
    box_pos = [Y(1) (box_y - (wdth * 0.3)) Y(2) - Y(1) (wdth * 0.6)];
    % mean line
    h{4} = line([Y(3) Y(3)], [(box_y - (wdth * 0.3)) (box_y + (wdth * 0.3))], 'col', color(i,:), 'LineWidth', line_width);
    % whiskers
    h{5} = line([Y(2) Y(5)], [box_y box_y], 'col', color(i,:), 'LineWidth', line_width);
    h{6} = line([Y(1) Y(4)], [box_y box_y], 'col', color(i,:), 'LineWidth', line_width);
    
    % 'box' of 'boxplot'
    h{3} = rectangle('Position', box_pos);
    set(h{3}, 'EdgeColor', color(i,:));
    set(h{3}, 'LineWidth', line_width);
    
end

% remove negative Y Ticks
axis = get(h{1},'Parent');
yTick = get(axis,'YTick');
set(axis,'YTick',yTick(find(yTick==0):end));


