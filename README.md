# LarvaAnalysis

MATLAB code for the calcium-imaging analysis in:

> **Gain Control of Peripheral Input by Core Brain Thermosensors Drives *Drosophila* Thermoregulation**
> Stanislav Lazopulo, Marta Zlatic, Albert Cardona, Paul Garrity, Aravinthan D.T. Samuel.
> *bioRxiv* (2026). doi: [10.64898/2026.11.03.764052](https://doi.org/10.64898/2026.11.03.764052)

The pipeline takes volumetric two-channel (red / green GCaMP) recordings stored in
`.h5` files, follows individual neurons through time, and extracts their raw
fluorescence signals, together with the stimulus temperature recorded during
imaging.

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
    Calcium_Single_Neuron.mlapp        App Designer GUI: neuron tracking, proofreading
                                       and per-neuron signal extraction
    stack2movie.m                      Writes an image stack to a video (used by the
                                       app's "Make Stable Movie" menu)
    background_100Hz.mat               Green-channel background image for 100 Hz imaging
    warp.mat                           Red-to-green channel registration transform
```

The signal-processing step (bleaching correction, normalization, figures) will be
added in a later folder.

## Requirements

- MATLAB (developed with R2025b)
- Image Processing Toolbox (`imwarp`, `imshowpair`, `drawcircle`, `imreconstruct`, `bwpropfilt`, ...)
- Curve Fitting Toolbox (`fit` with `'exp2'`, used for the bleaching fit)
- Parallel Computing Toolbox (optional; `parfor` runs serially without it)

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

TODO: where the raw data is deposited (e.g., Zenodo/DANDI DOI).

## Usage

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

## Citation

If you use this code, please cite:

> Lazopulo S, Zlatic M, Cardona A, Garrity P, Samuel ADT. Gain Control of Peripheral
> Input by Core Brain Thermosensors Drives *Drosophila* Thermoregulation. *bioRxiv*
> (2026). https://doi.org/10.64898/2026.11.03.764052

GitHub's "Cite this repository" button (from `CITATION.cff`) gives the same reference.

TODO: Zenodo DOI for this code release.

## License

TODO
