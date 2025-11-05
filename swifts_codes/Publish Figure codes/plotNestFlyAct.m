function plotNestFlyAct
%%This function saves the different states duration per Swift.settings.timebin in a .mat file which will later be used for plotting
%%using function 'plotNestGlidPer'
%%Give fullfilepath for the EXPFile

EXPFileList = {'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#6 A11925-S8\A11925-S8.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\#1 A11938-S2\D+1\A11938.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
        'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp', ...
    };

for i=1:length(EXPFileList)
    
    Info=loadEXP(EXPFileList{i});
    [ ~,Name]=fileparts(Info.ExpFileName);
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'Time');
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
    load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));

    Time=Time(end)/3600;

    NestActper=((sum(diff(NestEvntAct.Limits,1,2))/3600)/Time)*100;
    NestInActper=((sum(diff(NestEvntInAct.Limits,1,2))/3600)/Time)*100;
    Glideper=((sum(diff(GlidEvnt.Limits,1,2))/3600)/Time)*100;
    Flapper=((sum(diff(FlapEvnt.Limits,1,2))/3600)/Time)*100;
    Otherper=((sum(diff(NoneFlapEvnt.Limits,1,2))/3600)/Time)*100-Glideper;
    Undefinedper=(100-(NestActper+NestInActper+Glideper+Flapper+Otherper));

    PercentageStatespublish(i, :) = [NestActper NestInActper Glideper Flapper Otherper Undefinedper];

end

save('PercentageStatespublish.mat', 'PercentageStatespublish');
