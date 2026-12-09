classdef Calcium_Single_Neuron < matlab.apps.AppBase
    % Calcium_Single_Neuron  Track one neuron at a time through a recording
    % and measure its calcium (GCaMP) signal.
    %
    % Started from signal_extraction/calcium_imaging.m ("Run proof reading"):
    %   Calcium_Single_Neuron(filename, {tracking_stack, signal_stack}, ...
    %       transformation, description, first_frame, last_frame, ...
    %       frame_times, use_DoG)
    %   filename        - path of the .h5 recording; frame times are read
    %                     from its /time dataset
    %   tracking_stack  - height x width x time image the neuron is tracked
    %                     on (red channel registered to green); left panel
    %   signal_stack    - height x width x time image the signal is measured
    %                     on (background-subtracted green); right panel
    %   transformation  - per-frame transforms for tracking; [] = not used
    %   description     - text used as the window title
    %   first_frame, last_frame - frame range to analyze
    %   frame_times     - used only if the .h5 file has no /time dataset
    %   use_DoG         - 1: track on a difference-of-Gaussians filtered copy
    %                     of tracking_stack; 0: track on it directly
    %   An optional 9th argument gives neuron positions from an earlier
    %   session; those frames are then treated as already proofread.
    %
    % For each neuron (right-click on the window opens the Track and Plot
    % menus; the menu bar holds Menu > Plot and Make Stable Movie):
    %   1. Track > Tracking: drag a circle around the neuron on the left
    %      image. The neuron is then followed through all later frames.
    %   2. Check the tracking with the slider. Clicking on the left image
    %      moves the neuron to the clicked point in that frame. Clicking on
    %      the right image shifts the measuring circle relative to the
    %      tracked position, for all frames.
    %   3. Menu > Plot > Total Intensity GCaMP: measures the signal in every
    %      frame (figure 1000; workspace variable "signal").
    %   4. Menu > Plot > Ratio (use after total): plots (F - min F)/min F
    %      (figure 1001), draws the ROI on figure 1010 and moves on to the
    %      next neuron color.
    %   5. Save Signal adds the trace as a new column of the workspace
    %      variable "signals"; Reference Signal stores it as "Reference"
    %      (a non-responding neuron used as reference).

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure                  matlab.ui.Figure
        Menu                      matlab.ui.container.Menu
        PlotMenu_2                matlab.ui.container.Menu
        TotalIntensityGCaMPMenu   matlab.ui.container.Menu
        RatiouseaftertotalMenu    matlab.ui.container.Menu
        Signal_temperatureMenu    matlab.ui.container.Menu
        MakeStableMovieMenu       matlab.ui.container.Menu
        NeuronposButton           matlab.ui.control.Button
        SaveSignalButton          matlab.ui.control.Button
        ReferenceSignalButton     matlab.ui.control.Button
        InstructionTextArea       matlab.ui.control.TextArea
        InstructionTextAreaLabel  matlab.ui.control.Label
        TrackingLamp              matlab.ui.control.Lamp
        TrackingLampLabel         matlab.ui.control.Label
        Spinner                   matlab.ui.control.Spinner
        Slider                    matlab.ui.control.Slider
        Label                     matlab.ui.control.Label
        UIAxes_2                  matlab.ui.control.UIAxes
        UIAxes                    matlab.ui.control.UIAxes
        ContextMenu               matlab.ui.container.ContextMenu
        FileMenu                  matlab.ui.container.Menu
        SaveMenu                  matlab.ui.container.Menu
        CloseMenu                 matlab.ui.container.Menu
        TrackMenu                 matlab.ui.container.Menu
        LUTMenu                   matlab.ui.container.Menu
        TrackingMenu              matlab.ui.container.Menu
        SearchMenu                matlab.ui.container.Menu
        TresholdMenu              matlab.ui.container.Menu
        PlotMenu                  matlab.ui.container.Menu
        SignalMenu                matlab.ui.container.Menu
        TotalIntensityredMenu     matlab.ui.container.Menu
    end


    properties (Access = private)
        handles % State shared by the callbacks: image stacks, neuron positions, settings and results
        roi % Circle drawn by the user to start tracking (deleted after use)
        signal % File name of the recording and the name used in plot titles
    end

    methods (Access = private)

        function post_position = UpdateNeuronPosition(app,img,pre_position,radius,threshold)
            % Find the neuron in frame img, starting from its position in the
            % previous frame (pre_position, [x y]).
            % radius    - 0 keeps the neuron in place (stationary neurons);
            %             any other value enables tracking. The value itself
            %             does not limit the search area.
            % threshold - pixels below this percentage of the display range
            %             (LUT) are ignored
            % Returns the centroid of the bright blob nearest to pre_position,
            % or pre_position if no blob is found.
            if radius ==0
                post_position = pre_position;

            else
                % Scale the image to the display range and drop dim pixels
                imagescale = img-app.handles.low;
                imagescale=imagescale*(255/app.handles.high);
                imagescale(imagescale<255/100*threshold)=0;
                % Opening by reconstruction, then regional maxima: candidate
                % neuron centers
                se = strel('disk',1);
                Ie = imerode(imagescale,se);
                Iobr = imreconstruct(Ie,imagescale);
                Iobrd = imdilate(Iobr,se);
                fgm = imregionalmax(Iobrd);


                % Keep blobs between 3 px and the ROI diameter long
                cc = bwpropfilt(fgm,'MajorAxisLength',[3 2*app.handles.r(1)],8);
                stats = regionprops(cc,'Centroid');
                Centroids=cat(1,stats.Centroid);
                if isempty(Centroids)
                    post_position = pre_position;
                else
                    % Take the blob closest to the previous position
                    [~,idx]=min(sum((Centroids-repmat(pre_position,size(Centroids,1),1)).^2,2));
                    post_position=Centroids(idx,:); %update neuron positions
                end


            end
        end


        function mean_F = CalculateIntensity(app,F)
            % Signal of one ROI in one frame. F holds the intensities of the
            % pixels inside the ROI. Returns the mean of the brightest 10% of
            % the pixels, or of the brightest 50% if the ROI has fewer than
            % 100 pixels.
            % baseline_F and output_F (from n = 0.90) are computed but not
            % used in the result.
            n=0.90;
            F_sorted=sort(F,'descend');
            % mean of the dimmest 90% of the pixels (not used)
            baseline_F=mean(F_sorted(end-floor(n*length(F)):end));
            output_F= sum(F_sorted(1:floor((1-n)*length(F)))-baseline_F);
            if size(F)<100
                % Mean intensity of the brightest half of the pixels
                mean_F = sum(F_sorted(1:floor(length(F)/2)))/floor(length(F)/2);
            else
                % Mean intensity of the brightest 10% of the pixels
                mean_F = sum(F_sorted(1:floor(length(F)/10)))/floor(length(F)/10);
            end
            
        end

        function c_mask = CircleMask(app,ix,iy,cx,cy,r)
            % Logical iy x ix mask that is true inside the circle of radius r
            % centered at (cx, cy)
            [x,y]=meshgrid(-(cx-1):(ix-cx),-(cy-1):(iy-cy));
            c_mask=((x.^2+y.^2)<=r^2);

        end
    end


    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app, varargin)
            % Inputs are described in the class help at the top.
            % filename of hdf5
            app.signal.filename = varargin{1};                          
            % max intensity stacks of red and green channel
            image_stacks = varargin{2};                                 
            % Default threshold for neurons intensity (% of max)
            app.handles.tracking_threshold=10;
            % Difference-of-Gaussians filter (10 x 10 px kernels, sigma 6
            % and 7) for the tracking image; it enhances neuron-sized blobs
            gausian1=fspecial('gaussian',10,6);
            gausian2=fspecial('gaussian',10,7);
            dog=gausian1-gausian2;
            dogFilterStack = uint8(zeros(size(image_stacks{1})));
            for i=varargin{5}:varargin{6}
                dogFilterStack(:,:,i) = uint8(conv2(double(image_stacks{1}(:,:,i)),dog,'same')*255);
            end
            % decide if use difference of Gaussians for red channel if
            % DOG=1 use, if DOG=0 - don't use
            app.handles.DOG = varargin{8};
            if app.handles.DOG==1
                    app.handles.img_stack1=dogFilterStack;
            elseif app.handles.DOG==0
                    app.handles.img_stack1=image_stacks{1}
            end

            app.handles.img_stack2=image_stacks{2};
            % transformation for the image
            app.handles.transformation_array=varargin{3};
            % name from the details of the hdf5
            app.handles.filename=varargin{4};
            % first frame
            app.handles.istart=varargin{5};
            % last frame
            app.handles.iend=varargin{6};
            % time points
            % try using time from the Core's hdf5
            try
                app.handles.image_times=h5read(char(app.signal.filename),'/time');
                app.handles.image_times = app.handles.image_times-app.handles.image_times(1);
            catch
                warning("HDF5 file doesn't contain time")
                app.handles.image_times = varargin{7};
            end

            app.handles.neuron_number = 1;
            app.handles.colorset=[0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560;...
                0.4660 0.6740 0.1880;0.3010 0.7450 0.9330;0.6350 0.0780 0.1840;0 0.4470 0.7410;0.8500 0.3250 0.0980;0.9290 0.6940 0.1250;0.4940 0.1840 0.5560];
            app.handles.x_shift=0;
            app.handles.y_shift=0;
            % Get frame dimensions
            [height,width,sections]=size(app.handles.img_stack1);
            % Size the window and the two image panels to the frame size.
            % Frames are shown at 1 screen pixel per image pixel, scaled
            % down (never up) so that the window fits on the screen. The
            % scaling only affects the display: clicks and positions are
            % in image pixels.
            screen = get(groot,'ScreenSize');           % [left bottom width height]
            scale = min([1, (screen(3)-100)/(width*2+50), (screen(4)-200)/(height+200)]);
            panel_w = floor(width*scale);
            panel_h = floor(height*scale);
            fig_w = max(panel_w*2+50, 577);             % 577 px: width of the top controls
            fig_h = panel_h+200;
            app.UIFigure.Position = [max(1,round((screen(3)-fig_w)/2)) max(1,round((screen(4)-fig_h)/2)) fig_w fig_h];
            app.UIAxes.Position = [20 50 panel_w panel_h];
            app.UIAxes_2.Position = [panel_w+30 50 panel_w panel_h];
            app.Slider.Position = [20 50 panel_w*2 3];
            app.Spinner.Position = [20 panel_h+100 50 50];
            % Keep the buttons, lamp and instruction box in the band above
            % the images (their designed positions assume a 658 px tall
            % window)
            top_controls = [app.TrackingLampLabel, app.TrackingLamp, ...
                app.InstructionTextAreaLabel, app.InstructionTextArea, ...
                app.ReferenceSignalButton, app.SaveSignalButton, app.NeuronposButton];
            for c = top_controls
                c.Position(2) = c.Position(2) + fig_h - 658;
            end
            app.handles.image_width=width;
            app.handles.image_height=height;
            app.handles.image_depth=app.handles.iend-app.handles.istart+1;
            app.handles.sections=sections;
            % Initialize neuron positions: one cell per frame. Frames with
            % positions from an earlier session are marked as proofread, and
            % tracking stops when it reaches them.
            if length(varargin)==9
                app.handles.neuronal_position=varargin{9};
                app.handles.isproofread=ones(app.handles.image_depth,1);
            else
                app.handles.isproofread=zeros(app.handles.image_depth,1);
                app.handles.neuronal_position=cell(app.handles.iend-app.handles.istart+1,1);
            end
            % Set up the parameters for the app
            app.TrackingLamp.Color = 'green';
            % Default low and high LUT (display range; also used to scale
            % the tracking threshold)
            app.handles.low=0;
            app.handles.high=200;

            % Search radius: 0 keeps the neuron in place (stationary neurons);
            % any other value enables tracking (see UpdateNeuronPosition)
            app.handles.search_radius = 5;
            % Show the first frame: tracking image left, signal image right
            img1=imagesc(app.UIAxes,app.handles.img_stack1(:,:,app.handles.istart),[app.handles.low app.handles.high]);
            set(img1,"HitTest","off");
            img2=imagesc(app.UIAxes_2,app.handles.img_stack2(:,:,app.handles.istart),[app.handles.low app.handles.high]);
            set(img2,"HitTest","off")
            colormap(app.UIAxes,gray);
            colormap(app.UIAxes_2,gray);
            title(app.UIAxes,app.handles.filename)

            % Results and slider setup
            app.handles.signal=[];
            app.handles.normalized_signal=[];
            app.handles.ratio=[];
            step=floor(app.handles.image_depth/10);
            app.Slider.MajorTicks = [0:step:app.handles.image_depth];
            app.Slider.Limits = [1 app.handles.image_depth];

            app.handles.frame_number=1;
            app.handles.signal_number=1;
        end

        % Menu selected function: LUTMenu
        function LUTMenuSelected(app, event)
            % Set the display range (low, high) of both panels and redraw
            answer = inputdlg({'low','high'}, 'Cancel to clear previous', 1, ...
                {num2str(app.handles.low),num2str(app.handles.high)});
            app.handles.low=str2double(answer{1});
            app.handles.high=str2double(answer{2});
            hold(app.UIAxes,"on");
            hold(app.UIAxes_2,"on");
            img1=imagesc(app.UIAxes,app.handles.img_stack1(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img1,"HitTest","off");
            img2=imagesc(app.UIAxes_2,app.handles.img_stack2(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img2,"HitTest","off");
            hold(app.UIAxes,"off");
            hold(app.UIAxes_2,"off");
            colormap(app.UIAxes,gray);
            colormap(app.UIAxes_2,gray);

        end

        % Menu selected function: TresholdMenu
        function TresholdMenuSelected(app, event)
            % Set the tracking threshold (% of the display range)
            answer = inputdlg({'tracking threshold (% of max)'}, 'Cancel to clear previous', 1, ...
                {num2str(app.handles.tracking_threshold)});

            app.handles.tracking_threshold=str2double(answer{1});
        end

        % Value changed function: Slider
        function SliderValueChanged(app, event)
            % Show the selected frame and the neuron's circle in it (left:
            % tracked position; right: position plus the measuring shift)
            app.Slider.Value = floor(app.Slider.Value);
            app.handles.frame_number = app.Slider.Value;
            app.Spinner.Value = app.Slider.Value;
            hold(app.UIAxes,"on");
            hold(app.UIAxes_2,"on");
            img1=imagesc(app.UIAxes,app.handles.img_stack1(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img1,"HitTest","off");
            img2=imagesc(app.UIAxes_2,app.handles.img_stack2(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img2,"HitTest","off");
            hold(app.UIAxes,"off");
            hold(app.UIAxes_2,"off");
            colormap(app.UIAxes,gray);
            colormap(app.UIAxes_2,gray);

            if ~isempty(app.handles.neuronal_position{app.handles.frame_number,1})
                x=app.handles.neuronal_position{app.handles.frame_number,1}(1);
                y=app.handles.neuronal_position{app.handles.frame_number,1}(2);
                hold(app.UIAxes,"on");
                app.handles.points1{1}=rectangle(app.UIAxes,'Curvature',[1,1],'Position',[x-app.handles.r(1), y-app.handles.r(1),...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                app.handles.points2{1}=rectangle(app.UIAxes_2,'Curvature',[1,1],'Position',[x-app.handles.r(1)+app.handles.x_shift, y-app.handles.r(1)+app.handles.y_shift,...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                hold(app.UIAxes,"off");
            
            end
            
            title(app.UIAxes_2,app.handles.frame_number)

        end

        % Value changed function: Spinner
        function SpinnerValueChanged(app, event)
            % Same as SliderValueChanged, for the frame number box
            app.handles.frame_number = app.Spinner.Value;
            app.Slider.Value = app.Spinner.Value;
            hold(app.UIAxes,"on");
            hold(app.UIAxes_2,"on");
            img1=imagesc(app.UIAxes,app.handles.img_stack1(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img1,"HitTest","off");
            img2=imagesc(app.UIAxes_2,app.handles.img_stack2(:,:,app.handles.frame_number+app.handles.istart-1),[app.handles.low app.handles.high]);
            set(img2,"HitTest","off");
            hold(app.UIAxes,"off");
            hold(app.UIAxes_2,"off");
            colormap(app.UIAxes,gray);
            colormap(app.UIAxes_2,gray);

            if ~isempty(app.handles.neuronal_position{app.handles.frame_number,1})
                x=app.handles.neuronal_position{app.handles.frame_number,1}(1);
                y=app.handles.neuronal_position{app.handles.frame_number,1}(2);
                hold(app.UIAxes,"on");
                app.handles.points1{1}=rectangle(app.UIAxes,'Curvature',[1,1],'Position',[x-app.handles.r(1), y-app.handles.r(1),...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                app.handles.points2{1}=rectangle(app.UIAxes_2,'Curvature',[1,1],'Position',[x-app.handles.r(1)+app.handles.x_shift, y-app.handles.r(1)+app.handles.y_shift,...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                hold(app.UIAxes,"off");

            end
            
            title(app.UIAxes_2,app.handles.frame_number)
        end

        % Menu selected function: SearchMenu
        function SearchMenuSelected(app, event)
            % Set the search radius (0 = do not track)
            answer = inputdlg({'search radius'}, 'Cancel to clear previous', 1, {num2str(app.handles.search_radius)});

            app.handles.search_radius=str2double(answer{1});
        end

        % Menu selected function: TrackingMenu
        function TrackingMenuSelected(app, event)
            % On the first frame (or if no neuron was chosen yet), the user
            % drags a circle around the neuron; its center and radius define
            % the ROI. The neuron is then tracked from the current frame to
            % the last one, stopping at the first frame already proofread.
            app.InstructionTextArea.Value = 'drag a circle on the left image';
            if isempty(app.handles.neuronal_position{1,1})||(app.handles.frame_number==1)

                app.TrackingLamp.Color = 'red';

                app.roi = drawcircle(app.UIAxes);

                app.handles.neuronal_position{1,1}=app.roi.Center;
                app.handles.r(1)=app.roi.Radius;
                hold(app.UIAxes,"on");
                app.handles.points1{1}=rectangle(app.UIAxes,'Curvature',[1,1],'Position',[app.roi.Center(1)-app.handles.r(1), app.roi.Center(2)-app.handles.r(1),...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                app.handles.points2{1}=rectangle(app.UIAxes_2,'Curvature',[1,1],'Position',[app.roi.Center(1)-app.handles.r(1), app.roi.Center(2)-app.handles.r(1),...
                    2*app.handles.r(1), 2*app.handles.r(1)],'EdgeColor',app.handles.colorset(1,:));
                hold(app.UIAxes,"off");
                delete(app.roi)

                app.TrackingLamp.Color = 'green';

                
            end

            
            % Track neuron positions for the rest of frames. Without
            % transforms, UpdateNeuronPosition finds the neuron near its
            % previous position; with transforms, the previous position is
            % mapped forward with them.
            iend = app.handles.image_depth;
            for j=app.handles.frame_number+1:iend
                app.TrackingLamp.Color = 'red';
                if ~app.handles.isproofread(j)
                    
                        if isempty(app.handles.transformation_array)
                            app.handles.neuronal_position{j,1}=UpdateNeuronPosition(app,app.handles.img_stack1(:,:,j+app.handles.istart-1),...
                                app.handles.neuronal_position{j-1,1},2*app.handles.search_radius,app.handles.tracking_threshold);
                        else
                            shift=app.handles.transformation_array{j-1+app.handles.istart-1,2};
                            u=app.handles.neuronal_position{j-1,1}(1)-shift(1);
                            v=app.handles.neuronal_position{j-1,1}(2)-shift(2);
                            T=app.handles.transformation_array{j+app.handles.istart-1,1};
                            [xm,ym] = tformfwd(T,u,v);
                            app.handles.neuronal_position{j,1}(1)=xm;
                            app.handles.neuronal_position{j,1}(2)=ym;
                            shift_new=app.handles.transformation_array{j,2};
                            app.handles.neuronal_position{j,1}=app.handles.neuronal_position{j,1}+shift_new(1:2);
                        end
                    
                else
                    break;
                end
                app.TrackingLamp.Color = 'green';
            end

        end

        % Button down function: UIAxes
        function UIAxesButtonDown(app, event)
            % Click on the left image: move the neuron to the clicked point
            % in the current frame (manual correction of the tracking)
            x=event.IntersectionPoint(1);
            y=event.IntersectionPoint(2);
            d_min=app.handles.image_height;

            
            distance=norm(app.handles.neuronal_position{app.handles.frame_number,1}-[x y]);
            if distance<d_min
                d_min=distance;
                idx=1;
            end


            app.handles.neuronal_position{app.handles.frame_number,idx}(1)=x;
            app.handles.neuronal_position{app.handles.frame_number,idx}(2)=y;

            if ~isempty(app.handles.points1{idx})
                delete(app.handles.points1{idx});
                delete(app.handles.points2{idx});
            end
            hold(app.UIAxes,"on");
            app.handles.points1{idx}=rectangle(app.UIAxes,'Curvature',[1,1],'Position',[x-app.handles.r(idx), y-app.handles.r(idx),...
                2*app.handles.r(idx), 2*app.handles.r(idx)],'EdgeColor',app.handles.colorset(idx,:));
            app.handles.points2{idx}=rectangle(app.UIAxes_2,'Curvature',[1,1],'Position',[x-app.handles.r(idx)+app.handles.x_shift, y-app.handles.r(idx)+app.handles.y_shift,...
                2*app.handles.r(idx), 2*app.handles.r(idx)],'EdgeColor',app.handles.colorset(idx,:));
            hold(app.UIAxes,"off");
        end

        % Button down function: UIAxes_2
        function UIAxes_2ButtonDown(app, event)
            % Click on the right image: set the shift (x_shift, y_shift)
            % between the tracked position and the point where the signal
            % is measured. The shift applies to all frames.
            x=event.IntersectionPoint(1);
            y=event.IntersectionPoint(2);
            d_min=app.handles.image_height;

            distance=norm(app.handles.neuronal_position{app.handles.frame_number,1}-[x y]);
            if distance<d_min
                d_min=distance;
                idx=1;
            end
            
            app.handles.x_shift = x-app.handles.neuronal_position{app.handles.frame_number,idx}(1);
            app.handles.y_shift = y-app.handles.neuronal_position{app.handles.frame_number,idx}(2);
           
            if ~isempty(app.handles.points1{idx})
                delete(app.handles.points2{idx});
            end
            hold(app.UIAxes_2,"on");
            app.handles.points2{idx}=rectangle(app.UIAxes_2,'Curvature',[1,1],'Position',[x-app.handles.r(idx), y-app.handles.r(idx),...
                2*app.handles.r(idx), 2*app.handles.r(idx)],'EdgeColor',app.handles.colorset(idx,:));
            hold(app.UIAxes_2,"off");
        end

        % Menu selected function: TotalIntensityredMenu
        function TotalIntensityredMenuSelected(app, event)
            % Signal of the tracking (red) image inside the ROI in every
            % frame, at the tracked position. Plotted in figure 999 and
            % sent to the workspace as "Red".
            if ~isempty(app.handles.neuronal_position{app.handles.iend,1})

                GC=zeros(app.handles.iend,1);
                for j=1:app.handles.iend
                    x=app.handles.neuronal_position{j,1}(1);
                    y=app.handles.neuronal_position{j,1}(2);
                    c_mask=CircleMask(app,app.handles.image_width,app.handles.image_height,x,y,app.handles.r(1));
                    img=app.handles.img_stack1(:,:,j+app.handles.istart-1);
                    img_bw=img(c_mask);
                    GC(j)=CalculateIntensity(app,img_bw);
                end
                app.handles.total_intensity{1}=GC;





            end
            if ~isempty(app.handles.total_intensity)
                figure(999);
                hold("on");
                plot(app.handles.image_times,app.handles.total_intensity{1});
                title('Red')
                assignin("base","Red",app.handles.total_intensity{1})
            end


        end

        % Menu selected function: TotalIntensityGCaMPMenu
        function TotalIntensityGCaMPMenuSelected(app, event)
            % Signal of the GCaMP (green) image inside the ROI in every
            % frame, at the tracked position plus the measuring shift
            % (CalculateIntensity). Plotted in figure 1000 and sent to the
            % workspace as "signal".
            if ~isempty(app.handles.neuronal_position{app.handles.iend,1})

                GC=zeros(app.handles.iend,1);
                for j=1:app.handles.iend
                    x=app.handles.neuronal_position{j,1}(1)+app.handles.x_shift;
                    y=app.handles.neuronal_position{j,1}(2)+app.handles.y_shift;
                    c_mask=CircleMask(app,app.handles.image_width,app.handles.image_height,x,y,app.handles.r(1));
                    img=app.handles.img_stack2(:,:,j+app.handles.istart-1);
                    img_bw=img(c_mask);
                    GC(j)=CalculateIntensity(app,img_bw);
                end
                
                app.handles.total_intensity{1}=GC;

            end
            if ~isempty(app.handles.total_intensity)
                figure(1000);
                hold on


                plot(app.handles.total_intensity{1},'Color', app.handles.colorset(app.handles.neuron_number,:));
                
                

                title('GCaMP Total')
                assignin("base","signal",app.handles.total_intensity{1})
            end
        end

        % Menu selected function: SaveMenu
        function SaveMenuSelected(app, event)
            % Save the app's workspace (positions, settings, results) to a .mat file
            [fn, savepathname]= uiputfile('*.mat', 'choose file to save', strcat(app.handles.filename, '_',num2str(app.handles.istart),'-',num2str(app.handles.iend),'.mat'));
            if length(fn) > 1
                fnamemat = strcat(savepathname,fn);
                save(fnamemat);
            end
        end

        % Menu selected function: CloseMenu
        function CloseMenuSelected(app, event)
            % Note: this deletes a new empty uifigure, not the app window
            delete(uifigure)
        end

        % Menu selected function: RatiouseaftertotalMenu
        function RatiouseaftertotalMenuSelected(app, event)
            % For display: plot (F - min F)/min F of the last measured signal
            % (figure 1001), draw the ROI on the first frame (figure 1010)
            % and move on to the next neuron color

            if ~isempty(app.handles.total_intensity)
                
                figure(1001);
                hold on
                ratio = (app.handles.total_intensity{1}-min(app.handles.total_intensity{1}))/(min(app.handles.total_intensity{1}));
                plot(app.handles.image_times,ratio,'Color', app.handles.colorset(app.handles.neuron_number,:));
                figure(1010);
                hold on
                x=app.handles.neuronal_position{1,1}(1)+app.handles.x_shift;
                y=app.handles.neuronal_position{1,1}(2)+app.handles.y_shift;
                rectangle('Curvature',[1,1],'Position',[x-app.handles.r(1),y-app.handles.r(1), 2*app.handles.r(1), 2*app.handles.r(1)],...
                    'EdgeColor',app.handles.colorset(app.handles.neuron_number,:));
                hold off
                app.handles.neuron_number = app.handles.neuron_number+1;
                title('GCaMP Ratio')
            end
        end

        % Menu selected function: SignalMenu
        function SignalMenuSelected(app, event)
            % Check the tracking settings: show the blobs the tracker would
            % use in the current frame (after the size filter, then all
            % regional maxima), overlaid on the tracking image
            figure;
            img=app.handles.img_stack1(:,:,app.handles.frame_number);
            imagescale = img-app.handles.low;
            imagescale=imagescale*(255/app.handles.high);
            se = strel('disk',1);
            Ie = imerode(imagescale,se);
            Iobr = imreconstruct(Ie,imagescale);
            Iobrd = imdilate(Iobr,se);
            fgm = imregionalmax(Iobrd);
            cc = bwpropfilt(fgm,'MajorAxisLength',[3 2*app.handles.r(1)],8);
            imshowpair(img,cc)
            figure;
            imshowpair(img,fgm)
        end

        % Menu selected function: Signal_temperatureMenu
        function Signal_temperatureMenuSelected(app, event)
            % Figure 1002: stage temperature (sensor 1; readings below 10 degC
            % treated as glitches) above (F - min F)/min F of the last
            % measured signal. Left-click on the plot to add time ticks;
            % right-click to finish.
            figure(1002);
            hold on
            [~,app.signal.name]=fileparts(app.signal.filename);
            
            
            temperature=h5read(char(app.signal.filename),'/temperature1_real');
            temperature(temperature<10)=NaN;
            fig_temp=subplot(2,1,1);
            
            plot(fig_temp,app.handles.image_times,temperature)
            set(fig_temp,'InnerPosition',[0.07,0.75,0.9,0.17],'XLim',[0 app.handles.image_times(end)],'Box',"off",'FontSize',16,'XTickLabel',[],...
                'YTick',round(min(temperature)):1:round(max(temperature)),'YGrid',"on",'XTick',[],'XGrid',"on");
            title(fig_temp,[app.signal.name,'   ',app.handles.filename],'Interpreter',"none",'FontSize',18)
            fig_signal = subplot(2,1,2);
            hold on


            ratio = (app.handles.total_intensity{1}-min(app.handles.total_intensity{1}))/(min(app.handles.total_intensity{1}));
            plot(fig_signal,app.handles.image_times,ratio,"LineWidth",2);


            set(fig_signal,'InnerPosition',[0.07,0.15,0.9,0.60],'XLim',[0 app.handles.image_times(end)],'FontSize',16,...
                'XTick',[],'XGrid',"on");
            button = 1;
            while sum(button) <=1   % read ginputs until a mouse right-button occurs
                [x,~,button] = ginput(1);
                set(fig_temp,'XTick',round(sort([xticks,x])));
                set(fig_signal,'XTick',xticks);
            end


        end

        % Value changed function: InstructionTextArea
        function InstructionTextAreaValueChanged(app, event)
            value = app.InstructionTextArea.Value;
            
        end

        % Button pushed function: ReferenceSignalButton
        function ReferenceSignalButtonPushed(app, event)
            % Store the last measured signal as the reference neuron
            assignin("base","Reference",app.handles.total_intensity{1})
        end

        % Menu selected function: MakeStableMovieMenu
        function MakeStableMovieMenuSelected(app, event)
            % Make a movie of a region that moves with the tracked neuron,
            % so the neuron stays still in the movie (stack2movie). The
            % user drags a rectangle on the first frame. Also shows the
            % per-pixel standard deviation over time of that region (figure
            % 1003).
            app.InstructionTextArea.Value = 'drag a rectangle on the left image around the neurons you want to make a video of';
            ROI = drawrectangle(app.UIAxes);
            inset = app.handles.img_stack2(round(ROI.Position(2)):round(ROI.Position(2)+ROI.Position(4)),...
                round(ROI.Position(1)):round(ROI.Position(1)+ROI.Position(3)),1);            
            inset_stack=uint8(zeros(size(inset)));
            inset_height = [round(ROI.Position(2)) round(ROI.Position(2)+ROI.Position(4))];
            inset_width = [round(ROI.Position(1)) round(ROI.Position(1)+ROI.Position(3))];
            height_shift = app.handles.neuronal_position{1}(2)-inset_height;
            width_shift = app.handles.neuronal_position{1}(1)-inset_width;
            XL_image = uint8(zeros(app.handles.image_height*3,app.handles.image_width*3));
            warning('off','all')
            for i=app.handles.istart+1:app.handles.iend
                % Frame placed in the middle of a 3x larger black canvas, so
                % the moving region can extend past the frame edges
                XL_image(app.handles.image_height+1:app.handles.image_height*2,app.handles.image_width+1:app.handles.image_width*2) = app.handles.img_stack2(:,:,i);
                % Region follows the neuron's tracked position
                inset_width(i,:) = app.handles.neuronal_position{i}(1)-width_shift;
                inset_height(i,:) = app.handles.neuronal_position{i}(2)-height_shift;
                
                inset = XL_image(app.handles.image_height+inset_height(i,1):app.handles.image_height+inset_height(i,2),...
                    app.handles.image_width+inset_width(i,1):app.handles.image_width+inset_width(i,2),1);
                inset_stack(:,:,i)=inset;
            end
            warning('on','all')
            [~,app.signal.name]=fileparts(app.signal.filename);
            movie_params = inputdlg({'Enter movie name','Enter X Speed','Enter brightness multiplier'},'Movie inputs',[1 30],{app.signal.name,'40','4'});
            stack2movie(inset_stack,str2double(movie_params{2})*length(app.handles.image_times)/max(app.handles.image_times),...
                [movie_params{1},'_',movie_params{2},'_X',movie_params{3}],[1 size(inset_stack,1) 1 size(inset_stack,2)],str2double(movie_params{3}));
            inset_stack_double = double(inset_stack);
            stack_std = std(inset_stack_double,0,3);
            figure(1003);
            hold on
            imshow(stack_std/max(stack_std,[],'all'))
            hold off
            assignin("base","inset_height",inset_height);
            assignin("base","inset_width",inset_width);
        end

        % Button pushed function: SaveSignalButton
        function SaveSignalButtonPushed(app, event)
            % Add the last measured signal as a new column of "signals"
            app.handles.signal(:,app.handles.signal_number) = app.handles.total_intensity{1};
            assignin("base","signals",app.handles.signal)
            app.handles.signal_number = app.handles.signal_number+1;
            

        end

        % Button pushed function: NeuronposButton
        function NeuronposButtonPushed(app, event)
            % Check the z range: for each frame, read the full volume from
            % the .h5 file, take the green channel in a box around the
            % neuron and show its maximum at every z-plane over time
            % (z x time image). Uses "filename" from the base workspace.
            app.TrackingLamp.Color = 'red';
            filename = evalin('base', 'filename');
            frames_num=double(h5readatt(filename,'/','T'));
            NeurPos = cell2mat(app.handles.neuronal_position);
            NeurPos = floor([NeurPos(:,1)+app.handles.x_shift,NeurPos(:,2)+app.handles.y_shift]);
            NeurArea = [NeurPos(:,1)-floor(app.handles.r),NeurPos(:,1)+floor(app.handles.r),NeurPos(:,2)-floor(app.handles.r),NeurPos(:,2)+floor(app.handles.r)];
            app.TrackingLamp.Color = 'red';
            for i = 0:frames_num-1
                h5=h5read(filename,['/' int2str(i) '/frame']);
                neuron_intensity_stack = double(h5(:,NeurArea(i+1,3):NeurArea(i+1,4),NeurArea(i+1,1):NeurArea(i+1,2),2));
                neuron_intensity_stack_Z(:,i+1)=max(neuron_intensity_stack,[],[2,3]);
            end
            app.TrackingLamp.Color = 'green';
            figure;
            imshow(uint8(neuron_intensity_stack_Z*300/(max(neuron_intensity_stack_Z,[],'all'))));


        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        % (generated by App Designer; startupFcn resizes the window, image
        % panels, slider and spinner to the frame size)
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 577 658];
            app.UIFigure.Name = 'MATLAB App';

            % Create Menu
            app.Menu = uimenu(app.UIFigure);
            app.Menu.Text = 'Menu';

            % Create PlotMenu_2
            app.PlotMenu_2 = uimenu(app.Menu);
            app.PlotMenu_2.Text = 'Plot';

            % Create TotalIntensityGCaMPMenu
            app.TotalIntensityGCaMPMenu = uimenu(app.PlotMenu_2);
            app.TotalIntensityGCaMPMenu.MenuSelectedFcn = createCallbackFcn(app, @TotalIntensityGCaMPMenuSelected, true);
            app.TotalIntensityGCaMPMenu.Text = 'Total Intensity GCaMP';

            % Create RatiouseaftertotalMenu
            app.RatiouseaftertotalMenu = uimenu(app.PlotMenu_2);
            app.RatiouseaftertotalMenu.MenuSelectedFcn = createCallbackFcn(app, @RatiouseaftertotalMenuSelected, true);
            app.RatiouseaftertotalMenu.Text = 'Ratio (use after total)';

            % Create Signal_temperatureMenu
            app.Signal_temperatureMenu = uimenu(app.PlotMenu_2);
            app.Signal_temperatureMenu.MenuSelectedFcn = createCallbackFcn(app, @Signal_temperatureMenuSelected, true);
            app.Signal_temperatureMenu.Text = 'Signal_temperature';

            % Create MakeStableMovieMenu
            app.MakeStableMovieMenu = uimenu(app.Menu);
            app.MakeStableMovieMenu.MenuSelectedFcn = createCallbackFcn(app, @MakeStableMovieMenuSelected, true);
            app.MakeStableMovieMenu.Text = 'Make Stable Movie';

            % Create UIAxes
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, 'Title')
            app.UIAxes.XTick = [];
            app.UIAxes.YTick = [];
            app.UIAxes.ButtonDownFcn = createCallbackFcn(app, @UIAxesButtonDown, true);
            app.UIAxes.Position = [18 32 203 394];

            % Create UIAxes_2
            app.UIAxes_2 = uiaxes(app.UIFigure);
            title(app.UIAxes_2, 'Title')
            app.UIAxes_2.XTick = [];
            app.UIAxes_2.YTick = [];
            app.UIAxes_2.ButtonDownFcn = createCallbackFcn(app, @UIAxes_2ButtonDown, true);
            app.UIAxes_2.Position = [236 32 203 394];

            % Create Label
            app.Label = uilabel(app.UIFigure);
            app.Label.HorizontalAlignment = 'right';
            app.Label.Position = [2 199 25 22];
            app.Label.Text = '';

            % Create Slider
            app.Slider = uislider(app.UIFigure);
            app.Slider.ValueChangedFcn = createCallbackFcn(app, @SliderValueChanged, true);
            app.Slider.Position = [39 38 401 3];

            % Create Spinner
            app.Spinner = uispinner(app.UIFigure);
            app.Spinner.Limits = [1 Inf];
            app.Spinner.ValueChangedFcn = createCallbackFcn(app, @SpinnerValueChanged, true);
            app.Spinner.Position = [40 530 53 46];
            app.Spinner.Value = 1;

            % Create TrackingLampLabel
            app.TrackingLampLabel = uilabel(app.UIFigure);
            app.TrackingLampLabel.HorizontalAlignment = 'right';
            app.TrackingLampLabel.Position = [461 627 51 22];
            app.TrackingLampLabel.Text = 'Tracking';

            % Create TrackingLamp
            app.TrackingLamp = uilamp(app.UIFigure);
            app.TrackingLamp.Position = [527 620 35 35];

            % Create InstructionTextAreaLabel
            app.InstructionTextAreaLabel = uilabel(app.UIFigure);
            app.InstructionTextAreaLabel.HorizontalAlignment = 'right';
            app.InstructionTextAreaLabel.Position = [190 633 61 22];
            app.InstructionTextAreaLabel.Text = 'Instruction';

            % Create InstructionTextArea
            app.InstructionTextArea = uitextarea(app.UIFigure);
            app.InstructionTextArea.ValueChangedFcn = createCallbackFcn(app, @InstructionTextAreaValueChanged, true);
            app.InstructionTextArea.Position = [191 566 150 60];

            % Create ReferenceSignalButton
            app.ReferenceSignalButton = uibutton(app.UIFigure, 'push');
            app.ReferenceSignalButton.ButtonPushedFcn = createCallbackFcn(app, @ReferenceSignalButtonPushed, true);
            app.ReferenceSignalButton.Position = [473 566 81 38];
            app.ReferenceSignalButton.Text = {'Reference'; 'Signal'};

            % Create SaveSignalButton
            app.SaveSignalButton = uibutton(app.UIFigure, 'push');
            app.SaveSignalButton.ButtonPushedFcn = createCallbackFcn(app, @SaveSignalButtonPushed, true);
            app.SaveSignalButton.Position = [383 566 80 38];
            app.SaveSignalButton.Text = 'Save Signal';

            % Create NeuronposButton
            app.NeuronposButton = uibutton(app.UIFigure, 'push');
            app.NeuronposButton.ButtonPushedFcn = createCallbackFcn(app, @NeuronposButtonPushed, true);
            app.NeuronposButton.Position = [384 611 79 31];
            app.NeuronposButton.Text = 'Neuron pos';

            % Create ContextMenu
            app.ContextMenu = uicontextmenu(app.UIFigure);

            % Create FileMenu
            app.FileMenu = uimenu(app.ContextMenu);
            app.FileMenu.Text = 'File';

            % Create SaveMenu
            app.SaveMenu = uimenu(app.FileMenu);
            app.SaveMenu.MenuSelectedFcn = createCallbackFcn(app, @SaveMenuSelected, true);
            app.SaveMenu.Text = 'Save';

            % Create CloseMenu
            app.CloseMenu = uimenu(app.FileMenu);
            app.CloseMenu.MenuSelectedFcn = createCallbackFcn(app, @CloseMenuSelected, true);
            app.CloseMenu.Text = 'Close';

            % Create TrackMenu
            app.TrackMenu = uimenu(app.ContextMenu);
            app.TrackMenu.Text = 'Track';

            % Create LUTMenu
            app.LUTMenu = uimenu(app.TrackMenu);
            app.LUTMenu.MenuSelectedFcn = createCallbackFcn(app, @LUTMenuSelected, true);
            app.LUTMenu.Text = 'LUT';

            % Create TrackingMenu
            app.TrackingMenu = uimenu(app.TrackMenu);
            app.TrackingMenu.MenuSelectedFcn = createCallbackFcn(app, @TrackingMenuSelected, true);
            app.TrackingMenu.Text = 'Tracking';

            % Create SearchMenu
            app.SearchMenu = uimenu(app.TrackMenu);
            app.SearchMenu.MenuSelectedFcn = createCallbackFcn(app, @SearchMenuSelected, true);
            app.SearchMenu.Text = 'Search';

            % Create TresholdMenu
            app.TresholdMenu = uimenu(app.TrackMenu);
            app.TresholdMenu.MenuSelectedFcn = createCallbackFcn(app, @TresholdMenuSelected, true);
            app.TresholdMenu.Text = 'Treshold';

            % Create PlotMenu
            app.PlotMenu = uimenu(app.ContextMenu);
            app.PlotMenu.Text = 'Plot';

            % Create SignalMenu
            app.SignalMenu = uimenu(app.PlotMenu);
            app.SignalMenu.MenuSelectedFcn = createCallbackFcn(app, @SignalMenuSelected, true);
            app.SignalMenu.Text = 'Signal';

            % Create TotalIntensityredMenu
            app.TotalIntensityredMenu = uimenu(app.PlotMenu);
            app.TotalIntensityredMenu.MenuSelectedFcn = createCallbackFcn(app, @TotalIntensityredMenuSelected, true);
            app.TotalIntensityredMenu.Text = 'Total Intensity red';
            
            % Assign app.ContextMenu
            app.UIFigure.ContextMenu = app.ContextMenu;

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = Calcium_Single_Neuron(varargin)

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            % Execute the startup function
            runStartupFcn(app, @(app)startupFcn(app, varargin{:}))

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end