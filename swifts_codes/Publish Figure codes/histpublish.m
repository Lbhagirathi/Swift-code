function histpublish
%%This function plots the histogram of the variable Flap and plots all the
%%individuals in the same graph with the y axis being density (PDF)
%%EXPFileList Path needs to be correct

EXPFileList = {
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\A11908.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\A11923.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#6 A11925-S8\A11925-S8.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#3 A11911-S4\D+4\A11911-S4 D+4.exp', ...
    'C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#1 A11938-S2\D+1\A11938.exp'
};

fig=figure;

for n=1:length(EXPFileList)
    Info=loadEXP(EXPFileList{n});
    [~,Name]=fileparts(Info.ExpFileName);

    load(fullfile(Info.FilesDir,['Raw Data_' Name '.mat']));
    
    Swift.Settings.FlapSmoothWin=0.1;
    
    %reprocess flap:
    Flap=movmean(abs(hilbert(FlapFilt)),floor(Info.Fs*Swift.Settings.FlapSmoothWin));
    
    %plot hypnogram
    %extract histogram
    bin_width=0.03;
    edges=0:bin_width:3;
    [N,~]=histcounts(Flap,edges);
    hold on;
    N_normalized=N/sum(N)*bin_width;
    bin_center=edges(1:end-1)+bin_width/2;
    plot(bin_center,N_normalized);
    
end

xline(0.3,'color',[1 0 0],'LineWidth',1);
xline(0.1,'color',[0 0 1],'LineWidth',1);
y_text=min(N_normalized);
text(0.3,y_text,'0.3','Color',[1 0 0],'HorizontalAlignment','center','VerticalAlignment','top');
text(0.1,y_text,'0.1','Color',[0 0 1],'HorizontalAlignment','center','VerticalAlignment','top');
set(gca,'XColor',[0 0 0],'YColor',[0 0 0],'TickLength',[0 0]);
set(gca,"XLim",[0 1.25])
ylabel('Density');
xlabel('Flap Intensity');
grid off,
box off;
title('Flap Intensity distribution [5-15] Hz');

for n = 1:length(EXPFileList)
    filename = EXPFileList{n};
    id = regexp(filename, 'A11\d+', 'once', 'match');
    ids{n} = id;
    legend(ids, 'Interpreter', 'none');
end

set(fig, 'PaperPositionMode', 'auto')
exportgraphics(fig,'HistogramFlap.pdf','ContentType','vector');