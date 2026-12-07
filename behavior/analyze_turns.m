%% Settings: paths
% Edit these to match your computer and run this section first.
%
% magat_folder - folder with the MAGAT Analyzer code. The script changes into
%                it and adds its utility functions to the path.
% data_folder  - folder with the behavior experiments. The file dialog opens
%                here.
% shadedErrorBar.m (in the signal_processing folder of this repository) must
% also be on the MATLAB path.
magat_folder = 'C:\path\to\MAGATAnalyzer';
data_folder = 'C:\path\to\behavior_experiments';
%% Check how many tracks are long
% Check how many tracks are long. 1min=240time points
min_length = 1200;
k=0;
for i=1:length(eset.expt)
    for j=1:length(eset.expt(i).track)
        if eset.expt(i).track(j).npts>min_length
            k=k+1;
        end
    end
end



%% Analyze response to temperature oscillation
cd(magat_folder)
setupDirectories('utility functions')

save_fig=0; % IF save=1 -> save figures



% Input arguments
[FileName, PathName] = uigetfile('*.*' ,'Choose first file with experiment',data_folder,'MultiSelect','off');
Genotype = FileName(1:10);
Type_of_stimulus = FileName(12:26);


Date                = '20220331';
Stimulus_period     = 240;                           %   in number of frames
Movie_duration      = 4801;                         %   in number of frames
Frame_rate          = 4;                            %   in Hz
SlidingWindow       = 12;                            %   in number of frames 
% LOAD additional files
curr_dir          =     pwd;

output_dir = PathName(1:end-1);
[~, lastFolder] = fileparts(output_dir);
[~, parentFolder] = fileparts(fileparts(output_dir));
fig_dir = fullfile(output_dir, 'Results_GPT_new');
mkdir(fig_dir)
cd(output_dir);

%% Load all experiments
eset = ExperimentSet.fromMatFiles([],'all',true);




%% find turning for each track and then average
% Choose minimum length of track for consideration. 240 = 1 min
min_length = 1200;

%collect data about delay to check for missing frames
need_delay = 0;
total_delay = 0;


cd(curr_dir);
% Compute time traces of relevant behaviors
% larvae_running      =   cell(length(eset.expt),1);              % Total amount of larvae running
% larvae_turning      =   cell(length(eset.expt),1);              % Total amount of larvae turning
% larvae_pausing      =   cell(length(eset.expt),1);              % Total amount of larvae pausing (stop with no change in direction)
% larvae_state      =   cell(length(eset.expt),1);              % state of larvae 1 - running, 2 - pausing, 3 - turning

% i - number of experiment, k - number of track, j - number of reorientation

% loop through each experiment
for i=1:length(eset.expt)
   % larvae_running{i}        =   zeros(1,Movie_duration+5);
   % larvae_turning{i}        =   zeros(1,Movie_duration+5);
   % larvae_pausing{i}        =   zeros(1,Movie_duration+5);
   % larvae_state{i}        =   zeros(1,Movie_duration+5);
   
   % loop through each track
   for k=1:length(eset.expt(i).track)
       delay=0;

       startFrame = eset.expt(i).track(k).startFrame;

       % check if track over the minimum length
       if eset.expt(i).track(k).npts>min_length
           % convert reorientations into turns and pauses
           for j=1:length(eset.expt(i).track(k).reorientation)

               reorientation_startInd = int16(eset.expt(i).track(k).reorientation(j).startInd);
               reorientation_endInd = int16(eset.expt(i).track(k).reorientation(j).endInd);
               reorientation_inds = int16(eset.expt(i).track(k).reorientation(j).inds);
               run_startInd = int16(eset.expt(i).track(k).run(j).startInd);
               


               % check that there is no missed frames (elapsed time between
               % each frame ~0.25 sec
               if(max(diff(eset.expt(i).elapsedTime(startFrame+run_startInd:startFrame+reorientation_endInd)))<=0.26)
                   % check if there are head swings during reorientation
                   if (eset.expt(i).track(k).reorientation(j).numHS>0)

                       % larva is turning
                       larvae_turning{i,k}(startFrame+reorientation_inds)= 1;
                       larvae_state{i,k}(startFrame+reorientation_inds)= 3;
                   else

                       % larva is pausing
                       larvae_state{i,k}(startFrame+reorientation_inds)= 2;
                   end
               % if there are missing frames, delay next 
               else
                   need_delay = need_delay+1;
                   delay = delay+sum(diff(eset.expt(i).elapsedTime(startFrame+run_startInd:startFrame+reorientation_endInd))-0.25)*4;
                   total_delay = total_delay + delay;
               end
               
           end
           delay=0;
           % convert runs into running
           for j=1:length(eset.expt(i).track(k).run)
                
               run_startInd = int16(eset.expt(i).track(k).run(j).startInd);
               run_inds = int16(eset.expt(i).track(k).run(j).inds);
                
               
                   if(j<2)
                       % check that there is no missed frames (elapsed time between
                       % each frame ~0.25 sec
                       if(max(diff(eset.expt(i).elapsedTime(startFrame+run_startInd:min(Movie_duration,startFrame+max(run_inds)))))<=0.26)
                           if(isempty(eset.expt(i).track(k).run(j).prevReorientation)==0)
                               larvae_running{i,k}(startFrame+run_inds-round(delay))= 1;
                               larvae_state{i,k}(startFrame+run_inds)= 1;
                           end
                       elseif (Movie_duration>startFrame+max(run_inds))
                           need_delay = need_delay+1;
                           delay = delay+round(sum(diff(eset.expt(i).elapsedTime(startFrame+run_inds))-0.25)*4);
                           total_delay = total_delay + delay;
                       end
                   else
                       % check that there is no missed frames (elapsed time between
                       % each frame ~0.25 sec
                       if(max(diff(eset.expt(i).elapsedTime(startFrame+eset.expt(i).track(k).reorientation(j-1).startInd:min(startFrame+eset.expt(i).track(k).run(j).endInd,4801))))<=0.26)
                           if(isempty(eset.expt(i).track(k).run(j).prevReorientation)==0)
                               larvae_running{i,k}(startFrame+run_inds-round(delay))= 1;
                               larvae_state{i,k}(startFrame+run_inds)= 1;
                               
                           end
                       else
                           need_delay = need_delay+1;
                           delay_at{need_delay} = [i,k,j,eset.expt(i).track(k).run(j).endInd];
                           delay = delay+sum(diff(eset.expt(i).elapsedTime(startFrame+eset.expt(i).track(k).reorientation(j-1).startInd:min(startFrame+eset.expt(i).track(k).run(j).endInd,4801)))-0.25)*4;
                           total_delay = total_delay + delay;
                       end
                   end
               
           end
       end
   end
end
X = sprintf('There were %d segments with missing frames.',need_delay);
Y = sprintf('Total delay was %d frames.',total_delay);
disp(X)
disp(Y)
%% Read and plot temperature from files
% find the temperature file from the experiment
for i=1:size(eset.expt,2)
    disp(output_dir);
    temp_dir = fileparts(output_dir);
    [T_FileName, T_PathName] = uigetfile('*.*' , ['Select temperature file for ',eset.expt(i).fname],temp_dir,'MultiSelect','off');
    temperature_filename = fullfile(T_PathName, T_FileName);
    temperature=importdata(char(temperature_filename));
    % temperature is collected at 5 Hz frequency
    % average it over one period
    temperature.data(end+1:6000,:)=repmat(temperature.data(end,:),6000-size(temperature.data,1),1);
    temp_one = reshape(temperature.data(1:6000,4),300,[]);
    temp_one=sum(temp_one,2)/20;
    % Find mminimum temperature and use it as a starting point
    [Min_Temp(i),Index_Min_Temp(i)]=min(temp_one);
    temp_one = [temp_one(Index_Min_Temp(i):end);temp_one(1:Index_Min_Temp(i)-1)];
    % Plot it
    f19=figure(19);
    hold on
    time = [1/300:60/300:120];
    plot(time,[(temp_one-min(temp_one))/(max(temp_one)-min(temp_one));(temp_one-min(temp_one))/(max(temp_one)-min(temp_one))]);

    real_temperature = [temp_one;temp_one];
    xlabel('Time(s)')
    ylabel('Temperature')
    axis([0 Stimulus_period/Frame_rate*2 0 1])
    set(gca,'YTick',[0 1],'YTickLabel',[round(min(temp_one),1) round(max(temp_one),1)]);
end

% Find starting indeces for the stimulus periods
initial_indexes = cell(length(eset.expt),1);
for i=1:length(eset.expt)
    initial_indexes{i} = Stimulus_period/2*(0:2:(Movie_duration/Stimulus_period-2)*2)+floor(Index_Min_Temp(i)*Stimulus_period/300);
end
%% Collect turning behavior
% Compute probability rates
total_larvae_running        =   zeros(1,Stimulus_period);
total_larvae_turning        =   zeros(1,Stimulus_period);
total_larvae_pausing        =   zeros(1,Stimulus_period);
binned=[];
binned_avg=[];

% loop through experiments
for  i=1:length(initial_indexes)
    % loop through tracks
   for k=1:length(larvae_state)
       % check if the track is not empty
       start = find(larvae_state{i,k}>0,1);
       if ~isempty(start)
           % use the initial indexes of the experiment
           start = find(initial_indexes{i}>start,1);
           %reshape larva states with cycles per column
           % binned{i,k} = reshape(larvae_state{i,k}(initial_indexes{i}(start):end-1-mod(length(larvae_state{i,k})-initial_indexes{i}(start),240)),240,[]);
           binned{i,k} = reshape(larvae_state{i,k}(initial_indexes{i}(start)+240:min(end-1-mod(length(larvae_state{i,k})-initial_indexes{i}(start),240),240*9-1+initial_indexes{i}(start))),240,[]);
           % only keep turning states
           binned{i,k}(binned{i,k}<3)=0;
           % only keep binned with 3+ cycles
           
           % only keep binned cells with 3+ columns
           if size(binned{i,k},2) < 3
               binned{i,k} = [];
               continue;
           end
           % average over cycles
           binned_avg{i,k} = sum(binned{i,k},2)/(3*size(binned{i,k},2));

       
       end
       

   end
end


validCells = binned(~cellfun(@isempty, binned));

% convert each cell → mean timeseries
validCells = cellfun(@(x) reshape(x,[],1), validCells, 'UniformOutput', false);
nElem = max(cellfun(@numel, validCells));
allSeries=[];
for k = 1:numel(validCells)
    x = validCells{k}(:);
    x(end+1:nElem) = NaN;   % pad with zeros
    allSeries(:,k)=x;
end
meanTrace = mean(allSeries, 2, 'omitnan');
semTrace  = std(allSeries, 0, 2, 'omitnan')/sqrt(length(validCells));
figure;
shadedErrorBar([0.25:0.25:length(allSeries)/4],meanTrace,semTrace,'r',0,0);
% put all larvae into one matrix with columns for larva
binned_avg = binned_avg';
total = cat(2, binned_avg{:});
ratio_total_larvae_turning = total';
% mean and SEM for probability of turning at each time point
mean_total_larvae_turning = mean(total,2,'omitnan');
SEM_total_larvae_turning = std(total,[],2,'omitnan')/sqrt(size(total,2));

%% FRACTION OF LARVAE TURNING 

% Smooth mean_total_larvae_turning with a moving average window of 5
win = 5;
kernel = ones(win,1)/win;
mean_total_larvae_turning = conv([mean_total_larvae_turning;mean_total_larvae_turning;mean_total_larvae_turning], kernel, 'same');
mean_total_larvae_turning = mean_total_larvae_turning(end/3+1:2*end/3);
% Recompute SEM_total_larvae_turning similarly (optional: smooth SEM the same way)
SEM_total_larvae_turning = conv([SEM_total_larvae_turning;SEM_total_larvae_turning;SEM_total_larvae_turning], kernel, 'same');
SEM_total_larvae_turning = SEM_total_larvae_turning(end/3+1:2*end/3);

f28=figure(28);
set(gcf,'color','white')
set(gca,'FontSize',14)
hold on
shadedErrorBar([0.25:0.25:120],[mean_total_larvae_turning,mean_total_larvae_turning],...
    [SEM_total_larvae_turning;SEM_total_larvae_turning],'r',0,0);
xlabel('Time(s)')
ylabel('Fraction of larvae turning')
axis([0 Stimulus_period/Frame_rate*2 0 1])
colororder({'red','black'})
yyaxis right
plot(time,[(temp_one-min(temp_one))/(max(temp_one)-min(temp_one));(temp_one-min(temp_one))/(max(temp_one)-min(temp_one))],'Color','k');
set(gca,'YTick',[0 1],'YTickLabel',[]);
if save_fig==1
[~, lastFolder] = fileparts(output_dir);
[~, parentFolder] = fileparts(fileparts(output_dir));
saveas(f28,[fig_dir,'\Fraction of larvae turning smooth_',parentFolder,'_',lastFolder],'fig');
saveas(f28,[fig_dir,'\Fraction of larvae turning smooth_',parentFolder,'_',lastFolder],'jpg');
end


%% Goes through each track and calculates the change in turning rate during cooling and heating (MAIN)
% Each row is a 240-element vector

[numRows, numCols] = size(ratio_total_larvae_turning);
[~, lastFolder] = fileparts(output_dir);
[~, parentFolder] = fileparts(fileparts(output_dir));
% Sanity check
assert(numCols == 240, 'Each row must contain 240 elements.');

% Initialize result vectors
maxDiff_heatInterval = NaN(numRows, 1);
maxDiff_coolInterval = NaN(numRows, 1);
TotalDiff_heatInterval = NaN(numRows, 1);
decrease = 0;
% Loop over each row (trial)
for r = 1:numRows

    rowData = ratio_total_larvae_turning(r, :);

    % --- Heating Interval (1:120) ---
    heatInt = rowData(1:120);
    firstHeatVal = heatInt(1);
    
    % Find maximum on the heating interval
    [maxHeatVal(r), maxHeatIdx(r)] = max(heatInt(2:end));
    maxHeatIdx(r) = maxHeatIdx(r) + 1;
    
    
    if maxHeatIdx(r) > 30
        [minHeatVal(r), minHeatIdx(r)] = min(heatInt(2:maxHeatIdx(r)));
        % values = [firstVal, minVal, maxVal];        
        % maxDiff_heatInterval(r) = max(abs(values' - values),[],'all');
        maxDiff_heatInterval(r) = maxHeatVal(r)-minHeatVal(r);
    else
        [minHeatVal(r), minHeatIdx(r)] = min(heatInt(2:end));
        maxDiff_heatInterval(r) = minHeatVal(r) - firstHeatVal;

        % min_first = minVal-firstVal;
    end
    % Total maximum (if it's at the beginning, use middle value)
    [maxTotalVal, maxTotalIdx] = max(heatInt);
    if maxTotalIdx == 1
        maxTotalVal = max(heatInt(71:90));
        decrease = decrease+1;
    end
    TotalDiff_heatInterval(r) = maxTotalVal-minHeatVal(r);


    

    % --- Cooling Interval (121:240) ---
    coolInt = rowData(121:240);
    firstCoolVal = coolInt(1);
    
    % Find minimum
    [minCoolVal(r), minCoolIdx(r)] = min(coolInt(2:end));
    minCoolIdx(r) = minCoolIdx(r) + 1; %add 1 because of excluding first point
    % 
    if minCoolIdx(r) < length(coolInt)-10
        [maxCoolVal(r), maxCoolIdx(r)] = max(coolInt(minCoolIdx(r)+1:end));
        maxCoolIdx(r) = maxCoolIdx(r) + minCoolIdx(r);
        values = [firstCoolVal, minCoolVal(r), maxCoolVal(r)];
        maxDiff_coolInterval(r) = max(abs(values' - values),[],'all');
    else
        maxDiff_coolInterval(r) = minCoolVal(r) - firstCoolVal;
    end
end
X = sprintf('the turning rate was decreasing in %d cases',decrease);
disp(X)
% Plot change in turning from first minimum
% ✅ Summary Statistics
meanHeat = mean(maxDiff_heatInterval, 'omitnan');
semHeat  = std(maxDiff_heatInterval, 'omitnan') / sqrt(sum(~isnan(maxDiff_heatInterval)));

meanCool = mean(maxDiff_coolInterval, 'omitnan');
semCool  = std(maxDiff_coolInterval, 'omitnan') / sqrt(sum(~isnan(maxDiff_coolInterval)));

% ✅ Bar Plot with Error Bars
f17=figure(17);
set(gcf,'Position',[680,458,560,420])
barData = [meanCool, meanHeat];
semData = [semCool, semHeat];

bar(barData);
hold on;
errorbar(1:2, barData, semData, 'k', 'LineStyle', 'none', 'LineWidth', 1.5);
xticks([1 2]);
xticklabels({'Cooling Interval','Heating Interval'});
ylabel('Change in turning (fraction)');
title('Change in turning rate during cooling and heating');
set(gca,'YLim',[-1 1],'OuterPosition',[0 0 0.5 1])
grid on;


% ✅ Box Plot with Error Bars and Data Points
f20=figure(20);
set(gcf,'Position',[680,458,560,420])

boxchart([maxDiff_coolInterval,maxDiff_heatInterval])
groups = ones(length(maxDiff_heatInterval),1);
hold on;
swarmchart(groups,maxDiff_coolInterval,'filled','XJitterWidth',0.4)
groups(:) = 2;
swarmchart(groups,maxDiff_heatInterval,'filled','XJitterWidth',0.4)


% xticks([1 2]);
xticklabels({'Cooling Interval','Heating Interval'});
ylabel('Change in turning (fraction)');
title('Change in turning rate during cooling and heating');
set(gca,'YLim',[-1 1],'OuterPosition',[0 0 0.5 1])
grid on;
yline(0, 'k', 'LineWidth', 2)  % 'k' for black color


% Plot chanage in turning from total minimum
% ✅ Summary Statistics
meanTotHeat = mean(TotalDiff_heatInterval, 'omitnan');
semTotHeat  = std(TotalDiff_heatInterval, 'omitnan') / sqrt(sum(~isnan(maxDiff_heatInterval)));

meanCool = mean(maxDiff_coolInterval, 'omitnan');
semCool  = std(maxDiff_coolInterval, 'omitnan') / sqrt(sum(~isnan(maxDiff_coolInterval)));

% ✅ Bar Plot with Error Bars
f16=figure(16);
set(gcf,'Position',[680,458,560,420])
barData = [meanCool, meanTotHeat];
semData = [semCool, semTotHeat];

bar(barData);
hold on;
errorbar(1:2, barData, semData, 'k', 'LineStyle', 'none', 'LineWidth', 1.5);
xticks([1 2]);
xticklabels({'Cooling Interval','Heating Interval'});
ylabel('Max Difference');
title('Max Difference per Interval Across Rows');
set(gca,'YLim',[-1 1],'OuterPosition',[0 0 0.5 1])
grid on;


if save_fig==1
    savefig(f16,[fig_dir,'\total_change_in_turning_',parentFolder,'_',lastFolder]);
    savefig(f17,[fig_dir,'\change_in_turning_',parentFolder,'_',lastFolder]);
    savefig(f20,[fig_dir,'\boxplot_change_in_turning_',parentFolder,'_',lastFolder]);
    clear eset f16 f17 f18 f19 f20
    save([fig_dir,'\workspace.mat']);
    save([fig_dir,'\maxDiff_heatInterval_',parentFolder,'_',lastFolder,'.txt'],'maxDiff_heatInterval','-ascii');
    save([fig_dir,'\maxDiff_coolInterval_',parentFolder,'_',lastFolder,'.txt'],'maxDiff_coolInterval','-ascii');
end
