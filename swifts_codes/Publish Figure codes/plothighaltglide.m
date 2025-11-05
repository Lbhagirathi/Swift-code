function plothighaltglide
%%This function plots the glid durations in box plot during high altitude and descent
%%state
%%Give the full exp path to plot this

EXPFileList = {
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp'
};

GlideDurations=[];

group_inx= [];
condition_names = {};
group_names = {};
GroupDataLow={};
GroupDataHigh={};
nbVal=[];
Data={};

for i=1:length(EXPFileList)
    Info=loadEXP(EXPFileList{i});
    [~, Name]=fileparts(Info.ExpFileName);
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'GlidEvnt');

    idx_High=ismember(GlidEvnt.State,[8 9]);
    durationsHigh=diff(GlidEvnt.Limits(idx_High,:),1,2);
    GroupDataHigh{i}=durationsHigh;

    idx_Low=GlidEvnt.State == 3 ;
    durationsLow=diff(GlidEvnt.Limits(idx_Low,:),1,2);
    GroupDataLow{i}=durationsLow;
    
    nbVal(i,1:2)=[length(GroupDataHigh{i})  length(GroupDataLow{i})];

    condition_names{i}=Name;
end

group_names={'High Alt','Low alt'};
GlideDurations=NaN(max(nbVal(:,1))+max(nbVal(:,2)),length(EXPFileList));

for n=1:length(EXPFileList)
    GlideDurations(1:length(GroupDataHigh{n}),n)=GroupDataHigh{n};
    GlideDurations(max(nbVal(:,1))+1:max(nbVal(:,1))+length(GroupDataLow{n}),n)=GroupDataLow{n};
end
group_inx=[ones(max(nbVal(:,1)),1);2*ones(max(nbVal(:,2)),1)];

fig1=figure;

hold on;

h1=daboxplot(GlideDurations,'groups',group_inx,...
'outsymbol','kx',...
    'xtlabels', condition_names,'fill',0,'legend',group_names(1:2));
% an alternative color scheme for some plots
% c =  [0.45, 0.80, 0.69;...
%       0.98, 0.40, 0.35;...
%       0.55, 0.60, 0.79;...
%       0.90, 0.70, 0.30]; 
% h = daviolinplot(GlideDurations,'groups',group_inx,'outsymbol','k+',...
%     'xtlabels', condition_names,'color',c,'scatter',2,'jitter',1,...
%     'box',1,'boxcolors','same',
%     'boxspacing',1.1,'legend',group_names);
% 
% h = daviolinplot(GlideDurations,'groups',group_inx,...
%     'xtlabels', condition_names,'violin','full',...
%     'boxcolors','w'); 
% 

ylabel('(s)');
title ('Glide duration')
ylim([0,25]);
grid on
set(gca,'FontSize',9.5);

set(fig1, 'PaperPositionMode', 'auto')
exportgraphics(fig1,'HighLowAltGlid.pdf','ContentType','vector');

