function plotGlideDuration
%%this function makes a violin plot to show the Glide duration for every
%%individual
%%Give the fullfile path 

EXPFileList = {
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\A11938.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp'
};
GlidEvntDuration=[];
group_inx=[];

for i=1:length(EXPFileList)
    Info=loadEXP(EXPFileList{i});
    
    [~,Name]=fileparts(Info.ExpFileName);
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']));
    
    GlidEvntDuration=cat(1,GlidEvntDuration,diff(GlidEvnt.Limits,1,2));
    group_inx = cat(1,group_inx,i*ones(length(GlidEvnt.Limits),1));

    condition_names{i} = Name;

    group_names{i}=Name;

end

fig=figure; hold on;
h = daviolinplot(GlidEvntDuration,'groups',group_inx,'outsymbol','k+',...
    'boxcolors','same','scatter',1,'jitter',1,'xtlabels', condition_names,...
    'legend',group_names);
ylabel('Gliding Duration');
xl = xlim; xlim([xl(1)-0.1, xl(2)+0.2]); % make more space for the legend
set(gca,'ylim',[0 35],'FontSize',10);
grid on;

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'Gliddurationallind.pdf','ContentType','vector');