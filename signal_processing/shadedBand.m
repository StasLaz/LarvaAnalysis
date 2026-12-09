function varargout=shadedBand(x,y,errBar,lineProps,transparent,addition)
% shadedBand  Line plot with a shaded error band (used for mean +- SEM).
%
% H = shadedBand(x, y, errBar, lineProps, transparent, addition)
%
% Modified version of shadedErrorBar by Rob Campbell (2009), MATLAB Central
% File Exchange:
% https://www.mathworks.com/matlabcentral/fileexchange/26311-raacampbell-shadederrorbar
% The plotting method and the x, y, errBar, lineProps and transparent inputs
% are from the original; please credit it if you reuse this function.
%
% Changes from the original
% - New required input "addition" that sets the opacity of the line and of
%   the band (see below).
% - The main line is drawn 4 px wide.
% - The main line and the band edges are drawn with the opacity set by
%   "addition".
%
% Inputs
% x           - vector of x values (can be empty: 1:length(y) is used)
% y           - vector of y values, or a matrix of n observations by m
%               cases where m = length(x)
% errBar      - vector: symmetric band; 2 x length(x): row 1 upper and
%               row 2 lower distance from y; or a cell array of two
%               function handles {@line_statistic, @band_statistic}
%               applied to the matrix y
% lineProps   - line style, e.g. 'r' or {'-or','markerfacecolor',[1 .2 .2]}
%               (default '-k')
% transparent - 1: transparent band (needs the OpenGL renderer, so saved
%               .eps files are raster); 0: solid, lighter band (default 0)
% addition    - 0: opaque line, band 25% saturation; any other value:
%               line and edges 30% opaque, band 10% saturation (for
%               overlaying several bands)
%
% Output
% H - structure of handles: H.mainLine, H.patch, H.edge
%
% Example
% y = randn(30,80); x = 1:size(y,2);
% shadedBand(x, mean(y,1), std(y)/sqrt(size(y,1)), 'r', 0, 0);

% Opacity settings chosen by "addition": [band saturation, line opacity]
if addition == 0
    A = [0.25,1];
else
    A = [0.1,0.3];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% Error checking    
narginchk(3,6)


%Process y using function handles if needed to make the error bar
%dynamically
if iscell(errBar) 
    fun1=errBar{1};
    fun2=errBar{2};
    errBar=fun2(y);
    y=fun1(y);
else
    y=y(:)';
end

if isempty(x)
    x=1:length(y);
else
    x=x(:)';
end


%Make upper and lower error bars if only one was specified
if length(errBar)==length(errBar(:))
    errBar=repmat(errBar(:)',2,1);
else
    s=size(errBar);
    f=find(s==2);
    if isempty(f), error('errBar has the wrong size'), end
    if f==2, errBar=errBar'; end
end

if length(x) ~= length(errBar)
    error('length(x) must equal length(errBar)')
end

%Set default options
defaultProps={'-k'};
if nargin<4, lineProps=defaultProps; end
if isempty(lineProps), lineProps=defaultProps; end
if ~iscell(lineProps), lineProps={lineProps}; end

if nargin<5, transparent=0; end





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
% Plot to get the parameters of the line 

H.mainLine=plot(x,y,lineProps{:});

% Work out the color of the shaded region and associated lines
% Using alpha requires the render to be openGL and so you can't
% save a vector image. On the other hand, you need alpha if you're
% overlaying lines. There we have the option of choosing alpha or a
% de-saturated solid colour for the patch surface .

col=get(H.mainLine,'color');
edgeColor=col+(1-col)*0.55;
patchSaturation=A(1); %How de-saturated or transparent to make patch
if transparent
    faceAlpha=patchSaturation;
    patchColor=col;
    set(gcf,'renderer','openGL')
else
    faceAlpha=1;
    patchColor=col+(1-col)*(1-patchSaturation);
    set(gcf,'renderer','painters')
end

    
%Calculate the error bars
uE=y+errBar(1,:);
lE=y-errBar(2,:);


%Add the patch error bar
holdStatus=ishold;
if ~holdStatus, hold on,  end


%Make the patch
yP=[lE,fliplr(uE)];
xP=[x,fliplr(x)];

%remove nans otherwise patch won't work
xP(isnan(yP))=[];
yP(isnan(yP))=[];


H.patch=patch(xP,yP,1,'facecolor',patchColor,...
              'edgecolor','none',...
              'facealpha',faceAlpha);


%Make pretty edges around the patch. 
H.edge(1)=plot(x,lE,'-','color',edgeColor);
H.edge(2)=plot(x,uE,'-','color',edgeColor);

%Now replace the line (this avoids having to bugger about with z coordinates)
uistack(H.mainLine,'top')


if ~holdStatus, hold off, end


if nargout==1
    varargout{1}=H;
end
%ADDITIONS
H.mainLine.Color(4) = A(2);
H.mainLine.LineWidth = 4;
H.edge(1).Color(4) = A(2);
H.edge(2).Color(4) = A(2);
