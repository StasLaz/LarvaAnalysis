function h = plotMeanBand(x, y, err, color, bandStyle)
% plotMeanBand  Plot a mean trace with a shaded band of +-err around it
% (used for mean +- SEM).
%
% h = plotMeanBand(x, y, err, color)
% h = plotMeanBand(x, y, err, color, bandStyle)
%
% x, y      - x values and mean values, with the same number of elements.
%             Matrices are read column by column into one long trace.
% err       - half-width of the band (for example the SEM), with the same
%             number of elements as y
% color     - line color: a color letter or name ('r', 'green') or an RGB
%             triplet such as [217 83 25]/255
% bandStyle - 'solid' (default): opaque band in a light tint of the color
%             'transparent': band in the color itself at 20% opacity, so
%             overlapping traces stay visible
%
% The mean is drawn as a 4 px line on top of the band, and the band edges
% as thin lines in a light tint of the color. NaN values leave gaps.
% Returns a structure of handles: h.line, h.band and h.edges.
%
% Example
%   t = 0:0.25:60;  traces = sin(t/5) + randn(20, numel(t))/3;
%   plotMeanBand(t, mean(traces), std(traces)/sqrt(20), 'r');

if nargin < 5 || isempty(bandStyle)
    bandStyle = 'solid';
end

x = x(:)';
y = y(:)';
err = err(:)';
if numel(x) ~= numel(y) || numel(err) ~= numel(y)
    error('plotMeanBand:size', 'x, y and err must have the same number of elements.')
end

wasHeld = ishold;
hold on

% Mean trace (drawn first so its color can be read back as RGB,
% whichever way it was given)
h.line = plot(x, y, '-', 'Color', color, 'LineWidth', 4);
rgb = h.line.Color;
tint = @(f) rgb + (1 - rgb) * f;    % mix with white: 0 = the color, 1 = white

% Band between y - err and y + err, skipping NaN points
hi = y + err;
lo = y - err;
bandX = [x, fliplr(x)];
bandY = [hi, fliplr(lo)];
keep = ~isnan(bandY);
switch lower(bandStyle)
    case 'solid'
        h.band = patch(bandX(keep), bandY(keep), tint(0.75), 'EdgeColor', 'none');
    case 'transparent'
        h.band = patch(bandX(keep), bandY(keep), rgb, 'EdgeColor', 'none', 'FaceAlpha', 0.2);
    otherwise
        error('plotMeanBand:style', 'bandStyle must be ''solid'' or ''transparent''.')
end

% Band edges, then bring the mean trace to the front
h.edges = plot(x, hi, '-', x, lo, '-', 'Color', tint(0.55));
uistack(h.line, 'top')

if ~wasHeld
    hold off
end
if nargout == 0
    clear h
end
end
