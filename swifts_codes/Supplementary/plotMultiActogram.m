function plotMultiActogram

EXPFileList = {
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\A11938.exp'
};

n=length(EXPFileList);
colors=lines(n);
theta=linspace(0, 2*pi, 25)';

%Plot Glide
fig=figure('Name','Glide Actogram');
pax1=polaraxes;
hold(pax1,'on');

for i=1:n
    Info=loadEXP(EXPFileList{i});
    [~,Name]=fileparts(Info.ExpFileName);
    
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'TimeAbs');
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'GlidEvnt');
    
    Glid_duration_sec=GlidEvnt.Limits(:,2)-GlidEvnt.Limits(:,1);
    Glid_absTime=GlidEvnt.Limits(:,1) / (60*60*24) + TimeAbs(1);
    [~,~,~,HH_glide]=datevec(Glid_absTime);
    
    g=accumarray(HH_glide+1,Glid_duration_sec,[24,1])/60;
    g=[g; g(1)];
    
    polarplot(pax1,theta,g,'Color',colors(i,:),'LineWidth',1.5);
end

pax1.ThetaDir='clockwise';
pax1.ThetaZeroLocation='top';
rlim(pax1,'auto');
thetaticks(0:30:330);
thetaticklabels({'00','02','04','06','08','10','12','14','16','18','20','22'});
title(pax1,'Glid Duration (in min)');
ids = cellfun(@(x) regexp(x,'A11\d+','match','once'),EXPFileList,'UniformOutput',false);
legend(pax1,ids,'Interpreter','none','Location','southoutside');
pax1.FontSize=6.5;

saveas(fig,'Multi Actogram_Glid .png','png');
set(fig,'units','pixels');
'done'



%Plot Flap
fig=figure('Name','Flap Actogram');
pax2=polaraxes;
hold(pax2,'on');

for i=1:n
    Info=loadEXP(EXPFileList{i});
    [~,Name]=fileparts(Info.ExpFileName);
    
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'TimeAbs');
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'FlapEvnt');
    
    Flap_duration_sec=FlapEvnt.Limits(:,2)-FlapEvnt.Limits(:,1);
    Flap_absTime=FlapEvnt.Limits(:,1)/(60*60*24)+TimeAbs(1);
    [~,~,~,HH_flap]=datevec(Flap_absTime);
    
    f=accumarray(HH_flap + 1, Flap_duration_sec, [24,1])/60;
    f=[f; f(1)];
    
    polarplot(pax2,theta,f,'Color',colors(i,:),'LineWidth',1.5);
end

pax2.ThetaDir='clockwise';
pax2.ThetaZeroLocation='top';
rlim(pax2,'auto');
thetaticks(0:30:330);
thetaticklabels({'00','02','04','06','08','10','12','14','16','18','20','22'});
title(pax2,'Flap Duration (in min)');
ids=cellfun(@(x) regexp(x,'A11\d+','match','once'),EXPFileList,'UniformOutput',false);
legend(pax2,ids,'Interpreter','none','Location','southoutside');
pax2.FontSize=6.5;

saveas(fig,'Multi Actogram_Flap .png','png');
set(fig,'units','pixels');
'done'


%Plot NoneFlap
fig=figure('Name','Foraging & other Actogram');
pax3=polaraxes;
hold(pax3,'on');

for i=1:n
    Info=loadEXP(EXPFileList{i});
    [~,Name]=fileparts(Info.ExpFileName);
    
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'TimeAbs');
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'NoneFlapEvnt');

    Swift.Settings.GlidDBAThresh=0.1;
    idEvntglid=NoneFlapEvnt.DBA<=Swift.Settings.GlidDBAThresh;
    
    NoneFlap_duration_sec=NoneFlapEvnt.Limits(~idEvntglid,2)-NoneFlapEvnt.Limits(~idEvntglid,1);
    NoneFlap_absTime=NoneFlapEvnt.Limits(~idEvntglid,1)/(60*60*24)+TimeAbs(1);
    [~,~,~,HH_noneflap]=datevec(NoneFlap_absTime);
    
    n=accumarray(HH_noneflap+1,NoneFlap_duration_sec,[24,1])/60;
    n=[n; n(1)];
    
    polarplot(pax3,theta,n,'Color',colors(i,:),'LineWidth',1.5);
end

pax3.ThetaDir='clockwise';
pax3.ThetaZeroLocation='top';
rlim(pax3,'auto');
thetaticks(0:30:330);
thetaticklabels({'00','02','04','06','08','10','12','14','16','18','20','22'});
title(pax3,'Foraging & other Duration (in min)');
ids=cellfun(@(x) regexp(x,'A11\d+','match','once'),EXPFileList,'UniformOutput',false);
legend(pax3,ids,'Interpreter','none','Location','southoutside');
pax3.FontSize=6.5;

saveas(fig,'Multi Actogram_non-flap .png','png');
set(fig,'units','pixels');
'done'
