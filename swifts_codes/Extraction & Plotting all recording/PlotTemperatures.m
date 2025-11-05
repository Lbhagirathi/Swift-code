function PlotTemperatures(EXPFilename)
%%This function extracts the reinterprets the temperature data extracted
%%from the logger and the ones extracted from the Weather station at 1Hz
%%sampling freq
%%EXPFilename can be empty
%%load the exp file

Info=loadEXP(EXPFilename);


[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));

TempFilt=movmean(Temperature,Info.Fs*60);

%resample temperature logger
TimeAbs1Hz=TimeAbs(1):1/3600/24:TimeAbs(end);
Time1Hz=(TimeAbs1Hz-TimeAbs1Hz(1))*3600*24;
ReLogTempOk=interp1(TimeAbs,TempFilt,TimeAbs1Hz,'linear');

%call the function that load the weather information
%fm=fullfile("C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\temperature_2018.csv");
[DateT,StationTem]=readTemperatureCSVfile([]);
DateTnum = datenum(DateT);
ReStatTempOk=interp1(DateTnum,StationTem,TimeAbs1Hz,'linear');

%create and plot the figure
%plot the data
fig=figure('position',[1 1 1280 720],'units','normalize');
NbGraph=2;
High=0.9/NbGraph;

%plot weather data and temperature data
h(1)=subplot('position', [0.05 0.05+High 0.9 High]);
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
ylabel(sprintf('Station and Logger Temp'));
grid on;
box off;
set(h(1),'ylim',[-2 45]);
drawnow;

title(Name);
%plot the difference
h(2)=subplot('position',[0.05 0.05 0.9 High]);
plot(Time1Hz/60,ReLogTempOk-ReStatTempOk);
ylabel('Temp Difference (Logger-Station)');
grid on;
box off;

linkaxes(h,'x');

Nbdays2Disp=[];

%set new xlim
if isempty(Nbdays2Disp)
    NewXlim=[TF.Time(1) TF.Time(end)]/60;
    set(h(2),'xlim',NewXlim);
else
    NewXlim=[TF.Tim(1) TF.Tim(1)+1440*60*Nbdays2Disp]/60;
    set(h(2),'xlim',NewXlim);
end

set(h(1),'xticklabel',{});
set(h(2),'xticklabel',{});
xtick=get(h(2),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(2),'xticklabel',datestr(xtickLabel,'yyyy/mm/dd HH:MM'));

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

%xlabel('Date');

tp = legend(p,{'ReStatTempOk' 'ReLogTempOk'}, 'location', 'northwest');

%save the figure
saveas(fig,fullfile(Info.FilesDir,['Temperature' Name '.png']),'png');
set(fig,'units', 'pixels');
'done'

%save temperature data
save(fullfile(Info.FilesDir,['Temp_' Name '.mat']),'ReStatTempOk','ReLogTempOk','Time1Hz','TimeAbs1Hz');
'temp data saved'