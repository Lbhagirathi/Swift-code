function plotRawDataNest(EXPFilename)
%%This function plots the Raw Overview data of the accelerometer channels
%%for the manuscript while the bird is in the nest
%%EXPFilename can be left empty
%%Load the exp file

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '_slipanalyis.mat']));

X=XYZ(1,:);
Y=XYZ(2,:);
Z=XYZ(3,:);

% EEG1=LowPwr(1,:);
% EEG2=LowPwr(2,:);
% EEG3=LowPwr(3,:);
% EEG4=LowPwr(4,:);

idx= Time>28000 & Time<28030;

fig=figure('position',[1 1 1280 720],'units','normalize');

h(1)=subplot('position',[0.05 0.05+0.6 0.9 0.28]);
plot(Time(idx),X(idx),'Color',[0 0.6 0.2]);
set(gca, 'XColor', 'none', 'YLim', [-2 2]);
ylabel('X (G)', 'Color', 'k');
box off;
grid off;
drawnow;

h(2)=subplot('position',[0.05 0.05+0.3 0.9 0.28]);
plot(Time(idx),Y(idx),'Color',[0 0.6 0.2]);
set(gca, 'XColor', 'none', 'YLim', [-2 2]);
ylabel('Y (G)', 'Color','k');
box off;
grid off;
drawnow;

h(3)=subplot('position',[0.05 0.05 0.9 0.28]);
plot(Time(idx),Z(idx),'Color',[0 0.6 0.2]);
set(gca, 'XColor', 'none', 'YLim', [-2 2]);
ylabel('Z (G)','Color','k');
box off;
grid off;
axes(h(3)); hold on;
% plot([28000 28030],[-1.2 -1.2],'color',[0 0 0],'LineWidth',1.5);
% plot([28000 28030],[-1.25 -1.25],'color',[0 0 0],'LineWidth',1.5);
text(28015, -1.35, '30 sec', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
hold off;
drawnow;

linkaxes(h,'x');

for i = 1:length(h)
    set(h(i), 'XTick', [], 'XTickLabel', []);
end

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig, 'Nest Acc.pdf', 'ContentType', 'vector');