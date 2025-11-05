Swifts sleep during inactivity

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

function plotAllEEG(EXPFilename)
%%This function plots the EEG data which was extracted in 'function ExtractSwiftBehavParameters(EXPFilename,XYZChan,TempChan,EEGChan,Process)'
%%EXPFilename can be empty

function plotAllrecordingSwift(EXPFilename,Nbdays2Disp)
%%This function plots the Raw Data including the temperature data from the
%%weather station and also the logger temperature data + It plots the time
%%frequency + the states + the hypnogram + the flap and Glide duration
%%
%EXPFilename could be empty
%nbday2disp number of dfay to display if empty will display the whole data set
%load the exp file

function PlotFlapGlipEvnt(EXPFilename)
%%%EXPFilename could be empty
%load the exp file
%%This function plots the flap and glide events and all the extracted data
%%which can be useful

function [DateT,StationTem]=readTemperatureCSVfile(filename)
%%This function extracts the Ground temperature data extracted from the
%%nearest weather station and prepares for further processing in the
%%function 'PlotTemperature'
%%filename can be empty
%%load the CSV File which has the weather station data

function PlotTemperatures(EXPFilename)
%%This function extracts the reinterprets the temperature data extracted
%%from the logger and the ones extracted from the Weather station at 1Hz
%%sampling freq
%%EXPFilename can be empty
%%load the exp file

function extractperhour(EXPFilename)
%%This function extracts different parameters per hour
%%EXPFilename can be empty 
%%load EXPFile

% function t=ConvertInTable(S)
%%This code extarcts the max min std mean for the required parameter and
%%finally can be stored in xlsx file

function histpublish
%%This function plots the histogram of the variable Flap and plots all the
%%individuals in the same graph with the y axis being density (PDF)
%%EXPFileList Path needs to be correct

function PlotAllHist
%%This function plots the histogram for Gliding and other behaviours
%%The full path of the AllFlap_Glid Evnt file from all the individuals are
%%required

function plotflapglidpublish(EXPFilename)
%%This function plots a figure for the Fig 1. in the manuscript, which has
%%flapping(Red), gliding(Blue) and other(Grey) behaviours
%%EXPFilename can be empty 
%%Load the EXPFile

function plotGlideDuration
%%this function makes a violin plot to show the Glide duration for every
%%individual
%%Give the fullfile path 

function plothighaltglide
%%This function plots the glid durations during high altitude and descent
%%state
%%Give the full exp path to plot this

function plotNestFlyAct
%%This function saves the different states duration per Swift.settings.timebin in a .mat file which will later be used for plotting
%%Give fullfilepath for the EXPFile

function plotNestGlidPer
%%This function plots a violin plot showing percentage inactive while in the nest and percentage inactive while flying
%%load the .mat file made from plotFlyAct

function plotphasepref
%%this function plots a box plot to show the percentage Inactivity while flight and
%%while in the nest per 4hours of the day to show the rhythmicity if any
%%Give the fullfilepath for the exp file

function plotRawDataFlight(EXPFilename)
%%This function plots the Raw Overview data of the accelerometer channels for the manuscript
%%EXPFilename can be left empty
%%Load the exp file

function plotRawDataNest(EXPFilename)
%%This function plots the Raw Overview data of the accelerometer channels
%%for the manuscript while the bird is in the nest
%%EXPFilename can be left empty
%%Load the exp file

function plotstatespublish
%%This function plots the states for all the individuals over a 24h cycle
%%plot to show the amount of data we have and also the datetime is not the
%%same 
%%EXPFilename can be left empty
%%Load EXP file

function plotTimeFreq(EXPFilename)
%%This function plots the overview of the timefrequency and the temperature
%%+ the hypnogram + the Flap Binary
%%EXPFilename can be left empty
%%Load EXP file

function thresholdintensity(EXPFilename)
%%Schematic of how the different behaviour are separated in the Flap
%%Variable
%%EXPFilename can be empty
%%Load EXP file