function [sb_1,sb_2] = util_Fatigue_Fig_layout(data,bin_N,col,cmap,x_tits,y_lab,ldg)

if col == 1
    sb_pos_1 = [0.1 0.59 0.114 0.34];
    sb_pos_2 = [0.35 0.59 0.2 0.34];
elseif col == 2
    sb_pos_1 = [0.1 0.115 0.114 0.34];
    sb_pos_2 = [0.35 0.115 0.2 0.34];
end

% figure 2 part a
sb_1 = subplot('Position',sb_pos_1);hold on;
for i = 1:size(data,3)
    for f = 1:size(data,2)
        var_temp = data(:,f,i);
        bp(f,i) = mean(var_temp);%prctile(var_temp,50);
        var(f,i) = std(var_temp)/sqrt(length(var_temp));
    end
end

ebw = 0.1;
mark = {'s','v'};
jit = [0 0.2];
for i = 1:size(data,3)
    plot([1:3]+jit(i),bp(:,i),'k','Linewidth',1.5);
end
for i = 1:size(data,3)
    for f = 1:size(data,2)
        plot([f f]+jit(i),[bp(f,i)-var(f,i) bp(f,i)+var(f,i)],'k','Linewidth',1.5);
        plot([f-ebw f+ebw]+jit(i),[bp(f,i)-var(f,i) bp(f,i)-var(f,i)],'k','Linewidth',1.5);
        plot([f-ebw f+ebw]+jit(i),[bp(f,i)+var(f,i) bp(f,i)+var(f,i)],'k','Linewidth',1.5);
        plot(f+jit(i),bp(f,i),mark{i},'MarkerFaceColor',cmap(f,:),'MarkerEdgeColor','k','MarkerSize',8);
    end
end
% for legend
l(1) = plot(-1,0,mark{1},'MarkerFaceColor',[0.5 0.5 0.5],'MarkerEdgeColor','k','MarkerSize',8);
l(2) = plot(-1,0,mark{2},'MarkerFaceColor',[0.5 0.5 0.5],'MarkerEdgeColor','k','MarkerSize',8);

xlim([0.5 3.5]);
xticklabels(x_tits);xlabel('FT force level')%xtickangle(30);
ylabel(y_lab);
if size(data,3)==2
    leg = legend([l(1) l(2)],ldg.items,'Location',ldg.loc,'AutoUpdate','off');
    title(leg,ldg.title);
end
box(gca,'on');

% figure 2 part b
if size(data,3) ==1
    clear bp
    sb_2 = subplot('Position',sb_pos_2);hold on;

    x_pos = [1 2;5 9;9 16;13 23;17 30];
    i = 1;
    x_pos_shift_data = -1;
    jit = (rand(size(data,1),1)-0.5)/3;

    for f = 1:size(data,2)
        var_temp = data(:,f);

        % boxplot
        bp = prctile(var_temp,[25 50 75]);
        iqr = bp(3)-bp(1);
        for b = 1:3
            plot([x_pos(f,i)-0.33 x_pos(f,i)+0.33],[bp(b) bp(b)],'Color',cmap(f,:),'LineWidth',2);
        end
        plot([x_pos(f,i)-0.33 x_pos(f,i)-0.33],[bp(1) bp(3)],'Color',cmap(f,:),'LineWidth',2);
        plot([x_pos(f,i)+0.33 x_pos(f,i)+0.33],[bp(1) bp(3)],'Color',cmap(f,:),'LineWidth',2);
        out = isoutlier(var_temp,'gesd');
        plot([x_pos(f,i) x_pos(f,i)],[bp(1) min(var_temp(~out))],'Color',cmap(f,:),'LineWidth',1);
        plot([x_pos(f,i) x_pos(f,i)],[bp(3) max(var_temp(~out))],'Color',cmap(f,:),'LineWidth',1);

        % data
        plot(ones(1,size(data,1))*x_pos(f,i)+x_pos_shift_data+jit,var_temp,'ko','MarkerFaceColor','k','MarkerEdgeColor','k','MarkerSize',2);

        % distribution
        if length(bin_N)==0
            bin = (max(var_temp)-min(var_temp))/25;
        else
            bin = (max(var_temp)-min(var_temp))/bin_N;
        end
        [N,EDGES] = histcounts(var_temp,[min(var_temp):bin:max(var_temp)]);
        N = smoothdata(N/max(N),'sgolay',10);
        N(2:end+1) = N;N(1)=0;N(end+1)=0;
        Cent = EDGES(1:end-1)+EDGES(2)-EDGES(1);
        Cent(2:end+1) = Cent; Cent(1) = Cent(2)-(Cent(3)-Cent(2)); Cent(end+1) = Cent(end)+(Cent(3)-Cent(2));
        offset = ones(1,length(N))*x_pos(f,i)-1.5;
        w = fill(offset+N*-1,Cent,cmap(f,:));
        w.EdgeColor = cmap(f,:);
    end
    xlim([-2 10]);
    xticks(x_pos(:,1)-1);xticklabels(x_tits);xlabel('FT force level')%xtickangle(30);

elseif size(data,3) ==2
    sb_2 = subplot('Position',sb_pos_2);hold on;
    x_pos = [1 2;8 9;15 16;22 23;29 30];
    for f = 1:size(data,2)
        for i = 1:size(data,3)
            var_temp = data(:,f,i);
            if i ==1
                x_pos_shift_data = -1;
            else
                x_pos_shift_data = 1;
            end

            % boxplot
            bp = prctile(var_temp,[25 50 75]);
            iqr = bp(3)-bp(1);
            for b = 1:3
                plot([x_pos(f,i)-0.33 x_pos(f,i)+0.33],[bp(b) bp(b)],'Color',cmap(f,:),'LineWidth',2);
            end
            plot([x_pos(f,i)-0.33 x_pos(f,i)-0.33],[bp(1) bp(3)],'Color',cmap(f,:),'LineWidth',2);
            plot([x_pos(f,i)+0.33 x_pos(f,i)+0.33],[bp(1) bp(3)],'Color',cmap(f,:),'LineWidth',2);
            out = isoutlier(var_temp,'gesd');
            plot([x_pos(f,i) x_pos(f,i)],[bp(1) min(var_temp(~out))],'Color',cmap(f,:),'LineWidth',1);
            plot([x_pos(f,i) x_pos(f,i)],[bp(3) max(var_temp(~out))],'Color',cmap(f,:),'LineWidth',1);

            % data
            jit = (rand(length(var_temp),1)-0.5)/3;
            plot(ones(length(var_temp),1)*x_pos(f,i)+x_pos_shift_data+jit,var_temp,'ko','MarkerFaceColor','k','MarkerEdgeColor','k','MarkerSize',2);

            % distribution
            if length(bin_N)==0
                bin = (max(var_temp)-min(var_temp))/25;
            else
                bin = (max(var_temp)-min(var_temp))/bin_N;
            end
            [N,EDGES] = histcounts(var_temp,[min(var_temp):bin:max(var_temp)]);
            N = smoothdata(N/max(N),'sgolay',10);
            N(2:end+1) = N;N(1)=0;N(end+1)=0;
            Cent = EDGES(1:end-1)+EDGES(2)-EDGES(1);
            Cent(2:end+1) = Cent; Cent(1) = Cent(2)-(Cent(3)-Cent(2)); Cent(end+1) = Cent(end)+(Cent(3)-Cent(2));
            if i ==1
                offset = ones(1,length(N))*x_pos(f,i)-1.5;
                w = fill(offset+N*-1,Cent,cmap(f,:));
                w.EdgeColor = cmap(f,:);
            else
                offset = ones(1,length(N))*x_pos(f,i)+1.5;
                w = fill(offset+N,Cent,cmap(f,:));
                w.EdgeColor = cmap(f,:);
            end

            xlim([-2 19]);
        end % i = muscle
    end % f = FT force level
    xticks(x_pos(:,1)+0.5);xticklabels(x_tits);xlabel('FT force level')%xtickangle(30)

    %keyboard;
    annotation('textbox',[0.36 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{1},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');
    annotation('textbox',[0.385 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{2},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');
    annotation('textbox',[0.425 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{1},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');
    annotation('textbox',[0.45 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{2},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');
    annotation('textbox',[0.495 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{1},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');
    annotation('textbox',[0.52 sb_2.Position(2)+sb_2.Position(4)+0.01 0.0001 0.001],'String',ldg.items{2},'FitBoxToText','on','Fontsize',10,'EdgeColor','none');

end