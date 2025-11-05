function plotflapglidpublish(EXPFilename)
%%This function plots a figure for the Fig 1. in the manuscript, which has
%%flapping(Red), gliding(Blue) and other(Grey) behaviours
%%EXPFilename can be empty 
%%Load the EXPFile

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '_slipanalyis.mat']));

Z=XYZ(3,:);

idx= Time>9490 & Time<9550;

idx1=Time>9498.92 & Time<9500.76;
idx2=Time>9509.74 & Time<9512.39;
idx3=Time>9515.28 & Time<9517.35;
idx4=Time>9520.85 & Time<9521.16;
idx5=Time>9525.46 & Time<9528.14;
idx6=Time>9534 & Time<9536.93;
idx7=Time>9546.8 & Time<9549.66;


fig=figure;
hold on;
plot(Time(idx),Z(idx),'Color',[1 0 0]);
plot(Time(idx1),Z(idx1),'Color',[0.5 0.5 0.5]);
plot(Time(idx2),Z(idx2),'Color',[0 0 1]);
plot(Time(idx3),Z(idx3),'Color',[0.5 0.5 0.5]);
plot(Time(idx4),Z(idx4),'Color',[0 0 1]);
plot(Time(idx5),Z(idx5),'Color',[0 0 1]);
plot(Time(idx6),Z(idx6),'Color',[0.5 0.5 0.5]);
plot(Time(idx7),Z(idx7),'Color',[0 0 1]);
set(gca,'XColor','none','YLim',[-2.2 2.2]);
ylabel('Z (G)','Color','k');
box off;
grid off;
hold on;

text(9520,-1.35,'1 min','HorizontalAlignment','center','FontWeight','bold');
hold off;
drawnow;

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'FlapGLidother.pdf','ContentType','vector');

