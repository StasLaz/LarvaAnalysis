# Methods — claim-indexed reference

Source: `Methods_and_Statistics.docx` (manuscript draft). This file is the
**claim-of-record** for the Methods section. Every statement carries a stable
ID so that code can be reconciled against it line by line.

**Rules for automated reconciliation**

- This file is read-only for agents. Do **not** edit a claim to make it agree
  with the code, and do not edit the code to agree with a claim. Record
  disagreements in `docs/methods_code_crosswalk.md` and leave both sides alone.
- Claim IDs are stable. If a claim is split or retired, keep the old ID and
  mark it `[retired]` rather than renumbering.
- `[TODO: …]` marks an unresolved gap in the manuscript. Several are answerable
  only from the code or the analysis environment; see "Open gaps" at the end.
- Sections `FLY` and `IHC` describe wet-lab procedure and are generally not
  verifiable against the repository. `MET`, `IMG`, `CON` and `STAT` are where
  code and text should agree numerically.

---

## FLY — Fly strains

**FLY-1** The standard laboratory strain Canton-S (CS) was used as the wild-type control.

**FLY-2** The strain *w*1118, which provides the genetic background of the transgenic lines, was behaviorally indistinguishable from CS (Fig. S1).

**FLY-3** Stocks used: CS; *w*1118 (BDSC [TODO: stock no.]); *TrpA1*1 (BDSC 36342); *TrpA1*ins ([TODO: stock no.]); *TrpA1(A)* (*TrpA1-A-KI*), *TrpA1(B)* (*TrpA1-B-KI*), *TrpA1(C)* (*TrpA1-C-KI*), *TrpA1(D)* (*TrpA1-D-KI*), *TrpA1-AD-KO*, *TrpA1-BC-KO*, *TrpA1-E-KO*, *TrpA1(WT)-GAL4* (*TrpA1-WT-KI-T2A-GAL4*), *TrpA1(A)-GAL4* (*TrpA1-A-KI-T2A-GAL4*), *TrpA1(C)-GAL4* (*TrpA1-C-KI-T2A-GAL4*) and *TrpA1(C)-LexA* (*TrpA1-C-KI-T2A-LexA*), all from Y. Xiang; *TrpA1-AB-KO* (*TrpA1-AB-GAL4*) and *LexAop-FLP* from M. Rosbash; *Akh-GAL4* (BDSC 25684); *w;UAS-FRT-stop-FRT-CsChrimson::mVenus*; *w;UAS-FRT-stop-FRT-Kir2.1::GFP* ([TODO: stock no.]); *UAS-GCaMP7b*; *Ir25a*2; *UAS-syt-GCaMP6s*; *MB247-dsRed*; *R24E06-AD;R14E06-DBD* (SS01735), *R24E06-AD;VT045565-DBD* (SS01996), *R14E06-AD;R24E06-DBD* (SS01715); *ChAT-GAL4;UAS-GFP* (BDSC 6793); *Gad1-EGFP* (BDSC 59304); *Vmat-EGFP* (BDSC 60263); *UAS-TrpA1-RNAi* (BDSC 36780).

**FLY-4** All mutant lines are homozygous viable and have been characterized previously in other contexts. [TODO: cite]

**FLY-5** Stocks were maintained on standard medium (cornmeal, agar, yeast, corn syrup) at room temperature (approximately 23 °C).

**FLY-6** For experiments, adult males and virgin females of the relevant genotypes were placed in collection cages containing grape agar and yeast paste.

**FLY-7** Cages were kept at 23 °C and 60% relative humidity on a 12 h:12 h light:dark cycle and transferred to fresh medium every two days.

**FLY-8** Second-instar larvae, staged by spiracle morphology, were used for all experiments.

---

## BEH — Temperature behavioral assay

**BEH-1** Second-instar larvae were placed on the temperature stage inside a dark enclosure to exclude visual input.

**BEH-2** Ten to fifteen animals were recorded simultaneously for 20 min at 4 frames per second with a CCD camera.

**BEH-3** Occasional collisions between animals were identified and excluded from the analysis.

**BEH-4** The stage consisted of a copper block with a 100 × 100 × 4 mm well filled with 2% agar containing 0.1% activated charcoal to increase contrast.

**BEH-5** The stage was heated and cooled by four Peltier devices backed by water blocks, through which antifreeze was circulated and cooled by a benchtop chiller (VWR).

**BEH-6** Peltier output was regulated by a proportional–integral–derivative controller using feedback from thermocouples mounted in the stage.

**BEH-7** Temperature was oscillated sinusoidally with a period of 60 s and an amplitude of ±1 °C about the median temperature.

**BEH-8** Behavior was analyzed with the MAGAT Analyzer software package. [TODO: cite Gershow et al.]

**BEH-9** For each larva in each frame, a midline spanning the length of the animal was constructed and segmented into 11 points; the positions of these points in consecutive frames were used to derive speed, direction of motion and head angle.

**BEH-10** Trajectories were then segmented into runs and turns in MATLAB (MathWorks) as described previously. [TODO: cite]

**BEH-11** Only trajectories lasting longer than 5 min were analyzed.

---

## MET — Behavioral metrics

**MET-1** Each frame was classified as turning or running.

**MET-2** For each larva, the recording was folded onto the 60 s period of the temperature oscillation, and each time point within the cycle was assigned the category that occurred most often across cycles.

**MET-3** For each of the four phases of the cycle, the fraction of time turning was computed as the mean of the binary state over a ±3 s window centered on a fixed time point: warming, 17 s; peak, 34 s; cooling, 48 s; trough, 4 s, with t = 0 at the temperature minimum.

**MET-4** The time points for the two ramp phases were chosen near the peak of the turning response of Canton-S larvae, at 30 °C for warming and 22 °C for cooling. [TODO: confirm these are the lowest temperature of the oscillation rather than the median; state that the windows were fixed from these two conditions and applied unchanged to all others]

**MET-5** The time points for the two static phases were set at the temperature maximum and minimum, with an additional 4 s offset applied to the static phases to account for the latency of the behavioral response.

**MET-6** Change during heating was defined as the difference between the warming and trough values.

**MET-7** Change during cooling was defined as the difference between the cooling and peak values.

**MET-8** For display, the per-larva time series were pooled and the fraction of larvae turning was computed at each time point, then smoothed with a five-point running mean.

**MET-9** Smoothing was applied for display only and not before quantification.

---

## OPT — Optogenetic experiments

**OPT-1** Larvae carrying a GAL4 driver together with *UAS-CsChrimson* were reared in complete darkness in cages containing 2% agar and yeast paste supplemented with 0.5 mM all-*trans*-retinal.

**OPT-2** For experiments, animals were placed on the temperature stage held at a constant 18 °C and illuminated with modulated red light.

**OPT-3** A custom LED matrix (λ = 650 nm) mounted above the stage provided uniform illumination with a maximum irradiance of 1.5 W m⁻².

**OPT-4** Illumination was modulated sinusoidally with the same period as the thermal stimulus under custom hardware and software control (LabVIEW).

**OPT-5** Behavior was analyzed as for the temperature assay.

---

## IMG — Confocal microscopy and calcium imaging

**IMG-1** Imaging was performed on a spinning-disk confocal system (Nikon Instruments, Andor) with a 40×/1.4 NA oil-immersion objective.

**IMG-2** For calcium imaging, second-instar larvae were washed three times in distilled water and partially immobilized under a glass coverslip.

**IMG-3** Larvae were mounted on a copper stage with a steel plate, and temperature was regulated by a Peltier device with water cooling as in the behavioral assay.

**IMG-4** Temperature ramps of 1 °C were delivered at 0.1 °C s⁻¹, held for 20 s and returned at the same rate.

**IMG-5** Volumetric imaging was performed by stepping in z with a piezo manipulator over a range of approximately 50 [TODO: units and step size; number of planes; volume rate].

**IMG-6** Volumes were maximum-projected onto a single plane for quantification.

**IMG-7** Motion correction and neuron tracking were performed with custom-built software in MATLAB, and regions of interest were defined from maximum projections.

**IMG-8** For Fig. 5E,F, motion correction, the correlation image and the regions of interest were generated with CaImAn [TODO: version; cite Giovannucci et al. 2019] for display; these did not differ from the output of the custom code.

**IMG-9** Raw traces were corrected for bleaching by fitting a double-exponential decay to the fluorescence of non-responding neurons.

**IMG-10** Background was subtracted using an area adjacent to the expressing tissue.

**IMG-11** ΔF/F0 was computed with F0 taken as the 5th percentile of the fluorescence trace for each region of interest. [TODO: over the whole trace or a pre-stimulus window?]

---

## IHC — Immunohistochemistry

**IHC-1** For labeling LPATs, brains of second-instar larvae carrying *TrpA1(C)-Gal4* and *UAS-mCD8::GFP* were dissected and fixed in electron-microscopy-grade 2% formaldehyde in phosphate-buffered saline (PBS) for 1 h.

**IHC-2** Tissues were washed three times for 1 h in PBS with 0.3% Triton X-100 (PBSTX).

**IHC-3** Tissues were blocked in PBSTX with 5% normal goat serum (NGS) for 30 min.

**IHC-4** Preparations were incubated with rotation at 4 °C over two nights in PBSTX containing 5% NGS, chicken anti-GFP (Aves Labs, 1:4000) and mouse anti-nc82 (Developmental Studies Hybridoma Bank, 1:40).

**IHC-5** Primary antibody staining was followed by three 20-min washes in PBSTX.

**IHC-6** Tissues were then incubated in goat anti-chicken Alexa Fluor 488 and goat anti-mouse Alexa Fluor 568 secondary antibodies (A-11039 and A-17004, ThermoFisher Scientific; 1:800 and 1:500 respectively) in PBSTX with 5% NGS at 4 °C over two nights.

**IHC-7** Samples were mounted in SlowFade (Invitrogen Molecular Probes).

**IHC-8** Samples were imaged on a Zeiss LSM 900 laser scanning confocal microscope.

**IHC-9** Images were analyzed using Arivis (Zeiss) and Fiji.

**IHC-10** [TODO: Add the preparation used for Supplementary Fig. 2 — larvae carrying TrpA1(A)-driven mCherry together with the ChAT, Gad1 or Vmat GFP reporter. State whether these were imaged as native fluorescence or by antibody staining, and if the latter, the antibodies used.]

---

## CON — Connectomics

**CON-1** LPATs were identified in a complete central nervous system from a 6-h-old Canton-S × *w*1118 (BDSC 5905) larva acquired by serial-section transmission electron microscopy at a resolution of 3.8 × 3.8 × 50 nm. [TODO: cite Winding et al. 2023 or the original dataset]

**CON-2** The wiring diagram was mapped using CATMAID. [TODO: cite Saalfeld et al. 2009]

**CON-3** All neurons had been traced previously and synapse counts estimated.

**CON-4** LPATs were identified by morphological similarity and position among neurons downstream of the dorsal organ cool and warm cells.

**CON-5** The neurons so identified were used to select split-GAL4 drivers from an established collection. [TODO: cite]

**CON-6** A threshold of five synapses was used to define synaptic partners.

**CON-7** The input fractions in Fig. 5C include all synapses identified in the connectome.

**CON-8** The connectome was reconstructed from a first-instar animal whereas all physiological and behavioral experiments used second-instar larvae. [TODO: confirm the wording; the dataset is usually described as first instar]

---

## STAT — Statistics

**STAT-1** Each behavioral experiment was performed independently on at least three separate days and gave consistent results.

**STAT-2** The replication unit throughout is the individual larva, and sample sizes are given in the figures and figure legends.

**STAT-3** No statistical method was used to predetermine sample size.

**STAT-4** Investigators were not blinded to genotype, but all behavioral segmentation and all calcium-imaging source extraction were performed automatically by software without manual intervention.

**STAT-5** Because the per-animal measures are bounded proportions with mass at the extremes, normality was not assumed.

**STAT-6** Confidence intervals on means were obtained by nonparametric bootstrap over animals (20,000 resamples, percentile method).

**STAT-7** Comparisons between genotypes at a given median or base temperature used two-sided Mann–Whitney *U* tests, with the rank-biserial correlation *r* reported as an effect size.

**STAT-8** Comparisons of paired measures within the same animal, and tests of a single measure against zero, used Wilcoxon signed-rank tests.

**STAT-9** Where a family of related comparisons was made across temperatures or across genotypes, *p* values were corrected within that family by the Holm–Bonferroni procedure, and corrected values are reported.

**STAT-10** [TODO: Add the test used for the calcium-imaging comparisons in Fig. 4F, which the figure legend gives as Welch's ANOVA with Games–Howell post hoc tests.]

**STAT-11** To test whether the dependence of a behavioral measure on median temperature differed between genotypes, ordinary least-squares models were fitted with a genotype by median-temperature interaction term.

**STAT-12** In addition, an additive model was compared with a full interaction model by analysis of variance treating median temperature as a categorical factor, which makes no assumption of linearity.

**STAT-13** Both results are reported.

**STAT-14** The crossover temperature, defined as the median temperature at which turning during warming and during cooling are equal, was estimated from the zero crossing of a linear fit to the difference between them, with confidence intervals obtained by bootstrap stratified by temperature condition (5000 resamples).

**STAT-15** In box plots, the center line shows the median and the box the interquartile range; whiskers extend to the most extreme observation within 1.5 times the interquartile range of the box edges, and all individual animals are shown as points.

**STAT-16** Throughout, * denotes *p* < 0.05, ** *p* < 0.01 and *** *p* < 0.001, and ns indicates *p* ≥ 0.05.

**STAT-17** Analyses were performed in MATLAB (R2025b, MathWorks) and Python [TODO: version] using NumPy, SciPy, pandas and statsmodels [TODO: versions].

---

## DATA — Data and code availability

**DATA-1** [TODO: A statement of the form "available from the corresponding author upon reasonable request" is no longer accepted by many journals, including Science. Deposit the per-animal source data for each figure and the analysis code in a public repository (for example Zenodo, Dryad or GitHub with a DOI) and cite the accession here.]

---

## Appendix A — Constants asserted in the text

Every value below should appear in the code with the same value, or be flagged.
The right-hand column is filled in by the crosswalk, not by hand.

| Claim | Quantity | Value in text | Location in code |
|---|---|---|---|
| BEH-2 | Recording duration | 20 min | |
| BEH-2 | Frame rate | 4 fps | |
| BEH-2 | Animals per recording | 10–15 | |
| BEH-7 | Oscillation period | 60 s | |
| BEH-7 | Oscillation amplitude | ±1 °C | |
| BEH-9 | Midline points | 11 | |
| BEH-11 | Minimum trajectory duration | 5 min | |
| MET-3 | Averaging window half-width | ±3 s | |
| MET-3 | Warming time point | 17 s | |
| MET-3 | Peak time point | 34 s | |
| MET-3 | Cooling time point | 48 s | |
| MET-3 | Trough time point | 4 s | |
| MET-3 | Phase origin | t = 0 at temperature minimum | |
| MET-4 | Warming reference temperature | 30 °C | |
| MET-4 | Cooling reference temperature | 22 °C | |
| MET-5 | Static-phase latency offset | 4 s | |
| MET-8 | Display smoothing | 5-point running mean | |
| OPT-1 | All-*trans*-retinal | 0.5 mM | |
| OPT-2 | Base temperature | 18 °C | |
| OPT-3 | LED wavelength | 650 nm | |
| OPT-3 | Maximum irradiance | 1.5 W m⁻² | |
| IMG-4 | Ramp amplitude | 1 °C | |
| IMG-4 | Ramp rate | 0.1 °C s⁻¹ | |
| IMG-4 | Hold duration | 20 s | |
| IMG-5 | z range | ~50 [TODO] | |
| IMG-9 | Bleaching model | double exponential | |
| IMG-11 | F0 definition | 5th percentile per ROI | |
| CON-1 | EM resolution | 3.8 × 3.8 × 50 nm | |
| CON-6 | Synaptic-partner threshold | 5 synapses | |
| STAT-6 | Bootstrap resamples (CIs) | 20,000, percentile | |
| STAT-14 | Bootstrap resamples (crossover) | 5,000, stratified | |
| STAT-9 | Multiple-comparison correction | Holm–Bonferroni, within family | |
| STAT-15 | Whisker rule | 1.5 × IQR | |

---

## Appendix B — Open gaps

Gaps the repository or the analysis environment can resolve:

| Gap | Claim | What is needed | Likely source |
|---|---|---|---|
| G-1 | MET-4 | Whether 30 °C / 22 °C refer to the oscillation extremes or the median; confirmation that the windows were fixed once and applied unchanged | window-selection script |
| G-2 | IMG-5 | z range units, step size, number of planes, volume rate | acquisition settings / metadata |
| G-3 | IMG-8 | CaImAn version | environment file / lockfile |
| G-4 | IMG-11 | Whether F0 is the 5th percentile of the whole trace or of a pre-stimulus window | ΔF/F routine |
| G-5 | STAT-10 | Confirm Welch's ANOVA + Games–Howell for Fig. 4F | Fig. 4F analysis script |
| G-6 | STAT-17 | Python version; NumPy, SciPy, pandas, statsmodels versions | environment file / lockfile |
| G-7 | BEH-3 | The actual collision-detection and exclusion criterion, which the text does not state | segmentation code |

Gaps that require the authors, not the code:

| Gap | Claim | What is needed |
|---|---|---|
| G-8 | FLY-3 | Missing BDSC numbers for *w*1118 and two transgenic stocks |
| G-9 | FLY-4, BEH-8, BEH-10, CON-1, CON-2, CON-5 | Outstanding citations |
| G-10 | IHC-10 | Supplementary Fig. 2 preparation and imaging method |
| G-11 | CON-8 | Confirm first- vs second-instar wording |
| G-12 | DATA-1 | Repository accession / DOI |
