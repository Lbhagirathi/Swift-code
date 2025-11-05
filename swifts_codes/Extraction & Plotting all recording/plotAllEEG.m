function plotAllEEG(EXPFilename)
%%This function plots the EEG data which was extracted in 'function ExtractSwiftBehavParameters(EXPFilename,XYZChan,TempChan,EEGChan,Process)'
%%EXPFilename can be empty

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'LowPwr','Time','TimeHypno','FullHypno','EEGChanName','TimeAbs');
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'GlidBinary','NestInActBinary');
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']),'SwiftBin');

%Compute the PwTemp
PwTemp1=LowPwr;
Win=0.1;
idx=GlidBinary;
idx=RemoveTransition(idx,Info.Fs,Win);
PwTemp1(:,~idx)=NaN;

PwTemp2=LowPwr;
Win=0.1;
idx=NestInActBinary;
idx=RemoveTransition(idx,Info.Fs,Win);
PwTemp2(:,~idx)=NaN;

Pwrmed=LowPwr;
idx=GlidBinary | NestInActBinary;
idx=RemoveTransition(idx,Info.Fs,Win);
Pwrmed(:,~idx)=NaN;
Pwrmed=movmedian(Pwrmed,Info.Fs*2,2,'omitnan');

PwrDiff1=LowPwr(1,:)-LowPwr(2,:);
PwrDiff2=LowPwr(3,:)-LowPwr(4,:);
idx=GlidBinary | NestInActBinary;
idx=RemoveTransition(idx, Info.Fs, Win);
PwrDiff1(:,~idx)=NaN;
PwrDiff2(:,~idx)=NaN;

PwrDiffmed1=movmedian(PwrDiff1, Info.Fs * 2, 2, 'omitnan');
PwrDiffmed2=movmedian(PwrDiff2, Info.Fs * 2, 2, 'omitnan');

idx=GlidBinary;
idx=RemoveTransition(idx, Info.Fs, Win);
PwTempdiff1_Glid=PwrDiffmed1;
PwTempdiff1_Glid(~idx)=NaN;
PwTempdiff2_Glid=PwrDiffmed2;
PwTempdiff2_Glid(~idx)=NaN;

idx=NestInActBinary;
idx=RemoveTransition(idx, Info.Fs, Win);
PwTempdiff1_Nest=PwrDiffmed1;
PwTempdiff1_Nest(~idx)=NaN;
PwTempdiff2_Nest=PwrDiffmed2;
PwTempdiff2_Nest(~idx)=NaN;

clear LowPwr idx PwrDiffmed1 PwrDiffmed2

fig=figure('position',[1 1 1280 680],'units','normalize');

%Temperature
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

for i = 4:-1:1
    h(i+2) = subplot('position',[0.05 0.05+0.60-(i*0.10) 0.9 0.08]); 
    hold on;
    p(1)=plot(Time/60,PwTemp1(i,:),'color',[0 0 1],'LineWidth',1);
    p(2)=plot(Time/60,PwTemp2(i,:),'color',[0.043, 0.655, 0.137],'LineWidth',1); 
    p(3)=plot(Time/60,Pwrmed(i,:),'color',[0.8 0 0],'LineWidth',0.1); 
    ylabel(EEGChanName{i}); 
    grid on; 
    box off; 
    set(h(i+2),'ylim',[0 200]);
end
drawnow;

%Plot the differential
h(7) = subplot('position',[0.05 0.05+0.10 0.9 0.08]); 
hold on;
plot(Time/60,PwTemp1(1,:)-PwTemp1(2,:),'color',[0 0 1],'LineWidth',1);
plot(Time/60,PwTemp2(1,:)-PwTemp2(2,:),'color',[0.043, 0.655, 0.137],'LineWidth',1);
plot(Time/60,PwTempdiff1_Glid,'color',[0.8 0 0],'LineWidth',0.1);
plot(Time/60,PwTempdiff1_Nest,'color',[0.8 0 0],'LineWidth',0.1);
ylabel([EEGChanName{1} '-' EEGChanName{2}]); 
grid on; 
box off; 
set(h(7),'ylim',[0 200]);
drawnow;

h(8) = subplot('position',[0.05 0.05 0.9 0.08]); 
hold on;
plot(Time/60,PwTemp1(3,:)-PwTemp1(4,:),'color',[0 0 1],'LineWidth',1);
plot(Time/60,PwTemp2(3,:)-PwTemp2(4,:),'color',[0.043, 0.655, 0.137],'LineWidth',1);
plot(Time/60,PwTempdiff2_Glid,'color',[0.8 0 0],'LineWidth',0.1);
plot(Time/60,PwTempdiff2_Nest,'color',[0.8 0 0],'LineWidth',0.1);
ylabel([EEGChanName{3} '-' EEGChanName{4}]); 
grid on; 
box off; 
set(h(8),'ylim',[0 200]);
drawnow;

%add night patch
% linkaxes(h,'x');
linkaxes(h, 'x');


NewXlim=[Time(1) Time(end)]/60;

for nh=1:length(h)
    set(h(nh),'xlim',NewXlim);
    set(h(nh),'xticklabel',{});

    %plot night time
    %detect light dark and sleep lim
    NightTime=[22 4];
    NewTimeTFMin=NewXlim(1):60:NewXlim(end);
    NewAbsTimeTF=NewTimeTFMin/60/24+TimeAbs(1);
    [~,~,~,HH]=datevec(NewAbsTimeTF);
    NightTF=HH>=NightTime(1) | HH<NightTime(2); 
    LightTF=~NightTF;
    ylim=get(h(nh),'YLim');
    [Xpatch,Ypatch]=GenarateXYPatchContinuous(find(diff([1 LightTF 1])==-1),find(diff([1 LightTF 1])==1));
    Xpatch(3:end,:)=Xpatch(3:end,:)-1;
    hold on;
    patch(h(nh),NewTimeTFMin(Xpatch),Ypatch*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor','none','linestyle','none')
end
drawnow;
xtick=get(h(length(h)),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(length(h)),'xticklabel',datestr(xtickLabel,'dd/yyyy HH:MM'));
drawnow;
'ok'

saveas(fig,fullfile(Info.FilesDir,['EEG_' Name '.png']),'png');
set(fig,'units','pixels');
'done'
