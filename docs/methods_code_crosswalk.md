# Methods ↔ code crosswalk

Compares `methods.md` (claim-of-record; the version built from
`Lazopulo_etal_2026_with_SI_pg4_stan2.pdf`, commit `21c478e`) with the analysis
code on branch `claude/trusting-galileo-e0a5o2` at the same commit. Neither side
was edited. This replaces the crosswalk made against the previous
`methods.md` (commit `4530d4e`).

- **Methods file location.** `methods.md` is at the repository root, not
  `docs/methods.md`.
- **Code changes since the previous crosswalk.** Only
  `behavior/analyze_turns.m` changed, in four commits:
  - `b6fb67b`: comments stating that pauses are counted with runs (MET-1);
  - `2fd4a9b`: comments on how the fixed time points were chosen (MET-4/5),
    and the window comment corrected to ±2.75 s;
  - `b6f3c3b`: peak and trough values saved;
  - `fa459b8`: state term computed and saved (MET-10); output files renamed.

  These comments shift the line numbers of `analyze_turns.m` from line 111
  onward. **All line numbers in `methods.md` Appendix A and Section C come from
  commit `a02290e` and are now out of date for that file** (see §4).
- **Line numbers.** For `Calcium_Single_Neuron.mlapp` they refer to the app's
  code as stored inside the package (`matlab/document.xml`), which is what
  App Designer's Code View shows.
- **Verdicts.**
  - *match*: the code does what the claim says.
  - *mismatch*: the code does something different.
  - *unimplemented*: no code in this repository does it.
  - *undocumented*: the code does something `methods.md` does not describe
    (IMG-13 and rows U-1 to U-24).
- **Scope.** Claims about wet-lab procedure (FLY, IHC-1–8, BEH-1, BEH-4–6,
  OPT-1–4, IMG-1–3, CON-1–5, CON-8, DATA-1) were skipped. They say nothing about
  analysis.

## Main findings

1. **Three disagreements listed as open in `methods.md` Section C are now
   resolved in the code:**
   - **C-9 / MET-10.** The state term is computed (`analyze_turns.m` 442) and
     saved (479).
   - **C-1 / MET-1.** Pauses are counted with runs. The code's comments now say
     so (111–115, 222–224).
   - **MET-4.** The choice of the 17 s and 48 s points is documented in a code
     comment (395–401), though it still cannot be re-derived from the
     repository.
2. **Still open on the text side:**
   - **MET-2:** the code takes the mean across cycles, not the most frequent
     category.
   - **MET-3:** the window is ±11 frames, i.e. ±2.75 s; the text still says
     ±3 s.
   - **IMG-7, IMG-9, IMG-10 and IMG-11.**
   - **IMG-12:** there is no τ for 20 °C.
   - **STAT-2 and STAT-4.**
   - **IMG-13:** the calcium metrics are computed but not defined anywhere in
     the text.
3. **The new STAT-18 and STAT-19 (power by simulation) have no code in the
   repository.** The changed FIG-4 and FIG-6 cannot be reproduced either: there
   is no statistics code or data.
4. **One code behavior worth deciding on (U-24).** Frames that were never
   labeled are counted as "not turning", because the code treats them like
   runs. These are mainly frames in segments with dropped frames, which the
   code skips. The result is that they lower the turning fraction instead of
   being left out.

## 1. Claim-by-claim table

| Claim | Quoted claim | Implemented in (file:function, lines) | Actual value / behavior in code | Verdict |
|---|---|---|---|---|
| BEH-2 | "Ten to fifteen animals were recorded simultaneously for 20 min at 4 frames per second" | `behavior/analyze_turns.m`:(script) 39–40; 182–183 | `Movie_duration = 4801` frames (20 min × 60 s × 4 fps + 1); `Frame_rate = 4`. The temperature log is read as 6000 samples (20 min at 5 Hz). Animals per recording are not represented in the code. | match |
| BEH-3 | "Occasional collisions between animals were identified and excluded from the analysis." (now in the MAGAT paragraph) | — | No collision detection or exclusion anywhere in the repository. The text now places this step in MAGAT Analyzer, which is not in the repository (G-7). | unimplemented |
| BEH-7 | "Temperature was oscillated sinusoidally with a period of 60 s and an amplitude of ±1 °C about the median temperature." | `behavior/analyze_turns.m`:(script) 38, 183–187, 203 | Period: `Stimulus_period = 240` frames (60 s at 4 fps). The temperature log is folded into 300-sample (60 s at 5 Hz) periods. The waveform shape and the ±1 °C amplitude are not used: the temperature is only min–max normalized for display. | match |
| BEH-8 | "Behaviour was analysed with the MAGAT Analyzer software package [Gershow 2012]." | `behavior/analyze_turns.m`:(script) 28, 52 | Calls `setupDirectories` and `ExperimentSet.fromMatFiles` from MAGAT Analyzer. MAGAT itself is not in the repository; its version or fork is unknown. | match |
| BEH-9 | "…a midline … segmented into 11 points; … used to derive speed, direction of motion and head angle." | — (inside MAGAT Analyzer) | Not in the repository. `analyze_turns.m` only reads MAGAT's run and reorientation segmentation. | unimplemented |
| BEH-10 | "Trajectories were then segmented into runs and turns in MATLAB (MathWorks) as described previously [Hernandez-Nunez 2021]." | `behavior/analyze_turns.m`:(script) 76–167 | Uses MAGAT's `run` and `reorientation` objects. Reorientations with `numHS>0` are turns (U-14). | match |
| BEH-11 | "Only trajectories lasting longer than 5 min were analysed." | `behavior/analyze_turns.m`:(script) 59, 89 | `npts > 1200` frames, i.e. more than 300 s at 4 fps (strictly greater). | match |
| MET-1 | "Each frame was classified as turning or running." | `behavior/analyze_turns.m`:(script) 104–153, 222–225 | Frames are first labeled 1 = running, 2 = pausing (reorientation without head swings) or 3 = turning. At line 225 everything below 3 becomes 0, so each frame counts as turning or not turning. The comments at 111–115 and 222–224 state that pauses are counted with runs. Unlabeled frames are also counted as not turning (U-24). | match |
| MET-2 | "…the recording was folded onto the 60 s period … and each time point within the cycle was assigned the category that occurred most often across cycles." | `behavior/analyze_turns.m`:(script) 203–234 | Folding: yes (240 × cycles). Aggregation: the **mean** over cycles, `sum(state==3)/(3·ncycles)`, giving the fraction of cycles turning, not the most frequent category (Section C, C-2). Also undocumented: the first full cycle after a track starts is skipped; at most 8 cycles are used; tracks with fewer than 3 cycles are dropped (U-16). | mismatch |
| MET-3 (time points) | "…centred on a fixed time point: warming, 17 s; peak, 34 s; cooling, 48 s; trough, 4 s…" | `behavior/analyze_turns.m`:(script) 404–409, 432–436 | Frames 68, 136, 192 and 16, i.e. 17, 34, 48 and 4 s with index i ↔ t = i/4 s (U-22). | match |
| MET-3 (window) | "…the mean of the binary state over a ±3 s window…" | `behavior/analyze_turns.m`:(script) 410, 432–436 | `intervalDuration = 11` frames: ±2.75 s (23 frames), not ±3 s (±12 frames, 25 frames). The code comment now says ±2.75 s. The averaged quantity is each track's per-time-point turning fraction across cycles (see MET-2), not a binary state. | mismatch |
| MET-3 (phase origin) | "…with t = 0 at the temperature minimum." | `behavior/analyze_turns.m`:(script) 186–187, 203 | The cycle start for each experiment is the frame of the minimum of the cycle-averaged temperature: `floor(Index_Min_Temp·240/300)`. | match |
| MET-4 | "The time point for the warming phase was chosen near the peak of the turning response of Canton-S larvae in the T_mid = 31 °C experiment, and that for the cooling phase near the peak … at T_mid = 23 °C." | `behavior/analyze_turns.m`:(script) 395–401 (comment), 404–405 | The comment states this origin; the values are literals (frames 68 and 192). No code or data in the repository re-derives them from the 31 °C and 23 °C experiments. | unimplemented |
| MET-5 | "For the two static phases, the time points were chosen at the temperature maximum and minimum, with an additional 4 s offset… The same time windows were applied to all experiments." | `behavior/analyze_turns.m`:(script) 399–401 (comment), 407, 409 | Peak 136 frames = 34 s = 30 s (maximum) + 4 s. Trough 16 frames = 4 s = 0 s (minimum) + 4 s. The windows are constants, the same for every experiment. | match |
| MET-6 | "Change during heating was defined as the difference between the warming and trough values." | `behavior/analyze_turns.m`:(script) 440 | `change_turning_heating = turning_heating − turning_cold` (17 s window − 4 s window). | match |
| MET-7 | "Change during cooling was defined as the difference between the cooling and peak values." | `behavior/analyze_turns.m`:(script) 439 | `change_turning_cooling = turning_cooling − turning_hot` (48 s window − 34 s window). | match |
| MET-8 | "…the per-larva time series were pooled and the fraction of larvae turning was computed at each time point, then smoothed with a five-point running mean." | `behavior/analyze_turns.m`:(script) 261–276 | The mean across tracks of each track's per-time-point turning fraction is convolved with `ones(5,1)/5`, with circular padding (the series is tiled 3× and the middle third kept). The SEM is smoothed the same way (U-18). | match |
| MET-9 | "Smoothing was applied for display only and not before quantification." | `behavior/analyze_turns.m`:(script) 270–290 vs 299–481 | The smoothed mean feeds only figure 28. Both quantification sections use the unsmoothed `ratio_total_larvae_turning`. | match |
| MET-10 | "The state term is defined as turning at the peak minus turning at the trough (Fig. 1G)." | `behavior/analyze_turns.m`:(script) 442, 479 | `state_term = turning_hot − turning_cold` (34 s window − 4 s window), saved as `state_term_average_point_<…>.txt`. The peak and trough values are saved as `turning_peak/trough_average_point_<…>.txt` (474, 476). | match |
| OPT-5 | "Behaviour was analysed as for the temperature assay." | `behavior/analyze_turns.m` (whole script) | Same script as the temperature assay. The light cycle takes the place of the temperature cycle; which log was used to align it (the script reads column 4 of a 5 Hz log, line 183) is described only in the methods, not in the code. | match |
| IMG-4 | "Temperature ramps of 1 °C were delivered at 0.1 °C s⁻¹, held for 20 s and returned at the same rate." | `signal_processing/calcium_analysis.m`:(script) 158–159, 366–369 | The analysis assumes this protocol: windows `[10,30,40,60]` s and `[15,25,45,55]` s on segments that start 15 s before the ramp (10 s rise, 20 s hold, 10 s return). The plateau is wherever the temperature is above (maximum − 0.2 °C). The ramp amplitude and rate are not checked. | match |
| IMG-5 | "…over a range of 40 μm with 20 steps at a 100 Hz plane rate, giving 5 volumes per second." | `signal_extraction/calcium_imaging.m`:(script) 85–86, 182 | 20 planes are projected (`z_start=1`, `z_end=20`); the background file is `background_100Hz.mat`. The µm range and volume rate are not in the code; the frame times come from the `.h5` file. | match |
| IMG-6 | "Volumes were maximum-projected onto a single plane for quantification." | `signal_extraction/calcium_imaging.m`:(script) 139–148 | `max(h5(z_start:z_end,:,:,c),[],1)` for each time point and channel. | match |
| IMG-7 | "Motion correction and neuron tracking were performed with custom-built software in MATLAB, and regions of interest were defined from maximum projections." | `Calcium_Single_Neuron.mlapp`: `TrackingMenuSelected` 339–398, `UpdateNeuronPosition` 47–96, `CalculateIntensity` 99–125; `calcium_imaging.m` 209 | Circular ROIs are drawn by hand (`drawcircle`) on max projections and re-centered on every frame by blob tracking (U-5). There is no image registration apart from the fixed red-to-green warp (U-4). The signal is the brightest 10 % of ROI pixels (U-1). The text is true as far as it goes, but leaves these out (Section C, C-5). | mismatch |
| IMG-8 | "For Fig. 5E,F, motion correction, the correlation image and the regions of interest were generated with CaImAn [Giovannucci 2019]…" | — | No CaImAn code, environment file or version in the repository (G-3). The figure cross-reference (C-10) is a manuscript issue. | unimplemented |
| IMG-9 | "Raw traces were corrected for bleaching by fitting a double-exponential decay to the fluorescence of non-responding neurons." | `signal_processing/bleaching_correction_from_files.m`:`bleaching_correction_from_files` 35–42, 93 | `corrected = sig .* exp(time ./ tau)`: a single exponential with a fixed τ typed in by the user for each base temperature (336, 240, 217, 195, 168 s for 18, 22, 24, 26, 28 °C). According to the author, the τ values came from double-exponential fits, but no code that fits a double exponential remains. | mismatch |
| IMG-10 | "Background was subtracted using an area adjacent to the expressing tissue." | `signal_extraction/calcium_imaging.m`:(script) 182–186 | A premade image (`background_100Hz.mat`) is scaled by the ratio of summed intensities in a fixed patch (rows 1–20, columns 234–254) of frame 1, then subtracted from every green frame (uint8, so negative values clip to 0). Two alternative methods remain in the file (lines 156–173). | mismatch |
| IMG-11 | "ΔF/F0 was computed with F0 taken as the 5th percentile of the whole fluorescence trace for each region of interest." | `signal_processing/calcium_analysis.m`:(script) 279–282 | `F0 = sorted(signal)(floor(N/20))`, computed on the bleach-corrected signal (column 4) of each **cut ramp segment** (15 s before to 15 s after one ramp, chosen by clicking), not on the whole recording. | mismatch |
| IMG-12 | "Base temperatures used for the 1 °C ramp series were 18, 20, 22, 24, 26 and 28 °C." | `signal_processing/bleaching_correction_from_files.m` 9–12, 35, 38; `calcium_analysis.m` 124–130 | The τ table covers 18, 22, 24, 26 and 28 °C only. There is no τ for **20 °C**; the value used for 20 °C recordings is not recorded. | mismatch |
| IMG-13 | "(absent from the manuscript) No calcium metric is defined anywhere in the Methods, although Fig. 4F reports one." | `signal_processing/calcium_analysis.m`:(script) 366–437 | Three metrics per neuron: heating = mean ΔF/F0 over 25–30 s − mean over 10–15 s; plateau = ΔF/F0 at plateau start − at plateau end; cooling = maximum − minimum ΔF/F0 over 40–60 s (U-9). | undocumented |
| IHC-9 | "Images were analysed using Arivis (Zeiss) and Fiji." | — | External software; nothing in the repository. | unimplemented |
| CON-6 | "A threshold of five synapses was used to define synaptic partners." | — | No connectomics code in the repository. | unimplemented |
| CON-7 | "The input fractions in Fig. 5C include all synapses identified in the connectome." | — | No connectomics code in the repository. | unimplemented |
| CON-9 | "tPN 7 and tPN 4 account for 40% and 20% of input synapses respectively onto LPBT 1 and LPBT 2." | — | No connectome query in the repository. | unimplemented |
| STAT-2 | "The replication unit throughout is the individual larva…" | `behavior/analyze_turns.m` 262, 299–481; `signal_processing/calcium_analysis.m` 254–287, 362–437 | Behavior: one value per MAGAT **track** (a larva whose track is broken contributes more than one point). Calcium: one value per ramp file, i.e. one neuron per file (`find_columns` uses the first signal column only). | mismatch |
| STAT-4 | "…all behavioural segmentation and all calcium-imaging source extraction were performed automatically by software without manual intervention." | app `TrackingMenuSelected` 347, `UIAxesButtonDown` 401–429; `calcium_analysis.m` 98, 189; `bleaching_correction_from_files.m` 35–42 | Behavioral segmentation is automatic. Calcium extraction has manual steps: hand-drawn ROI, click-to-correct positions, manual neuron selection (`listdlg`), manual ramp window (`ginput`), manual τ entry. | mismatch |
| STAT-5 | "…normality was not assumed." | — | No statistical tests in the repository. | unimplemented |
| STAT-6 | "Confidence intervals on means were obtained by nonparametric bootstrap over animals (20,000 resamples, percentile method)." | — | No bootstrap code. Figures show mean ± SEM instead (U-10). | unimplemented |
| STAT-7 | "…two-sided Mann–Whitney U tests, with the rank-biserial correlation r…" | — | Not in the repository. | unimplemented |
| STAT-8 | "…Wilcoxon signed-rank tests." | — | Not in the repository. | unimplemented |
| STAT-9 | "…corrected within that family by the Holm–Bonferroni procedure…" | — | Not in the repository. | unimplemented |
| STAT-10 | [retired] "Superseded: FIG-6 now names the test for the Fig. 4F comparisons." | — | Retired; see FIG-6. | — |
| STAT-11 | "Ordinary least-squares models were fitted with a genotype by median-temperature interaction term." | — | Not in the repository. | unimplemented |
| STAT-12 | "An additive model was compared with a full interaction model by analysis of variance treating median temperature as a categorical factor." | — | Not in the repository. | unimplemented |
| STAT-13 | "Both results are reported." | — | Not in the repository. | unimplemented |
| STAT-14 | "The crossover temperature … zero crossing of a linear fit … bootstrap stratified by temperature condition (5000 resamples)." | — | Not in the repository. | unimplemented |
| STAT-15 | "In box plots the centre line is the median and the box the interquartile range; whiskers extend to the most extreme observation within 1.5 × IQR …, and all individual animals are shown as points." | `behavior/analyze_turns.m` 365–379, 452–466; `signal_processing/calcium_analysis.m` 443–465 | `boxchart` defaults (median, IQR, whiskers at 1.5 × IQR) plus `swarmchart` points. `boxchart` also draws its own outlier markers, so outliers appear twice. The behavior points are tracks (see STAT-2). | match |
| STAT-16 | "* denotes p < 0.05, ** p < 0.01 and *** p < 0.001, and ns indicates p ≥ 0.05." | — | No significance annotation in the code. | unimplemented |
| STAT-17 | "Analyses were performed in MATLAB (R2025b, MathWorks) and Python 3.9.12 using NumPy, SciPy, pandas and statsmodels." | `Calcium_Single_Neuron.mlapp` metadata | MATLAB: the app was saved in R2025b (`mwcorePropertiesReleaseInfo.xml`). Python: no Python code, version pin or package list in the repository (G-6). | match (MATLAB) / unimplemented (Python) |
| STAT-18 | "…minimum detectable differences were computed by simulation, using the same test and correction as the corresponding figure (80% power)." | — | No power-analysis or simulation code in the repository (G-13). | unimplemented |
| STAT-19 | "Every behavioural comparison reported as showing no difference had at least 71% power to detect an effect the size of the TrpA1¹ phenotype." | — | No power-analysis code or data in the repository (G-13). | unimplemented |
| FIG-1 | "Warming- and cooling-evoked turning balance near T_mid = 27.4 °C in Canton-S (95% CI 27.0 to 27.9), from linear fits." | — | No crossover fit or bootstrap code (see STAT-14, G-11). The per-track inputs come from `analyze_turns.m` 439–440, one experiment folder at a time. | unimplemented |
| FIG-2 | "The difference between TrpA1 mutants and wild type in warming-evoked turning becomes significant around 25 °C." | — | No between-genotype tests in the repository. | unimplemented |
| FIG-3 | "Pooled across genotypes, A-intact gives +0.340 (n = 303 larvae) and A-absent −0.170 (n = 452), p = 7.2 × 10⁻⁴⁰, Mann–Whitney U, rank-biserial r = +0.57." | — | No pooling or Mann–Whitney code. n would count tracks, not larvae (STAT-2). | unimplemented |
| FIG-4 | "AB-KO/BC-KO is indistinguishable from CS (p = 0.17); AB-KO/AD-KO differs from CS (p = 1.7 × 10⁻³)." | — | No statistics or Holm–Bonferroni code in the repository, so neither the new nor the old p values can be reproduced. | unimplemented |
| FIG-5 | "RNAi knockdown with TrpA1(WT)-GAL4, TrpA1(A)-GAL4 or TrpA1(C)-GAL4 abolished the warming increase (all p ≤ 4 × 10⁻⁴ vs Canton-S); Akh-GAL4 did not (p = 0.54)." | — | No statistics code in the repository. | unimplemented |
| FIG-6 | "Fig. 4F: responses differed between genotypes at 18, 26 and 28 °C, but not at 20, 22 or 24 °C, by two-sided Mann–Whitney U with Holm–Bonferroni correction across the six base temperatures." | — | No calcium statistics code. The per-neuron inputs come from `calcium_analysis.m` 430–437. See also IMG-12: no τ recorded for 20 °C. | unimplemented |
| FIG-7 | "Fig. S1 sample sizes: w1118 n = 36 at T_mid = 24 °C and n = 84 at 29 °C; TrpA1ins n = 59 at 24 °C and n = 62 at 29 °C." | — | No data in the repository; the code does not report sample sizes. | unimplemented |
| FIG-8 | "Fig. S3 sample sizes: n = 5, 8 and 5 animals for the three split-GAL4 lines. Fig. S4: n = 5 preparations." | — | No data in the repository; the code does not report sample sizes. | unimplemented |
| FIG-9 | "Presynaptic terminal calcium reached Δf/f = 1.2 at ramp onset and declined to approximately 20% of peak by the end of the plateau." | `signal_processing/calcium_analysis.m` 499–562 (mean trace only) | The mean ΔF/F0 trace is plotted, but no code computes its peak or the end-of-plateau fraction. The values cannot be reproduced without the data. | unimplemented |

Verdict count for the 59 rows (not counting the retired STAT-10):

| Verdict | Rows |
|---|---|
| match | 19 |
| mismatch | 9 |
| unimplemented | 29 |
| undocumented | 1 |
| match (MATLAB) / unimplemented (Python) | 1 |

### Code behavior not described in methods.md

| ID | Behavior in code | File:function, lines | Verdict |
|---|---|---|---|
| U-1 | Per-frame ROI signal = mean of the brightest 10 % of ROI pixels, or the brightest 50 % if the ROI has fewer than 100 pixels. `n = 0.90`, `baseline_F` and `output_F` are computed but unused. | `Calcium_Single_Neuron.mlapp`:`CalculateIntensity` 99–125 | undocumented |
| U-2 | Temperature readings below 8 °C are set to NaN (sensor glitches). The app's temperature plot uses below 10 °C. | `calcium_imaging.m` 61, 63; app `Signal_temperatureMenuSelected` 587 | undocumented |
| U-3 | [retired] Only z-planes 1–20 are projected; documented by IMG-5. | `calcium_imaging.m` 85–86 | — |
| U-4 | The red channel is registered to the green with a fixed geometric transform (`warp.mat`, `imwarp`). | `calcium_imaging.m` 207–209 | undocumented |
| U-5 | Tracking runs on a difference-of-Gaussians image (10-px kernels, σ = 6 and 7, ×255). It keeps pixels above 10 % of the display range (LUT 0–200), finds regional maxima after a disk(1) opening by reconstruction, keeps blobs with major axis 3–2r px (8-connectivity) and moves to the nearest blob. `search_radius = 5` only switches tracking on or off. | app `startupFcn` 146–167, 217–221; `UpdateNeuronPosition` 47–96 | undocumented |
| U-6 | Neurons are selected by hand per file; the reference neuron is column 4. | `calcium_analysis.m` 63–114 | undocumented |
| U-7 | Ramp segments are cut by hand: from 15 s before the first click to 15 s after the second. | `calcium_analysis.m` 158–205 | undocumented |
| U-8 | Plateau = samples with temperature above (maximum − 0.2 °C). | `calcium_analysis.m` 366 | undocumented |
| U-9 | Calcium metrics per neuron: heating, plateau and cooling, as described under IMG-13. | `calcium_analysis.m` 368–437 | undocumented |
| U-10 | Group traces are shown as mean ± SEM (shaded), not bootstrap CIs. | `calcium_analysis.m` 330–333, 552–554; `analyze_turns.m` 255–258, 264–265, 282 | undocumented |
| U-11 | Ramp traces are put on a common time axis with `synchronize(...,'union')`, and rows missing from the last file are dropped. | `calcium_analysis.m` 326–331, 548–553 | undocumented |
| U-12 | Bleaching correction drops rows with time = 0 (the first frame) or non-finite values. | `bleaching_correction_from_files.m` 81 | undocumented |
| U-13 | Behavior segments with any inter-frame interval > 0.26 s (nominal 0.25 s) are left unlabeled (dropped-frame exclusion). | `analyze_turns.m` 102, 137, 150 | undocumented |
| U-14 | A turn requires ≥1 head swing; reorientations with none are pauses. | `analyze_turns.m` 104–116 | undocumented |
| U-15 | Temperature log: 5 Hz, first 6000 samples (padded with the last value), column 4, averaged over 20 periods of 300 samples, rotated to start at the minimum. | `analyze_turns.m` 182–187 | undocumented |
| U-16 | Cycles per track: the first full cycle is skipped, at most 8 are used, and tracks with fewer than 3 are dropped. | `analyze_turns.m` 221–234 | undocumented |
| U-17 | **Second behavioral measure** (the "MAIN" section): within frames 1–120 (heating) or 121–240 (cooling), excluding the first point, if the maximum lies after frame 30 (7.5 s) the change is the maximum − the minimum before it; otherwise it is the minimum − the first value. Saved as `maxDiff_heat/coolInterval_*.txt` with its own box plot. | `analyze_turns.m` 299–388 | undocumented |
| U-18 | Display SEM of the fraction turning is smoothed with the same 5-point kernel. | `analyze_turns.m` 274–276 | undocumented |
| U-19 | The bleaching step takes the first column whose header contains "signal", "fluor", "f", "intensity" or "selectedsignals". Only one signal per file is processed. | `bleaching_correction_from_files.m`:`find_columns` 144–162 | undocumented |
| U-20 | τ values for each base temperature: 336, 240, 217, 195, 168 s (18, 22, 24, 26, 28 °C). | `bleaching_correction_from_files.m` 9–12, 35, 38; `calcium_analysis.m` 124–130 (comment) | undocumented |
| U-21 | App figures 1001 and 1002 show the min-normalized ratio `(F − min F)/min F` (display only). | app `RatiouseaftertotalMenuSelected` 547, `Signal_temperatureMenuSelected` 600 | undocumented |
| U-22 | Frame-index-to-time convention: index i ↔ t = i/4 s (`0.25:0.25:120`). With i ↔ (i−1)/4 instead, every MET-3 time point is 0.25 s earlier. | `analyze_turns.m` 258, 282, 404–409 | undocumented |
| U-23 | Both behavior sections save `workspace.mat` to the same path in `Results_GPT_new`; the fixed-time-point section (480) overwrites the MAIN section's copy (385). | `analyze_turns.m` 385, 480 | undocumented |
| U-24 | Frames inside the analyzed cycles that were never labeled are counted as "not turning" together with runs and pauses (state 0 → 0 at line 225). These are frames in segments skipped for dropped frames (U-13), and frames of runs with no preceding reorientation. They lower the turning fraction instead of being excluded. | `analyze_turns.m` 137–157, 225, 234 | undocumented |

## 2. Appendix A of methods.md: current location in code

Lines in `methods.md` Appendix A for `analyze_turns.m` come from commit
`a02290e` and are stale; the current lines are below.

| Claim | Quantity | Value in text | Location in code (commit `21c478e`) |
|---|---|---|---|
| BEH-2 | Recording duration | 20 min | `analyze_turns.m` 39 (`4801` frames); 182–183 (`6000` samples at 5 Hz) |
| BEH-2 | Frame rate | 4 fps | `analyze_turns.m` 40 |
| BEH-2 | Animals per recording | 10–15 | not in code |
| BEH-7 | Oscillation period | 60 s | `analyze_turns.m` 38 (`240` frames), 183 (`300` samples) |
| BEH-7 | Oscillation amplitude | ±1 °C | not in code |
| BEH-9 | Midline points | 11 | not in repository (MAGAT) |
| BEH-11 | Minimum trajectory duration | 5 min | `analyze_turns.m` 59, 89 (`npts > 1200`) |
| MET-3 | Averaging window half-width | ±3 s | `analyze_turns.m` 410: `intervalDuration = 11` frames = ±2.75 s — **mismatch** (was 396) |
| MET-3 | Warming time point | 17 s | `analyze_turns.m` 404 (frame 68) (was 390) |
| MET-3 | Peak time point | 34 s | `analyze_turns.m` 407 (frame 136) (was 393) |
| MET-3 | Cooling time point | 48 s | `analyze_turns.m` 405 (frame 192) (was 391) |
| MET-3 | Trough time point | 4 s | `analyze_turns.m` 409 (frame 16) (was 395) |
| MET-3 | Phase origin | t = 0 at temperature minimum | `analyze_turns.m` 186–187, 203 (was 182–183, 199) |
| MET-4 | Warming window chosen from | T_mid = 31 °C | comment `analyze_turns.m` 397–398; value is a literal at 404 |
| MET-4 | Cooling window chosen from | T_mid = 23 °C | comment `analyze_turns.m` 397–398; value is a literal at 405 |
| MET-5 | Static-phase latency offset | 4 s | comment `analyze_turns.m` 399–401; implicit in 407 (136 = 120 + 16) and 409 (16) |
| MET-8 | Display smoothing | 5-point running mean | `analyze_turns.m` 270–276 (was 264–270) |
| OPT-1 | All-*trans*-retinal | 0.5 mM | not in code (wet lab) |
| OPT-2 | Base temperature | 18 °C | not in code |
| OPT-3 | LED wavelength | 650 nm | not in code |
| OPT-3 | Maximum irradiance | 1.5 W m⁻² | not in code |
| IMG-4 | Ramp amplitude | 1 °C | not in code (only the plateau tolerance, 0.2 °C, `calcium_analysis.m` 366) |
| IMG-4 | Ramp rate | 0.1 °C s⁻¹ | implied by `calcium_analysis.m` 368–369 |
| IMG-4 | Hold duration | 20 s | implied by `calcium_analysis.m` 368–369 (plateau 25–45 s) |
| IMG-5 | z range / steps / plane rate | 40 μm, 20 steps, 100 Hz | 20 planes: `calcium_imaging.m` 85–86; 100 Hz: file name `background_100Hz.mat` (182); 40 µm: not in code |
| IMG-5 | Volume rate | 5 volumes s⁻¹ | not in code (frame times read from `.h5` `/time`) |
| IMG-9 | Bleaching model | double exponential | **mismatch**: single exponential, `bleaching_correction_from_files.m` 93 |
| IMG-11 | F0 definition | 5th percentile, whole trace | **mismatch**: whole cut ramp segment, `calcium_analysis.m` 280–282 |
| IMG-12 | Ramp base temperatures | 18, 20, 22, 24, 26, 28 °C | **mismatch**: no 20 °C entry, `bleaching_correction_from_files.m` 35 |
| CON-1 | EM resolution | 3.8 × 3.8 × 50 nm | not in repository |
| CON-6 | Synaptic-partner threshold | 5 synapses | not in repository |
| CON-9 | tPN 7 / tPN 4 input fraction | 40% / 20% | not in repository |
| STAT-6 | Bootstrap resamples (CIs) | 20,000, percentile | not in repository |
| STAT-14 | Bootstrap resamples (crossover) | 5,000, stratified | not in repository |
| STAT-9 | Multiple-comparison correction | Holm–Bonferroni | not in repository |
| STAT-15 | Whisker rule | 1.5 × IQR | `boxchart` default: `analyze_turns.m` 365, 452 (was 359, 436); `calcium_analysis.m` 445, 456, 463 |
| STAT-18 | Power target | 80% | not in repository |
| STAT-19 | Minimum realized power | 71% | not in repository |
| FIG-1 | Crossover temperature | 27.4 °C (CI 27.0–27.9) | not in repository |
| FIG-3 | Pooled effect | +0.340 (n=303) / −0.170 (n=452) | not in repository |
| FIG-4 | Trans-heterozygote *p* values | 0.17 / 1.7 × 10⁻³ | not in repository |
| FIG-9 | Peak terminal Δf/f | 1.2 | not computed (trace plotted at `calcium_analysis.m` 499–562) |

### Open gaps (Appendix B) that the repository answers

| Gap | Answer from the code |
|---|---|
| G-3 | Not resolvable: no CaImAn code or environment file. |
| G-6 | Not resolvable: no Python code, requirements or lockfile. |
| G-7 | Not resolvable here: no collision code in the repository, consistent with the text now placing it in MAGAT. |
| G-11 | Not resolvable: no crossover script. The inputs it would use are `change_turning_heating` / `change_turning_cooling` (`analyze_turns.m` 439–440), one experiment folder at a time. |
| G-13 | Not resolvable: no power-analysis simulation in the repository. |

## 3. Status of methods.md Section C against the current code

| ID | Claim | Status at commit `21c478e` |
|---|---|---|
| C-1 | MET-1 | **Resolved in code.** Pauses are counted with runs, and the comments at `analyze_turns.m` 111–115 and 222–224 say so. "Turning or running" now describes the code, apart from unlabeled frames (U-24). |
| C-2 | MET-2 | Open. The code takes the mean across cycles, not the most frequent category. |
| C-3 | MET-3 | Open. The code uses ±11 frames (±2.75 s, line 410); the text still says ±3 s. |
| C-4 | IMG-11 | Open. The code uses the cut ramp segment, not the whole trace. |
| C-5 | IMG-7 | Open (text). |
| C-6 | IMG-9 | Open (text). |
| C-7 | IMG-10 | Open (text). |
| C-8 | IMG-12 | Open. No τ for 20 °C. |
| C-9 | MET-10 | **Resolved in code** (`fa459b8`): `state_term` computed at 442 and saved at 479. The description in Section C ("never subtracted; neither saved") is out of date. |
| C-10 | IMG-8 | Text only; cannot be checked against code. |
| C-11 | IMG-13 | Open (text). |
| C-12 | FLY-3 | Authors only. |
| C-13 | STAT-2 | Open. |
| C-14 | STAT-4 | Open. |
| C-15 | STAT-18, STAT-19 | Open. No power-analysis code. |
| C-16 | DATA-1 | Authors only. |

The two further code issues in Section C still hold: the second behavioral
measure (U-17) and the `workspace.mat` overwrite (U-23).

## 4. Numeric constants in the analysis code that do not appear in methods.md

**How this list was made.**

- **Extraction.** Every numeric literal in the five analysis files was pulled
  out mechanically, with comments and strings ignored (1,057 occurrences;
  unchanged since the last crosswalk because the new code added no numbers):
  - `signal_extraction/calcium_imaging.m`
  - `signal_extraction/Calcium_Single_Neuron.mlapp`
  - `signal_processing/calcium_analysis.m`
  - `signal_processing/bleaching_correction_from_files.m`
  - `behavior/analyze_turns.m`

  The plotting helpers `shadedErrorBar*.m` and `stack2movie.m` are not
  analysis code and are excluded.
- **When a constant counts as documented.** Only when methods.md states the
  same quantity, possibly in other units (for example `1200` frames = 5 min).
  A number that appears in methods.md for a different quantity does not count.
- **Excluded as documented:**
  - `1200` (BEH-11)
  - `240` frames per period (BEH-7 × BEH-2)
  - `4801` frames (BEH-2, 20 min + 1)
  - `Frame_rate = 4` (BEH-2)
  - `win = 5` (MET-8)
  - `68`, `136`, `192`, `16` (MET-3, at 4 fps)
  - `1`, `20` z-planes (IMG-5)
  - `/20` in the F0 index (IMG-11)
  - `boxchart` 1.5 × IQR (STAT-15)

### 4a. Analysis parameters (these change results)

| File:line | Constant | Role |
|---|---|---|
| `calcium_imaging.m`:61, 63 | `8` | °C threshold below which temperature readings are set to NaN |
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
| `bleaching_correction_from_files.m`:35, 38 | `336`, `240`, `217`, `195`, `168` | τ (s) for 18, 22, 24, 26, 28 °C (in the prompt and default strings); no 20 °C value |
| `bleaching_correction_from_files.m`:81 | `0` | Rows with time = 0 are dropped |
| `bleaching_correction_from_files.m`:99, 104, 109 | `0`, `1` | Fallback base = 1 if the normalization base is 0 or non-finite |
| `calcium_analysis.m`:158–159 | `15`, `15` | Seconds kept before and after the clicked ramp |
| `calcium_analysis.m`:229 | `4` | Column used for ΔF/F0 (bleach-corrected signal) |
| `calcium_analysis.m`:265 | `2` | Time step rounded to 0.01 s |
| `calcium_analysis.m`:366 | `0.2` | °C tolerance that defines the plateau |
| `calcium_analysis.m`:368 | `10`, `30`, `40`, `60` | Heating and cooling window bounds (s) |
| `calcium_analysis.m`:369 | `15`, `25`, `45`, `55` | Averaging window bounds (s) |
| `analyze_turns.m`:102, 137, 150 | `0.26` | Maximum inter-frame interval (s) before a segment is skipped |
| `analyze_turns.m`:121, 144, 159 | `0.25`, `4` | Nominal frame interval and frames-per-second conversion in the delay count |
| `analyze_turns.m`:104 | `0` | `numHS > 0`: a turn requires ≥1 head swing |
| `analyze_turns.m`:108, 116, 140, 153 | `3`, `2`, `1` | State codes for turning, pausing and running |
| `analyze_turns.m`:150, 159 | `4801` | Hard-coded copy of `Movie_duration` |
| `analyze_turns.m`:182–183 | `6000`, `4`, `300` | Temperature samples used, temperature column, samples per period (5 Hz) |
| `analyze_turns.m`:184 | `20` | Number of periods averaged for the temperature profile |
| `analyze_turns.m`:203 | `2`, `0:2:…`, `-2`, `300` | Cycle-start index construction and 5 Hz → 4 Hz conversion |
| `analyze_turns.m`:221 | `240` (+offset), `9`, `-1` | Skip the first cycle; use up to 8 cycles |
| `analyze_turns.m`:225 | `3` | Binarization: state < 3 → 0 (pauses and unlabeled frames counted with runs) |
| `analyze_turns.m`:229 | `3` | Minimum number of cycles per track |
| `analyze_turns.m`:234 | `3` | Divisor that turns state 3 into a 0/1 fraction |
| `analyze_turns.m`:273, 276 | `3`, `1`, `2` | Three-fold tiling for circular smoothing |
| `analyze_turns.m`:317, 346 | `120`, `121`, `240` | Heating and cooling halves of the cycle (MAIN section) |
| `analyze_turns.m`:321, 331, 350, 357 | `2` | The first point of each half is excluded from the search (MAIN section) |
| `analyze_turns.m`:325, 353 | `30` | Frames (7.5 s) a peak must exceed to count as an increase (MAIN section) |
| `analyze_turns.m`:410 | `11` | Window half-width in frames (±2.75 s); methods.md says ±3 s |

### 4b. Data-layout, user-interface and display constants (do not change results)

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
| `analyze_turns.m` | 30, 189, 191, 196–197, 258, 278–290, 362–379, 450–466 | `save_fig = 0`; figure IDs 19, 20, 26, 28; display time axis `1/300:60/300:120` and `0.25:0.25:120`; axes `[0 … 0 1]`; font 14; figure position `[680,458,560,420]`; jitter 0.4; y-limits `[-1 1]`; outer position `[0 0 0.5 1]`; `yline` width 2 |
| `Calcium_Single_Neuron.mlapp` | 190–201, 234–239, 480, 512, 545, 549, 581, 593–604, 655–660, 698 | Color table; window, axes, slider and spinner layout (`400 200`, `+50`, `+200`, `20 50`, `+30`, `3`, `+100`, `50 50`); slider ticks `/10`; figure IDs 999–1003, 1010; axes positions and fonts 16 and 18; line width 2; movie dialog `[1 30]`; canvas ×3; display scaling ×300 |
| `Calcium_Single_Neuron.mlapp` | 708–881 (`createComponents`) | 55 literals: generated layout positions and sizes of UI components |
| all files | — | Loop starts and indices `0`, `1`, `2`; `end-1`; `NaN(…,1)`; `dim` arguments `2`, `3` to `mean`, `std`, `sum`, `max` |
