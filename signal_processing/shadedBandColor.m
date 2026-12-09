function varargout=shadedBandColor(x,y,errBar,lineProps,transparent,addition,bandAlpha)
% shadedBandColor  Line plot with a shaded error band in the line's color
% (used for mean +- SEM in the paper figure).
%
% H = shadedBandColor(x, y, errBar, lineProps, transparent, addition, bandAlpha)
%
% Modified version of shadedErrorBar by Rob Campbell (2009), MATLAB Central
% File Exchange:
% https://www.mathworks.com/matlabcentral/fileexchange/26311-raacampbell-shadederrorbar
% The plotting method and the x, y, errBar, lineProps and transparent inputs
% are from the original; please credit it if you reuse this function.
%
% Changes from the original
% - lineProps can be an RGB color, e.g. [217 83 25]/255, used for the line
%   and the band; the default color is [217 83 25]/255.
% - The band is transparent by default and its opacity is set by
%   "bandAlpha".
% - New input "addition" that sets the opacity of the line and band edges.
% - The main line is drawn 4 px wide.
%
% Inputs
% x           - vector of x values (can be empty: 1:length(y) is used)
% y           - vector of y values, or a matrix of n observations by m
%               cases where m = length(x)
% errBar      - vector: symmetric band; 2 x length(x): row 1 upper and
%               row 2 lower distance from y; or a cell array of two
%               function handles {@line_statistic, @band_statistic}
%               applied to the matrix y
% lineProps   - RGB color, or a line style such as {'-','Color',c}
%               (default: solid line in [217 83 25]/255)
% transparent - 1: transparent band (needs the OpenGL renderer, so saved
%               .eps files are raster); 0: solid, lighter band (default 1)
% addition    - 0: opaque line and edges (default); any other value: 30%
%               opaque
% bandAlpha   - opacity of the band, 0 to 1 (default 0.2)
%
% Output
% H - structure of handles: H.mainLine, H.patch, H.edge
%
% Example
% c = [217 83 25]/255;
% y = randn(30,80); x = 1:size(y,2);
% shadedBandColor(x, mean(y,1), std(y)/sqrt(size(y,1)), c);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Error checking
narginchk(3,7)

myColor = [217/255, 83/255, 25/255];

if nargin<6 || isempty(addition), addition=0; end
if nargin<7 || isempty(bandAlpha), bandAlpha=0.2; end

if addition == 0
    lineAlpha = 1;
else
    lineAlpha = 0.3;
end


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
defaultProps={'-','Color',myColor};
if nargin<4 || isempty(lineProps), lineProps=defaultProps; end
if isnumeric(lineProps) && numel(lineProps)==3
    lineProps={'-','Color',lineProps(:)'};
end
if ~iscell(lineProps), lineProps={lineProps}; end

if nargin<5 || isempty(transparent), transparent=1; end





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
if transparent
    faceAlpha=bandAlpha;
    patchColor=col;
    set(gcf,'renderer','openGL')
else
    faceAlpha=1;
    patchColor=col+(1-col)*(1-bandAlpha);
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


%ADDITIONS
H.mainLine.Color(4) = lineAlpha;
H.mainLine.LineWidth = 4;
H.edge(1).Color(4) = lineAlpha;
H.edge(2).Color(4) = lineAlpha;


if nargout==1
    varargout{1}=H;
end
