function bleaching_correction_from_files()
% bleaching_correction_from_files
% Interactively select multiple Excel/CSV files that each contain
%   time, temperature, signal  (columns; any header names).
% For each file:
%   - drop rows with time==0 or NaN
%   - corrected = signal .* exp(time / tau)
%   - normalized:
%       'first'  : corrected / corrected(1)
%       'min'    : (corrected - min(10%corrected)) / min(10%corrected) Uses
%       lowest 10% instead of completely minimum
%       'dFFmin' : (corrected - min(corrected)) / min(corrected)
%   - write <originalname>_corrected_<mode>_tau<tau>.csv

    % ---------- choose files ----------
    [fn, fp] = uigetfile({'*.xlsx;*.xls;*.csv','Data files (*.xlsx,*.xls,*.csv)'}, ...
                          'Select one or more data files (time, temperature, signal)', ...
                          'MultiSelect','on');
    if isequal(fn,0)
        disp('No files selected.'); return;
    end
    if ischar(fn), fn = {fn}; end

    % ---------- ask for tau & mode ----------
    prompt  = {['Bleaching time constant τ (seconds):','(e.g., 336 for 18C, 240 for 22C, 217 for 24C, 195 for 26C, 168 for 28C)'], ...
           'Normalization mode:  first | min | dFFmin | dFFref'};
    title   = 'Bleaching correction settings';
    def     = {'336','dFFmin'};
    answ    = inputdlg(prompt,title,1,def);
    if isempty(answ), disp('Cancelled.'); return; end

    tauSeconds = str2double(answ{1});
    if ~isfinite(tauSeconds) || tauSeconds<=0
        error('τ must be a positive number (seconds).');
    end
    mode = lower(strtrim(answ{2}));
    if ~ismember(mode, {'first','min','dffmin','dffref'})
        error('Normalization mode must be one of: first, min, dFFmin, dFFref');
    end

    % ---------- choose output folder ----------
    outDir = uigetdir(fp, 'Choose output folder');
    if isequal(outDir,0), disp('Cancelled.'); return; end
    perDir = fullfile(outDir,'per_file_corrected');
    if ~exist(perDir,'dir'), mkdir(perDir); end

    % ---------- process each file ----------
    for i = 1:numel(fn)
        inPath = fullfile(fp, fn{i});
        try
            T = readtable(inPath, 'TextType','string');
        catch ME
            warning('Skipping %s: %s', fn{i}, ME.message);
            continue;
        end

        % --- locate columns (case-insensitive) ---
        [itime, itemp, isig] = find_columns(T);
        if any(isnan([itime,itemp,isig]))
            warning('Could not find time/temperature/signal columns in %s. Skipping.', fn{i});
            continue;
        end

        time  = to_double(T{:, itime});
        temp  = to_double(T{:, itemp});
        sig   = to_double(T{:, isig});



        % --- per-file mask: keep finite, time ~= 0 ---
        keep = isfinite(time) & (time ~= 0) & isfinite(sig);
        time = time(keep);
        temp = temp(keep);
        sig  = sig(keep);
        

        if isempty(time)
            warning('No valid rows after filtering in %s. Skipping.', fn{i}); %#ok<WNTAG>
            continue;
        end

        % --- bleaching correction ---
        corrected = sig .* exp(time ./ tauSeconds);

        % --- normalization modes ---
        switch mode
            case 'first'
                base = corrected(1);
                if ~isfinite(base) || base==0, base = 1; end
                normalized = corrected ./ base;
                normName = 'corrected_norm_first';
            case 'min'
                base = min(corrected);
                if ~isfinite(base) || base==0, base = 1; end
                normalized = corrected ./ base;
                normName = 'corrected_norm_min';
            case 'dffmin'
                base = min(corrected);
                if ~isfinite(base) || base==0, base = 1; end
                normalized = (corrected - base) ./ base;
                normName = 'dF_over_Fmin';
            case 'dffref'
                % Reference-based ΔF/F
                % --- reference signal (4th column) ---
                if width(T) < 4
                    error('dFFref mode requires a 4th column as Reference signal.');
                end
                ref = to_double(T{:,4});
                ref = ref(keep);
                bad = ~isfinite(ref) | ref == 0;
                ref(bad) = NaN;  % avoid division by zero
                normalized = (corrected - ref) ./ ref;
                normName = 'dF_over_Fref';
        end

        % --- output table ---
        Tout = table(time, temp, sig, corrected, normalized, ...
            'VariableNames', {'time_s','temperature_C','signal_raw','signal_corrected', normName});

        % --- write CSV next to outputs folder ---
        baseName = strip_ext(fn{i});
        outName  = sprintf('%s_corrected_%s_tau%g.csv', baseName, mode, tauSeconds);
        outPath  = fullfile(perDir, outName);
        writetable(Tout, outPath);

        fprintf('✓ Wrote: %s\n', outPath);
    end

    fprintf('\nAll done.\nOutput folder: %s\n', perDir);
end

% ===== helpers =====

function [itime, itemp, isig] = find_columns(T)
% Try to find time / temperature / signal by header names; fallback to first 3 columns.
    V = string(T.Properties.VariableNames);
    vlow = lower(V);

    itime = find(contains(vlow, "time"), 1, 'first');
    itemp = find(contains(vlow, "temp"), 1, 'first'); % matches temperature, temp_C, etc.
    % common signal keywords
    isig  = find(contains(vlow, ["signal","fluor","f","intensity","selectedsignals"]), 1, 'first');

    % Fallback: assume 1st= time, 2nd= temperature, 3rd= signal (if sizes permit)
    if isempty(itime) && width(T)>=1, itime = 1; end
    if isempty(itemp) && width(T)>=2, itemp = 2; end
    if isempty(isig)  && width(T)>=3, isig  = 3; end

    if isempty(itime), itime = NaN; end
    if isempty(itemp), itemp = NaN; end
    if isempty(isig),  isig  = NaN; end
end

function x = to_double(xin)
% Convert any array/cell/string to double, NaN where not numeric.
    if iscell(xin)
        x = nan(size(xin));
        for k = 1:numel(xin), x(k) = str2double(string(xin{k})); end
    else
        try
            x = double(xin);
        catch
            x = str2double(string(xin));
        end
    end
end

function s = strip_ext(name)
    [~, s, ~] = fileparts(name);
end
