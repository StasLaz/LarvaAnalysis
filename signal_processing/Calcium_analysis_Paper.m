% Script to analyse calcium data and make figures
clear
% myColor = [106/255, 86/255, 164/255]; % TrpA1-C;Trpa1ins color of the plot 
% myColor = [217/255, 83/255, 25/255]; % TrpA1-A color of the plot
 myColor = [1/255, 1/255, 1/255]; % Black
%% Settings: paths
% data_folder - folder with the <recording>_data.csv files written by
%               signal_extraction/calcium_imaging.m. The file dialogs in this
%               script open here. Edit it to match your computer and run this
%               section first. The signal_processing folder of the repository
%               must be on the MATLAB path (it holds
%               bleaching_correction_from_files.m).
data_folder = 'C:\path\to\h5_recordings';
%% Script to choose the signal and make files with that signal only
% 

% Clear workspace
% clear;
% close all;



% Prompt the user to select an Excel file
[FileNames, PathName] = uigetfile('*.xls*;*.xlsx*;*.csv*' , 'Select data files',data_folder,'MultiSelect','on');

% Change path to the folder with the data
 cd(PathName)


% Check if the user canceled the file selection
if isequal(FileNames, 0)
    disp('User canceled the file selection.');
    return;
end

% Ensure FileNames is a cell array even if only one file is selected
if ischar(FileNames)
    FileNames = {FileNames};
end

% Process each selected file
for fileIdx = 1:length(FileNames)
    % Load the data from the current Excel file
    filePath = fullfile(PathName, FileNames{fileIdx});
    data = readtable(filePath);
    
    % Extract time data from column #1
    time = data{:, 1};
    
    % Extract temperature data from column #2
    temperature = data{:, 2};
    % Extract reference data from column #4
    reference = data{:, 4};
    
    % Extract fluorescent signals (columns #4 and onwards)
    signals = data{:, 5:end};
    
    % Get the number of fluorescent signals
    numSignals = size(signals, 2);
    
    % Plot temperature and fluorescent signals
    figure('Position',[300,300,600,600]);
    subplot(2, 1, 1);
    plot(time, temperature, 'r');
    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    
    subplot(2, 1, 2);
    plot(time, signals);
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
    legend(arrayfun(@(x) ['Signal ', num2str(x)], 1:numSignals, 'UniformOutput', false)); % Adjust the legend as per the number of signals
    
    % Prompt the user to select which signals to keep
    [signalIndices,tf] = listdlg('PromptString', 'Select signals to keep:', ...
                            'SelectionMode', 'multiple', ...
                            'ListString', arrayfun(@(x) ['Signal ', num2str(x)], 1:numSignals, 'UniformOutput', false));
    if isequal(tf, 0)
        disp('User canceled the file selection.');
        continue;
    end
    % Filter the signals based on the user's selection
    selectedSignals = signals(:, signalIndices);
    % Save the extracted data to a new Excel file
    outputFileName = fullfile(PathName, ['selected_', FileNames{fileIdx},]);
    writetable(table(time, temperature, selectedSignals,reference), outputFileName);
    
    disp(['Selected data saved to ', outputFileName]);
    
    % Close the figure before processing the next file
    close all;
end

disp('Processing complete.');

%% Run Bleaching correction
% tau for temps:    336 for 18C, 
%                   240 for 22C, 
%                   217 for 24C, 
%                   195 for 26C, 
%                   168 for 28C)
bleaching_correction_from_files();


%%
ramp='ramp2b_';    % default is 'ramp1_'


% Prompt the user to select an Excel file
[FileNames, PathName] = uigetfile('*.xls*;*.xlsx*;*.csv*' , 'Select data files',data_folder,'MultiSelect','on');

% Check if the user canceled the file selection
if isequal(FileNames, 0)
    disp('User canceled the file selection.');
    return;
end

% Ensure FileNames is a cell array even if only one file is selected
if ischar(FileNames)
    FileNames = {FileNames};
end

% Process each selected file
for fileIdx = 1:length(FileNames)
    starting = 15; % How many data points before the chosen (Default 34 wich is 15 sec)
    cutoff = 15; % How many data points after the chosen (Default 20)
    % Load the data from the current Excel file
    filePath = fullfile(PathName, FileNames{fileIdx});
    data = readtable(filePath);
    
    % Extract time data from column #1
    time = data{:, 1};
    
    % Extract temperature data from column #3
    temperature = data{:, 2};
    
    % Extract fluorescent signals (columns #4 and onwards)
    signal = data{:, 3};
    
    % Plot temperature and fluorescent signals
    figure('Position',[100,100,1200,800]);
    subplot(2, 1, 1);
    plot(time, temperature, 'r');
    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    
    subplot(2, 1, 2);
    plot(time, signal);
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
      
    % Allow the user to select two time points
    disp('Please select two time points on the fluorescent signals plot.');
    [x, ~] = ginput(2);
    % firstTimePoint = round(x(1));
    % secondTimePoint = round(x(2));

    % Find the indices corresponding to the selected time points
    % [~, firstIdx] = min(abs(time - firstTimePoint));
    [~, firstIdx] = min(abs(time - x(1) + starting));
    % [~, secondIdx] = min(abs(time - secondTimePoint));
    [~, secondIdx] = min(abs(time - x(2) - cutoff));

    % Calculate the indices for the data to be saved
    startIndex = max(firstIdx, 1); % Ensure the index is not less than 1
    endIndex = min(secondIdx, length(time)); % Ensure the index does not exceed the data length

    % Extract the relevant data
    OutTable = data(startIndex:endIndex, 1:end);
    
    % Save the extracted data to a new Excel file
    outputFileName = fullfile(PathName, [ramp, FileNames{fileIdx}]);
    writetable(OutTable, outputFileName);
    
    disp(['Selected data saved to ', outputFileName]);
    
    % Close the figure before processing the next file
    close all;
end

disp('Processing complete.');

%% Plot figures
% Clear workspace
warning('off')
clearvars -except data_folder
% close all;
% what signal to use (default is 3, corrected is 4 and normalized is 5)
choose_signal = 4;



% Prompt the user to select multiple output Excel files
[FileNames, PathName] = uigetfile('*.xls;*.xlsx;*.csv' , 'Select data file',data_folder,'MultiSelect','on');

% Check if the user canceled the file selection
if isequal(FileNames, 0)
    disp('User canceled the file selection.');
    return;
end

% Ensure FileNames is a cell array even if only one file is selected
if ischar(FileNames)
    FileNames = {FileNames};
end

% Initialize a figure for plotting
figure;
set(gcf,'Position',[700,50,900,900])
hold on;
temperature=[];
signals=[];
% Loop through each selected file
for fileIdx = 1:length(FileNames)
    % Load the data from the current Excel file
    filePath = fullfile(PathName, FileNames{fileIdx});
    data = readtable(filePath);
    data_length = length(data{:, 2});
    
    % Extract time, temperature, and selected signals
    time = data{:, 1}-data{1, 1};  % Assuming the first column is time
    % time(time==0)=NaN;
    
    %Find the average timestep for data
    timestep = round(mean(diff(time)),2);

    

    temperature = data{:, 2};  % Assuming the second column is temperature
    % temperature = fillmissing(temperature, 'previous');

    
    
    % row = temperature(:, fileIdx);
    % lastNonZeroIdx = find(temperature(:, fileIdx) ~= 0, 1, 'last');
    % temperature(lastNonZeroIdx:end, fileIdx) = temperature(lastNonZeroIdx, fileIdx);
    
    signals = data{:, choose_signal};  % (default is 3, corrected is 4 and normalized is 5)
    As = sortrows(signals);
    Amin = As(floor(length(As)/20));
    signals_norm = (signals-Amin)/Amin;
    % signals(signals==0)=NaN;
    
    % make the timetable
    TTable{fileIdx} = array2timetable([temperature,signals_norm],'TimeStep',seconds(timestep),'VariableNames',{'temperature','signal'});

    
    % Plot the fluorescent signals with the corresponding time
    subplot(2, 1, 1);
    plot(seconds(TTable{fileIdx}.Time), TTable{fileIdx}.temperature, 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    
    hold on;
    
    subplot(2, 1, 2);
    plot(seconds(TTable{fileIdx}.Time), TTable{fileIdx}.signal, 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
    hold on;
end
% for fileIdx = 1:length(FileNames)
%     lastNonZeroIdx = find(temperature(:, fileIdx) ~= 0, 1, 'last');
%     temperature(lastNonZeroIdx:end, fileIdx) = temperature(lastNonZeroIdx, fileIdx);
% end
% Adjust legends and show the plot
subplot(2, 1, 1,'Position',[0.13,0.8,0.5,0.15]);
set(gca,'XGrid','on','YGrid','on','XTick',15:10:300)

hold off;

% signals_norm(signals_norm<=0) = NaN;

subplot(2, 1, 2,'Position',[0.13,0.11,0.5,0.65]);
set(gca,'XGrid','on','XTick',15:10:300,'YLim',[-0.5 inf])
yline(0, 'k', 'LineWidth', 1.5);
% figure

Tsync=synchronize(TTable{:}, 'union');
rowsWithMissing = any(ismissing(Tsync{:,end}), 2);
iii=find(rowsWithMissing);
Tsync(iii,:) =[];
Avg = mean(Tsync{:,2:2:end},2,'omitnan');
Err = std(Tsync{:,2:2:end},[],2,'omitnan')/sqrt(size(Tsync{:,2:2:end},2));
% [~,a]=max(time(end,:),[],'All');
shadedErrorBar(seconds(Tsync.Time),Avg,Err,'g',0,0)
legend(FileNames,'Visible','on','Interpreter','none','Position',[0.63,0.8,0.36,0.13])
hold off;

%% Split into temp_increase, const_temp, temp_decrease

% myColor = [106/255, 86/255, 164/255]; % TrpA1-C;Trpa1ins color of the plot 
% myColor = [217/255, 83/255, 25/255]; % TrpA1-A color of the plot
myColor = [1/255, 1/255, 1/255]; % Black
yLim = [-0.5 4.5]; %default [-1 2.5]
save_fig = 1;
% decide on the timepoints for plot (in seconds)


%plot increase
figure;
set(gcf,'Position',[700,50,900,900])

hold on;
for fileIdx = 1:length(FileNames)
    
    

    plato = find(TTable{fileIdx}.temperature>max(TTable{fileIdx}.temperature)-0.2);
    
    if seconds(TTable{fileIdx}.Time(plato(end))-TTable{fileIdx}.Time(plato(1)))<25
        timepoints = [10,30,40,60];     %timepoints of the ramp for plotting dF during heating, constant and cooling
        timepointsAvg = [15,25,45,55];  %timepoints to average the dF over time intervals
    else
        timepoints = [10,30,50,70];     %timepoints of the ramp for plotting dF during heating, constant and cooling
        timepointsAvg = [15,25,55,65];  %timepoints to average the dF over time intervals
    end

    for i=1:length(timepoints)
        [~, TimeIdx(i)] = min(abs(seconds(TTable{fileIdx}.Time) - timepoints(i)));
        [~, TimeAvgIdx(i)] = min(abs(seconds(TTable{fileIdx}.Time) - timepointsAvg(i)));

    end

    
    subplot(3, 3, 1);
    
    plot(seconds(TTable{fileIdx}.Time(TimeIdx(1):TimeIdx(2))),TTable{fileIdx}.temperature(TimeIdx(1):TimeIdx(2)), 'DisplayName', FileNames{fileIdx});

    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    set(gca,'YLim',[round(min(TTable{fileIdx}.temperature(TimeIdx(1):TimeIdx(2))))-0.2 round(max(TTable{fileIdx}.temperature(TimeIdx(1):TimeIdx(2))))+0.2])
    hold on;
    
    subplot(3, 3, 4);
    plot(seconds(TTable{fileIdx}.Time(TimeIdx(1):TimeIdx(2))),TTable{fileIdx}.signal(TimeIdx(1):TimeIdx(2)), 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
    set(gca,'YLim',yLim)
    hold on;
    
    subplot(3, 3, 2);
    plot(seconds(TTable{fileIdx}.Time(plato(1):plato(end))),TTable{fileIdx}.temperature(plato(1):plato(end)), 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    set(gca,'YLim',[round(min(TTable{fileIdx}.temperature(plato(1):plato(end))))-0.2 round(max(TTable{fileIdx}.temperature(plato(1):plato(end))))+0.2])
    hold on;
    
    subplot(3, 3, 5);
    plot(seconds(TTable{fileIdx}.Time(plato(1):plato(end))),TTable{fileIdx}.signal(plato(1):plato(end)), 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
    set(gca,'YLim',yLim)
    hold on;

    %use separate conditions for 20 and 30 second ramps
    
    
    subplot(3, 3, 3);
    plot(seconds(TTable{fileIdx}.Time(TimeIdx(3):TimeIdx(4))),TTable{fileIdx}.temperature(TimeIdx(3):TimeIdx(4)), 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Temperature');
    title('Temperature');
    set(gca,'YLim',[round(min(TTable{fileIdx}.temperature(TimeIdx(3):TimeIdx(4))))-0.2 round(max(TTable{fileIdx}.temperature(TimeIdx(3):TimeIdx(4))))+0.2])
    hold on;
    
    subplot(3, 3, 6);
    plot(seconds(TTable{fileIdx}.Time(TimeIdx(3):TimeIdx(4))),TTable{fileIdx}.signal(TimeIdx(3):TimeIdx(4)), 'DisplayName', FileNames{fileIdx});
    xlabel('Time');
    ylabel('Fluorescent Signals');
    title('Fluorescent Signals');
    set(gca,'YLim',yLim)
    hold on;
    
    % change in signal during heating
    % dF_F0_heating(fileIdx) = max(TTable{fileIdx}.signal(linIdx(1):linIdx(2)))-min(TTable{fileIdx}.signal(linIdx(1):linIdx(2))); % uses maximum and minimum values during the heating interval
    dF_F0_heating(fileIdx) = mean(TTable{fileIdx}.signal(TimeAvgIdx(2):TimeIdx(2)))-mean(TTable{fileIdx}.signal(TimeIdx(1):TimeAvgIdx(1)));   % uses average over 5 seconds prior and after heating


    % change in signal during constant temperature
    dF_F0_constant(fileIdx) = TTable{fileIdx}.signal(plato(1))-TTable{fileIdx}.signal(plato(end));

    % change in signal during cooling
    dF_F0_cooling(fileIdx) = max(TTable{fileIdx}.signal(TimeIdx(3):TimeIdx(4)))-min(TTable{fileIdx}.signal(TimeIdx(3):TimeIdx(4)));



end
groups = ones(length(dF_F0_heating),1);
subplot(3, 3, 7);
b = boxchart(dF_F0_heating);
b.BoxFaceColor = myColor;
b.BoxFaceAlpha = 0.2;      % 20% transparent (1.0 - 0.2 = 0.8)
b.WhiskerLineColor = myColor;
b.MarkerColor = myColor;
% boxchart(dF_F0_heating)
hold on;
swarmchart(groups,dF_F0_heating,36,myColor,'filled','XJitterWidth',0.4)
set(gca,'YLim',yLim,'Position',[0.130359096804775,0.11,0.113046700296675,0.215735294117647],'FontSize',24,'XTickLabel',[],'YGrid','on');

subplot(3, 3, 8);
boxchart(dF_F0_constant)
hold on;

swarmchart(groups,dF_F0_constant,36,myColor,'filled','XJitterWidth',0.4)
set(gca,'YLim',yLim)

subplot(3, 3, 9);
boxchart(dF_F0_cooling)
hold on;
swarmchart(groups,dF_F0_cooling,36,myColor,'filled','XJitterWidth',0.4)
set(gca,'YLim',yLim)
parts = split(PathName, filesep);
dF_F0_file = fullfile(PathName,strjoin(['dF_F0',parts(end-4),parts(end-3)],'_'));
figure_file_fig = fullfile(PathName,strjoin(['dF_F0',parts(end-4),parts(end-3),'summary_min_ramp_2'],'_'));
if save_fig == 1
    saveas(gcf, figure_file_fig);
    writematrix(dF_F0_heating',[dF_F0_file,'_heating_2.txt'],'Delimiter','\t');
    writematrix(dF_F0_cooling',[dF_F0_file,'_cooling_2.txt'],'Delimiter','\t');
    writematrix(dF_F0_constant',[dF_F0_file,'_constant_2.txt'],'Delimiter','\t');

end

%% Plot figures for paper
% Clear workspace
warning('off')
% close all;
save_fig = 1;

% make adjustment for 30 second ramps by excluding every third element in
% the plato part




% Initialize a figure for plotting
figure;
set(gcf,'Position',[700,50,900,900])
hold on;

% Loop through each selected file
for fileIdx = 1:length(FileNames)
    
    % adjust length of plato to be the same 20 seconds for 30 sec
    % experiments

    plato = find(TTable{fileIdx}.temperature>max(TTable{fileIdx}.temperature)-0.2);

    if seconds(TTable{fileIdx}.Time(plato(end))-TTable{fileIdx}.Time(plato(1)))>25
        startIdx = plato(1);
        endIdx = plato(end);
        idx = true(1, length(TTable{fileIdx}.signal));
        rangeIndices = startIdx:endIdx;
        skipIndices = rangeIndices(mod(1:length(rangeIndices), 3) == 0);
        idx(skipIndices) = false;

        S = TTable{fileIdx}.signal(idx);
        TTable{fileIdx}.signal(1:length(S)) = S;
        T = TTable{fileIdx}.temperature(idx);
        TTable{fileIdx}.temperature(1:length(T)) = T;
        TTable{fileIdx}(length(T)+1:end,:) = [];


    end
    
    % Plot the fluorescent signals with the corresponding time
    
    %use separate conditions for 20 and 30 second ramps
    
    subplot(2, 1, 2);
    h = plot(seconds(TTable{fileIdx}.Time),TTable{fileIdx}.signal, 'DisplayName', FileNames{fileIdx},'Color',myColor);
    h.Color(4) = 0.5;
    % xticklabels([]);
    % yticklabels([]);
    yticklabels()
    
    hold on;
end

subplot(2, 1, 1);
plot(seconds(TTable{fileIdx}.Time),TTable{fileIdx}.temperature, 'DisplayName', FileNames{fileIdx},'Color','r','LineWidth',3);
% xlabel('Time');
% ylabel('Temperature');
% title('Temperature');

hold on;




% Adjust legends and show the plot
subplot(2, 1, 1,'Position',[0.13,0.8,0.5,0.15]);
set(gca,'XGrid','on','XTick',[15 25 45 55],'XLim',[0 70])

hold off;

subplot(2, 1, 2,'Position',[0.13,0.11,0.5,0.65]);
set(gca,'XGrid','on','XTick',[15 25 45 55],'XLim',[0 70],'YLim',yLim);
yline(0, 'k', 'LineWidth', 1.5);
Tsync=synchronize(TTable{:}, 'union');
rowsWithMissing = any(ismissing(Tsync{:,end}), 2);
iii=find(rowsWithMissing);
Tsync(iii,:) =[];
Avg = mean(Tsync{:,2:2:end},2,'omitnan');
Err = std(Tsync{:,2:2:end},[],2,'omitnan')/sqrt(size(Tsync{:,2:2:end},2));
shadedErrorBarColor(seconds(Tsync.Time),Avg,Err,myColor);

hold off;

figure_file_fig = fullfile(PathName,strjoin(['ramp',parts(end-4),parts(end-3),'paper.fig'],'_'));
if save_fig == 1
    saveas(gcf, figure_file_fig);
end
warning('on')