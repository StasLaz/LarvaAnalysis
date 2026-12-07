% Calcium analysis: bleaching correction, dF/F0 and figures for temperature
% ramps.
%
% Works on the <recording>_data.csv files written by
% signal_extraction/calcium_imaging.m (columns: time, temperature1,
% temperature2, Reference, signals_1, signals_2, ...).
% Run it section by section (Ctrl+Enter), in this order:
%   1. Settings: paths
%   2. Choose signals             - keep selected neurons -> selected_<file>
%   3. Run bleaching correction   - -> <file>_corrected_<mode>_tau<tau>.csv
%   4. Cut single ramps           - -> <ramp prefix><file>
%   5. Plot figures               - dF/F0 of every ramp file, mean +- SEM
%   6. Split into temp_increase, const_temp, temp_decrease
%                                 - heating / plateau / cooling values, box plots
%   7. Plot figures for paper     - traces and mean +- SEM for the paper figure
% Needs bleaching_correction_from_files.m, shadedErrorBar.m and
% shadedErrorBarColor.m from the signal_processing folder.
clear
% Plot color for the box plots and the paper figure (one per genotype)
% myColor = [106/255, 86/255, 164/255]; % TrpA1-C;Trpa1ins color of the plot 
% myColor = [217/255, 83/255, 25/255]; % TrpA1-A color of the plot
 myColor = [1/255, 1/255, 1/255]; % Black
%% Settings: paths
% data_folder - folder with the <recording>_data.csv files written by
%               signal_extraction/calcium_imaging.m. The file dialogs in this
%               script open here. Edit it to match your computer and run this
%               section first. The signal_processing folder of the repository
%               must be on the MATLAB path (it holds
%               bleaching_correction_from_files.m, shadedErrorBar.m and
%               shadedErrorBarColor.m).
data_folder = 'C:\path\to\h5_recordings';
%% Script to choose the signal and make files with that signal only
% For each selected _data.csv file, plot the temperature and all neurons, and
% choose which neurons to keep. Each file is saved as selected_<file> with
% columns time, temperature (sensor 1), the selected signals and the
% reference neuron.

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
    
    % Extract fluorescent signals (columns #5 and onwards)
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
% Select the selected_ files of one base temperature and enter the bleaching
% time constant tau for that temperature. Each signal is multiplied by
% exp(t/tau) (see bleaching_correction_from_files.m). The tau values come
% from double-exponential fits to the fluorescence of non-responding neurons
% at each base temperature.
% tau for temps:    336 for 18C, 
%                   240 for 22C, 
%                   217 for 24C, 
%                   195 for 26C, 
%                   168 for 28C)
bleaching_correction_from_files();


%% Cut single ramps
% For each corrected file, click the start and the end of one temperature
% ramp on the signal plot. The rows from `starting` seconds before the first
% click to `cutoff` seconds after the second click are saved as
% <ramp><file>. The prefix names the ramp in the recording (ramp1_ = first
% ramp, ramp2_ = second, ...); run the section once per ramp.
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
    starting = 15; % How many seconds before the first click to keep
    cutoff = 15; % How many seconds after the second click to keep
    % Load the data from the current Excel file
    filePath = fullfile(PathName, FileNames{fileIdx});
    data = readtable(filePath);
    
    % Extract time data from column #1
    time = data{:, 1};
    
    % Extract temperature data from column #2
    temperature = data{:, 2};
    
    % Extract the raw fluorescent signal (column #3), used for display only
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

    % Find the indices corresponding to the selected time points, extended by
    % `starting` seconds before and `cutoff` seconds after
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
% Select the ramp files of one condition. For each file, the chosen signal is
% converted to dF/F0 with F0 = 5th percentile of the trace, and stored in a
% timetable together with the temperature. All traces are plotted, with
% their mean +- SEM.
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
    % dF/F0 with F0 = 5th percentile of the trace (1/20 of the sorted values)
    As = sortrows(signals);
    Amin = As(floor(length(As)/20));
    signals_norm = (signals-Amin)/Amin;
    % signals(signals==0)=NaN;
    
    % make the timetable (time starts at 0 for every ramp; the time step is
    % the mean frame interval of this file)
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

% Put all ramps on a common time axis, drop the time points that the last
% file does not have, and plot the mean +- SEM over files (one file = one
% animal). Columns 2:2:end of Tsync are the signals.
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
% Uses TTable and FileNames from "Plot figures". For each ramp, plots the
% heating, plateau and cooling parts (top two rows) and computes one value
% per animal for each part (box plots, bottom row):
%   heating  - mean dF/F0 over 25-30 s minus mean over 10-15 s
%   plateau  - dF/F0 at the start minus at the end of the plateau
%   cooling  - maximum minus minimum dF/F0 during cooling
% The plateau is where the temperature is within 0.2 degC of its maximum.

% myColor = [106/255, 86/255, 164/255]; % TrpA1-C;Trpa1ins color of the plot 
% myColor = [217/255, 83/255, 25/255]; % TrpA1-A color of the plot
myColor = [1/255, 1/255, 1/255]; % Black
yLim = [-0.5 4.5]; %default [-1 2.5]
save_fig = 1; % 1 = save the figure and the values

% decide on the timepoints for plot (in seconds)


%plot increase
figure;
set(gcf,'Position',[700,50,900,900])

hold on;
for fileIdx = 1:length(FileNames)
    
    

    plato = find(TTable{fileIdx}.temperature>max(TTable{fileIdx}.temperature)-0.2);
    
    % Plateaus shorter than 25 s are the 20 s protocol; longer ones are 30 s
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
% Box plots with individual animals; whiskers extend to 1.5x the IQR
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
% Save the figure and the heating/cooling/constant values (one per animal,
% tab-separated .txt) next to the ramp files. The suffix _2 marks the second
% ramp.
%
% Name for the saved files, e.g. the genotype and base temperature. A dialog
% asks for it, filled in with the names of the folders 3 and 2 levels above
% the ramp files (if the path is that deep). Press OK to keep it or type
% another name; Cancel also keeps it. The paper figure below uses the same
% name.
parts = split(PathName, filesep);
if numel(parts) >= 5
    default_name = strjoin([parts(end-4),parts(end-3)],'_');
else
    default_name = 'condition';
end
answer = inputdlg('Name for the saved files (e.g. genotype_temperature):', ...
    'Output name',[1 60],{default_name});
if isempty(answer) || isempty(strtrim(answer{1}))
    output_name = default_name;
else
    output_name = strtrim(answer{1});
end
dF_F0_file = fullfile(PathName,['dF_F0_',output_name]);
figure_file_fig = fullfile(PathName,['dF_F0_',output_name,'_summary_min_ramp_2']);
if save_fig == 1
    saveas(gcf, figure_file_fig);
    writematrix(dF_F0_heating',[dF_F0_file,'_heating_2.txt'],'Delimiter','\t');
    writematrix(dF_F0_cooling',[dF_F0_file,'_cooling_2.txt'],'Delimiter','\t');
    writematrix(dF_F0_constant',[dF_F0_file,'_constant_2.txt'],'Delimiter','\t');

end

%% Plot figures for paper
% Uses TTable, FileNames, myColor, yLim and output_name from the two sections
% above.
% Plots every ramp (thin lines), the mean +- SEM (shaded) and the stage
% temperature of the last file (red), and saves the figure.
% Note: this section shortens the 30 s plateaus in TTable itself, so run
% "Plot figures" again before running this section a second time.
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
    % experiments: drop every third sample of the plateau and remove the
    % rows left over at the end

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

figure_file_fig = fullfile(PathName,['ramp_',output_name,'_paper.fig']);
if save_fig == 1
    saveas(gcf, figure_file_fig);
end
warning('on')