# Methods — claim-indexed reference

Source: `Lazopulo_etal_2026_with_SI_pg4_stan2.pdf` (Materials and Methods, plus
the quantitative claims in Results and figure legends). Supersedes the version
built from `Lazopulo_etal_2026_with_SI_pg4_stan.docx`; claim IDs carry over
unchanged.

Code verdicts in Appendix A and Section C come from the crosswalk run against
branch `claude/trusting-galileo-e0a5o2` at commit `a02290e`. Claims whose text
changed in this draft are marked; their code rows were not re-checked.

**Rules for automated reconciliation**

- This file is read-only for agents. Do **not** edit a claim to make it agree
  with the code, and do not edit the code to agree with a claim. Record
  disagreements in `docs/methods_code_crosswalk.md` and leave both sides alone.
- Claim IDs are stable. If a claim is split or retired, keep the old ID and
  mark it `[retired]` rather than renumbering.
- Sections `FLY` and `IHC` describe wet-lab procedure and are not verifiable
  against the repository. `MET`, `IMG`, `CON`, `STAT` and `FIG` are where code
  and text must agree numerically.
- **Section C lists the disagreements that are still open in the manuscript.**
  Corrections for most of them sit as unaccepted suggestions in the Methods
  working doc; none has reached this draft.

---

## What changed in this draft

1. **BEH-3 moved.** The collision sentence left the recording paragraph and now
   sits in the MAGAT paragraph, after the midline sentence. Read as placing
   collision handling in the MAGAT stage rather than in the lab's own code,
   which is consistent with the repository containing none.
2. **Two new statistics claims** (STAT-18, STAT-19): minimum detectable
   differences by simulation, and a floor of 71% power for the null results.
3. **Figure legend numbers changed.** FIG-4's two *p* values, and FIG-6 now
   names its test, closing gap G-5.

Nothing else in the Methods changed. Every mismatch in Section C survives from
the previous draft.

---

## FLY — Fly strains

**FLY-1** The standard laboratory strain Canton-S (CS) was used as the wild-type control.

**FLY-2** The strain *w*1118, which provides the genetic background of the transgenic lines, was behaviourally indistinguishable from CS (Fig. S1).

**FLY-3** Stocks used: CS; *w*1118 (BDSC 5905) [Hazelrigg 1984]; *TrpA1*1 (BDSC 36342) [Kwon 2008]; *TrpA1*ins [Hamada 2008] from P. Garrity; *TrpA1(A)*, *(B)*, *(C)*, *(D)* knock-ins, *TrpA1-AD-KO*, *TrpA1-BC-KO*, *TrpA1-E-KO*, *TrpA1(WT)-GAL4*, *TrpA1(A)-GAL4*, *TrpA1(C)-GAL4*, *TrpA1(C)-LexA* from Y. Xiang [Gu 2019]; *TrpA1-AB-KO* (*TrpA1-AB-GAL4*) [Kim 2010] from C. Montell; *LexAop-FLP* from M. Rosbash; *Akh-GAL4* (BDSC 25684); *w;UAS-FRT-stop-FRT-CsChrimson::mVenus*; *w;UAS-FRT-stop-FRT-Kir2.1::GFP* from T. Shirangi [Shirangi 2016]; *UAS-GCaMP7b*; *Ir25a*2 [Benton 2009]; *TrpA1(A)-GAL4;Ir25a*2; *UAS-syt-GCaMP6s*; *MB247-dsRed*; SS01735, SS01996, SS01715 from M. Zlatic; *ChAT-GAL4;UAS-GFP* (BDSC 6793); *Gad1-EGFP* (BDSC 59304); *Vmat-EGFP* (BDSC 60263); *UAS-TrpA1-RNAi* (BDSC 36780).

**FLY-4** All mutant lines are homozygous viable and have been characterized previously in other contexts.

**FLY-5** Stocks were maintained on standard medium (cornmeal, agar, yeast, corn syrup) at approximately 23 °C.

**FLY-6** Adult males and virgin females were placed in collection cages containing grape agar and yeast paste.

**FLY-7** Cages were kept at 23 °C and 60% relative humidity on a 12 h:12 h light:dark cycle and transferred to fresh medium every two days.

**FLY-8** Second-instar larvae, staged by spiracle morphology, were used for all experiments.

---

## BEH — Temperature behavioural assay

**BEH-1** Second-instar larvae were placed on the temperature stage inside a dark enclosure to exclude visual input.

**BEH-2** Ten to fifteen animals were recorded simultaneously for 20 min at 4 frames per second with a CCD camera.

**BEH-3** Occasional collisions between animals were identified and excluded from the analysis. *(Moved in this draft into the MAGAT paragraph, after BEH-9. The repository contains no collision code, so this now reads as a MAGAT step — see G-7.)*

**BEH-4** The stage consisted of a copper block with a 100 × 100 × 4 mm well filled with 2% agar containing 0.1% activated charcoal to increase contrast.

**BEH-5** The stage was heated and cooled by four Peltier devices backed by water blocks, through which antifreeze was circulated and cooled by a benchtop chiller (VWR).

**BEH-6** Peltier output was regulated by a proportional–integral–derivative controller using feedback from thermocouples mounted in the stage.

**BEH-7** Temperature was oscillated sinusoidally with a period of 60 s and an amplitude of ±1 °C about the median temperature.

**BEH-8** Behaviour was analysed with the MAGAT Analyzer software package [Gershow 2012].

**BEH-9** For each larva in each frame, a midline spanning the length of the animal was constructed and segmented into 11 points; the positions of these points in consecutive frames were used to derive speed, direction of motion and head angle.

**BEH-10** Trajectories were then segmented into runs and turns in MATLAB (MathWorks) as described previously [Hernandez-Nunez 2021].

**BEH-11** Only trajectories lasting longer than 5 min were analysed.

---

## MET — Behavioural metrics

**MET-1** Each frame was classified as turning or running. **[mismatch — see C-1]**

**MET-2** For each larva, the recording was folded onto the 60 s period of the temperature oscillation, and each time point within the cycle was assigned the category that occurred most often across cycles. **[mismatch — see C-2]**

**MET-3** For each of the four phases of the cycle, the fraction of time turning was computed as the mean of the binary state over a ±3 s window centred on a fixed time point: warming, 17 s; peak, 34 s; cooling, 48 s; trough, 4 s, with t = 0 at the temperature minimum. *(Time points and phase origin match the code; the window does not — see C-3.)*

**MET-4** The time point for the warming phase was chosen near the peak of the turning response of Canton-S larvae in the T_mid = 31 °C experiment, and that for the cooling phase near the peak of the turning response at T_mid = 23 °C. *(The code holds these as literals; nothing in the repository derives them.)*

**MET-5** For the two static phases, the time points were chosen at the temperature maximum and minimum, with an additional 4 s offset applied to account for the latency of the behavioural response. The same time windows were applied to all experiments.

**MET-6** Change during heating was defined as the difference between the warming and trough values.

**MET-7** Change during cooling was defined as the difference between the cooling and peak values.

**MET-8** For display, the per-larva time series were pooled and the fraction of larvae turning was computed at each time point, then smoothed with a five-point running mean.

**MET-9** Smoothing was applied for display only and not before quantification.

**MET-10** The state term is defined as turning at the peak minus turning at the trough (Fig. 1G). *(Fig. 1 legend. Nothing in the repository computes it — see C-9.)*

---

## OPT — Optogenetic experiments

**OPT-1** Larvae carrying a GAL4 driver together with *UAS-CsChrimson* were reared in complete darkness in cages containing 2% agar and yeast paste supplemented with 0.5 mM all-*trans*-retinal.

**OPT-2** Animals were placed on the temperature stage held at a constant 18 °C and illuminated with modulated red light.

**OPT-3** A custom LED matrix (λ = 650 nm) mounted above the stage provided uniform illumination with a maximum irradiance of 1.5 W m⁻².

**OPT-4** Illumination was modulated sinusoidally with the same period as the thermal stimulus under custom hardware and software control (LabVIEW).

**OPT-5** Behaviour was analysed as for the temperature assay. *(No optogenetics-specific code; how light-cycle alignment was done is not in the repository.)*

---

## IMG — Confocal microscopy and calcium imaging

**IMG-1** Imaging was performed on a spinning-disk confocal system (Nikon Instruments, Andor) with a 40×/1.4 NA oil-immersion objective.

**IMG-2** Second-instar larvae were washed three times in distilled water and partially immobilized under a glass coverslip.

**IMG-3** Larvae were mounted on a copper stage with a steel plate, with temperature regulated by a Peltier device and water cooling as in the behavioural assay.

**IMG-4** Temperature ramps of 1 °C were delivered at 0.1 °C s⁻¹, held for 20 s and returned at the same rate.

**IMG-5** Volumetric imaging was performed by stepping in z with a piezo manipulator over a range of 40 μm with 20 steps at a 100 Hz plane rate, giving 5 volumes per second.

**IMG-6** Volumes were maximum-projected onto a single plane for quantification.

**IMG-7** Motion correction and neuron tracking were performed with custom-built software in MATLAB, and regions of interest were defined from maximum projections. **[incomplete — see C-5]**

**IMG-8** For Fig. 5E,F, motion correction, the correlation image and the regions of interest were generated with CaImAn [Giovannucci 2019] for display; these did not differ from the output of the custom code. **[Fig. 5 has panels A–D only — see C-10. No CaImAn code in the repository — G-3.]**

**IMG-9** Raw traces were corrected for bleaching by fitting a double-exponential decay to the fluorescence of non-responding neurons. **[mismatch — see C-6]**

**IMG-10** Background was subtracted using an area adjacent to the expressing tissue. **[mismatch — see C-7]**

**IMG-11** ΔF/F0 was computed with F0 taken as the 5th percentile of the whole fluorescence trace for each region of interest. **[mismatch — see C-4]**

**IMG-12** Base temperatures used for the 1 °C ramp series were 18, 20, 22, 24, 26 and 28 °C. *(Fig. 4 legend. No bleaching τ is recorded for 20 °C — see C-8.)*

**IMG-13** *(absent from the manuscript)* No calcium metric is defined anywhere in the Methods, although Fig. 4F reports one. The code computes three — see C-11.

---

## IHC — Immunohistochemistry

**IHC-1** Brains of second-instar larvae carrying *TrpA1(C)-Gal4* and *UAS-mCD8::GFP* were dissected and fixed in electron-microscopy-grade 2% formaldehyde in PBS for 1 h.

**IHC-2** Tissues were washed three times for 1 h in PBS with 0.3% Triton X-100 (PBSTX).

**IHC-3** Tissues were blocked in PBSTX with 5% normal goat serum (NGS) for 30 min.

**IHC-4** Preparations were incubated with rotation at 4 °C over two nights in PBSTX with 5% NGS, chicken anti-GFP (Aves Labs, 1:4000) and mouse anti-nc82 (DSHB, 1:40).

**IHC-5** Primary antibody staining was followed by three 20-min washes in PBSTX.

**IHC-6** Tissues were incubated over two further nights at 4 °C in goat anti-chicken Alexa Fluor 488 and goat anti-mouse Alexa Fluor 568 (A-11039 and A-17004, ThermoFisher; 1:800 and 1:500) in PBSTX with 5% NGS.

**IHC-7** Samples were mounted in SlowFade (Invitrogen Molecular Probes).

**IHC-8** Samples were imaged on a Zeiss LSM 900 laser scanning confocal microscope.

**IHC-9** Images were analysed using Arivis (Zeiss) and Fiji.

**IHC-10** [retired] The ChAT / Gad1 / Vmat supplementary preparation is no longer in the figures; the three stocks remain in FLY-3 — see C-12.

---

## CON — Connectomics

**CON-1** LPBTs were identified in a complete central nervous system from a 6-h-old Canton-S × *w*1118 (BDSC 5905) larva acquired by serial-section transmission electron microscopy at 3.8 × 3.8 × 50 nm [Winding 2023].

**CON-2** The wiring diagram was mapped using CATMAID [Saalfeld 2009].

**CON-3** All neurons had been traced previously and synapse counts estimated.

**CON-4** LPBTs were identified by morphological similarity and position among neurons downstream of the dorsal organ cool and warm cells.

**CON-5** The neurons so identified were used to select split-GAL4 drivers from an established collection [Meissner 2025].

**CON-6** A threshold of five synapses was used to define synaptic partners.

**CON-7** The input fractions in Fig. 5C include all synapses identified in the connectome.

**CON-8** The connectome was reconstructed from a first-instar animal whereas all physiological and behavioural experiments used second-instar larvae.

**CON-9** tPN 7 and tPN 4 account for 40% and 20% of input synapses respectively onto LPBT 1 and LPBT 2. *(Fig. 5C legend. No connectomics code in the repository.)*

---

## STAT — Statistics

**STAT-1** Each behavioural experiment was performed independently on at least three separate days and gave consistent results.

**STAT-2** The replication unit throughout is the individual larva, and sample sizes are given in the figures and figure legends. **[mismatch — see C-13]**

**STAT-3** No statistical method was used to predetermine sample size.

**STAT-4** Investigators were not blinded to genotype, but all behavioural segmentation and all calcium-imaging source extraction were performed automatically by software without manual intervention. **[mismatch — see C-14]**

**STAT-5** Because the per-animal measures are bounded proportions with mass at the extremes, normality was not assumed.

**STAT-6** Confidence intervals on means were obtained by nonparametric bootstrap over animals (20,000 resamples, percentile method).

**STAT-7** Comparisons between genotypes at a given median or base temperature used two-sided Mann–Whitney *U* tests, with the rank-biserial correlation *r* reported as an effect size.

**STAT-8** Comparisons of paired measures within the same animal, and tests of a single measure against zero, used Wilcoxon signed-rank tests.

**STAT-9** Where a family of related comparisons was made across temperatures or across genotypes, *p* values were corrected within that family by the Holm–Bonferroni procedure, and corrected values are reported.

**STAT-10** [retired] Superseded: FIG-6 now names the test for the Fig. 4F comparisons. Gap G-5 closed.

**STAT-11** Ordinary least-squares models were fitted with a genotype by median-temperature interaction term.

**STAT-12** An additive model was compared with a full interaction model by analysis of variance treating median temperature as a categorical factor.

**STAT-13** Both results are reported.

**STAT-14** The crossover temperature, the median temperature at which turning during warming and during cooling are equal, was estimated from the zero crossing of a linear fit to the difference between them, with confidence intervals from a bootstrap stratified by temperature condition (5000 resamples).

**STAT-15** In box plots the centre line is the median and the box the interquartile range; whiskers extend to the most extreme observation within 1.5 × IQR of the box edges, and all individual animals are shown as points.

**STAT-16** Throughout, * denotes *p* < 0.05, ** *p* < 0.01 and *** *p* < 0.001, and ns indicates *p* ≥ 0.05.

**STAT-17** Analyses were performed in MATLAB (R2025b, MathWorks) and Python 3.9.12 using NumPy, SciPy, pandas and statsmodels. *(MATLAB version confirmed from the app package. No Python code in the repository — G-6.)*

**STAT-18** *(new in this draft)* To establish what the realized sample sizes could resolve, minimum detectable differences were computed by simulation, using the same test and correction as the corresponding figure (80% power). **[No power-analysis code in the repository — see C-15.]**

**STAT-19** *(new in this draft)* Every behavioural comparison reported as showing no difference had at least 71% power to detect an effect the size of the *TrpA1*1 phenotype. **[Not reproducible from the repository — see C-15.]**

---

## FIG — Quantitative claims in Results and legends

**FIG-1** Warming- and cooling-evoked turning balance near T_mid = 27.4 °C in Canton-S (95% CI 27.0 to 27.9), from linear fits. *(Attributed to Fig. 1C, but the warming-minus-cooling difference is what Fig. 1E/1F show — see G-11.)*

**FIG-2** The difference between *TrpA1* mutants and wild type in warming-evoked turning becomes significant around 25 °C.

**FIG-3** Pooled across genotypes, A-intact gives +0.340 (n = 303 larvae) and A-absent −0.170 (n = 452), p = 7.2 × 10⁻⁴⁰, Mann–Whitney *U*, rank-biserial *r* = +0.57.

**FIG-4** *(changed in this draft)* AB-KO/BC-KO is indistinguishable from CS (p = 0.17); AB-KO/AD-KO differs from CS (p = 1.7 × 10⁻³). Previously 0.056 and 3.5 × 10⁻⁴. The Fig. 2G comparisons are now stated to be Holm–Bonferroni corrected, which accounts for the direction of both shifts; confirm that is the reason.

**FIG-5** RNAi knockdown with *TrpA1(WT)-GAL4*, *TrpA1(A)-GAL4* or *TrpA1(C)-GAL4* abolished the warming increase (all p ≤ 4 × 10⁻⁴ vs Canton-S); *Akh-GAL4* did not (p = 0.54).

**FIG-6** *(changed in this draft)* Fig. 4F: responses differed between genotypes at 18, 26 and 28 °C, but not at 20, 22 or 24 °C, by two-sided Mann–Whitney *U* with Holm–Bonferroni correction across the six base temperatures.

**FIG-7** Fig. S1 sample sizes: *w*1118 n = 36 at T_mid = 24 °C and n = 84 at 29 °C; *TrpA1*ins n = 59 at 24 °C and n = 62 at 29 °C.

**FIG-8** Fig. S3 sample sizes: n = 5, 8 and 5 animals for the three split-GAL4 lines. Fig. S4: n = 5 preparations.

**FIG-9** Presynaptic terminal calcium reached Δf/f = 1.2 at ramp onset and declined to approximately 20% of peak by the end of the plateau.

None of FIG-1 to FIG-9 can be reproduced from the repository: it holds no
statistics, pooling, crossover-fit or sample-size code, and no data.

---

## DATA — Data and code availability

**DATA-1** The data and code used for the manuscript will be made available through public repositories. **[Not sufficient for *Science* — see C-16.]**

---

## Appendix A — Constants, with code locations

Code locations from the crosswalk at commit `a02290e`. `analyze_turns.m` is
`behavior/analyze_turns.m`; `calcium_analysis.m` and
`bleaching_correction_from_files.m` are under `signal_processing/`;
`calcium_imaging.m` under `signal_extraction/`.

| Claim | Quantity | Value in text | Location in code |
|---|---|---|---|
| BEH-2 | Recording duration | 20 min | `analyze_turns.m` 39 (4801 frames), 178–179 |
| BEH-2 | Frame rate | 4 fps | `analyze_turns.m` 40 |
| BEH-2 | Animals per recording | 10–15 | not in code |
| BEH-7 | Oscillation period | 60 s | `analyze_turns.m` 38 (240 frames), 179 |
| BEH-7 | Oscillation amplitude | ±1 °C | not in code |
| BEH-9 | Midline points | 11 | not in repository (MAGAT) |
| BEH-11 | Minimum trajectory duration | 5 min | `analyze_turns.m` 59, 89 (`npts > 1200`) |
| MET-3 | Averaging window half-width | ±3 s | `analyze_turns.m` 396: 11 frames = ±2.75 s — **mismatch** |
| MET-3 | Warming time point | 17 s | `analyze_turns.m` 390 (frame 68) |
| MET-3 | Peak time point | 34 s | `analyze_turns.m` 393 (frame 136) |
| MET-3 | Cooling time point | 48 s | `analyze_turns.m` 391 (frame 192) |
| MET-3 | Trough time point | 4 s | `analyze_turns.m` 395 (frame 16) |
| MET-3 | Phase origin | t = 0 at temperature minimum | `analyze_turns.m` 182–183, 199 |
| MET-4 | Warming window chosen from | T_mid = 31 °C | not in code (literal at 390) |
| MET-4 | Cooling window chosen from | T_mid = 23 °C | not in code (literal at 391) |
| MET-5 | Static-phase latency offset | 4 s | implicit in `analyze_turns.m` 393, 395 |
| MET-8 | Display smoothing | 5-point running mean | `analyze_turns.m` 264–270 |
| OPT-1 | All-*trans*-retinal | 0.5 mM | not in code (wet lab) |
| OPT-2 | Base temperature | 18 °C | not in code |
| OPT-3 | LED wavelength | 650 nm | not in code |
| OPT-3 | Maximum irradiance | 1.5 W m⁻² | not in code |
| IMG-4 | Ramp amplitude | 1 °C | not in code |
| IMG-4 | Ramp rate | 0.1 °C s⁻¹ | implied by `calcium_analysis.m` 368–369 |
| IMG-4 | Hold duration | 20 s | implied by `calcium_analysis.m` 368–369 |
| IMG-5 | z range / steps / plane rate | 40 μm, 20 steps, 100 Hz | 20 planes `calcium_imaging.m` 85–86; 100 Hz from file name 182; 40 μm not in code |
| IMG-5 | Volume rate | 5 volumes s⁻¹ | not in code (frame times from `.h5`) |
| IMG-9 | Bleaching model | double exponential | **mismatch**: single exponential, `bleaching_correction_from_files.m` 93 |
| IMG-11 | F0 definition | 5th percentile, whole trace | **mismatch**: cut ramp segment, `calcium_analysis.m` 280–282 |
| IMG-12 | Ramp base temperatures | 18, 20, 22, 24, 26, 28 °C | **mismatch**: no 20 °C τ, `bleaching_correction_from_files.m` 35 |
| CON-1 | EM resolution | 3.8 × 3.8 × 50 nm | not in repository |
| CON-6 | Synaptic-partner threshold | 5 synapses | not in repository |
| CON-9 | tPN 7 / tPN 4 input fraction | 40% / 20% | not in repository |
| STAT-6 | Bootstrap resamples (CIs) | 20,000, percentile | not in repository |
| STAT-14 | Bootstrap resamples (crossover) | 5,000, stratified | not in repository |
| STAT-9 | Multiple-comparison correction | Holm–Bonferroni | not in repository |
| STAT-15 | Whisker rule | 1.5 × IQR | `boxchart` default: `analyze_turns.m` 359, 436 |
| STAT-18 | Power target | 80% | not in repository |
| STAT-19 | Minimum realized power | 71% | not in repository |
| FIG-1 | Crossover temperature | 27.4 °C (CI 27.0–27.9) | not in repository |
| FIG-3 | Pooled effect | +0.340 (n=303) / −0.170 (n=452) | not in repository |
| FIG-4 | Trans-heterozygote *p* values | 0.17 / 1.7 × 10⁻³ | not in repository |
| FIG-9 | Peak terminal Δf/f | 1.2 | not computed |

---

## Appendix B — Open gaps

Closed: **G-1** (window selection, MET-4/5), **G-2** (piezo, IMG-5), **G-4**
(F0 window — stated, though it disagrees with the code: C-4), **G-5** (Fig. 4F
test, now in FIG-6), plus the stock-list citations and BDSC numbers.

| Gap | Claim | What is needed | Source |
|---|---|---|---|
| G-3 | IMG-8 | CaImAn version | not resolvable from the repository |
| G-6 | STAT-17 | NumPy, SciPy, pandas, statsmodels versions | not resolvable; no Python in the repository |
| G-7 | BEH-3 | The collision criterion. Now attributed to MAGAT, so it may belong in a MAGAT citation rather than here | MAGAT, not this repository |
| G-11 | FIG-1 | Whether the crossover fit is over Fig. 1C phase means or the Fig. 1E/1F contrasts | no crossover script exists |
| G-13 | STAT-18, STAT-19 | The simulation that produced the power figures | not in the repository |

---

## Section C — Text ↔ code disagreements still open

Each survives into this draft. Corrections for C-1 to C-7, C-13 and C-14 are
waiting as unaccepted suggestions in the Methods working doc.

| ID | Claim | What the text says | What the code does | Fix on which side |
|---|---|---|---|---|
| C-1 | MET-1 | Two states: turning or running | Three states; a reorientation with no head swing is a pause. Binarized only at quantification | text |
| C-2 | MET-2 | The most frequent category across cycles | The mean across cycles. Also: first cycle skipped, at most 8 used, tracks under 3 cycles dropped | text |
| C-3 | MET-3 | ±3 s window | ±11 frames = ±2.75 s (`analyze_turns.m` 396) | either — a one-character code change gives a round ±3 s |
| C-4 | IMG-11 | 5th percentile of the whole trace | 5th percentile of each cut ramp segment, 15 s before to 15 s after | text |
| C-5 | IMG-7 | "Motion correction and neuron tracking" | Hand-drawn circular ROIs re-centred by blob tracking; no registration beyond a fixed red-to-green warp; signal = brightest 10% of ROI pixels | text |
| C-6 | IMG-9 | Double-exponential fit | Single exponential with a τ typed in per base temperature (336, 240, 217, 195, 168 s) | text |
| C-7 | IMG-10 | Area adjacent to the expressing tissue | A reference image scaled by a fixed 20 × 21 px patch of frame 1 | text |
| C-8 | IMG-12 | Ramps from 20 °C included | No τ recorded for 20 °C | authors |
| C-9 | MET-10 | State term shown in Fig. 1G | Peak and trough computed but never subtracted; neither saved (both saves commented out) | code |
| C-10 | IMG-8 | "Fig. 5E,F" | Fig. 5 has panels A–D; correlation images are in Fig. S4 | text |
| C-11 | IMG-13 | No calcium metric defined | Three computed: heating (mean 25–30 s − mean 10–15 s), plateau (start − end), cooling (max − min over 40–60 s) | text — add them |
| C-12 | FLY-3 | Three reporter stocks listed | No figure uses them | authors |
| C-13 | STAT-2 | Replication unit is the larva | One value per MAGAT track; a broken track contributes more than one point. Calcium: one neuron per file | text, unless tracks are stitched upstream |
| C-14 | STAT-4 | Calcium extraction automatic, no manual intervention | Hand-drawn ROIs, click-corrected positions, manual neuron and ramp-window selection, manual τ | text |
| C-15 | STAT-18, STAT-19 | Power computed by simulation | No power-analysis code or data in the repository | code — the script needs committing |
| C-16 | DATA-1 | "will be made available" | — | authors: deposit and cite a DOI |

Two further code issues, affecting no claim:

- An undocumented second behavioural measure runs before the fixed-time-point
  section and writes its own box plot and `.txt` output.
- Both behavioural sections save `workspace.mat` to the same path, so the
  second overwrites the first.
