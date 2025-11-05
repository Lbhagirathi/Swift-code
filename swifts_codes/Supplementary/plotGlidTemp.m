function plotGlidTemp(EXPFilename)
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
hold(h(3), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[0 20])
grid on
box off;
drawnow;

%plot nb of gliding
h(4)=subplot('position',[0.05 0.05+0.30 0.9 0.13]);
ylabel('Nb Glid per quarter-hour')
line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.nbGlidPerHour,'color',[0 0 0.8],'marker','none','linestyle','-','linewidth',1);
set(gca,'ycolor',[0 0 0],'ylim',[0 1000])
grid on;
box off;
drawnow;

%plot the change in angle
h(5)=subplot('position',[0.05 0.05+0.15 0.9 0.13]);
ylabel('pitch')
line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',GlidEvnt.Pitch,'color',[0 0 0.8],'marker','.','markersize',2,'linestyle','none');
hl2=line('xdata',SwiftBin.Time/60,'ydata',SwiftBin.meanpitchDuration,'color',[0 0 0],'marker','none','linestyle','-','linewidth',1);
hold(h(5), 'on');
set(gca,'ycolor',[0 0 0],'ylim',[-100 100])
grid on;
box off;
drawnow;

%%plot frequency
h(6)=subplot('position',[0.05 0.05 0.9 0.13]);
ylabel('Glid DBA')
line('xdata',GlidEvnt.Limits(:,1)/60,'ydata',GlidEvnt.DBA,'color',[0 0.0 0.8],'marker','.','markersize',2,'linestyle','none');
set(gca,'ycolor',[0.3 0.1 0.4],'ylim',[0 0.12])
grid on;
box off;
drawnow;

%%Add the patch aligning ascent and glid
linkaxes(h, 'x');

NewXlim=[Time(1) Time(end)]/60;

for nh=1:length(h)
    set(h(nh),'xlim',NewXlim);
    set(h(nh),'xticklabel',{});
    ylim=get(h(nh),'YLim');
    Deb=[];
    End=[];
    [Xpatch, Ypatch] = GenarateXYPatchContinuous(Deb, End); 
    hold on;
    patch(h(nh),Xpatch,Ypatch*diff(ylim)+ylim(1),[0 0 1],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
end
drawnow;
xtick=get(h(length(h)),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(length(h)),'xticklabel',datestr(xtickLabel,'dd/yyyy HH:MM'));
drawnow;
'ok'

%%legends
tp = legend(p,{'Station Temperature' 'Logger Temperature'}, 'location', 'northwest');
% legend(ha, {'Undefined', 'Nest', 'Short Glide', 'Long Glide', 'NoneFlapGlid' ,'Flap'}, ...
%        'Location', 'northwest');
legend(hl1, 'Mean Glid Duration', 'Location', 'northwest');
legend(hl2, 'Mean Pitch', 'Location', 'northwest');

saveas(fig,fullfile(Info.FilesDir,['GlidTempOverlay_' Name '.png']),'png');
set(fig,'units','pixels');
'done'


