function plotphasepref
%%this function plots a box plot to show the percentage Inactivity while flight and
%%while in the nest per 4hours of the day to show the rhythmicity if any
%%Give the fullfilepath for the exp file


EXPFileList = {
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\A11938.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp'...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp',
};


Hourly=[];

for i=1:length(EXPFileList)
    Info=loadEXP(EXPFileList{i});
    
    [~,Name]=fileparts(Info.ExpFileName);
    load(fullfile(Info.FilesDir, ['All Flap_Glid Reshape_perhour_' Name '.mat']));

    HourBins=hour(SwiftBin.TimeAbs);

    NbHour=4;
    
    for h=1:24/NbHour

        currhours=(0:NbHour-1)+(h-1)*NbHour;
        idx=ismember(HourBins,currhours);

        % Hourly.PerFlap{h}(i)=nanmean(SwiftBin.PerFlap(idx));
        Hourly{1}(i,h)=nanmean(SwiftBin.PerGlid(idx));
        % Hourly.PerNoneFlapGlid(h,i)=nanmean(SwiftBin.PerNoneFlapGlid(idx));

        % Hourly.PerNestAct(h,i)=nanmean(SwiftBin.PerActNest(idx));
        Hourly{2}(i,h)=nanmean(SwiftBin.PerInActNest(idx));
        % Hourly.PerNest(h,i)=(nanmean(SwiftBin.PerActNest(idx)))+(nanmean(SwiftBin.PerInActNest(idx)));
        condition_names{h} = sprintf('%d-%d h',currhours(1), currhours(end));
    end
end

group_names = {'Glid', 'Nest Inactivity' };

c1 =  [0 0 1;...
      0 0 1;...
      0 0 1;...
      0 0 1];

c2 =  [0 1 0;...
      0 1 0;...
      0 1 0;...
      0 1 0];

fig1=figure; hold on;
rng('default')
subplot(1,2,1)
h = daboxplot(Hourly{1},'linkline',1,...
    'xtlabels', condition_names,'legend',group_names(1),...
    'whiskers',0,'outliers',1,'outsymbol','r*','scatter',2,'boxalpha',0.6,'color',c1);
ylabel('%'); ylim([0 20]);
xl = xlim; xlim([xl(1), xl(2)]);
set(gca,'FontSize',12)
grid on;

subplot(1,2,2)
h2 = daboxplot(Hourly{2}(1:4,:),'linkline',1,...
    'xtlabels', condition_names,'legend',group_names(2),...
    'whiskers',0,'outliers',1,'outsymbol','r*','scatter',2,'boxalpha',0.6,'color',c2);
ylabel('%'); ylim([0 100]);
xl = xlim; xlim([xl(1), xl(2)]);
set(gca,'FontSize',12)
grid on
set(fig1, 'PaperPositionMode', 'auto')
exportgraphics(fig1,'gliding and nesting hourly.pdf','ContentType','vector');
