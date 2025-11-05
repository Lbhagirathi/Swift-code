function PlotAllHist
%%This function plots the histogram for Gliding and other behaviours
%%The full path of the AllFlap_Glid Evnt file from all the individuals are
%%required

fname{1}=fullfile('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#6 A11925-S8\MAT\AllFlap_Glid Evnt_A11925-S8.mat');
fname{2}=fullfile("C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#3 A11911-S4\D+4\MAT\AllFlap_Glid Evnt_A11911-S4 D+4.mat");
fname{3}=fullfile('C:\Users\L Bhagirathi\Downloads\Apus apus\2019 07 swifts\Wild_Data\#1 A11938-S2\D+1\MAT\AllFlap_Glid Evnt_A11938.mat');
fname{4}=fullfile("C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\02 A11908 2018-07-10\MAT Files\AllFlap_Glid Evnt_A11908.mat");
fname{5}=fullfile("C:\Users\L Bhagirathi\Downloads\Apus apus\2018 07 Swifts\01 A11923 2018-07-09\MAT Files\AllFlap_Glid Evnt_A11923.mat");

%Plot All GLid histogram
fig_hist_Glid = figure;
bin_width=0.001;
edges = 0:bin_width:2;

for n=1:length(fname)
    load(fname{n})
    hold on;
    [N, ~]=histcounts(myDBA(FullHypnoInterp==2), edges);
    N_normalized=N/sum(N)*bin_width;
    bin_center=edges(1:end-1)+bin_width/2;
    plot(bin_center,N_normalized);
end

xline(0.1, 'color', [0 0 1], 'LineWidth', 1);
yl=ylim;
text(0.1, yl(1), '0.1', 'Color', [0 0 1], ...
'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
ylabel('Density');
xlabel('DBA');
set(gca, 'YColor', [0 0 0],'xlim',[0 1]);
grid on;
title('Normalized Nest DBA Distribution');
box off;

ids = cellfun(@(x) regexp(x, 'A11\d+', 'once', 'match'), fname, 'UniformOutput', false);
legend(ids, 'Interpreter', 'none');

set(fig_hist_Glid, 'PaperPositionMode', 'auto')
exportgraphics(fig_hist_Glid,'Nest Histogram.pdf','ContentType','vector');
'done'


%Plot the histogram NoneFlapEvnt.DBA
fig_hist_DBA = figure;
bin_width=0.01;
edges = 0:bin_width:1;

for n=1:length(fname)
    load(fname{n})
    hold on;
    [N, ~] = histcounts(NoneFlapEvnt.DBA, edges);
    N_normalized=N/sum(N)*bin_width;
    bin_center=edges(1:end-1)+bin_width/2;
    plot(bin_center,N_normalized);
end

yl=ylim;
xline(0.1, 'color', [0 0 1], 'LineWidth', 1);
text(0.1, yl(1), '0.1', 'Color', [0 0 1], ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
ylabel('Density');
xlabel('DBA');
set(gca, 'YColor', [0 0 0]);
grid on;
title('Normalized Non-Flap DBA Distribution');
box off;

ids = cellfun(@(x) regexp(x, 'A11\d+', 'once', 'match'), fname, 'UniformOutput', false);
legend(ids, 'Interpreter', 'none');

set(fig_hist_DBA, 'PaperPositionMode', 'auto')
exportgraphics(fig_hist_DBA,'Non-Flap_histogram.pdf','ContentType','vector');
'done'
