function plotAllrecordingSwift(EXPFilename,Nbdays2Disp)
%%This function plots the Raw Data including the temperature data from the
%%weather station and also the logger temperature data + It plots the time
%%frequency + the states + the hypnogram + the flap and Glide duration
%EXPFilename could be empty
%nbday2disp number of dfay to display if empty will display the whole data set
%load the exp file
Info=loadEXP(EXPFilename);

%Load data which is already processed from ExtractSwiftBehavParameters fun
[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))
'data loaded'

%reprocess flap:
Flap=movmean(abs(hilbert(FlapFilt)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));

%plot hypnogram
%extract histogram
fig_hist=figure;
bin_width=0.03;
edges = 0:bin_width:3;
[N,~] = histcounts(Flap,edges);
hold on;
N_normalized=N/sum(N)*bin_width;
bin_center=edges(1:end-1)+bin_width/2;
plot(bin_center,N_normalized);
xline(0.3, 'r-', 'LineWidth', 1);
y_text=min(N_normalized);
text(0.3, y_text, '0.3', 'Color', [1 0 0],'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
ylabel('Density');
xlabel('Flap Intensity');
grid on,
box on;
title('Flap Intensity distribution btwn 5-15 Hz');
drawnow;

%add save figure
% saveas(fig_hist,fullfile(Info.FilesDir,['Histogram_' Name '.png']),'png');
% set(fig_hist,'units', 'pixels');
'done'

%plot the data
fig=figure('position',[1 1 1280 720],'units','normalize');

%plot temperature
h(1)=subplot('position',[0.05 0.05+0.75 0.9 0.13]);
[Xpatch,Ypatch]=GenarateXYPatch(1,[TimeHypno(1) TimeHypno(end)]);
Map=Generatecolormap(Info.State);
set(h(1),'ylim',[0 11])
hpatchHypno = patch('XData', Xpatch/60, 'YData', Ypatch*5+45, 'CDataMapping', 'direct', ...
    'Parent', h(1), 'EdgeColor', 'none', 'FaceColor', 'flat','FaceVertexCData',Map(FullHypno(1:end-1)+1,:));
colormap(h(1), Map);
hold(h(1), 'on');
plot(h(1), TimeHypno/60, FullHypno + 45, 'LineStyle', 'none');
p(1)=plot(Time1Hz/60,ReStatTempOk,'color',[0 0 0.5],'LineWidth',2);hold on 
p(2)=plot(Time1Hz/60,ReLogTempOk,'color',[0.2 0.4 0.5]);
ylabel(sprintf('Temperature(°C)'));
grid on;
box off;
set(h(1),'ylim',[-2 50]);
drawnow;

title(Name);

%plot state percentage
h(2)=subplot('position',[0.05 0.05+0.60 0.9 0.13]);
    AreaColor=[Info.State([Info.State(:).Code]==0).Color;
        0.043,0.655,0.137;
        0.102,0.455,0.129;
        % 0.0,0,1;
        0,0,0.5;
        0.5,0.5,0.5;
        1,0,0];

    AreaData=[SwiftBin.PerUD;
              SwiftBin.PerInActNest;
              SwiftBin.PerActNest;
              % SwiftBin.PerShortGlid;
              SwiftBin.PerGlid;
              SwiftBin.PerNoneFlapGlid;
              SwiftBin.PerFlap];
ha=area(SwiftBin.Time/60,AreaData');
 for na=1:length(ha)
   ha(na).FaceColor=AreaColor(na,:);
 end


set(h(2),'ylim',[0 100]);
ylabel('%')
grid on;
box off;
drawnow;


%plot Flapping
h(3)=subplot('position',[0.05 0.05+0.45 0.9 0.13]);
hold on;
plot(Time/60,Flap,'k');
yline(0.3, 'r-', 'LineWidth', 1);
text(min(Time)/60 - 0.5, 0.3, '0.3', 'Color', [1 0 0], 'HorizontalAlignment', 'right', 'FontSize', 8);
ylabel(sprintf('Flapping Intensity \n [5-15Hz]'));
grid on;
box off;
drawnow;

%Flap Glid together
h(4)=subplot('position',[0.05 0.05+0.30 0.9 0.13]);
ylabel('Evnt duration')
hl1=line('parent',h(4),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration,'color',[1 0 0],'marker','none','linestyle','-','linewidth',1);
line('parent',h(4),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration+SwiftBin.stdFlapDuration,'color',[1 0 0],'marker','none','linestyle','-','linewidth',0.2);
line('parent',h(4),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration-SwiftBin.stdFlapDuration,'color',[1 0 0],'marker','none','linestyle','-','linewidth',0.2);
hold(h(4), 'on');
hl2=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration,'color',[0 0 1],'marker','none','linestyle','-','linewidth',1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration+SwiftBin.stdGlidDuration,'color',[0 0 1],'marker','none','linestyle','-','linewidth',0.2);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration-SwiftBin.stdGlidDuration,'color',[0 0 1],'marker','none','linestyle','-','linewidth',0.2);
hold(h(4), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[0 20])
grid on;
box off;
drawnow;


%plot TF
h(5)=subplot('position',[0.05 0.05 0.9 0.28]);
pcolor(TF.Time/60,TF.F, 10*log10(TF.S)');                     
shading('flat');
%define colormap
%colormap(parula(2048));
colormap(jet(2048));
ylabel('Acc Z (Hz)');
box off;

%define color limit
%get(h(2),'clim')
set(h(5),'clim',[-80   -2])
hold on;

% datetick(h(2),'x','HH:MM');
line('parent',h(5),'xdata',FlapEvnt.Limits(:,1)/60,'ydata',FlapEvnt.Fqcy,'marker','.','markersize',2,'linestyle','none','linewidth',2)

linkaxes(h(ishandle(h)),'x');

%set new xlim
if isempty(Nbdays2Disp)
    NewXlim=[TF.Time(1) TF.Time(end)]/60;
    set(h(5),'xlim',NewXlim);
else
    NewXlim=[TF.Tim(1) TF.Tim(1)+1440*60*Nbdays2Disp]/60;
    set(h(3),'xlim',NewXlim);
end

set(h(1),'xticklabel',{});
set(h(2),'xticklabel',{});
set(h(3),'xticklabel',{});
set(h(4),'xticklabel',{});
set(h(5),'xticklabel',{});
xtick=get(h(5),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(5),'xticklabel',datestr(xtickLabel,'yyyy/mm/dd HH:MM'));

%plot night time
%detect light dark and sleep lim
NightTime=[22 4];
NewTimeTFMin=NewXlim(1):60:NewXlim(end);
NewAbsTimeTF=NewTimeTFMin/60/24+TimeAbs(1);
[~,~,~,HH]=datevec(NewAbsTimeTF);
NightTF=HH>=NightTime(1) | HH<NightTime(2); 
LightTF=~NightTF;
ylim=get(h(1),'YLim');
[Xpatch,Ypatch]=GenarateXYPatchContinuous(find(diff([1 LightTF 1])==-1),find(diff([1 LightTF 1])==1));
Xpatch(3:end,:)=Xpatch(3:end,:)-1;
hold on;
patch(h(1),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
ylim=get(h(2),'YLim');
patch(h(2),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
ylim=get(h(3),'YLim');
patch(h(3),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
ylim=get(h(4),'YLim');
patch(h(4),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
ylim=get(h(5),'YLim');
patch(h(5),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
%xlabel('Date');


% legendsss%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tp = legend(p, {'Station Temperature', 'Logger Temperature'}, 'Location', 'northwest');
legend(ha, {'Undefined', 'Nest InAct','Nest Act', 'Glide', 'NoneFlapGlid' ,'Flap'}, ...
       'Location', 'northwest');
legend([hl1 hl2], {'Mean Flap Duration', 'Mean Glide Duration'}, 'Location', 'northwest');


%save figure
saveas(fig,fullfile(Info.FilesDir,[Name '.png']),'png');
set(fig,'units','pixels');
'done'

%exportgraphics(fig,[Name '.pdf'],'Resolution',300,'BackgroundColor','none','ContentType','vector')