function ExtractSwiftBehavParameters(EXPFilename,XYZChan,TempChan,EEGChan,Process)
%%this function extracts the raw data and also the FlapGlidEvnts and FlapGlidReshape from the loaded exp file
%%EXPFilename can be left empty so as to load from the directory
%%XYZChan for 2018 individuals [6 7 8] and for 2019 individuals [7 8 9]
%%TempChan is 5 for 2018 ones and 6 for 2019 ones
%%EEGChan = [1 2 3 4]
%%Process can be 1 or 2 or 3 separately and can also be together depending
%%on which part you want to extract if together [1 2 3]
%%Process 1 - Raw DAta
%%Process 2 - FlapGlidEvnts
%%Process 3 - FlapGlidReshape

if nargin==3
    Process=[1 2 3];
end
if isempty(Process)==1
    Process=[1 2 3];
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
T0Min=0;
DurationMin=inf;

Swift=[];
%extract data
Swift.Settings.FlapFreq=[5 15];
Swift.Settings.DBAFreq=1;
Swift.Settings.EEGFreq=[2 12];
Swift.Settings.AngleFreq=1;
Swift.Settings.FlapSmoothWin=0.1;
Swift.Settings.DBASmoothWin=0.1;
Swift.Settings.MinFlapDuration=0.2;
Swift.Settings.FlapThresh=0.3;
Swift.Settings.MinGlidDuration=0.1;
Swift.Settings.NightTime=[22 4];
Swift.Settings.XYZChan=XYZChan;
Swift.Settings.EEGChan=EEGChan;
Swift.Settings.TempChan=TempChan;
Swift.Settings.BinDurationMin=15;
Swift.Settings.ShortLongGlidSec=2;
Swift.Settings.GlidDBAThresh=0.1;
Swift.Settings.MinNestInActDuration=0.1;
Swift.Settings.MinNestActDuration=0.1;
Swift.Settings.EEGWin=1;

%Load Data
Info=loadEXP(EXPFilename);
[ ~,Name]=fileparts(Info.ExpFileName);

%extract raw data
if sum(ismember(Process,1)==1)

    %extract the data
    [Data,Time,TimeAbs]=ExtractContinuousData([],Info,[XYZChan TempChan],T0Min*60,(T0Min+DurationMin)*60,[],1,0);
    XYZ=Data(1:3,:);
    Temperature=Data(4,:);
    clear Data;
    
    %get nan idx
    Z=XYZ(3,:);
    idNaN=isnan(Z);
    
    X=XYZ(1,:);

    TempFilt=movmean(Temperature,Info.Fs*10);

    %DC Remove
    Z=Z-mean(Z(~idNaN));

    %replace nan by 0
    Z(idNaN)=0;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%extract flapping period
    FlapFilt=FiltData(Z,'bp',Info.Fs,Swift.Settings.FlapFreq,10);
    AngleDataFilt=atand(FiltData(Z,'lp',Info.Fs,Swift.Settings.AngleFreq,10)./FiltData(X,'lp',Info.Fs,Swift.Settings.AngleFreq,10));

    EEGChanName = Info.ChLabel(1:4);

    %extract eeg power 2-12Hz
    [LowPwr,Time,TimeAbs]=ExtractContinuousData([],Info,EEGChan,T0Min*60,(T0Min+DurationMin)*60,[],1,0);
    LowPwr(:,idNaN)=0;
    LowPwr=movmean(abs(hilbert(FiltData(LowPwr*1e6,'bp',Info.Fs,Swift.Settings.EEGFreq,10))),floor(Info.Fs*Swift.Settings.EEGWin),2);
    LowPwr(:,idNaN)=NaN;

    %extractBehavStates
    [FullHypno,~,TimeHypno,~]=ExtractFullHypno(Info);

    save(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'XYZ','FlapFilt','TempFilt','AngleDataFilt','Time','TimeAbs','FullHypno','TimeHypno','LowPwr','EEGChanName');
    'Raw data saved'
else
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat'])); 
    'Raw data loaded'
end

%extract flap and glid event
if sum(ismember(Process,2)==1)

    Info2=loadEXP(fullfile(Info.FilesDir,[Info.ExpFileName(1:end-4) '_2.exp']));
    [FullHypno2,~,TimeBin2]=ExtractFullHypno(Info2);

    Swift.Info=Info;
    %reinterpolate hypno at 128Hz
    FullHypnoInterp=interp1(TimeHypno,FullHypno,Time,'previous','extrap');

    Flap=movmean(abs(hilbert(FlapFilt)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));

    Z=XYZ(3,:);
    idNaN=isnan(Z);

    %DC Remove
    Z=FiltData(Z,'hp',Info.Fs,Swift.Settings.DBAFreq,10);

    %replace nan by 0
    Z(idNaN)=0;
    myDBA=movmean(abs(hilbert(Z)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));
   
    InstFreq=[movmean(instfreq(FlapFilt,Info.Fs,'method','hilbert'),Info.Fs);NaN];

    %compute time frequency
    MTT.Movingwin=[5 2];%win and step
    MTT.BandWidth=1;
    MTT.Taper=3;
    MTT.params.trialave = 1;
    MTT.params.Fs = Info.Fs;%will be filled after
    MTT.params.tapers = [MTT.BandWidth MTT.Movingwin(1) 2*MTT.BandWidth*MTT.Movingwin(1)-MTT.Taper];
    MTT.params.fpass = [1 20];
    MTT.params.pad = 0;

    %filter the data
    %get nan idx
    Z=XYZ(3,:);
    idNaN=isnan(Z);

    %DC Remove
    Z=Z-mean(Z(~idNaN));

    %replace nan by 0
    Z(idNaN)=0;
    Zf=FiltData(Z,'hp',Info.Fs,1,10);

    %Process the time frequency analysis
    [S,T,F]=mtspecgramc(Zf,MTT.Movingwin,MTT.params);
    TF.FlapTimeAbs=TimeAbs(1)+T/3600/24;
    TF.Time=Time(1)+T;
    TF.S=S;
    TF.F=F;
    TF.Settings=MTT;

    FlapBinary=Flap>Swift.Settings.FlapThresh;
    
    FlapEvnt=[];
    %FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
    % %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
    [TimeFlap0,TimeFlap1]=ExtractTimLimFromCode(FlapBinary & FullHypnoInterp==3,Time,0,1,Swift.Settings.MinFlapDuration,Swift.Settings.MinGlidDuration,0);
    IdxFlap0=TimeFlap0*Info.Fs+1;
    IdxFlap1=TimeFlap1*Info.Fs;            

    FlapEvnt.Limits=[TimeFlap0' TimeFlap1'];

    for n=1:length(IdxFlap0)
        FlapEvnt.LogTemp(n)=nanmean(TempFilt(IdxFlap0(n):IdxFlap1(n)));
        FlapEvnt.Intensity(n)=nanmedian(Flap(IdxFlap0(n):IdxFlap1(n)));
        FlapEvnt.DBA(n)=nanmedian(myDBA(IdxFlap0(n):IdxFlap1(n)));
        FlapEvnt.CVYPower(n)=nanstd(XYZ(2,IdxFlap0(n):IdxFlap1(n)))/nanmean(XYZ(2,IdxFlap0(n):IdxFlap1(n)));
        FlapEvnt.YPower(n)=nanmean(abs(XYZ(2,IdxFlap0(n):IdxFlap1(n))));
        FlapEvnt.Fqcy(n)=nanmean(InstFreq(IdxFlap0(n):IdxFlap1(n)));
        
        FlapEvnt.State(n)=mode(FullHypno2(TimeBin2>=floor(TimeFlap0(n)) & TimeBin2<=ceil(TimeFlap1(n))));
    end

    %gliding
    NoneFlapEvnt=[];

    [TimeGlid0,TimeGlid1]=ExtractTimLimFromCode(~FlapBinary & FullHypnoInterp==3,Time,0,1,Swift.Settings.MinGlidDuration,Swift.Settings.MinFlapDuration,0);
    IdxGlid0=TimeGlid0*Info.Fs+1;
    IdxGlid1=TimeGlid1*Info.Fs;
    NoneFlapEvnt.Limits=[TimeGlid0' TimeGlid1'];

    for n=1:length(TimeGlid0)
        NoneFlapEvnt.LogTemp(n)=mean(TempFilt(IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.Pitch(n)=mean(AngleDataFilt(IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.Intensity(n)=nanmedian(Flap(IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.DBA(n)=nanmedian(myDBA(IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.CVYPower(n)=nanstd(XYZ(2,IdxGlid0(n):IdxGlid1(n)))/nanmean(XYZ(2,IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.YPower(n)=nanmean(XYZ(2,IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.Fqcy(n)=nanmean(InstFreq(IdxGlid0(n):IdxGlid1(n)));
        NoneFlapEvnt.State(n)=mode(FullHypno2(TimeBin2>=floor(TimeGlid0(n)) & TimeBin2<=ceil(TimeGlid1(n))));
        % NestEvntInact.LowFreq(1,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(2,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(3,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(4,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
    end

    idEvntglid=NoneFlapEvnt.DBA<=Swift.Settings.GlidDBAThresh;

    GlidBinary=IndexVectFromLim(NoneFlapEvnt.Limits(idEvntglid,:)',Time);
    
    GlidEvnt.Limits=NoneFlapEvnt.Limits(idEvntglid,:);
    GlidEvnt.Pitch=NoneFlapEvnt.Pitch(idEvntglid);
    GlidEvnt.LogTemp=NoneFlapEvnt.LogTemp(idEvntglid);
    GlidEvnt.Intensity=NoneFlapEvnt.Intensity(idEvntglid);
    GlidEvnt.CVYPower=NoneFlapEvnt.CVYPower(idEvntglid);
    GlidEvnt.YPower=NoneFlapEvnt.YPower(idEvntglid);
    GlidEvnt.Fqcy=NoneFlapEvnt.Fqcy(idEvntglid);
    GlidEvnt.DBA=NoneFlapEvnt.DBA(idEvntglid);
    GlidEvnt.State=NoneFlapEvnt.State(idEvntglid);
   
    % NestEvntInact.LowFreq(1,n)=nNoneFlapEvnt.EEG
    % NestEvntInact.LowFreq(2,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
    % NestEvntInact.LowFreq(3,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
    % NestEvntInact.LowFreq(4,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));

    NestInActBinary=myDBA<0.1 & FullHypnoInterp==2;

    NestEvntInAct=[];
    %FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
    % %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
    [TimeNestInAct0,TimeNestInAct1]=ExtractTimLimFromCode(NestInActBinary,Time,0,1,Swift.Settings.MinNestInActDuration,Swift.Settings.MinNestActDuration,0);
    IdxInActNest0=TimeNestInAct0*Info.Fs+1;
    IdxInActNest1=TimeNestInAct1*Info.Fs;

    NestEvntInAct.Limits=[TimeNestInAct0' TimeNestInAct1'];
    
    for n=1:length(IdxInActNest0)
        NestEvntInAct.LogTemp(n)=nanmean(TempFilt(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.Intensity(n)=nanmedian(Flap(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.DBA(n)=nanmedian(myDBA(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.CVYPower(n)=nanstd(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)))/nanmean(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.YPower(n)=nanmean(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)));
        % NestEvntInact.LowFreq(1,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(2,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(3,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(4,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
    end

    NestEvntAct=[];
    %FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
    %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
    [TimeNestAct0,TimeNestAct1]=ExtractTimLimFromCode(~NestInActBinary & FullHypnoInterp==2,Time,0,1,Swift.Settings.MinNestActDuration,Swift.Settings.MinNestInActDuration,0);
    IdxActNest0=TimeNestAct0*Info.Fs+1;
    IdxActNest1=TimeNestAct1*Info.Fs;

    NestEvntAct.Limits=[TimeNestAct0' TimeNestAct1'];
    
    for n=1:length(IdxActNest0)
        NestEvntAct.LogTemp(n)=nanmean(TempFilt(IdxActNest0(n):IdxActNest1(n)));
        NestEvntAct.Intensity(n)=nanmedian(Flap(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntAct.DBA(n)=nanmedian(myDBA(IdxActNest0(n):IdxActNest1(n)));
        NestEvntAct.CVYPower(n)=nanstd(XYZ(2,IdxActNest0(n):IdxActNest1(n)))/nanmean(XYZ(2,IdxActNest0(n):IdxActNest1(n)));
        NestEvntAct.YPower(n)=nanmean(XYZ(2,IdxActNest0(n):IdxActNest1(n)));
        % NestEvntInact.LowFreq(1,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(2,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(3,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(4,n)=nanmedian(LowPwr(IdxNest0(n):IdxNest1(n)));
    end

    save(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'FlapBinary','GlidBinary','FlapEvnt','NoneFlapEvnt','GlidEvnt','Swift','TF','NestEvntInAct','FullHypnoInterp','myDBA','NestInActBinary','NestEvntAct');
    'Flap Glid Events saved'

    %sqve evemt for slipanalysis
    Event.Deb=[FlapEvnt.Limits(:,1)'  GlidEvnt.Limits(:,1)'];
    Event.End=[FlapEvnt.Limits(:,2)'  GlidEvnt.Limits(:,2)'];
    Event.Type=[zeros(1,size(FlapEvnt.Limits,1)) ones(1,size(GlidEvnt.Limits,1))];
    Data=[];
    Data.Event=Event;
    Data.Settings(1).Chan=[XYZChan(3) XYZChan(3)];
    Data.Settings(2).Chan=[XYZChan(3) XYZChan(3)];
    save(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '_slipanalyis.mat']),'Data')
 
else
    load(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat'])');
    'Flap Glid Events loaded'
end



%extract  data per bin
if sum(ismember(Process,3)==1)
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%%%%%reshape data per bin
    %reinterpolate hypno at 128Hz
    FullHypnoInterp=interp1(TimeHypno,FullHypno,Time,'previous','extrap');

    %reshape the data to get all the intervals of flap and glide
    FlapBinary=RemoveShortEvents(FlapBinary & FullHypnoInterp==3,Info.Fs,Swift.Settings.MinFlapDuration);
    FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,Swift.Settings.MinGlidDuration);
    FlapDataReshaped=ReshapeData(FlapBinary, Swift.Settings.BinDurationMin, Info.Fs, 0);

    
    % GlidBinary=RemoveShortEvents(GlidBinary,Info.Fs,Swift.Settings.MinGlidDuration);
    % GlidBinary=MergeClosedEvents(GlidBinary,Info.Fs,Swift.Settings.MinFlapDuration);
    GlideDataReshaped = ReshapeData(GlidBinary,Swift.Settings.BinDurationMin, Info.Fs, 0);

    NoneFlapGlidReshaped=ReshapeData(~GlidBinary & ~FlapBinary & FullHypnoInterp==3,Swift.Settings.BinDurationMin, Info.Fs, 0);

    NestInActDataReshaped = ReshapeData(NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
    NestActDataReshaped = ReshapeData(~NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
    % UDDataReshaped = ReshapeData(FullHypnoInterp==0 | FullHypnoInterp==5, Swift.Settings.BinDurationMin, Info.Fs, 0);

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

        % idxGlidShortOk=GlidEvnt.Limits(:,1)>=CurrentTimeReshape(1) & GlidEvnt.Limits(:,1)<=CurrentTimeReshape(end) & diff(GlidEvnt.Limits,1,2)<=Swift.Settings.ShortLongGlidSec;
        % idxGlidLongOk=GlidEvnt.Limits(:,1)>=CurrentTimeReshape(1) & GlidEvnt.Limits(:,1)<=CurrentTimeReshape(end) & diff(GlidEvnt.Limits,1,2)>=Swift.Settings.ShortLongGlidSec;

        if  isempty(idxFlapOk)==0
            %Calculate total time flap per hour
            SwiftBin.Time(h)=(CurrentTimeReshape(1)+CurrentTimeReshape(end))/2;
            SwiftBin.TimeAbs(h)=Info.BinFiles(1).TStart+SwiftBin.Time(h)/3600/24;

            SwiftBin.PerFlap(h)=sum(FlapDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerGlid(h)=sum(GlideDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;

            SwiftBin.PerInActNest(h)=sum(NestInActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerActNest(h)=sum(NestActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerNoneFlapGlid(h)=sum(NoneFlapGlidReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;

            SwiftBin.PerGlid(h)=sum(diff(GlidEvnt.Limits(idxGlidOk,:),1,2))/60/Swift.Settings.BinDurationMin*100;
            % SwiftBin.PerLongGlid(h)=sum(diff(GlidEvnt.Limits(idxGlidLongOk,:),1,2))/60/Swift.Settings.BinDurationMin*100;

            SwiftBin.PerUD(h)=100-SwiftBin.PerFlap(h)-SwiftBin.PerGlid(h)-SwiftBin.PerInActNest(h)-SwiftBin.PerActNest(h)-SwiftBin.PerNoneFlapGlid(h);

            SwiftBin.nbFlapPerHour(h)=sum(idxFlapOk)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbNoneFlapGlidperHour(h)=sum(IdxNoneFlapGlidOk)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbGlidPerHour(h)=sum(idxGlidOk)*60/Swift.Settings.BinDurationMin;
            % SwiftBin.nbShortGlidPerHour(h)=sum(idxGlidShortOk)*60/Swift.Settings.BinDurationMin;
            % SwiftBin.nbLongGlidPerHour(h)=sum(idxGlidLongOk)*60/Swift.Settings.BinDurationMin;

            SwiftBin.stdFlapDuration(h)=std(diff(FlapEvnt.Limits(idxFlapOk,:),1,2));
            SwiftBin.meanFlapDuration(h)=mean(diff(FlapEvnt.Limits(idxFlapOk,:),1,2));
            SwiftBin.stdIntensityFlapping(h)=std(FlapEvnt.Intensity(idxFlapOk));
            SwiftBin.meanIntensityFlapping(h)=mean(FlapEvnt.Intensity(idxFlapOk));
            SwiftBin.stdFqcyFlapping(h)=std(FlapEvnt.Fqcy(idxFlapOk));
            SwiftBin.meanFqcyFlapping(h)=mean(FlapEvnt.Fqcy(idxFlapOk));

            idxclimb=FlapEvnt.State==7;
            idxhighalt=FlapEvnt.State==8;
            idxdescent=FlapEvnt.State==9;

            SwiftBin.meanFqcyFlappingClimb(h)=mean(FlapEvnt.Fqcy(idxclimb));
            SwiftBin.meanFqcyFlappingHighAlt(h)=mean(FlapEvnt.Fqcy(idxhighalt));
            SwiftBin.meanFqcyFlappingDescent(h)=mean(FlapEvnt.Fqcy(idxdescent));
            
            SwiftBin.nbNoneFlapGlidperHourClimb(h)=sum(idxclimb)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbNoneFlapGlidperHourhighalt(h)=sum(idxhighalt)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbNoneFlapGlidperHourdescent(h)=sum(idxdescent)*60/Swift.Settings.BinDurationMin;

            SwiftBin.nbGlidPerHourClimb(h)=sum(idxclimb)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbGlidPerHourhighalt(h)=sum(idxhighalt)*60/Swift.Settings.BinDurationMin;
            SwiftBin.nbGlidHourdescent(h)=sum(idxdescent)*60/Swift.Settings.BinDurationMin;

            SwiftBin.stdNoneFlapGlidDuration(h)=std(diff(NoneFlapEvnt.Limits(IdxNoneFlapGlidOk,:),1,2));
            SwiftBin.meanNoneFlapGlidDuration(h)=mean(diff(NoneFlapEvnt.Limits(IdxNoneFlapGlidOk,:),1,2));
            SwiftBin.stdIntensityNoneFlapGlid(h)=std(NoneFlapEvnt.Intensity(IdxNoneFlapGlidOk));
            SwiftBin.meanIntensityNoneFlapGlid(h)=mean(NoneFlapEvnt.Intensity(IdxNoneFlapGlidOk));
            SwiftBin.stdFqcyNoneFlapGlid(h)=std(NoneFlapEvnt.Fqcy(IdxNoneFlapGlidOk));
            SwiftBin.meanFqcyNoneFlapGlid(h)=mean(NoneFlapEvnt.Fqcy(IdxNoneFlapGlidOk));
            
            SwiftBin.stdGlidDuration(h)=std(diff(GlidEvnt.Limits(idxGlidOk,:),1,2));
            SwiftBin.meanGlidDuration(h)=mean(diff(GlidEvnt.Limits(idxGlidOk,:),1,2));
            SwiftBin.meanpitchDuration(h)=mean(GlidEvnt.Pitch(idxGlidOk));
            SwiftBin.stdpitchDuration(h)=mean(GlidEvnt.Pitch(idxGlidOk));

            SwiftBin.meanGlidTemperature(h)=mean(GlidEvnt.LogTemp(idxGlidOk));
            SwiftBin.stdGlidTemperature(h)=std(GlidEvnt.LogTemp(idxGlidOk));
        end
    end


    save(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']),'SwiftBin','Swift');

    'Processed data save'
else
    load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
    'Processed data loaded'
end




% 
% %save the Flapping events to import in SLipanalysis
% Data.Settings(1).Chan=[9 9];
% Data.Settings(2).Chan=[9 9];
% Data.Settings(3).Chan=[9 9];
% Data.Event.End=TimeFlap1;
% Data.Event.Deb=TimeFlap0;
% Data.Event.Type=repmat(0,1,length(TimeFlap1));
% save(fullfile(Info.FilesDir,['EventFlapping_' Name '.mat']),'Data');

%LongtestFlap
% [LongestDur,LongestIdx]=max(TimeFlap1-TimeFlap0);
% plot longest flap
% figure;plot(Flap(IdxFlap0(LongestIdx):IdxFlap1(LongestIdx)));
% 
% %Longtest Glid
% [LongestGlidDur,LongestGlidIdx]=max(TimeGlid1-TimeGlid0);
% TimeGlid0(LongestGlidIdx)/60
% datestr(RecordingStart+(TimeGlid0(LongestGlidIdx)/60/60/24),'yyyy/mm/dd HH:MM:SS')


%nesting period

