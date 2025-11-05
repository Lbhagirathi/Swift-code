function ExtractSwiftBoxData(EXPFilename,XYZChan,TempChan,EEGChan,Process)
%%%%this function extracts the raw data from the Expfile of box recordings and also the FlapGlidEvnts and FlapGlidReshape from the loaded exp file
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
    Process=[1 2 3]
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

    %DC Remove
    Z=Z-mean(Z(~idNaN));

    %replace nan by 0
    Z(idNaN)=0;

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%extract flapping period
    AngleDataFilt=atand(FiltData(Z,'lp',Info.Fs,Swift.Settings.AngleFreq,10)./FiltData(X,'lp',Info.Fs,Swift.Settings.AngleFreq,10));

    EEGChanName = Info.ChLabel(1:4);

    %extract eeg power 2-12Hz
    [LowPwr,Time,TimeAbs]=ExtractContinuousData([],Info,EEGChan,T0Min*60,(T0Min+DurationMin)*60,[],1,0);
    LowPwr(:,idNaN)=0;
    LowPwr=movmean(abs(hilbert(FiltData(LowPwr*1e6,'bp',Info.Fs,Swift.Settings.EEGFreq,10))),floor(Info.Fs*Swift.Settings.EEGWin),2);
    LowPwr(:,idNaN)=NaN;

    %extractBehavStates
    [FullHypno,~,TimeHypno,~]=ExtractFullHypno(Info);

    save(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']),'XYZ','AngleDataFilt','Time','TimeAbs','Temperature','FullHypno','TimeHypno','LowPwr','EEGChanName');
    'Raw data saved'
   
else
    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat'])); 
    'Raw data loaded'
end

%extract flap and glid event
if sum(ismember(Process,2)==1)


    Swift.Info=Info;
    %reinterpolate hypno at 128Hz
    FullHypnoInterp=interp1(TimeHypno,FullHypno,Time,'previous','extrap');
    Z=XYZ(3,:);
    idNaN=isnan(Z);

    %DC Remove
    Z=FiltData(Z,'hp',Info.Fs,Swift.Settings.DBAFreq,10);

    %replace nan by 0
    Z(idNaN)=0;
    myDBA=movmean(abs(hilbert(Z)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));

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

    NestInActBinary=myDBA<0.1 & FullHypnoInterp==2;

    NestEvntInAct=[];
    %FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
    % %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
    [TimeNestInAct0,TimeNestInAct1]=ExtractTimLimFromCode(NestInActBinary,Time,0,1,Swift.Settings.MinNestInActDuration,Swift.Settings.MinNestActDuration,0);
    IdxInActNest0=TimeNestInAct0*Info.Fs+1;
    IdxInActNest1=TimeNestInAct1*Info.Fs;

    NestEvntInAct.Limits=[TimeNestInAct0' TimeNestInAct1'];
    
    for n=1:length(IdxInActNest0)
        NestEvntInAct.LogTemp(n)=nanmean(Temperature(IdxInActNest0(n):IdxInActNest1(n)));
        % NestEvntInact.Intensity(n)=nanmedian(Flap(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.DBA(n)=nanmedian(myDBA(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.CVYPower(n)=nanstd(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)))/nanmean(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntInAct.YPower(n)=nanmean(XYZ(2,IdxInActNest0(n):IdxInActNest1(n)));
        % NestEvntInact.LowFreq(1,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(2,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(3,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(4,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
    end

    NestEvntAct=[];
    %FlapBinary=RemoveShortEvents(FlapBinary,Info.Fs,MinFlapDuration);
    % %FlapBinary=MergeClosedEvents(FlapBinary,Info.Fs,MinGlidDuration);
    [TimeNestAct0,TimeNestAct1]=ExtractTimLimFromCode(~NestInActBinary & FullHypnoInterp==2,Time,0,1,Swift.Settings.MinNestActDuration,Swift.Settings.MinNestInActDuration,0);
    IdxActNest0=TimeNestAct0*Info.Fs+1;
    IdxActNest1=TimeNestAct1*Info.Fs;

    NestEvntAct.Limits=[TimeNestAct0' TimeNestAct1'];
    
    for n=1:length(IdxActNest0)
        NestEvntAct.LogTemp(n)=nanmean(Temperature(IdxActNest0(n):IdxActNest1(n)));
        % NestEvntInact.Intensity(n)=nanmedian(Flap(IdxInActNest0(n):IdxInActNest1(n)));
        NestEvntAct.DBA(n)=nanmedian(myDBA(IdxActNest0(n):IdxActNest1(n)));
        NestEvntAct.CVYPower(n)=nanstd(XYZ(2,IdxActNest0(n):IdxActNest1(n)))/nanmean(XYZ(2,IdxActNest0(n):IdxActNest1(n)));
        NestEvntAct.YPower(n)=nanmean(XYZ(2,IdxActNest0(n):IdxActNest1(n)));
        % NestEvntInact.LowFreq(1,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(2,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(3,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
        % NestEvntInact.LowFreq(4,n)=nanmedian(EEG2-12(IdxNest0(n):IdxNest1(n)));
    end

    save(fullfile(Info.FilesDir,['AllFlap_Glid Evnt_' Name '.mat']),'Swift','TF','NestEvntInAct','FullHypnoInterp','myDBA','NestInActBinary','NestEvntAct');
    'Flap Glid Events saved'

    %sqve evemt for slipanalysis
    Event.Deb=[NestEvntInAct.Limits(:,1)'  NestEvntAct.Limits(:,1)'];
    Event.End=[NestEvntInAct.Limits(:,2)'  NestEvntAct.Limits(:,2)'];
    Event.Type=[zeros(1,size(NestEvntInAct.Limits,1)) ones(1,size(NestEvntAct.Limits,1))];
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

    NestDataReshaped=ReshapeData(FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
    NestInActDataReshaped=ReshapeData(NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);
    NestActDataReshaped=ReshapeData(~NestInActBinary & FullHypnoInterp==2 , Swift.Settings.BinDurationMin, Info.Fs, 0);

    TimeReshaped=ReshapeData(Time, Swift.Settings.BinDurationMin, Info.Fs, 0);

    %For every hour
    nHours = size(NestDataReshaped, 2);

    SwiftBin=[];
    %loop over each and every hour
    for h = 1:nHours
        NestbinaryHour = NestDataReshaped(:, h)';
        CurrentTimeReshape = TimeReshaped(:, h)';

        IdxInActNestOk=NestEvntInAct.Limits(:,1)>=CurrentTimeReshape(1) & NestEvntInAct.Limits(:,1)<=CurrentTimeReshape(end);
        IdxActNestOk=NestEvntAct.Limits(:,1)>=CurrentTimeReshape(1) & NestEvntAct.Limits(:,1)<=CurrentTimeReshape(end);

        if  isempty(IdxInActNestOk)==0
            %Calculate total time flap per hour
            SwiftBin.Time(h)=(CurrentTimeReshape(1)+CurrentTimeReshape(end))/2;
            SwiftBin.TimeAbs(h)=Info.BinFiles(1).TStart+SwiftBin.Time(h)/3600/24;

            SwiftBin.PerInActNest(h)=sum(NestInActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;
            SwiftBin.PerActNest(h)=sum(NestActDataReshaped(:,h))/Info.Fs/60/Swift.Settings.BinDurationMin*100;  

            SwiftBin.PerUD(h)=100-SwiftBin.PerInActNest(h)-SwiftBin.PerActNest(h);
        end
    end

    save(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']),'SwiftBin','Swift');

    'Processed data save'
else
    load(fullfile(Info.FilesDir,['All Flap_Glid Reshape_' Name '.mat']));
    'Processed data loaded'
end
