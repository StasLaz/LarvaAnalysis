# LarvaAnalysis

MATLAB code for the calcium-imaging and behavior analysis in:

> **Gain Control of Peripheral Input by Core Brain Thermosensors Drives *Drosophila* Thermoregulation**
> Stanislav Lazopulo, Marta Zlatic, Albert Cardona, Paul Garrity, Aravinthan D.T. Samuel.
> *bioRxiv* (2026). doi: [10.64898/2026.11.03.764052](https://doi.org/10.64898/2026.11.03.764052)

The pipeline takes volumetric two-channel (red / green GCaMP) recordings stored in
`.h5` files, follows individual neurons through time, and extracts their raw
fluorescence signals, together with the stimulus temperature recorded during
imaging. The signals are then corrected for bleaching, converted to ΔF/F₀ and
summarized per temperature ramp.

Recordings were made on a spinning-disk confocal (40×/1.4 NA) while the stage
temperature was controlled by a Peltier device. Each volume is 20 z-steps over
40 µm at a 100 Hz plane rate (5 volumes/s). See *Materials and Methods,
Confocal microscopy and calcium imaging* in the paper.

## Repository layout

```
signal_extraction/
    calcium_imaging.m                  Main script: loads an .h5 recording, builds
                                       max-intensity projections, subtracts background,
                                       and launches the tracking app
    Calcium_Single_Neuron.m            Tracking app (exported from App Designer): neuron
                                       tracking, proofreading and per-neuron signal extraction
    stack2movie.m                      Writes an image stack to a video (used by the
                                       app's "Make Stable Movie" menu)
    background_100Hz.mat               Green-channel background image for 100 Hz imaging
    warp.mat                           Red-to-green channel registration transform
signal_processing/
    calcium_analysis.m                 Selects neurons, runs the bleaching correction,
                                       cuts single ramps, computes ΔF/F₀ and makes
                                       the summary and paper figures
    bleaching_correction_from_files.m  Bleaching correction (called by the script above)
    shadedBand.m                       Line plot with a shaded error band (mean ± SEM)
    shadedBandColor.m                  Same, with the band in the line's color
behavior/
    analyze_turns.m                    Turning of larvae during temperature oscillations,
                                       from MAGAT Analyzer tracks
```

## Requirements

- MATLAB (developed with R2025b)
- Image Processing Toolbox (`imwarp`, `imshowpair`, `drawcircle`, `imreconstruct`, `bwpropfilt`, ...)
- Parallel Computing Toolbox (optional; `parfor` runs serially without it)

`shadedBand.m` and `shadedBandColor.m` are modified versions of
[shadedErrorBar](https://www.mathworks.com/matlabcentral/fileexchange/26311-raacampbell-shadederrorbar)
by Rob Campbell (MATLAB File Exchange). They were renamed so they are not
confused with the original; the changes are listed at the top of each file.

Two calibration files in `signal_extraction/` are also needed. Their folder is set
by `calibration_folder` at the top of `calcium_imaging.m`:

| File | Contents |
|------|----------|
| `background_100Hz.mat` | Background image of the green channel, subtracted from each frame |
| `warp.mat` | Geometric transform (`tform`) that registers the red channel onto the green channel |

## Input data format

Each recording is one HDF5 file containing:

| Location | Contents |
|----------|----------|
| `/<i>/frame` (i = 0 … T−1) | Volume for time point *i*; as read by MATLAB: Z × H × W × C (channel 1 = red, 2 = green) |
| `/time` | Timestamp of each frame |
| `/temperature1_real`, `/temperature2_real` | Temperature readings (°C) per frame |
| Root attributes `T`, `C`, `W`, `H`, `D` | Number of frames, channels, width, height, depth |
| Root attribute `description` | Free-text description of the experiment |


## Usage: signal extraction

`calcium_imaging.m` is meant to be run **section by section** (Ctrl+Enter
in the MATLAB editor), not as a whole script.

1. **Settings: paths**: at the top of the script, set `code_folder` (this
   `signal_extraction/` folder), `data_folder` (your `.h5` recordings) and
   `calibration_folder` (where `background_100Hz.mat` and `warp.mat` are; also
   `signal_extraction/`). Run this section first.
2. **Read file**: select an `.h5` recording; the temperature trace is plotted.
3. **Convert h5 into max intensity stack**: z-slices `z_start:z_end` (default
   1–20) are collapsed into a maximum-intensity projection for each channel and time point.
4. **Remove background (MAIN)**: run only this section of the three background
   options. The premade background is scaled to the frame's intensity and subtracted
   from the green channel.
5. **Run proof reading**: the red channel is warped onto the green channel and
   the tracking app opens (red on the left, green on the right).
6. In the app, for each neuron:
   - **Track → Tracking**: drag a circle around the neuron on the red image. The
     neuron is tracked automatically through all frames. Use the slider to
     check the result and click on the image to correct its position on any frame.
     **Track → Search / Treshold / LUT** set the search radius, the detection
     threshold and the display range.
   - **Menu → Plot → Total Intensity GCaMP**: compute the green-channel signal
     inside the ROI for every frame.
   - **Save Signal**: append that trace to the `signals` matrix. Use
     **Reference Signal** instead for a non-responding reference neuron.
7. **Build table / Save plots and data**: writes `<recording>_data.csv` with columns
   `time`, `temperature1`, `temperature2`, `Reference` and `signals_1…n`, and
   saves the figures (`_Total`, `_Ratio`, `_temperature` and `_neurons` `.fig`
   files) next to the recording.

### How the per-neuron signal is computed

For every frame, the signal is the mean of the brightest 10 % of pixels inside
the circular ROI. For ROIs with fewer than 100 pixels, the brightest 50 % are
used instead (`CalculateIntensity` in the app).

## Usage: signal processing and figures

`signal_processing/calcium_analysis.m` works on the `<recording>_data.csv`
files and is also run section by section. Add `signal_processing/` to the
MATLAB path first.

1. **Settings: paths**: set `data_folder` to the folder with the `.csv` files.
2. **Choose signals**: for each selected file, pick the neurons to keep. Writes
   `selected_<file>` with columns time, temperature, the selected signals and
   the reference.
3. **Run bleaching correction** (`bleaching_correction_from_files`): select the
   `selected_` files and enter the bleaching time constant τ for the base
   temperature (336 s at 18 °C, 240 s at 22 °C, 217 s at 24 °C, 195 s at 26 °C,
   168 s at 28 °C). The signal is multiplied by exp(t/τ). The τ values come from
   double-exponential fits to the fluorescence of non-responding neurons at
   each base temperature. Writes
   `<file>_corrected_<mode>_tau<τ>.csv` (columns time, temperature, raw signal,
   corrected signal, normalized signal) to a `per_file_corrected` folder.
4. **Cut ramps**: for each corrected file, click the start and end of one
   temperature ramp. The data from 15 s before to 15 s after is saved with the
   prefix set by `ramp` (e.g. `ramp2b_`).
5. **Plot figures**: select the ramp files. The corrected signal is converted to
   ΔF/F₀ with F₀ the 5th percentile of each trace, and all traces are plotted
   with their mean ± SEM.
6. **Split into temp_increase, const_temp, temp_decrease**: plots the heating,
   plateau and cooling parts of each ramp and computes per animal:
   - heating: mean ΔF/F₀ over 25–30 s minus mean over 10–15 s,
   - plateau: ΔF/F₀ at the start minus at the end of the plateau,
   - cooling: maximum minus minimum ΔF/F₀ over 40–60 s

   These windows assume the protocol in the paper: 1 °C ramps at 0.1 °C/s with
   a 20 s plateau, cut with 15 s before and after the ramp. A dialog asks for a name for the outputs (for example `TrpA1-C_18C`). The box
   plots are saved as `dF_F0_<name>_summary_min_ramp_2.fig` and the values as
   `dF_F0_<name>_heating_2.txt`, `_cooling_2.txt` and `_constant_2.txt` (`_2`
   = second ramp), next to the ramp files.
7. **Plot figures for paper**: individual traces and mean ± SEM for the paper
   figure, saved as `ramp_<name>_paper.fig`.

## Usage: behavior

`behavior/analyze_turns.m` analyzes larval turning in response to temperature
oscillations. It needs the MAGAT Analyzer package (Gershow et al., *Nature
Methods* 2012), which segments each track into runs and reorientations, and
`shadedBand.m` from `signal_processing/` on the MATLAB path. Set
`magat_folder` and `data_folder` at the top of the script, then run it section
by section:

1. **Load all experiments**: choose a file in the experiment folder; all
   experiments in that folder are loaded. Results are saved to a
   `Results_GPT_new` subfolder.
2. **Find turning for each track**: tracks longer than 1200 frames (5 min at
   4 Hz) are kept. Each frame of a track is labeled as running, pausing
   (reorientation without head swings) or turning (reorientation with at least
   one head swing). Segments with dropped frames are skipped.
3. **Read and plot temperature**: select the temperature log for each
   experiment (5 Hz); it is averaged over the 60 s stimulus period and aligned
   to its minimum.
4. **Collect turning behavior**: each track is cut into 60 s stimulus cycles
   (skipping the first, up to 8 cycles; tracks with fewer than 3 cycles are
   dropped) and the fraction of time spent turning is averaged over cycles.
5. **Fraction of larvae turning**: mean ± SEM over larvae through one cycle,
   with the temperature.
6. **Change in turning during heating and cooling (MAIN)**: for each track, one
   60 s cycle starts at the temperature minimum, so frames 1–120 are heating and
   121–240 cooling.
   - Heating: if turning peaks after the first 7.5 s, the change is the peak
     minus the lowest value before it; otherwise turning only decreases, and the
     change is the minimum minus the first value.
   - Cooling: measured the same way as heating, so the change is the first
     increase in turning even if turning decreases again later.

   Saves a box plot (one point per track) as a `.fig` file, and the values as `maxDiff_heatInterval_<...>.txt` and
   `maxDiff_coolInterval_<...>.txt`.
7. **Turning at specific time points**: for each track, the mean turning
   fraction in windows of ±11 frames (±2.75 s) around 17 s (warming), 34 s
   (peak), 48 s (cooling) and 4 s (trough) of the cycle. Change during heating =
   warming − trough; change during cooling = cooling − peak; state term =
   peak − trough. Saves a box plot and the values as
   `turning_heating/cooling/peak/trough_average_point_<...>.txt`,
   `change_turning_heating/cooling_average_point_<...>.txt` and
   `state_term_average_point_<...>.txt`.



If you use this code, please cite:

> Lazopulo S, Zlatic M, Cardona A, Garrity P, Samuel ADT. Gain Control of Peripheral
> Input by Core Brain Thermosensors Drives *Drosophila* Thermoregulation. *bioRxiv*
> (2026). https://doi.org/10.64898/2026.11.03.764052

GitHub's "Cite this repository" button (from `CITATION.cff`) gives the same reference.

TODO: Zenodo DOI for this code release.

## License

This code is released under the MIT License; see [`LICENSE`](LICENSE).

`signal_processing/shadedBand.m` and `signal_processing/shadedBandColor.m`
are modified versions of Rob Campbell's shadedErrorBar (MATLAB File Exchange)
and remain under the terms of its original license.
