function plotNestGlidPer
%%This function plots a violin plot showing percentage inactive while in the nest and percentage inactive while flying
%%load the .mat file made from plotFlyAct

load("C:\Users\L Bhagirathi\Downloads\PercentageStatespublish.mat")

NestActper=PercentageStatespublish(:,1);
NestInActper=PercentageStatespublish(:,2);
Glideper=PercentageStatespublish(:,3);
Flapper=PercentageStatespublish(:,4);
Otherper=PercentageStatespublish(:,5);

NestInActRatio=(NestInActper./(NestInActper+NestActper))*100;
GlideRatio=(Glideper./(Glideper+Flapper+Otherper))*100;

Y=[NestInActRatio;GlideRatio];

group = [repmat({'Inactivity in nest'},length(NestInActRatio),1);
         repmat({'Gliding in Flight (Inactivity)'},length(GlideRatio),1)];

fig=figure;
v=violinplot(Y, group);
v(1).ViolinColor=[0 0 1];
v(2).ViolinColor=[0 1 0];
ylabel('Percentage');
grid on;
title('Percentage Inactivity in flight and nest');

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'Inactivitypercentageinnestandflight.pdf','ContentType','vector');