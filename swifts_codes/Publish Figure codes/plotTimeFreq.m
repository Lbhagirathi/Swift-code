function plotTimeFreq(EXPFilename)
%%This function plots the overview of the timefrequency and the temperature
%%+ the hypnogram + the Flap Binary
%%EXPFilename can be left empty
%%Load EXP file

Nbdays2Disp=[];

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))

Flap=movmean(abs(hilbert(FlapFilt)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));

fig=figure('position',[1 1 1280 720],'units','normalize');

h(1)=subplot('position',[0.05 0.05+0.85 0.9 0.05]);
[Xpatch,Ypatch]=GenarateXYPatch(1,[TimeHypno(1) TimeHypno(end)]);
Map=Generatecolormap(Info.State);
hpatchHypno = patch('XData', Xpatch/60, 'YData', Ypatch, 'CDataMapping', 'direct', ...
    'Parent', h(1), 'EdgeColor', 'none', 'FaceColor', 'flat','FaceVertexCData',Map(FullHypno(1:end-1)+1,:));
colormap(h(1), Map);
hold(h(1), 'on');
plot(h(1),TimeHypno/60,FullHypno, 'LineStyle', 'none');
box off;
axis off;
grid off;
drawnow;

% 
% plot temperature
h(2)=subplot('position',[0.05 0.05+0.6 0.9 0.25]);
p(1)=plot(Time1Hz/60,ReStatTempOk,'color',[0 0 0.5],'LineWidth',2);hold on 
p(2)=plot(Time1Hz/60,ReLogTempOk,'color',[0.2 0.4 0.5]);
set(gca,'XColor','none','YColor', [0 0 0], 'TickLength', [0 0]);
ylabel(sprintf('Temperature(°C)'));
grid off;
box off;
set(h(2),'ylim',[0 40]);
drawnow;

%plot TF
h(3)=subplot('position',[0.05 0.05+0.3 0.9 0.28]);
pcolor(TF.Time/60,TF.F, 10*log10(TF.S)');                     
shading('flat');
% define colormap
% colormap(parula(2048));
set(gca,'XColor','none');
colormap(jet(2048));
% colorbar;
ylabel('Acc Z (Hz)');
box off;


%plot Flapping
h(4)=subplot('position',[0.05 0.05 0.9 0.28]);
hold on;
plot(Time/60,Flap,'k');
set(gca,'YColor', [0 0 0], 'TickLength', [0 0])
ylabel(sprintf('Flapping Intensity \n [5-15Hz]'));
grid off;
box off;
drawnow;

linkaxes(h,'x');

%set new xlim
if isempty(Nbdays2Disp)
    NewXlim=[TF.Time(1) TF.Time(end)]/60;
    set(h(2),'xlim',NewXlim);
else
    NewXlim=[TF.Tim(1) TF.Tim(1)+1440*60*Nbdays2Disp]/60;
    set(h(3),'xlim',NewXlim);
end

for i=1:3
    set(h(i), 'XTick', [], 'XTickLabel', []);
end

xtick=get(h(4),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(4),'xticklabel',datestr(xtickLabel,'yyyy/mm/dd HH:MM'));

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

tp = legend(p, {'Ground Temperature', 'Logger Temperature'}, 'Location', 'northwest');

saveas(fig,fullfile(Info.FilesDir,[Name '.png']),'png');

set(fig,'units','pixels');

% set(fig,'renderer','painters'); 
% save2pdf('OverviewPublish',fig,200);