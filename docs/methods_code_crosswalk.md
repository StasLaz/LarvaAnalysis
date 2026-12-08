# Methods ↔ code crosswalk

Compares `methods.md` (the claim-of-record) with the analysis code on branch
`claude/trusting-galileo-e0a5o2` at commit `c6bdc03`. Neither side was edited.

- **Methods file location.** `methods.md` is at the repository root, not
  `docs/methods.md` as its own header says.
- **Line numbers.** For `Calcium_Single_Neuron.mlapp` they refer to the app's
  code as stored inside the package (`matlab/document.xml`). This is the code
  shown in App Designer's Code View.
- **Verdicts.**
  - *match*: the code does what the claim says.
  - *mismatch*: the code does something different.
  - *unimplemented*: no code in this repository does it.
  - *undocumented*: the code does something `methods.md` does not describe
    (rows U-1 to U-22).
- **Scope.** Claims about wet-lab procedure (FLY, IHC-1–8, BEH-1, BEH-4–6,
  OPT-1–4, IMG-1–3, CON-1–5, DATA-1) were skipped. They say nothing about
  analysis.

## Main finding

**The behavioral metrics in MET-3 and MET-5 to MET-7 describe code that is no
longer in the repository.**

- **The methods' metric.** MET-3 to MET-7 describe fixed time points
  (warming 17 s, peak 34 s, cooling 48 s, trough 4 s, each averaged over ±3 s).
  Changes are computed as warming − trough and cooling − peak. This was the
  section "Use for turning at specific time points" in the original upload
  (`b402102:behavior/analyze_turns.m`, lines 736–777).
- **When it was removed.** Commit `4ff01f6` removed it, keeping only the
  "(MAIN)" section. That commit is on `main` through PR #3.
- **The metric now in the code.** It is the "(MAIN)" peak-minus-preceding-
  minimum rule (U-17), which `methods.md` does not describe. Commit `29c2177`
  on this branch also changed the cooling part of it.

Either the methods or the code has to change before the paper and the
repository agree.

## 1. Claim-by-claim table

| Claim | Quoted claim | Implemented in (file:function, lines) | Actual value / behavior in code | Verdict |
|---|---|---|---|---|
| BEH-2 | "Ten to fifteen animals were recorded simultaneously for 20 min at 4 frames per second" | `behavior/analyze_turns.m`:(script) 39–40; 178 | `Movie_duration = 4801` frames (20 min × 60 s × 4 fps + 1); `Frame_rate = 4`. The temperature log is read as 6000 samples (20 min at 5 Hz). Animals per recording are not represented in the code. | match |
| BEH-3 | "Occasional collisions between animals were identified and excluded from the analysis." | — | No collision detection or exclusion anywhere in the repository. MAGAT Analyzer may do it upstream; that cannot be checked here. | unimplemented |
| BEH-7 | "Temperature was oscillated sinusoidally with a period of 60 s and an amplitude of ±1 °C about the median temperature." | `behavior/analyze_turns.m`:(script) 38, 179–183, 199 | Period: `Stimulus_period = 240` frames (60 s at 4 fps). The temperature log is folded into 300-sample (60 s at 5 Hz) periods. The waveform shape and the ±1 °C amplitude are not used: the temperature is only min–max normalized for display. | match |
| BEH-8 | "Behavior was analyzed with the MAGAT Analyzer software package." | `behavior/analyze_turns.m`:(script) 28, 52 | Calls `setupDirectories` and `ExperimentSet.fromMatFiles` from MAGAT Analyzer. MAGAT itself is not in the repository; its version or fork is unknown. | match |
| BEH-9 | "…a midline … segmented into 11 points; … used to derive speed, direction of motion and head angle." | — (inside MAGAT Analyzer) | Not in the repository. `analyze_turns.m` only reads MAGAT's run and reorientation segmentation. | unimplemented |
| BEH-10 | "Trajectories were then segmented into runs and turns in MATLAB (MathWorks) as described previously." | `behavior/analyze_turns.m`:(script) 76–160 | Uses MAGAT's `run` and `reorientation` objects. Reorientations with `numHS>0` are turns; those with no head swing are pauses (see MET-1, U-14). | match |
| BEH-11 | "Only trajectories lasting longer than 5 min were analyzed." | `behavior/analyze_turns.m`:(script) 59, 89 | `npts > 1200` frames, i.e. more than 300 s at 4 fps (strictly greater). | match |
| MET-1 | "Each frame was classified as turning or running." | `behavior/analyze_turns.m`:(script) 104–149, 219 | Three states: 1 = running, 2 = pausing (reorientation with no head swing), 3 = turning (≥1 head swing). Frames in segments with dropped frames, and frames before the first run with a preceding reorientation, stay 0. For quantification, line 219 makes it binary: turning vs everything else. | mismatch |
| MET-2 | "…the recording was folded onto the 60 s period … and each time point within the cycle was assigned the category that occurred most often across cycles." | `behavior/analyze_turns.m`:(script) 199–228 | Folding: yes (240 × cycles). Aggregation: the **mean** over cycles, `sum(state==3)/(3·ncycles)`, giving the fraction of cycles turning, not the most frequent category. Also undocumented: the first full cycle after a track starts is skipped; at most 8 cycles are used; tracks with fewer than 3 cycles are dropped. | mismatch |
| MET-3 (time points) | "…mean of the binary state over a ±3 s window centered on a fixed time point: warming, 17 s; peak, 34 s; cooling, 48 s; trough, 4 s…" | Not in current code. Formerly `b402102:behavior/analyze_turns.m` 741–777 | Current code has no fixed time points (see U-17). The removed code used frames 68, 136, 192 and 16 (17, 34, 48 and 4 s with index i ↔ t = i/4 s), with `intervalDuration = 11` frames, i.e. ±2.75 s (a 23-frame window), not ±3 s. | unimplemented |
| MET-3 (phase origin) | "…with t = 0 at the temperature minimum." | `behavior/analyze_turns.m`:(script) 182–183, 199 | The cycle start for each experiment is the frame of the minimum of the cycle-averaged temperature: `floor(Index_Min_Temp·240/300)`. | match |
| MET-4 | "The time points for the two ramp phases were chosen near the peak of the turning response of Canton-S larvae, at 30 °C for warming and 22 °C for cooling." | — | No window-selection code. The time points were hard-coded literals in the removed section. G-1 cannot be resolved from the repository. | unimplemented |
| MET-5 | "…set at the temperature maximum and minimum, with an additional 4 s offset…" | Not in current code. Formerly `b402102:…` 744, 746 | Removed code: peak 136 frames = 34 s = 30 s (maximum) + 4 s; trough 16 frames = 4 s = 0 s (minimum) + 4 s. This is consistent with the claim, but the values were written as literals, with no offset parameter. Absent from current code. | unimplemented |
| MET-6 | "Change during heating was defined as the difference between the warming and trough values." | Current: `behavior/analyze_turns.m`:(script) 310–333. Formerly `b402102:…` 777 | Current: if turning peaks after frame 30 (7.5 s) of frames 1–120, the change is the peak − the minimum before the peak; otherwise it is the minimum − the first value. The removed code computed warming − trough as claimed. | mismatch |
| MET-7 | "Change during cooling was defined as the difference between the cooling and peak values." | Current: `behavior/analyze_turns.m`:(script) 334–353. Formerly `b402102:…` 776 | Current: the same rule as heating, applied to frames 121–240 (changed in `29c2177`). The removed code computed cooling − peak as claimed. | mismatch |
| MET-8 | "…the per-larva time series were pooled and the fraction of larvae turning was computed at each time point, then smoothed with a five-point running mean." | `behavior/analyze_turns.m`:(script) 253–270 | The mean across tracks of each track's per-time-point turning fraction is convolved with `ones(5,1)/5`, with circular padding (the series is tiled 3× and the middle third kept). The SEM is smoothed the same way. | match |
| MET-9 | "Smoothing was applied for display only and not before quantification." | `behavior/analyze_turns.m`:(script) 264–284 vs 293–354 | The smoothed mean feeds only figure 28. The quantification uses the unsmoothed `ratio_total_larvae_turning`. | match |
| OPT-5 | "Behavior was analyzed as for the temperature assay." | — | No optogenetics-specific code. `analyze_turns.m` aligns cycles to the minimum of a temperature log (column 4). How light-driven experiments were aligned to the light cycle is not in the repository. | unimplemented |
| IMG-4 | "Temperature ramps of 1 °C were delivered at 0.1 °C s⁻¹, held for 20 s and returned at the same rate." | `signal_processing/calcium_analysis.m`:(script) 158–159, 366–369 | The analysis assumes this protocol: windows `[10,30,40,60]` s and `[15,25,45,55]` s on segments that start 15 s before the ramp (10 s rise, 20 s hold, 10 s return). The plateau is wherever the temperature is above (maximum − 0.2 °C). The ramp amplitude and rate are not checked. | match |
| IMG-5 | "…stepping in z with a piezo manipulator over a range of approximately 50 [TODO…]" | `signal_extraction/calcium_imaging.m`:(script) 85–86 | The code projects z-planes 1–20 (`z_start=1`, `z_end=20`). The z range in µm is not in the code. `README.md` states "20 z-steps over 40 µm at a 100 Hz plane rate (5 volumes/s)" (from an earlier draft), which conflicts with "approximately 50". | mismatch |
| IMG-6 | "Volumes were maximum-projected onto a single plane for quantification." | `signal_extraction/calcium_imaging.m`:(script) 139–148 | `max(h5(z_start:z_end,:,:,c),[],1)` for each time point and channel. | match |
| IMG-7 | "Motion correction and neuron tracking were performed with custom-built software in MATLAB, and regions of interest were defined from maximum projections." | `Calcium_Single_Neuron.mlapp`: `TrackingMenuSelected` 339–398, `UpdateNeuronPosition` 47–96; `calcium_imaging.m` 209 | Circular ROIs are drawn by hand (`drawcircle`) on max projections and re-centered on every frame by blob tracking (U-5). There is no image registration apart from the fixed red-to-green warp (U-4), so motion correction amounts to moving the ROI with the neuron. | match |
| IMG-8 | "For Fig. 5E,F, motion correction, the correlation image and the regions of interest were generated with CaImAn…" | — | No CaImAn code, environment file or version in the repository (G-3 unresolved). | unimplemented |
| IMG-9 | "Raw traces were corrected for bleaching by fitting a double-exponential decay to the fluorescence of non-responding neurons." | `signal_processing/bleaching_correction_from_files.m`:`bleaching_correction_from_files` 35–42, 93 | `corrected = sig .* exp(time ./ tau)`: a single exponential with a fixed τ typed in by the user for each base temperature (336, 240, 217, 195, 168 s for 18, 22, 24, 26, 28 °C). According to the author, the τ values came from double-exponential fits, but no code that fits a double exponential remains. (A `fit(...,'exp2')` on the reference neuron existed in `calcium_imaging.m` until commit `076a1a2`.) | mismatch |
| IMG-10 | "Background was subtracted using an area adjacent to the expressing tissue." | `signal_extraction/calcium_imaging.m`:(script) 182–186 | A premade image (`background_100Hz.mat`) is scaled by the ratio of summed intensities in a fixed patch (rows 1–20, columns 234–254) of frame 1, then subtracted from every green frame (uint8, so negative values clip to 0). The patch is fixed in pixel coordinates, not chosen next to the tissue for each recording. Two alternative methods remain in the file (lines 156–173). | mismatch |
| IMG-11 | "ΔF/F0 was computed with F0 taken as the 5th percentile of the fluorescence trace for each region of interest." | `signal_processing/calcium_analysis.m`:(script) 279–282 | `F0 = sorted(signal)(floor(N/20))`: the order statistic at N/20, with no interpolation, computed on the bleach-corrected signal (column 4) of each **cut ramp segment** (15 s before the ramp to 15 s after it). This answers G-4: over the whole cut segment, not a pre-stimulus window and not the whole recording. | match |
| IHC-9 | "Images were analyzed using Arivis (Zeiss) and Fiji." | — | External software; nothing in the repository. | unimplemented |
| CON-6 | "A threshold of five synapses was used to define synaptic partners." | — | No connectomics code in the repository. | unimplemented |
| CON-7 | "The input fractions in Fig. 5C include all synapses identified in the connectome." | — | No connectomics code in the repository. | unimplemented |
| STAT-2 | "The replication unit throughout is the individual larva…" | `behavior/analyze_turns.m` 256, 293–382; `signal_processing/calcium_analysis.m` 254–287, 362–437 | Behavior: one value per MAGAT **track** (a larva whose track is broken contributes more than one point). Calcium: one value per ramp file, i.e. one neuron per file (`find_columns` uses the first signal column only). | mismatch |
| STAT-4 | "…all behavioral segmentation and all calcium-imaging source extraction were performed automatically by software without manual intervention." | app `TrackingMenuSelected` 347, `UIAxesButtonDown` 401–429; `calcium_analysis.m` 98, 189; `bleaching_correction_from_files.m` 35–42 | Behavioral segmentation is automatic. Calcium extraction has manual steps: hand-drawn ROI, click-to-correct positions, manual neuron selection (`listdlg`), manual ramp window (`ginput`), manual τ entry. | mismatch |
| STAT-5 | "…normality was not assumed." | — | No statistical tests in the repository. | unimplemented |
| STAT-6 | "Confidence intervals … nonparametric bootstrap over animals (20,000 resamples, percentile method)." | — | No bootstrap code. Figures show mean ± SEM instead (U-10). | unimplemented |
| STAT-7 | "…two-sided Mann–Whitney U tests, with the rank-biserial correlation r…" | — | Not in the repository. | unimplemented |
| STAT-8 | "…Wilcoxon signed-rank tests." | — | Not in the repository. | unimplemented |
| STAT-9 | "…corrected within that family by the Holm–Bonferroni procedure…" | — | Not in the repository. | unimplemented |
| STAT-10 | "[TODO: … Welch's ANOVA with Games–Howell post hoc tests.]" | — | Not in the repository (G-5 unresolved). | unimplemented |
| STAT-11 | "…ordinary least-squares models … genotype by median-temperature interaction term." | — | Not in the repository. | unimplemented |
| STAT-12 | "…an additive model was compared with a full interaction model by analysis of variance…" | — | Not in the repository. | unimplemented |
| STAT-13 | "Both results are reported." | — | Not in the repository. | unimplemented |
| STAT-14 | "The crossover temperature … zero crossing of a linear fit … bootstrap stratified by temperature condition (5000 resamples)." | — | Not in the repository. | unimplemented |
| STAT-15 | "In box plots, the center line shows the median and the box the interquartile range; whiskers … 1.5 times the interquartile range…, and all individual animals are shown as points." | `behavior/analyze_turns.m` 356–371; `signal_processing/calcium_analysis.m` 443–465 | `boxchart` defaults (median, IQR, whiskers at 1.5 × IQR) plus `swarmchart` points. `boxchart` also draws its own outlier markers, so outliers appear twice. The behavior points are tracks (see STAT-2). | match |
| STAT-16 | "* denotes p < 0.05, ** p < 0.01 and *** p < 0.001, and ns indicates p ≥ 0.05." | — | No significance annotation in the code. | unimplemented |
| STAT-17 | "Analyses were performed in MATLAB (R2025b, MathWorks) and Python [TODO: version] using NumPy, SciPy, pandas and statsmodels…" | `Calcium_Single_Neuron.mlapp` metadata | MATLAB: the app was saved in R2025b (`mwcorePropertiesReleaseInfo.xml`). Python: no Python code or environment file in the repository (G-6 unresolved). | match (MATLAB) / unimplemented (Python) |

### Code behavior not described in methods.md

| ID | Behavior in code | File:function, lines | Verdict |
|---|---|---|---|
| U-1 | Per-frame ROI signal = mean of the brightest 10 % of ROI pixels, or the brightest 50 % if the ROI has fewer than 100 pixels. `n = 0.90`, `baseline_F` and `output_F` are computed but unused. | `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 99–125 | undocumented |
| U-2 | Temperature readings below 8 °C are set to NaN (sensor glitches). The app's temperature plot uses below 10 °C. | `calcium_imaging.m` 61, 63; app `Signal_temperatureMenuSelected` 587 | undocumented |
| U-3 | Only z-planes 1–20 are projected. | `calcium_imaging.m` 85–86 | undocumented |
| U-4 | The red channel is registered to the green with a fixed geometric transform (`warp.mat`, `imwarp`). | `calcium_imaging.m` 207–209 | undocumented |
| U-5 | Tracking runs on a difference-of-Gaussians image (10-px kernels, σ = 6 and 7, ×255). It keeps pixels above 10 % of the display range (LUT 0–200), finds regional maxima after a disk(1) opening by reconstruction, keeps blobs with major axis 3–2r px (8-connectivity) and moves to the nearest blob. `search_radius = 5` only switches tracking on or off: the radius value is never used beyond the `== 0` test. | app `startupFcn` 146–167, 217–221; `UpdateNeuronPosition` 47–96 | undocumented |
| U-6 | Neurons are selected by hand per file; the reference neuron is column 4. | `calcium_analysis.m` 63–114 | undocumented |
| U-7 | Ramp segments are cut by hand: from 15 s before the first click to 15 s after the second. | `calcium_analysis.m` 158–205 | undocumented |
| U-8 | Plateau = samples with temperature above (maximum − 0.2 °C). | `calcium_analysis.m` 366 | undocumented |
| U-9 | Calcium metrics per neuron: heating = mean ΔF/F0 over 25–30 s − mean over 10–15 s; plateau = ΔF/F0 at plateau start − at plateau end; cooling = maximum − minimum ΔF/F0 over 40–60 s. methods.md defines no calcium metric. | `calcium_analysis.m` 368–437 | undocumented |
| U-10 | Group traces are shown as mean ± SEM (shaded), not bootstrap CIs. | `calcium_analysis.m` 330–333, 552–554; `analyze_turns.m` 249–252, 258–259, 276 | undocumented |
| U-11 | Ramp traces are put on a common time axis with `synchronize(...,'union')`, and rows missing from the last file are dropped. | `calcium_analysis.m` 326–331, 548–553 | undocumented |
| U-12 | Bleaching correction drops rows with time = 0 (the first frame) or non-finite values. | `bleaching_correction_from_files.m` 81 | undocumented |
| U-13 | Behavior segments with any inter-frame interval > 0.26 s (nominal 0.25 s) are left unlabeled (dropped-frame exclusion). | `analyze_turns.m` 102, 133, 146 | undocumented |
| U-14 | A turn requires ≥1 head swing; reorientations with none are pauses. | `analyze_turns.m` 104–113 | undocumented |
| U-15 | Temperature log: 5 Hz, first 6000 samples (padded with the last value), column 4, averaged over 20 periods of 300 samples, rotated to start at the minimum. | `analyze_turns.m` 178–183 | undocumented |
| U-16 | Cycles per track: the first full cycle is skipped, at most 8 are used, and tracks with fewer than 3 are dropped. | `analyze_turns.m` 217–228 | undocumented |
| U-17 | **Current behavioral metric** (the "MAIN" section): within frames 1–120 (heating) or 121–240 (cooling), excluding the first point, if the maximum lies after frame 30 (7.5 s) the change is the maximum − the minimum before it; otherwise it is the minimum − the first value. | `analyze_turns.m` 293–354 | undocumented |
| U-18 | Display SEM of the fraction turning is smoothed with the same 5-point kernel. | `analyze_turns.m` 268–270 | undocumented |
| U-19 | The bleaching step takes the first column whose header contains "signal", "fluor", "f", "intensity" or "selectedsignals". Only one signal per file is processed. | `bleaching_correction_from_files.m`:`find_columns` 144–162 | undocumented |
| U-20 | τ values for each base temperature: 336, 240, 217, 195, 168 s. | `bleaching_correction_from_files.m` 35, 38; `calcium_analysis.m` 124–130 (comment) | undocumented |
| U-21 | App figures 1001 and 1002 show the min-normalized ratio `(F − min F)/min F` (display only). | app `RatiouseaftertotalMenuSelected` 547, `Signal_temperatureMenuSelected` 600 | undocumented |
| U-22 | Frame-index-to-time convention in behavior plots: index i ↔ t = i/4 s (`0.25:0.25:120`). With i ↔ (i−1)/4 instead, every time point in MET-3 shifts by 0.25 s. | `analyze_turns.m` 252, 276 | undocumented |

## 2. Appendix A of methods.md: location in code

| Claim | Quantity | Value in text | Location in code |
|---|---|---|---|
| BEH-2 | Recording duration | 20 min | `analyze_turns.m` 39 (`4801` frames); 178–179 (`6000` samples at 5 Hz) |
| BEH-2 | Frame rate | 4 fps | `analyze_turns.m` 40 |
| BEH-2 | Animals per recording | 10–15 | not in code |
| BEH-7 | Oscillation period | 60 s | `analyze_turns.m` 38 (`240` frames), 179 (`300` samples) |
| BEH-7 | Oscillation amplitude | ±1 °C | not in code |
| BEH-9 | Midline points | 11 | not in repository (MAGAT) |
| BEH-11 | Minimum trajectory duration | 5 min | `analyze_turns.m` 59, 89 (`npts > 1200`) |
| MET-3 | Averaging window half-width | ±3 s | not in current code; formerly `intervalDuration = 11` frames = ±2.75 s (`b402102` 747) — **mismatch** |
| MET-3 | Warming time point | 17 s | not in current code; formerly frame 68 (`b402102` 741) |
| MET-3 | Peak time point | 34 s | not in current code; formerly frame 136 (`b402102` 744) |
| MET-3 | Cooling time point | 48 s | not in current code; formerly frame 192 (`b402102` 742) |
| MET-3 | Trough time point | 4 s | not in current code; formerly frame 16 (`b402102` 746) |
| MET-3 | Phase origin | t = 0 at temperature minimum | `analyze_turns.m` 182–183, 199 |
| MET-4 | Warming reference temperature | 30 °C | not in code |
| MET-4 | Cooling reference temperature | 22 °C | not in code |
| MET-5 | Static-phase latency offset | 4 s | not in current code; formerly implicit in frames 136 and 16 |
| MET-8 | Display smoothing | 5-point running mean | `analyze_turns.m` 264–270 |
| OPT-1 | All-*trans*-retinal | 0.5 mM | not in code (wet lab) |
| OPT-2 | Base temperature | 18 °C | not in code |
| OPT-3 | LED wavelength | 650 nm | not in code |
| OPT-3 | Maximum irradiance | 1.5 W m⁻² | not in code |
| IMG-4 | Ramp amplitude | 1 °C | not in code (only the plateau tolerance, 0.2 °C, `calcium_analysis.m` 366) |
| IMG-4 | Ramp rate | 0.1 °C s⁻¹ | not in code; implied by the window times `calcium_analysis.m` 368–369 |
| IMG-4 | Hold duration | 20 s | implied by `calcium_analysis.m` 368–369 (plateau 25–45 s) |
| IMG-5 | z range | ~50 [TODO] | not in code; planes = 20 (`calcium_imaging.m` 85–86); `README.md` says 40 µm |
| IMG-9 | Bleaching model | double exponential | **mismatch**: single exponential, `bleaching_correction_from_files.m` 93 |
| IMG-11 | F0 definition | 5th percentile per ROI | `calcium_analysis.m` 280–282 (index `floor(N/20)` of the cut segment) |
| CON-1 | EM resolution | 3.8 × 3.8 × 50 nm | not in repository |
| CON-6 | Synaptic-partner threshold | 5 synapses | not in repository |
| STAT-6 | Bootstrap resamples (CIs) | 20,000, percentile | not in repository |
| STAT-14 | Bootstrap resamples (crossover) | 5,000, stratified | not in repository |
| STAT-9 | Multiple-comparison correction | Holm–Bonferroni, within family | not in repository |
| STAT-15 | Whisker rule | 1.5 × IQR | `boxchart` default: `analyze_turns.m` 359; `calcium_analysis.m` 445, 456, 463 |

### Open gaps (Appendix B) that the repository answers

| Gap | Answer from the code |
|---|---|
| G-1 | Not resolvable: there is no window-selection script, and the fixed time points are no longer in the code. |
| G-2 | Partly: 20 planes are projected; the background file is for a 100 Hz plane rate. The µm range and step size are not in the code. |
| G-3 | Not resolvable: no CaImAn code or environment file. |
| G-4 | **Resolved:** F0 is the N/20-th sorted value of the whole cut ramp segment (15 s before to 15 s after the ramp), not a pre-stimulus window. |
| G-5 | Not resolvable: no Fig. 4F statistics code. |
| G-6 | Not resolvable: no Python code or lockfile. |
| G-7 | Not resolvable: no collision-detection code in the repository. |

## 3. Numeric constants in the analysis code that do not appear in methods.md

**How this list was made.**

- **Extraction.** Every numeric literal in the five analysis files was pulled
  out mechanically, with comments and strings ignored (1,032 occurrences):
  - `signal_extraction/calcium_imaging.m`
  - `signal_extraction/Calcium_Single_Neuron.mlapp`
  - `signal_processing/calcium_analysis.m`
  - `signal_processing/bleaching_correction_from_files.m`
  - `behavior/analyze_turns.m`

  The plotting helpers `shadedErrorBar*.m` and `stack2movie.m` are not
  analysis code and are excluded.
- **When a constant counts as documented.** Only when methods.md states the
  same quantity, possibly in other units (for example `1200` frames = 5 min).
  A number that appears in methods.md for a different quantity does not count:
  `20` z-planes is not documented by "20 min".
- **Excluded as documented:**
  - `1200` (BEH-11)
  - `240` frames per period (BEH-7 × BEH-2)
  - `4801` frames (BEH-2, 20 min + 1)
  - `Frame_rate = 4` (BEH-2)
  - `win = 5` (MET-8)
  - `/20` in the F0 index (IMG-11)
  - `boxchart` 1.5 × IQR (STAT-15)

### 3a. Analysis parameters (these change results)

| File:line | Constant | Role |
|---|---|---|
| `calcium_imaging.m`:61, 63 | `8` | °C threshold below which temperature readings are set to NaN |
| `calcium_imaging.m`:85–86 | `1`, `20` | z-planes used for the max projection |
| `calcium_imaging.m`:183–184 | `234:254`, `1:frames_depth` (= 1:20) | Pixel patch used to scale the background image |
| `calcium_imaging.m`:211, 213 | final `1` | DoG filtering of the tracking image switched on |
| `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 102 | `0.90` | Assigned but has no effect on the output |
| `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 108 | `100` | Pixel count below which the brightest 50 % is used |
| `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 110 | `2` | Brightest 1/2 of the pixels (small ROIs) |
| `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 113 | `10` | Brightest 1/10 of the pixels (ROIs of 100 px or more) |
| `Calcium_Single_Neuron.mlapp`:`startupFcn` 146 | `10` | Tracking threshold, % of the display range |
| `Calcium_Single_Neuron.mlapp`:`startupFcn` 150–151 | `10`, `6`, `7` | DoG Gaussian kernel size and σ values |
| `Calcium_Single_Neuron.mlapp`:`startupFcn` 157 | `255` | DoG output scaling |
| `Calcium_Single_Neuron.mlapp`:`startupFcn` 217–218 | `0`, `200` | Default LUT (display range), which also sets the tracking threshold |
| `Calcium_Single_Neuron.mlapp`:`startupFcn` 221 | `5` | Search radius (only `== 0` is tested) |
| `Calcium_Single_Neuron.mlapp`:`UpdateNeuronPosition` 74–75 | `255`, `100` | Intensity rescaling and percent conversion for the threshold |
| `Calcium_Single_Neuron.mlapp`:`UpdateNeuronPosition` 76; `SignalMenuSelected` 568 | `1` | `strel('disk',1)` radius |
| `Calcium_Single_Neuron.mlapp`:`UpdateNeuronPosition` 84; `SignalMenuSelected` 573 | `3`, `2`, `8` | Blob major-axis range [3, 2r] px and 8-connectivity |
| `Calcium_Single_Neuron.mlapp`:`TrackingMenuSelected` 379 | `2` | Search radius ×2 passed to the tracker |
| `Calcium_Single_Neuron.mlapp`:`Signal_temperatureMenuSelected` 587 | `10` | °C threshold for the NaN temperature in the app plot |
| `bleaching_correction_from_files.m`:35, 38 | `336`, `240`, `217`, `195`, `168` | τ (s) for 18, 22, 24, 26, 28 °C (in the prompt and default strings) |
| `bleaching_correction_from_files.m`:81 | `0` | Rows with time = 0 are dropped |
| `bleaching_correction_from_files.m`:99, 104, 109 | `0`, `1` | Fallback base = 1 if the normalization base is 0 or non-finite |
| `calcium_analysis.m`:158–159 | `15`, `15` | Seconds kept before and after the clicked ramp |
| `calcium_analysis.m`:229 | `4` | Column used for ΔF/F0 (bleach-corrected signal) |
| `calcium_analysis.m`:265 | `2` | Time step rounded to 0.01 s |
| `calcium_analysis.m`:366 | `0.2` | °C tolerance that defines the plateau |
| `calcium_analysis.m`:368 | `10`, `30`, `40`, `60` | Heating and cooling window bounds (s) |
| `calcium_analysis.m`:369 | `15`, `25`, `45`, `55` | Averaging window bounds (s) |
| `analyze_turns.m`:102, 133, 146 | `0.26` | Maximum inter-frame interval (s) before a segment is skipped |
| `analyze_turns.m`:117, 140, 155 | `0.25`, `4` | Nominal frame interval and frames-per-second conversion in the delay count |
| `analyze_turns.m`:104 | `0` | `numHS > 0`: a turn requires ≥1 head swing |
| `analyze_turns.m`:108, 112, 136, 149 | `3`, `2`, `1` | State codes for turning, pausing and running |
| `analyze_turns.m`:146, 155 | `4801` | Hard-coded copy of `Movie_duration` |
| `analyze_turns.m`:178–179 | `6000`, `4`, `300` | Temperature samples used, temperature column, samples per period (5 Hz) |
| `analyze_turns.m`:180 | `20` | Number of periods averaged for the temperature profile |
| `analyze_turns.m`:199 | `2`, `0:2:…`, `-2`, `300` | Cycle-start index construction and 5 Hz → 4 Hz conversion |
| `analyze_turns.m`:217 | `240` (+offset), `9`, `-1` | Skip the first cycle; use up to 8 cycles |
| `analyze_turns.m`:219 | `3` | Binarization: state < 3 → 0 |
| `analyze_turns.m`:223 | `3` | Minimum number of cycles per track |
| `analyze_turns.m`:228 | `3` | Divisor that turns state 3 into a 0/1 fraction |
| `analyze_turns.m`:267, 270 | `3`, `1`, `2` | Three-fold tiling for circular smoothing |
| `analyze_turns.m`:311, 340 | `120`, `121`, `240` | Heating and cooling halves of the cycle (frames) |
| `analyze_turns.m`:315, 325, 344, 351 | `2` | The first point of each half is excluded from the search |
| `analyze_turns.m`:319, 347 | `30` | Frames (7.5 s) a peak must exceed to count as an increase |

### 3b. Data-layout, user-interface and display constants (do not change results)

| File | Lines | Constants and role |
|---|---|---|
| `calcium_imaging.m` | 87, 93–94, 144–148, 124–125, 164–173, 186, 209–213 | Channel indices (1 = red, 2 = green); `image_stacks` slots 1–4; projection dimension `1` |
| `calcium_imaging.m` | 69, 75, 95, 99, 227–230 | Figure IDs 998, 1000, 1001, 1002, 1010; font size 16; display brightness ×3 |
| `calcium_analysis.m` | 69–77, 165–171, 258–269 | Input column layout: 1 time, 2 temperature, 3 raw signal, 4 reference (or corrected signal), 5+ signals |
| `calcium_analysis.m` | 22, 350 | Plot color `[1/255 1/255 1/255]` |
| `calcium_analysis.m` | 83, 174, 249, 359, 511 | Figure positions `[300,300,600,600]`, `[100,100,1200,800]`, `[700,50,900,900]` |
| `calcium_analysis.m` | 84, 90, 175, 181, 291, 299, 311, 318, 378–462, 518, 528, 540, 545 | Subplot grids (2×1, 3×3) and axes positions `[0.13,0.8,0.5,0.15]`, `[0.13,0.11,0.5,0.65]`, `[0.1303…,0.11,0.1130…,0.2157…]` |
| `calcium_analysis.m` | 312, 319, 320, 351, 385, 401, 417, 541, 546, 547 | Ticks `15:10:300`, `[15 25 45 55]`; limits `[-0.5 inf]`, `[-0.5 4.5]`, `[0 70]`; ±0.2 °C axis padding; `yline` width 1.5 |
| `calcium_analysis.m` | 333, 334, 447, 452–465, 520, 529 | `shadedErrorBar` flags `0,0`; legend position `[0.63,0.8,0.36,0.13]`; box alpha 0.2; marker size 36; jitter 0.4; font 24; line alpha 0.5; line width 3 |
| `calcium_analysis.m` | 477–483 | Path depth `5`, `end-4`, `end-3` for the suggested output name; dialog size `[1 60]` |
| `bleaching_correction_from_files.m` | 39, 42, 46, 115, 118, 157–159 | Dialog line count `1`; answer indices; reference column `4`; fallback columns 1–3 |
| `analyze_turns.m` | 30, 185, 187, 192–193, 252, 272–284, 356–373 | `save_fig = 0`; figure IDs 19, 20, 28; display time axis `1/300:60/300:120` and `0.25:0.25:120`; axes `[0 … 0 1]`; font 14; figure position `[680,458,560,420]`; jitter 0.4; y-limits `[-1 1]`; outer position `[0 0 0.5 1]`; `yline` width 2 |
| `Calcium_Single_Neuron.mlapp` | 190–201, 234–239, 480, 512, 545, 549, 581, 593–604, 655–660, 698 | Color table; window, axes, slider and spinner layout (`400 200`, `+50`, `+200`, `20 50`, `+30`, `3`, `+100`, `50 50`); slider ticks `/10`; figure IDs 999–1003, 1010; axes positions and fonts 16 and 18; line width 2; movie dialog `[1 30]`; canvas ×3; display scaling ×300 |
| `Calcium_Single_Neuron.mlapp` | 708–881 (`createComponents`) | 55 literals: generated layout positions and sizes of UI components |
| all files | — | Loop starts and indices `0`, `1`, `2`; `end-1`; `NaN(…,1)`; `dim` arguments `2`, `3` to `mean`, `std`, `sum`, `max` |
