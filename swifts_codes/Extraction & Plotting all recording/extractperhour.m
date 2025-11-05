function extractperhour(EXPFilename)
%%This function extracts different parameters per hour
%%EXPFilename can be empty 
%%load EXPFile

Info=loadEXP(EXPFilename);

[ ~,Name]=fileparts(Info.ExpFileName);
load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');

Swift.Settings.BinDurationMin=60;

FullHypnoInterp=interp1(TimeHypno,FullHypno,Time,'previous','extrap');

%reshape the data to get all the intervals of flap and glide
FlapBinary=RemoveShortEvents(FlapBinary & FullHypnoInterp==3,Info.Fs,Swift.Settings.MinFlapDuration);
FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,Swift.Settings.MinGlidDuration);
FlapDataReshaped=ReshapeData(FlapBinary, Swift.Settings.BinDurationMin, Info.Fs, 0);

GlideDataReshaped = ReshapeData(GlidBinary,Swift.Settings.BinDurationMin, Info.Fs, 0);
NoneFlapGlidReshaped=ReshapeData(~GlidBinary & ~FlapBinary & FullHypnoInterp==3,Swift.Settings.BinDurationMin, Info.Fs, 0);
NestInActDataReshaped = ReshapeData(NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
NestActDataReshaped = ReshapeData(~NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
    
TimeReshaped = ReshapeData(Time, Swift.Settings.BinDurationMin, Info.Fs, 0);

%For every hour
nHours = size(FlapDataReshaped, 2);

SwiftBin=[];
    %loop over each and every hour
    for h = 1:nHours
        FlapbinaryHour = FlapDataReshaped(:, h)';
        GlidebinaryHour = GlideDataReshaped(:, h)';
        CurrentTimeReshape = TimeReshaped(:, h)';

        idxFlapOk=FlapEvnt.Limits(:,1)>=CurrentTimeReshape(1) & FlapEvnt.Limits(:,1)<=CurrentTimeReshape(end);
        idxGlidOk=GlidEvnt.Limits(:,1)>=CurrentTimeReshape(1) & GlidEvnt.Limits(:,1)<=CurrentTimeReshape(end);
        IdxNoneFlapGlidOk=NoneFlapEvnt.Limits(:,1)>=CurrentTimeReshape(1) & NoneFlapEvnt.Limits(:,1)<=CurrentTimeReshape(end);

        idxGlidShortOk=GlidEvnt.Limits(:,1)>=CurrentTimeReshape(1) & GlidEvnt.Limits(:,1)<=CurrentTimeReshape(end) & diff(GlidEvnt.Limits,1,2)<=Swift.Settings.ShortLongGlidSec;
        idxGlidLongOk=GlidEvnt.Limits(:,1)>=CurrentTimeReshape(1) & GlidEvnt.Limits(:,1)<=CurrentTimeReshape(end) & diff(GlidEvnt.Limits,1,2)>=Swift.Settings.ShortLongGlidSec;

        if  isempty(idxFlapOk)==0
            %Calculate total time flap per hour
            SwiftBin.Time(h)=(CurrentTimeReshape(1)+CurrentTimeReshape(end))/2;
            SwiftBin.TimeAbs(h)=Info.BinFiles(1).TStart+SwiftBin.Time(h)/3600/24;

            SwiftBin.PerFlap(h)=sum(FlapDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerGlid(h)=sum(GlideDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerInActNest(h)=sum(NestInActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerActNest(h)=sum(NestActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerNoneFlapGlid(h)=sum(NoneFlapGlidReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;

            SwiftBin.PerShortGlid(h)=sum(diff(GlidEvnt.Limits(idxGlidShortOk,:),1,2)) /60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerLongGlid(h)=sum(diff(GlidEvnt.Limits(idxGlidLongOk,:),1,2)) /60/Swift.Settings.BinDurationMin*100;

            SwiftBin.PerUD(h)=100-SwiftBin.PerFlap(h)-SwiftBin.PerGlid(h)-SwiftBin.PerInActNest(h)-SwiftBin.PerActNest(h)-SwiftBin.PerNoneFlapGlid(h);

            SwiftBin.stdGlidDuration(h)=std(diff(GlidEvnt.Limits(idxGlidOk,:),1,2));
            SwiftBin.meanGlidDuration(h)=mean(diff(GlidEvnt.Limits(idxGlidOk,:),1,2));
            SwiftBin.meanpitchDuration(h)=mean(GlidEvnt.Pitch(idxGlidOk));
            SwiftBin.stdpitchDuration(h)=mean(GlidEvnt.Pitch(idxGlidOk));
        end
    end

save(fullfile(Info.FilesDir,['All Flap_Glid Reshape_perhour_' Name '.mat']),'SwiftBin');