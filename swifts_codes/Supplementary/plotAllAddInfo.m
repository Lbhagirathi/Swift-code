function plotAllAddInfo(EXPFilename)

Info=loadEXP(EXPFilename);

%Load data which is already processed from ExtractSwiftBehavParameters fun
[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'Time','TimeAbs');
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'GlidEvnt','FlapEvnt','NoneFlapEvnt');
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))
'data loaded'

Glid_duration_sec=(GlidEvnt.Limits(:,2)'-GlidEvnt.Limits(:,1)');

Glid_absTime=GlidEvnt.Limits(:,1)'/60/60/24 + TimeAbs(1);
[~,~,~,HH]=datevec(Glid_absTime);

% Define night hours: 22:00 to 08:00
isNight=(HH>=22 | HH<8);
isDay=~isNight;

NightDurations = Glid_duration_sec(isNight);
DayDurations = Glid_duration_sec(isDay);

GlideTimes = [NightDurations, DayDurations];
GroupLabels = [repmat({'Night (22–08)'}, 1, numel(NightDurations)), ...
               repmat({'Day (08–22)'}, 1, numel(DayDurations))];

fig=figure;
h = violinplot(GlideTimes, GroupLabels);
for i = 1:length(h)
    h(i).ScatterPlot.Marker = '.';      
    h(i).ScatterPlot.SizeData = 10;
end
ylabel('Glide Duration (min)');
title('Glide Duration by Time of Day');
grid on;
box on;

hold on;

meanNight=mean(GlideTimes(isNight));
stdNight=std(GlideTimes(isNight));

meanDay=mean(GlideTimes(isDay));
stdDay=std(GlideTimes(isDay));

x1=[0.85 1.15 1.15 0.85];  
y1=[meanNight - stdNight, meanNight - stdNight, meanNight + stdNight, meanNight + stdNight];
fill(x1, y1, [0.7 0.7 0.7], 'FaceAlpha', 0.3, 'EdgeColor', 'none');  

x2 = [1.85 2.15 2.15 1.85];
y2 = [meanDay-stdDay,meanDay-stdDay,meanDay+stdDay,meanDay+stdDay];
fill(x2,y2,[0.7 0.7 0.7],'FaceAlpha',0.3,'EdgeColor','none');

% Plot means as black lines
plot([0.85 1.15],[meanNight meanNight],'k-','LineWidth', 2);
plot([1.85 2.15],[meanDay meanDay],'k-','LineWidth', 2);

hold off;

saveas(fig,fullfile(Info.FilesDir,['D and N_' Name '.png']),'png');
set(fig,'units','pixels');
'done'

Glid_duration_sec=(GlidEvnt.Limits(:,2)'-GlidEvnt.Limits(:,1)');

Glid_absTime=GlidEvnt.Limits(:,1)'/60/60/24+TimeAbs(1);
[~,~,~,HH]=datevec(Glid_absTime);

GlideTimes=Glid_duration_sec;
hours=0:23;
HourLabels=categorical(HH,hours,cellstr(num2str(hours')),'Ordinal',true);

fig=figure;
h=violinplot(GlideTimes,HourLabels);

for i=1:length(h)
    h(i).ScatterPlot.Marker='.';
    h(i).ScatterPlot.SizeData=10;
end

ylim([0 20]);
ylabel('Glide Duration (min)');
xlabel('Hour of Day');
title('Glide Duration by Hour of Day');
grid on;
box on;

% Save figure as before
saveas(fig, fullfile(Info.FilesDir, ['GlideDuration_byHour_' Name '.png']), 'png');
set(fig, 'units', 'pixels');
'done'

GlidDurations=diff(GlidEvnt.Limits, 1, 2);

GlidTemps=interp1(Time1Hz,ReLogTempOk-ReStatTempOk,GlidEvnt.Limits(:,1));

fig=figure;
plot(GlidDurations,GlidTemps,'.','Color',[0 0 0.8],'MarkerSize',1);
ylabel('Temperature (°C)');
xlabel('Gliding Duration (seconds)');
title(['Gliding Duration vs Temperature for ' Name]);
grid on;
box off;

saveas(fig, fullfile(Info.FilesDir, ['Temp vs Glid duration' Name '.png']), 'png');
set(fig, 'units', 'pixels');
'done'