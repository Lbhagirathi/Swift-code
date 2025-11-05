function plotActogram(EXPFilename)

Info=loadEXP(EXPFilename);

%Load data which is already processed from ExtractSwiftBehavParameters fun
[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'Time','TimeAbs');
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'GlidEvnt','FlapEvnt','NoneFlapEvnt');
load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
load(fullfile(Info.FilesDir,['Temp_' Name '.mat']))
'data loaded'

% Durations
Glid_duration_sec=(GlidEvnt.Limits(:,2)'-GlidEvnt.Limits(:,1)')';
Flap_duration_sec=(FlapEvnt.Limits(:,2)'-FlapEvnt.Limits(:,1)')';

% Absolute times
Glid_absTime=GlidEvnt.Limits(:,1)'/(60*60*24)+TimeAbs(1);
Flap_absTime=FlapEvnt.Limits(:,1)'/(60*60*24)+TimeAbs(1);

% Extract hours
[~,~,~,HH_glide]=datevec(Glid_absTime);
[~,~,~,HH_flap]=datevec(Flap_absTime);

% Column vectors
HH_glide=HH_glide(:);
Glid_duration_sec=Glid_duration_sec(:);

HH_flap=HH_flap(:);
Flap_duration_sec=Flap_duration_sec(:);

% Hourly accumulation
glide_duration_hourly=accumarray(HH_glide+1,Glid_duration_sec,[24,1]);
flap_duration_hourly=accumarray(HH_flap+1,Flap_duration_sec,[24,1]);

% Polar plot angles
theta=linspace(0,2*pi,25);
theta=theta(:);

% Match data length to theta
g=[glide_duration_hourly;glide_duration_hourly(1)];
f=[flap_duration_hourly;flap_duration_hourly(1)];

% Plot
figure;
polarplot(theta,g,'Color',[0, 0, 1],'LineWidth',2); hold on;
% polarplot(theta, f, 'Color', [1, 0, 0], 'LineWidth', 2);

pax=gca;
pax.ThetaDir='clockwise';
pax.ThetaZeroLocation='top'; 
title('Actogram of Glide Duration each hour of the day');

% rlim([0, max([g;f])*1.1]);
rlim([0,max(g)*1.1]);
thetaticks(0:30:330);
thetaticklabels({'00','02','04','06','08','10','12','14','16','18','20','22'});

legend('Glide','Location','southoutside');
drawnow;

figure;
% polarplot(theta, g, 'Color', [0, 0, 1], 'LineWidth', 2); 
polarplot(theta,f,'Color',[1, 0, 0],'LineWidth',2);hold on;

pax=gca;
pax.ThetaDir='clockwise';
pax.ThetaZeroLocation='top'; 
title('Actogram of Flap Duration each hour of the day');

rlim([0,max(f)*1.1]);
thetaticks(0:30:330);
thetaticklabels({'00','02','04','06','08','10','12','14','16','18','20','22'});

legend('Flap','Location','southoutside');
drawnow;

saveas(fig,fullfile(Info.FilesDir,['Individual Actogram' Name '.png']),'png');
set(fig,'units','pixels');
'done'