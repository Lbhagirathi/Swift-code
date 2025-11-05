function PlotFlapGlipEvnt(EXPFilename)
%%%EXPFilename could be empty
%load the exp file
%%This function plots the flap and glide events and all the extracted data
%%which can be useful

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))

%call the function that load the weather information

%create and plot the figure
%plot the data
fig=figure('position',[1 1 1280 720],'units','normalize');

%plot temperature + hypnogram
h(1)=subplot('position', [0.05 0.05+0.75 0.9 0.13]);
[Xpatch,Ypatch]=GenarateXYPatch(1,[TimeHypno(1) TimeHypno(end)]);
Map=Generatecolormap(Info.State);
set(h(1),'ylim',[0 11])
hpatchHypno = patch('XData', Xpatch/60, 'YData', Ypatch*4+40, 'CDataMapping', 'direct', ...
    'Parent', h(1), 'EdgeColor', 'none', 'FaceColor', 'flat','FaceVertexCData',Map(FullHypno(1:end-1)+1,:));
colormap(h(1), Map);
hold(h(1), 'on');
plot(h(1), TimeHypno/60, FullHypno + 40, 'LineStyle', 'none');
p(1)=plot(Time1Hz/60,ReStatTempOk,'color',[0 0 0.5],'LineWidth',2);hold on 
p(2)=plot(Time1Hz/60,ReLogTempOk,'color',[0.2 0.4 0.5]);
ylabel(sprintf('Temperature(°C)'));
grid on;
box off;
set(h(1),'ylim',[-2 45]);
drawnow;

title(Name);

%plot state percentage
h(2)=subplot('position',[0.05 0.05+0.60 0.9 0.13]);
AreaColor=[Info.State([Info.State(:).Code]==0).Color;...
    0.043, 0.655, 0.137; ...  %light green for Inactive nest
    0.102, 0.455, 0.129;...   %dark green for active nest
    0.0 0 1;...  %light blue short glid
    0 0 0.5;...   %dark blue long glid
    0.5 0.5 0.5;... %Grey for NoneFlapGlid
    1 0 0];   %red flap 0.2 0.05 0.2
AreaData=[SwiftBin.PerUD;SwiftBin.PerInActNest;SwiftBin.PerActNest;SwiftBin.PerShortGlid;SwiftBin.PerGlid-SwiftBin.PerShortGlid;SwiftBin.PerNoneFlapGlid;SwiftBin.PerFlap];
ha=area(SwiftBin.Time/60,AreaData');
 for na=1:length(ha)
   ha(na).FaceColor=AreaColor(na,:);
 end


set(h(2),'ylim',[0 100]);
ylabel('%')
grid on;
box off;
drawnow;

%plot Mean Duration of Flapping
h(3)=subplot('position',[0.05 0.05+0.35 0.9 0.23]);
ylabel('Flap duration in sec')
line('parent',h(3),'xdata',FlapEvnt.Limits(:,1)/60,'ydata',diff(FlapEvnt.Limits,1,2),'color',[0.8 0.0 0.0],'marker','.','markersize',2,'linestyle','none');
hl1=line('parent',h(3),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
line('parent',h(3),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration+SwiftBin.stdFlapDuration,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
line('parent',h(3),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFlapDuration-SwiftBin.stdFlapDuration,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
hold(h(3), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[0 75])
grid on
box off;
drawnow;

%plot nb of Flapping
h(4)=subplot('position',[0.05 0.05+0.20 0.9 0.13]);
ylabel('Nb Flap per hour')
line('parent',h(4),'xdata',SwiftBin.Time/60,'ydata',SwiftBin.nbFlapPerHour*(60/Swift.Settings.BinDurationMin),'color',[0.8 0 0],'marker','none','linestyle','-','linewidth',1);
set(gca,'ycolor',[0 0 0],'ylim',[0 1500])
grid on;
box off;
drawnow;

%%plot intensity
h(5)=subplot('position',[0.05 0.05+0.10 0.9 0.09]);
ylabel('Intsty')
line('xdata',FlapEvnt.Limits(:,1)/60,'ydata',FlapEvnt.Intensity,'color',[0.8 0 0],'marker','.','markersize',2,'linestyle','none','linewidth',2)
hl2=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanIntensityFlapping,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanIntensityFlapping+SwiftBin.meanIntensityFlapping,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanIntensityFlapping-SwiftBin.meanIntensityFlapping,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
hold(h(5), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[0 3])
grid on;
box off;
drawnow;

%%plot frequency
h(6)=subplot('position',[0.05 0.05 0.9 0.09]);
ylabel('Fqncy')
line('xdata',FlapEvnt.Limits(:,1)/60,'ydata',FlapEvnt.Fqcy,'color',[0.8 0.0 0.0],'marker','.','markersize',2,'linestyle','none');
hl3=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFqcyFlapping,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFqcyFlapping+SwiftBin.stdFqcyFlapping,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanFqcyFlapping-SwiftBin.stdFqcyFlapping,'color',[0.5 0 0],'marker','none','linestyle','-','linewidth',0.1);
hold(h(6), 'on');
set(gca,'ycolor',[0.3 0.1 0.4],'ylim',[5 15])
grid on;
box off;
drawnow;

%add night patch
% linkaxes(h,'x');
linkaxes(h(ishandle(h)), 'x');


NewXlim=[Time(1) Time(end)]/60;

set(h(1),'xlim',NewXlim);

set(h(1),'xticklabel',{});
set(h(2),'xticklabel',{});
set(h(3),'xticklabel',{});
set(h(4),'xticklabel',{});
set(h(5),'xticklabel',{});
set(h(6),'xticklabel',{});
xtick=get(h(6),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(6),'xticklabel',datestr(xtickLabel,'dd/yyyy HH:MM'));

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
ylim=get(h(6),'YLim');
patch(h(6),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
'ok'


% legends
% lp=legend('parent',h(2),{'UD' 'Nest' 'Short Glid' 'Long Glid' 'Flap'},'location','northwest');
tp = legend(p,{'Station Temperature' 'Logger Temperature'}, 'location', 'northwest');
% legend(ha, {'Undefined', 'Nest', 'Short Glide', 'Long Glide','Non-FlapGlid' ,'Flap'}, ...
%        'Location', 'northwest');
legend(hl1, 'Mean Flap Duration', 'Location', 'northwest');
legend(hl2, 'Mean Intensity of Flapping', 'Location', 'northwest');
legend(hl3, 'Mean Frequency of Flapping', 'Location', 'northwest');

%save the figure
saveas(fig,fullfile(Info.FilesDir,['Flap_' Name '.png']),'png');
set(fig,'units', 'pixels');
'done'


%Gliding data extraction
%plot the data
fig=figure('position',[1 1 1280 720],'units','normalize');

%plot temperature + hypnogram
h(1)=subplot('position', [0.05 0.05+0.75 0.9 0.13]);
[Xpatch,Ypatch]=GenarateXYPatch(1,[TimeHypno(1) TimeHypno(end)]);
Map=Generatecolormap(Info.State);
set(h(1),'ylim',[0 11])
hpatchHypno = patch('XData', Xpatch/60, 'YData', Ypatch*4+40, 'CDataMapping', 'direct', ...
    'Parent', h(1), 'EdgeColor', 'none', 'FaceColor', 'flat','FaceVertexCData',Map(FullHypno(1:end-1)+1,:));
colormap(h(1), Map);
hold(h(1), 'on');
plot(h(1), TimeHypno/60, FullHypno + 40, 'LineStyle', 'none');
p(1)=plot(Time1Hz/60,ReStatTempOk,'color',[0 0 0.5],'LineWidth',2);hold on 
p(2)=plot(Time1Hz/60,ReLogTempOk,'color',[0.2 0.4 0.5]);
ylabel(sprintf('Temperature(°C)'));
grid on;
box off;
set(h(1),'ylim',[-2 45]);
drawnow;

title(Name);

%plot state percentage
h(2)=subplot('position',[0.05 0.05+0.60 0.9 0.13]);
AreaColor=[Info.State([Info.State(:).Code]==0).Color;...
    0.043, 0.655, 0.137; ...  %light green for Inactive nest
    0.102, 0.455, 0.129;...   %dark green for active nest
    0.0 0 1;...  %light blue short glid
    0 0 0.5;...   %dark blue long glid
    0.5 0.5 0.5;... %Grey for NoneFlapGlid
    1 0 0];   %red flap 0.2 0.05 0.2
AreaData=[SwiftBin.PerUD;SwiftBin.PerInActNest;SwiftBin.PerActNest;SwiftBin.PerShortGlid;SwiftBin.PerGlid-SwiftBin.PerShortGlid;SwiftBin.PerNoneFlapGlid;SwiftBin.PerFlap];
ha=area(SwiftBin.Time/60,AreaData');
 for na=1:length(ha)
   ha(na).FaceColor=AreaColor(na,:);
 end

set(h(2),'ylim',[0 100]);
ylabel('%')
grid on;
box off;
drawnow;

%plot Mean Duration of gliding
h(3)=subplot('position',[0.05 0.05+0.45 0.9 0.13]);
ylabel('Glid duration (s)')
line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',diff(GlidEvnt.Limits,1,2),'color',[0 0.0 0.8],'marker','.','markersize',2,'linestyle','none');
hl1=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration+SwiftBin.stdGlidDuration,'color',[0 0 0.5],'marker','none','linestyle','-','linewidth',0.1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanGlidDuration-SwiftBin.stdGlidDuration,'color',[0 0 0.5],'marker','none','linestyle','-','linewidth',0.1);
hold(h(3), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[0 20])
grid on
box off;
drawnow;

%plot nb of gliding
h(4)=subplot('position',[0.05 0.05+0.30 0.9 0.13]);
ylabel('Nb Glid per hour')
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.nbGlidPerHour(60/Swift.Settings.BinDurationMin),'color',[0 0 0.8],'marker','none','linestyle','-','linewidth',1);
set(gca,'ycolor',[0 0 0],'ylim',[0 1000])
grid on;
box off;
drawnow;

%plot the change in angle
h(5)=subplot('position',[0.05 0.05+0.15 0.9 0.13]);
ylabel('pitch')
line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',GlidEvnt.Pitch,'color',[0 0 0.8],'marker','.','markersize',2,'linestyle','none');
hl2=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanpitchDuration,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanpitchDuration+SwiftBin.stdpitchDuration,'color',[0 0 0.5],'marker','none','linestyle','-','linewidth',0.1);
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanpitchDuration-SwiftBin.stdpitchDuration,'color',[0 0 0.5],'marker','none','linestyle','-','linewidth',0.1);
hold(h(5), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[-100 100])
grid on;
box off;
drawnow;

% %%plot intensity
% h(5)=subplot('position',[0.05 0.05+0.15 0.9 0.13]);
% ylabel('Intsty')
% line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',GlidEvnt.Intensity,'color',[0 0 0.8],'marker','.','markersize',2,'linestyle','none','linewidth',2)
% set(gca,'ycolor',[0 0 0],'ylim',[0 0.4])
% grid on;
% box off;
% drawnow;

%%plot frequency
h(6)=subplot('position',[0.05 0.05 0.9 0.13]);
ylabel('Glid DBA')
line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',GlidEvnt.DBA,'color',[0 0.0 0.8],'marker','.','markersize',2,'linestyle','none');
set(gca,'ycolor',[0.3 0.1 0.4],'ylim',[0 0.12])
grid on;
box off;
drawnow;

%add night patch
% linkaxes(h,'x');
linkaxes(h(ishandle(h)), 'x');


NewXlim=[Time(1) Time(end)]/60;

set(h(1),'xlim',NewXlim);

set(h(1),'xticklabel',{});
set(h(2),'xticklabel',{});
set(h(3),'xticklabel',{});
set(h(4),'xticklabel',{});
set(h(5),'xticklabel',{});
set(h(6),'xticklabel',{});
xtick=get(h(6),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(6),'xticklabel',datestr(xtickLabel,'dd/yyyy HH:MM'));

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
ylim=get(h(6),'YLim');
patch(h(6),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')

%%legends
tp = legend(p,{'Station Temperature' 'Logger Temperature'}, 'location', 'northwest');
% legend(ha, {'Undefined', 'Nest', 'Short Glide', 'Long Glide', 'NoneFlapGlid' ,'Flap'}, ...
%        'Location', 'northwest');
legend(hl1, 'Mean Glid Duration', 'Location', 'northwest');
legend(hl2, 'Mean Pitch', 'Location', 'northwest');

%save the figure
saveas(fig,fullfile(Info.FilesDir,['Glid_' Name '.png']),'png');
set(fig,'units', 'pixels');
'done'


