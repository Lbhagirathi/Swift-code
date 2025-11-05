function plotstatespublish
%%This function plots the states for all the individuals over a 24h cycle
%%plot to show the amount of data we have and also the datetime is not the
%%same 
%%EXPFilename can be left empty
%%Load EXP file

EXPFileList = {'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\A11938.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp', ...
    };

fname{1}={load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\Raw Data_A11925-S8.mat','TimeAbs'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\All Flap_Glid Reshape_A11925-S8.mat'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\AllFlap_Glid Evnt_A11925-S8.mat')};
fname{2}={load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\Raw Data_A11911-S4 D+4.mat','TimeAbs'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\All Flap_Glid Reshape_A11911-S4 D+4.mat'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\AllFlap_Glid Evnt_A11911-S4 D+4.mat')};
fname{3}={load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\Raw Data_A11938.mat','TimeAbs'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\All Flap_Glid Reshape_A11938.mat'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\AllFlap_Glid Evnt_A11938.mat')};
fname{4}={load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\Raw Data_A11908.mat','TimeAbs'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\All Flap_Glid Reshape_A11908.mat'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\AllFlap_Glid Evnt_A11908.mat')};
fname{5}={load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\Raw Data_A11923.mat','TimeAbs'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\All Flap_Glid Reshape_A11923.mat'),load('C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\AllFlap_Glid Evnt_A11923.mat')};

Offset=[0 89/60 673/60 91/60 151/60];

fig=figure; hold on;

for i=1:length(fname)
    
    Info=loadEXP(EXPFileList{i});
    h(i)=subplot('position',[0.05,0.05+(i-1)*0.18,0.9,0.17]);

    SwiftBin=fname{i}{2}.SwiftBin;
    Time_hours=SwiftBin.Time/3600+Offset(i);

    idx=Time_hours<=80;
    Time_hours=Time_hours(idx);

    AreaColor=[Info.State([Info.State(:).Code]==0).Color;
        0.043,0.655,0.137;
        0.102,0.455,0.129;
        % 0.0,0,1;
        0,0,0.5;
        0.5,0.5,0.5;
        1,0,0];

    AreaData=[SwiftBin.PerUD;
              SwiftBin.PerInActNest;
              SwiftBin.PerActNest;
              % SwiftBin.PerShortGlid;
              SwiftBin.PerGlid;
              SwiftBin.PerNoneFlapGlid;
              SwiftBin.PerFlap];

    AreaData=AreaData(:,idx);

    ha=area(Time_hours,AreaData');
    for na=1:length(ha)
        ha(na).FaceColor=AreaColor(na,:);
    end

    set(gca,'XColor',[0 0 0],'YColor',[0 0 0],'TickLength',[0 0]);
    
    if i>1
        set(h(i),'xticklabel',{})
    end
    
    ylabel('%')
    box off;
    grid off;
end
hold on;
linkaxes(h, 'x');
xtick=get(h(1),'xtick');
StartHour=21.5-1/60;
xtickLabel=datestr((xtick+StartHour)/24,'HH:MM');
set(h(1),'xticklabel',xtickLabel);
xlabel(h(1), 'Time');

NightTime=[31/60 391/60,31/60+24 391/60+24,31/60+48 391/60+48,31/60+72 391/60+72];

for i = 1:2:length(NightTime)
    night_start = NightTime(i);
    night_end = NightTime(i+1);

    for ax = 1:length(h)
        xl = get(h(ax), 'XLim');

        patch_start = max(night_start, xl(1));
        patch_end = min(night_end, xl(2));

        if patch_end < patch_start
            continue
        end

        xpatch = [patch_start, patch_end, patch_end, patch_start];
        ylim_i = get(h(ax), 'YLim');
        ypatch = [ylim_i(1), ylim_i(1), ylim_i(2), ylim_i(2)];

        patch(h(ax), xpatch, ypatch, [0 0 0], ...
              'FaceAlpha', 0.1, 'EdgeColor', 'none', 'LineStyle', 'none');
    end
end


for i=5
    legend(ha, {'Undefined', 'Nest InActivity','Nest Activity', 'Glide', 'Foraging, Soaring and other' ,'Flap'}, ...
    'Location', 'northeast');
end

drawnow;

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'StatesPublish.pdf','ContentType','vector');