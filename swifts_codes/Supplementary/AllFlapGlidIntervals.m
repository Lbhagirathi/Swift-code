% function AllFlapGlidIntervals(EXPFileName)

%FlapFreq
FlapFreq=[5 15];
FlapSmoothWin=1;

Nbdays2Disp=[]

NightTime=[22 4];

%Load Data
Info=loadEXP([]);
[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
'data loaded'

%extractBehavStates
[FullHypno,TimeScaleAbs,TimeScaleBin,TimeScaleHypno]=ExtractFullHypno(Info);

%reinterpolate hypno at 128Hz
FullHypnoInterp=interp1(TimeScaleBin,FullHypno,Time,'previous','extrap');

%get nan idx
Z=XYZ(3,:);
idNaN=isnan(Z);

%DC Remove
Z=Z-mean(Z(~idNaN));

%replace nan by 0
Z(idNaN)=0;

%extract flapping period

Flap=movmean(abs(hilbert(FiltData(Z,'bp',Info.Fs,FlapFreq,10)),floor(Info.Fs*FlapSmoothWin));
InstFreq=instfreq(Z,'FrequencyLimits',FlapFreq);

%compute time frequency
MTT.Movingwin=[5 2];%win and step
MTT.BandWidth=1;
MTT.Taper=3;
MTT.params.trialave = 1;
MTT.params.Fs = Info.Fs;%will be filled after
MTT.params.tapers = [MTT.BandWidth MTT.Movingwin(1) 2*MTT.BandWidth*MTT.Movingwin(1)-MTT.Taper];
MTT.params.fpass = [1 20];
MTT.params.pad = 0;

%filter the data
Zf=FiltData(Z,'hp',Info.Fs,1,10);

%Process the time frequency analysis
[S1,t,F]=mtspecgramc(Zf,MTT.Movingwin,MTT.params);
TimeAbsTF=TimeAbs(1)+t/3600/24;
TimeTF=Time(1)+t;

FlapThresh=0.3;
FlapBinary=Flap>FlapThresh;
MinFlapDuration=0.2;
MinGlidDuration=0.1;
FlapEvnt=[];
%FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
% %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
[TimeFlap0,TimeFlap1]=ExtractTimLimFromCode(FlapBinary & FullHypnoInterp==3,Time,0,1,MinFlapDuration,MinGlidDuration,0);
IdxFlap0=TimeFlap0*Info.Fs;
IdxFlap1=TimeFlap1*Info.Fs;

FlapEvnt.Limits=[TimeFlap0 TimeFlap1];

for n=1:length(TimeGlid0)
    FlapEvnt.LogTemp=mean(Temperature(IdxFlap0(n):IdxFlap1(n)));
    FlapEvnt.Intensity=Flap(IdxFlap0(n):IdxFlap1(n));
    FlapEvnt.CVYPower=std(XYZ(2,IdxFlap0(n):IdxFlap1(n)))/mean(XYZ(2,IdxFlap0(n):IdxFlap1(n)));
    FlapEvnt.YPower=mean(XYZ(2,IdxFlap0(n):IdxFlap1(n)));
    FlapEvnt.Fqcy=mean(InstFreq(IdxFlap0(n):IdxFlap1(n)));
end



%gliding
GlidEvnt=[];

[TimeGlid0,TimeGlid1]=ExtractTimLimFromCode(~FlapBinary & FullHypnoInterp==3,Time,0,1,MinGlidDuration,MinFlapDuration,0);
IdxGlid0=TimeGlid0*Info.Fs;
IdxGlid1=TimeGlid1*Info.Fs;
GlidEvnt.Limits=[TimeGlid0 TimeGlid1];

for n=1:length(TimeGlid0)
    GlidEvnt.LogTemp=mean(Temperature(IdxGlid0(n):IdxGlid1(n)));
    GlidEvnt.Picth=atand(mean(XYZ(3,IdxGlid0(n):IdxGlid1(n))/mean(XYZ(1,IdxGlid0(n):IdxGlid1(n)))));
end












%reshape the data to get all the intervals of flap and glide
FlapDataReshaped = ReshapeData(FlapBinary, 60, Info.Fs, 0);
GlideDataReshaped = ReshapeData(~FlapBinary & FullHypnoInterp==3, 60, Info.Fs, 0);
TimeReshaped = ReshapeData(Time, 60, Info.Fs, 0);

%For every hour
nHours = size(FlapDataReshaped, 2);

S=struct;

%loop over each and every hour
for h = 1:nHours
    FlapbinaryHour = FlapDataReshaped(:, h);
    GlidebinaryHour = GlideDataReshaped(:, h);
    TimeHour = TimeReshaped(:, h);

    FlapbinaryHour = FlapbinaryHour(:)';
    GlidebinaryHour = GlidebinaryHour(:)';
    TimeHour = TimeHour(:)';     

    % Find transitions
    [TimeFlapH0,TimeFlapH1]=ExtractTimLimFromCode(FlapbinaryHour,TimeHour,0,1,0,0,0);
    IdxFlapH0=TimeFlapH0*Info.Fs;
    IdxFlapH1=TimeFlapH1*Info.Fs;

    [TimeGlidH0,TimeGlidH1]=ExtractTimLimFromCode(GlidebinaryHour,TimeHour,0,1,0,0,0);
    IdxGlidH0=TimeGlidH0*Info.Fs;
    IdxGlidH1=TimeGlidH1*Info.Fs;

    FlapAllBouts{h} = [TimeFlapH0 TimeFlapH1];
    GlidAllBouts{h} = [TimeGlidH0 TimeGlidH1];

    %Calculate total time flap per hour
    s.Time(h)=TimeHour(1,h);
    s.FlapDuration(h)=sum(FlapbinaryHour)/Info.Fs;
    s.GlidDuration(h)=sum(GlidebinaryHour)/Info.Fs;
    s.nbFlap(h)=length(TimeFlapH0);
    s.nbGlid(h)=length(TimeGlidH0);
    s.meanFlapDuration(h)=mean(TimeFlapH1-TimeFlapH0);
    s.meanGlidDuration(h)=mean(TimeGlidH1-TimeGlidH0);
    s.stdFlapDuration(h)=std(TimeFlapH1-TimeFlapH0);
    s.stdGlidDuration(h)=std(TimeGlidH1-TimeGlidH0);
    s.meanFlapDuration(isnan(s.meanFlapDuration)) = 0;
    s.meanGlidDuration(isnan(s.meanGlidDuration)) = 0;
    s.stdFlapDuration(isnan(s.stdFlapDuration)) = 0;
    s.stdGlidDuration(isnan(s.stdGlidDuration)) = 0;
    s.FlapGlidratio(h)=s.FlapDuration(h)/s.GlidDuration(h);
end
'loop works'

[~, baseName, ~] = fileparts(Info.ExpFileName);
saveFileName = [baseName '_TotalFlapGlid.mat'];       
save(saveFileName, 's')

fig=figure('position',[1 1 1280 720],'Units','normalized');
NbGraph=4;
High=0.9/NbGraph;

%plot temperature
h(1)=subplot('position',[0.05 0.05+High*3 0.9 High]);
[Xpatch,Ypatch]=GenarateXYPatch(1,[TimeScaleBin(1) TimeScaleBin(end)]);
Map=Generatecolormap(Info.State);
set(h(1),'ylim',[0 11])
hpatchHypno = patch('XData', Xpatch/60, 'YData', Ypatch+45, 'CDataMapping', 'direct', ...
    'Parent', h(1), 'EdgeColor', 'none', 'FaceColor', 'flat','FaceVertexCData', Map(FullHypno(1:end-1)+1, :));
colormap(h(1), Map);
hold(h(1), 'on');
plot(h(1), TimeScaleBin/60, FullHypno + 45, 'LineStyle', 'none');
plot(Time/60,Temperature,'k');
ylabel(sprintf('Ambient temperature\n (C)'));
grid on;
title(Name);
box off;
set(h(1),'ylim',[-2 47]);
drawnow;

% [y, m] = std(varargin)

% h(2) = subplot('position', [0.05 0.05+High*2 0.9 High]);
% plot(s.Time/60+60, s.FlapDuration, 'b'); hold on;
% plot(s.Time/60+60, s.GlidDuration, 'r');
% ylabel('Duration of event(s) per hour');
% grid on;
% title(Name);
% box off;
% set(h(2), 'ylim', [0 3500]);
% legend({'Flaps', 'Glides'});
% drawnow;

% plot Flapping
h(2)=subplot('position',[0.05 0.05+High*2 0.9 High]);
plot(Time/60,Flap,'k');
ylabel(sprintf('Flapping Intensity \n [5-15Hz]'));
grid on;
box off;
drawnow;

h(3)=subplot('position',[0.05 0.05+High 0.9 High]);
plot(s.Time/60+60, s.meanFlapDuration, 'b');hold on;
plot(s.Time/60+60, s.meanGlidDuration, 'r');hold on;
errorbar(s.Time/60+60, s.meanFlapDuration, s.stdFlapDuration, 'b.');
errorbar(s.Time/60+60, s.meanGlidDuration, s.stdGlidDuration, 'r.');
fill([s.Time/60+60 fliplr(s.Time/60+60)], [s.meanFlapDuration + s.stdFlapDuration fliplr(s.meanFlapDuration - s.stdFlapDuration)], ...
    'b', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
fill([s.Time/60+60 fliplr(s.Time/60+60)], [s.meanGlidDuration + s.stdGlidDuration fliplr(s.meanGlidDuration - s.stdGlidDuration)], ...
    'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
ylabel('Mean Duration of Events/h');
grid on;
box off;
set(h(3), 'ylim', [-100 100]);
legend({'Flaps', 'Glides'});
drawnow;

% % Also plot mean ± std between the last whole hour and the final time point
% idxPartial = s.Time/60 + 60 > floor(s.Time(end)/60 + 60);
% if any(idxPartial)
%     errorbar(mean(s.Time(idxPartial)/60 + 60), mean(s.meanFlapDuration(idxPartial)), std(s.meanFlapDuration(idxPartial)), 'bs', 'MarkerFaceColor', 'b');
%     errorbar(mean(s.Time(idxPartial)/60 + 60), mean(s.meanGlidDuration(idxPartial)), std(s.meanGlidDuration(idxPartial)), 'rs', 'MarkerFaceColor', 'r');
% end

%plot Flapping
% h(3)=subplot('position',[0.05 0.05+High 0.9 High]);
% plot(Time/60,Flap,'k');
% ylabel(sprintf('Flapping Intensity \n [5-15Hz]'));
% grid on;
% box off;
% drawnow;

%plot TF
h(4)=subplot('position',[0.05 0.05 0.9 High]);
pcolor(TimeTF/60,F, 10*log10(S1)');                     
shading('flat');
%define colormap
%colormap(parula(2048));
colormap(jet(2048));
ylabel('Acc Z (Hz)');
box off;

%define color limit
%get(h(2),'clim')
set(h(4),'clim',[-80   -2])

% datetick(h(2),'x','HH:MM');


linkaxes(h,'x');

%set new xlim
if isempty(Nbdays2Disp)
    NewXlim=[TimeTF(1) TimeTF(end)]/60;
    set(h(4),'xlim',NewXlim);
else
    NewXlim=[TimeTF(1) TimeTF(1)+1440*60*Nbdays2Disp]/60;
    set(h(4),'xlim',NewXlim);
end


set(h(1),'xticklabel',{});
set(h(2),'xticklabel',{});
set(h(3),'xticklabel',{});
xtick=get(h(4),'xtick');
xtickLabel=xtick/60/24+TimeAbs(1);
set(h(4),'xticklabel',datestr(xtickLabel,'HH:MM:SS'));

saveas(fig,fullfile(Info.FilesDir,[Name '-mean&std&flap' '.png']),'png');
set(fig,'units', 'pixels');
'done'


%plot night time
%detect light dark and sleep lim
NewTimeTFMin=NewXlim(1):60:NewXlim(end);
NewAbsTimeTF=NewTimeTFMin/60/24+TimeAbs(1);
[~,~,~,HH]=datevec(NewAbsTimeTF);
NightTF=HH>=NightTime(1) | HH<NightTime(2); 
LightTF=~NightTF;
ylim=get(h(1),'YLim');
[Xpatch1,Ypatch1]=GenarateXYPatchContinuous(find(diff([1 LightTF 1])==-1),find(diff([1 LightTF 1])==1));
Xpatch1(3:end,:)=Xpatch1(3:end,:)-1;
hold on;
patch(h(1),(NewTimeTFMin(Xpatch1))',Ypatch1*diff(ylim)+ylim(1),[0 0 0],'FaceAlpha',0.1,'edgecolor',[0 0 0],'LineWidth',2)
 'DONE'
% %xlabel('Date');

%plot
% hH=axes;
% [Xpatch,Ypatch]=GenarateXYPatch(1,[TimeScaleBin(1) TimeScaleBin(end)]);
% Map=Generatecolormap(Info.State);
% set(hH,'ylim',[0 11])
% hpatchHypno = patch('XData',Xpatch,'YData',Ypatch+4,'CDataMapping','direct','parent',hH, ...
%     'edgecolor','none','FaceColor','flat','FaceVertexCData',Map(FullHypno(1:end-1)+1,:));
% colormap(hH,Map);
% hold on;h(3)=subplot('position',[0.05 0.05 0.9 High]);
% plot(TimeScaleBin,FullHypno);


