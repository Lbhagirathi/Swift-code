function [DateT,StationTem]=readTemperatureCSVfile(filename)
%%This function extracts the Ground temperature data extracted from the
%%nearest weather station and prepares for further processing in the
%%function 'PlotTemperature'
%%filename can be empty
%%load the CSV File which has the weather station data

if nargin==0  | isempty(filename) 
   [f,d]=uigetfile('*.csv') ;
  filename=fullfile (d,f);
end

% [DateT, StationTemp18]=
%% Set up the Import Options and import the data
opts = delimitedTextImportOptions("NumVariables", 4);

% Specify range and delimiter
opts.DataLines = [1, Inf];
opts.Delimiter = ";";

% Specify column names and types
opts.VariableNames = ["Date", "Time", "Temperature"];
opts.VariableTypes = ["char", "char", "double"];

% Specify file level properties
opts.ExtraColumnsRule = "ignore";
opts.EmptyLineRule = "read";

% Specify variable properties
opts = setvaropts(opts, ["Date", "Time"], "WhitespaceRule", "preserve");
opts = setvaropts(opts, ["Date", "Time"], "EmptyFieldRule", "auto");

% Import the data
temperatureTab= readtable(filename, opts);
temperatureCell = table2cell(temperatureTab);
DateVec=datevec(temperatureCell(:,1),'yyyy-mm-dd');
DateVectemp=datevec(temperatureCell(:,2),'HH:MM:SS');
DateVec(:,4:6)=DateVectemp(:,4:6);
clear DateVectemp;

DateT = datetime(DateVec);
DateT.TimeZone = 'UTC';
DateT = datetime(DateT, 'TimeZone', '+02:00');
StationTem=cat(1,temperatureCell{:,3});

% figure,
% plot(DateT,StationTemp18)
