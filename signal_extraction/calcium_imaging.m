% Calcium imaging: extract raw per-neuron GCaMP signals from volumetric
% two-channel recordings stored in .h5 files.
%
% Run this script section by section (Ctrl+Enter in the MATLAB editor), not
% all at once: several sections are alternatives, and the tracking app has to
% be used before the table can be built and saved.
%
% Workflow
%   1. Settings: paths                     - set the folders (run first)
%   2. Read file / Plot temperature        - choose an .h5 recording
%   3. Display one frame                   - check the image and z range
%   4. Convert h5 into max intensity stack - z max projection, all time points
%   5. Remove background (MAIN)            - subtract the premade background
%   6. Run proof reading                   - track neurons in the app
%   7. Build table / Save plots and data   - write <recording>_data.csv
%   8. Bleaching correction sections       - work on a saved _data.csv
%
% Image stacks (height x width x time, uint8):
% image_stacks{1} - red channel
% image_stacks{2} - green channel
% image_stacks{3} - green channel-background
% image_stacks{4} - red channel warped to match green
clear
close all
%% Settings: paths
% All file locations used by this script are set here. Edit them to match
% your computer, and run this section first: later sections use these
% variables.
%
% code_folder        - folder with this script, Calcium_Single_Neuron.mlapp
%                      and stack2movie.m (the signal_extraction folder of the
%                      repository). The script changes into it so that MATLAB
%                      finds the app.
% data_folder        - folder with the .h5 recordings. The file dialogs open
%                      here; output .csv and .fig files are saved next to the
%                      selected recording.
% calibration_folder - folder with background_100Hz.mat (green-channel
%                      background) and warp.mat (red-to-green registration).
%                      Both files are in the signal_extraction folder of the
%                      repository.
code_folder = 'C:\path\to\LarvaAnalysis\signal_extraction';
data_folder = 'C:\path\to\h5_recordings';
calibration_folder = 'C:\path\to\LarvaAnalysis\signal_extraction';
%% Read file and display info and temperature
cd(code_folder)

% If warp = 1, correct geometrically red to match green
warp_image = 1;
% What z-slices to use
% z_start=1;

%%
% Choose the .h5 recording to analyze
[FileName, PathName] = uigetfile('*.*' , 'Select h5 file',data_folder,'MultiSelect','off');
filename = fullfile(PathName, FileName);
% info=h5info(filename);
%% Plot temperature from hdf5 file
% The temperature sensors occasionally glitch and report ~0 degC for a single
% time point. Set readings below 8 degC to NaN so they do not affect the
% analysis.
temperature1=h5read(char(filename),'/temperature1_real');
temperature1(temperature1<8)=NaN;
temperature2=h5read(char(filename),'/temperature2_real');
temperature2(temperature2<8)=NaN;
% Frame timestamps, shifted so the recording starts at t = 0
time=h5read(char(filename),'/time');
time = time-time(1);
% Plot both temperature sensors against frame number, titled with the
% experiment description stored in the file
figure(998)
hold on
% plot([time-time(1)],temperature);
plot(temperature1)
hold on
plot(temperature2)
set(gca,'FontSize',16)
endout = regexp(filename,filesep,'split');
% details = info.Attributes(6).Value;
details = h5readatt(filename,'/','description');
title(details, endout(end),'interpreter', 'none');
xlabel('frame number')
ylabel('Temperature (^oC)')
%% Display one frame
% Range of z-slices used for the maximum-intensity projection. Each volume
% has 20 z-steps; z_start:z_end is used by all later sections.
z_start=1;
z_end =20;
channel=[1,2]; % 1 for red, 2 for green
% Read one volume (frames are stored as /0/frame, /1/frame, ...; each is
% z x height x width x channel) and show the max projection of the green
% (left) and red (right) channels side by side, brightened 3x for display.
% h5_frame=h5read(filename,['/' int2str(i) '/frame']);
h5_frame=h5read(filename,'/1/frame');
max_intensity_stack_frame(:,:,1) = max(h5_frame(z_start:z_end,:,:,channel(2)),[],1);
max_intensity_stack_frame_RED(:,:,1) = max(h5_frame(z_start:z_end,:,:,channel(1)),[],1);
figure(1010)

hold on
% imshow(max_intensity_stack_frame*3)
imshowpair(max_intensity_stack_frame*3,max_intensity_stack_frame_RED*3, 'montage');
%% Convert h5 into max intensity stack
% Collapse each volume into a single plane by taking the maximum over
% z-slices z_start:z_end, for every time point and both channels.
tic;
% Recording dimensions from the file attributes: T = number of time points,
% C = channels, W = width, H = height
frames_num=double(h5readatt(filename,'/','T'));
channels_num = double(h5readatt(filename,'/','C'));
frames_width = double(h5readatt(filename,'/','W'));
frames_hight = double(h5readatt(filename,'/','H'));
frames_depth = z_end-z_start+1;
%frames_depth = double(h5readatt(filename,'/','D'))-z_start+1;



% Preallocate the stacks (height x width x time). The _X and _Y side
% projections are not used below.
image_stacks=[];
% max_intensity_stack = uint8(zeros([info.Groups(1).Datasets.Dataspace.Size([2 3]),length(info.Groups)]));
max_intensity_stack = uint8(zeros([frames_hight,frames_width,frames_num]));
% max_intensity_stack_X = uint8(zeros([info.Groups(1).Datasets.Dataspace.Size([1 2]),length(info.Groups)]));
max_intensity_stack_X = uint8(zeros([frames_depth,frames_hight,frames_num]));
% max_intensity_stack_Y = uint8(zeros([info.Groups(1).Datasets.Dataspace.Size([1 3]),length(info.Groups)]));
max_intensity_stack_Y = uint8(zeros([frames_depth,frames_width,frames_num]));
image_stacks{1,1}=max_intensity_stack;
image_stacks{1,channels_num}=max_intensity_stack;
% for i = 0:frames_num-1
%     h5=h5read(filename,['/' int2str(i) '/frame']);
%     for n=1:channels_num
%         max_intensity_stack(:,:,i+1) = max(h5(z_start:z_end,:,:,n),[],1);
%         max_intensity_stack_X(:,:,i+1,n) = max(h5(z_start:z_end,:,:,n),[],3);
%         max_intensity_stack_Y(:,:,i+1,n) = max(h5(z_start:z_end,:,:,n),[],2);
% %         image_stacks{n} = cat(3,image_stacks{n},max_intensity_stack(:,:,i+1));
%         image_stacks{n}(:,:,i+1) = max_intensity_stack(:,:,i+1);
%     end
% end

% Read the volumes in parallel (runs serially without the Parallel Computing
% Toolbox). temp_1 = red, temp_2 = green max projection of each time point.
parfor i = 1:frames_num
    h5=h5read(filename,['/' int2str(i-1) '/frame']);

        % max_intensity_stack_X(:,:,i+1,n) = max(h5(z_start:z_end,:,:,n),[],3);
        % max_intensity_stack_Y(:,:,i+1,n) = max(h5(z_start:z_end,:,:,n),[],2);
        temp_1(:,:,i) = max(h5(z_start:z_end,:,:,1),[],1);
        temp_2(:,:,i) = max(h5(z_start:z_end,:,:,2),[],1);
end
image_stacks{1,1}=temp_1;
image_stacks{1,2}=temp_2;

toc;

%% CHOOSE ONE OF THE THREE METHODS OF BACKGROUND SUBTRACTION
% Each of the next three sections writes the background-subtracted green
% channel to image_stacks{3}. Run only one of them; the analysis in the
% paper uses the third, "Remove background (MAIN)".
%% Remove background
% Using minimum intensity for each pixel in stack
% total_intensity=permute(sum(image_stacks{2},[1 2]),[3 2 1]);
% [~,I]=min(total_intensity);
% image_stacks{3} = image_stacks{2}-image_stacks{2}(:,:,I);
min_frame = zeros(frames_hight,frames_width);
for i=1:frames_hight
    for j=1:frames_width
        min_frame(i,j) = min(image_stacks{2}(i,j,:));
    end
end
image_stacks{3} = image_stacks{2}-uint8(min_frame);
%% Remove background
% Using minimum intensity frame from the stack: the time point with the
% lowest total green intensity is subtracted from every frame
total_intensity=permute(sum(image_stacks{2},[1 2]),[3 2 1]);
[~,I]=min(total_intensity);
image_stacks{3} = image_stacks{2}-image_stacks{2}(:,:,I);
%% Remove background (MAIN)
% Using premade background
% background_100Hz.mat is a background image of the green channel for
% 100 Hz imaging. It is scaled to this recording by comparing the summed
% intensity of a fixed reference patch (rows 1:frames_depth, i.e. 1-20 with
% the default z range, and columns 234-254) in the background and in the
% first frame, then subtracted from every frame. The stacks are uint8, so
% values that would become negative are set to 0.
background=importdata(fullfile(calibration_folder,'background_100Hz.mat'));
x=sum(background(1:frames_depth,234:254),"all");
x2=sum(image_stacks{2}(1:frames_depth,234:254,1),"all");
background = background*(x2/x);
image_stacks{3} = image_stacks{2}-background;
%% Run proof reading
% image_stacks{1} - red channel
% image_stacks{2} - green channel
% image_stacks{3} - green channel-background
% image_stacks{4} - red channel warped to match green
%
% Opens Calcium_Single_Neuron. Neurons are tracked on the first image (the
% red channel, registered to the green channel with warp.mat when
% warp_image = 1) and their signal is measured on the second image (the
% background-subtracted green channel). The remaining arguments are: no
% precomputed transformation ([]), the description used as the title, the
% first and last frame, frame times to use if the file has none, and 1 to
% filter the tracking image with a difference of Gaussians.
%
% For each neuron in the app: Track > Tracking (draw a circle around the
% neuron), check and correct its position with the slider, then
% Menu > Plot > Total Intensity GCaMP and Ratio, and press Save Signal (or
% Reference Signal for a non-responding reference neuron). This creates the
% variables signals and Reference in the workspace and the figures saved
% below.
if warp_image==1
    tform=importdata(fullfile(calibration_folder,'warp.mat'));
    image_stacks{4} = imwarp(image_stacks{1},tform,"OutputView",imref2d(size(max_intensity_stack_frame)));

    Calcium_Single_Neuron(filename,{image_stacks{4},image_stacks{3}},[],details,1,frames_num,1:frames_num,1);
else
    Calcium_Single_Neuron(filename,{image_stacks{2},image_stacks{3}},[],details,1,frames_num,1:frames_num,1);
end
%% Build table
% One row per time point: time, both temperatures, the reference neuron and
% one column per saved neuron (signals_1, signals_2, ... in the .csv).
% Reference and signals come from the app's Reference Signal and Save Signal
% buttons.
T=table(time,temperature1,temperature2,Reference,signals);

%% Save plots and data
% Saves the figures and the signal table next to the .h5 recording
% Figures made by the app: 1000 = GCaMP total intensity, 1001 = ratio,
% 1002 = signal with temperature, 1010 = first frame with the neuron ROIs.
[~,name,~]=fileparts(FileName);
saveas(figure(1000),[PathName,name,'_Total'],'fig');
saveas(figure(1001),[PathName,name,'_Ratio'],'fig');
saveas(figure(1002),[PathName,name,'_temperature'],'fig');
saveas(figure(1010),[PathName,name,'_neurons'],'fig');
writetable(T,[PathName,name,'_data.csv']);
%% Using reference signal (non-responding neurons)
% Bleaching estimate from the reference neuron: click 10 points along the
% reference trace, fit a double exponential a*exp(b*x)+c*exp(d*x), and
% evaluate it at every frame (y).
figure;
plot(T.Reference)
[x,y] = ginput(10);
f=[];
f = fit(x,y,'exp2');
hold on
plot(f)
x=1:length(T.time);
y=f.a*exp(f.b*x)+f.c*exp(f.d*x);
%%
% Preview: divide each neuron's signal by the bleaching fit and plot its
% change relative to the first frame. Traces are offset by 0.5 for display.
figure;
hold on
for n=1:size(T.signals,2)

F_norm = T.signals(:,n) ./y';

plot(time,(F_norm-F_norm(1))/F_norm(1)-(n-1)*0.5);
end
%% Load csv file
% The sections below work on a saved <recording>_data.csv. Columns 1-4 are
% time, temperature1, temperature2 and Reference; columns 5 onward are the
% neurons (signals_1, signals_2, ...).
[FileName, PathName] = uigetfile('*.*' , 'Select csv file',data_folder,'MultiSelect','off');
filename = fullfile(PathName, FileName);
T = readtable(filename);
%%
% Bleaching fit shared by all neurons: click 5 points along the reference
% trace (the first neuron is shown too, for comparison) and fit a double
% exponential.
figure;
plot(T.Reference)
hold on
if size(T,2)>5
    plot(T.signals_1)
end
[x,y] = ginput(5);
f=[];
f = fit(x,y,'exp2');
hold on
plot(f)
x=1:length(T.time);
y=f.a*exp(f.b*x)+f.c*exp(f.d*x);
%%
% Preview: each neuron divided by the bleaching fit, relative to the first
% frame, offset by 0.5 for display
figure;
hold on
for n=5:size(T,2)

F_norm = T(:,n)./y';

plot(T.time,(table2array(F_norm)-table2array(F_norm(1,1)))/table2array(F_norm(1,1))-(n-5)*0.5);

end

%% Subtract the bleaching fit and save
% Subtracts the shared bleaching fit from every neuron and saves the table
% as <name>_unbleached (spreadsheet) next to the .csv.

for n=5:size(T,2)

    T(:,n) = T(:,n)-y';
end

[~,name,~]=fileparts(FileName);
writetable(T,[PathName,name,'_unbleached'],"FileType","spreadsheet");



%% Another way
% Alternative bleaching correction with a separate fit for each neuron:
% for every neuron, click 5 points along its trace; the double-exponential
% fit is then subtracted from that neuron. The table is not saved here.

figure;
plot(T.Reference)
hold on
for i = 5:size(T,2)
    plot(table2array(T(:,i)))
    [x1,y1] = ginput(5);
    % f=[];
    f = fit(x1,y1,'exp2');
    plot(f)
    x=1:length(T.time);
    y(i-4,:)=f.a*exp(f.b*x)+f.c*exp(f.d*x);
end

for n=5:size(T,2)

    T(:,n) = T(:,n)-y(n-4,:)';
end
%%
%%
% Preview of the corrected traces, relative to the first frame and offset
% by 0.5 for display
figure;
hold on
for n=5:size(T,2)

F_norm = T(:,n)./y';

plot(T.time,(table2array(F_norm)-table2array(F_norm(1,1)))/table2array(F_norm(1,1))-(n-5)*0.5);

end


%%
% Align two tables of the same neurons: choose a first and a second .csv.
% Each neuron column of the second table is shifted so that its first value
% equals the first value of the same column in the first table. The shifted
% second table is saved as a spreadsheet under the second file's name.
[FileName, PathName] = uigetfile('*.*' , 'Select csv file',data_folder,'MultiSelect','off');
filename = fullfile(PathName, FileName);
T = readtable(filename);
[FileName, PathName] = uigetfile('*.*' , 'Select csv file',PathName,'MultiSelect','off');
filename = fullfile(PathName, FileName);
T2 = readtable(filename);
T2(:,5:end) = T2(:,5:end)-T2(1,5:end)+T(1,5:end);
[~,name,~]=fileparts(FileName);
writetable(T2,[PathName,name],"FileType","spreadsheet");