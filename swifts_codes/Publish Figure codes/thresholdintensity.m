function thresholdintensity(EXPFilename)
%%Schematic of how the different behaviour are separated in the Flap
%%Variable
%%EXPFilename can be empty
%%Load EXP file

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '_slipanalyis.mat']));

Swift.Settings.FlapSmoothWin=0.1;
Swift.Settings.FlapFreq=[5 15];

Z=XYZ(3,:);

FlapFilt=FiltData(Z,'bp',Info.Fs,Swift.Settings.FlapFreq,10);

%reprocess flap:
Flap=movmean(abs(hilbert(FlapFilt)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));

idx= Time>9490 & Time<9550;

fig=figure;
plot(Time(idx),Flap(idx),'Color',[0 0 0]);
yline(0.3,'color',[1 0 0],'LineWidth',1);
yline(0.1,'color',[0 0 1],'LineWidth',1);
x_text=min(Time(idx));
text(x_text,0.3,'0.3','Color',[1 0 0],'HorizontalAlignment','right','VerticalAlignment','bottom');
text(x_text,0.1,'0.1','Color',[0 0 1],'HorizontalAlignment','right','VerticalAlignment','bottom');
set(gca,'XColor','none','YLim',[0 1.5],'YColor',[0 0 0],'TickLength',[0 0])
ylabel(sprintf('Flapping Intensity \n [5-15]Hz'));
grid off;
box off;
drawnow;

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'thresholdintensity.pdf','ContentType','vector');