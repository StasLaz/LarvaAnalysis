# Methods — claim-indexed reference

Source: `Lazopulo_etal_2026_with_SI_pg4_stan.docx` (Materials and Methods, plus
the quantitative claims in Results and figure legends). Supersedes the version
built from `Methods_and_Statistics.docx`; claim IDs are carried over unchanged.

This file is the **claim-of-record** for the manuscript Methods.

**Rules for automated reconciliation**

- This file is read-only for agents. Do **not** edit a claim to make it agree
  with the code, and do not edit the code to agree with a claim. Record
  disagreements in `docs/methods_code_crosswalk.md` and leave both sides alone.
- Claim IDs are stable. If a claim is split or retired, keep the old ID and
  mark it `[retired]` rather than renumbering.
- `[TODO: …]` marks an unresolved gap. See "Open gaps" at the end.
- Sections `FLY` and `IHC` describe wet-lab procedure and are generally not
  verifiable against the repository. `MET`, `IMG`, `CON`, `STAT` and `FIG` are
  where code and text must agree numerically.
- `FIG` holds numbers asserted in Results and figure legends rather than in
  Methods. These are outputs, so the code must reproduce them exactly.

---

## FLY — Fly strains

**FLY-1** The standard laboratory strain Canton-S (CS) was used as the wild-type control.

**FLY-2** The strain *w*1118, which provides the genetic background of the transgenic lines, was behaviourally indistinguishable from CS (Fig. S1).

**FLY-3** Stocks used: CS; *w*1118 (BDSC 5905) [Hazelrigg et al. 1984]; *TrpA1*1 (BDSC 36342) [Kwon et al. 2008]; *TrpA1*ins [Hamada et al. 2008] from P. Garrity; *TrpA1(A)* (*TrpA1-A-KI*), *TrpA1(B)* (*TrpA1-B-KI*), *TrpA1(C)* (*TrpA1-C-KI*), *TrpA1(D)* (*TrpA1-D-KI*), *TrpA1-AD-KO*, *TrpA1-BC-KO*, *TrpA1-E-KO*, *TrpA1(WT)-GAL4* (*TrpA1-WT-KI-T2A-GAL4*), *TrpA1(A)-GAL4* (*TrpA1-A-KI-T2A-GAL4*), *TrpA1(C)-GAL4* (*TrpA1-C-KI-T2A-GAL4*) and *TrpA1(C)-LexA* (*TrpA1-C-KI-T2A-LexA*) from Y. Xiang [Gu et al. 2019]; *TrpA1-AB-KO* (*TrpA1-AB-GAL4*) [Kim et al. 2010] from C. Montell; *LexAop-FLP* from M. Rosbash; *Akh-GAL4* (BDSC 25684); *w;UAS-FRT-stop-FRT-CsChrimson::mVenus*; *w;UAS-FRT-stop-FRT-Kir2.1::GFP* from T. Shirangi [Shirangi et al. 2016]; *UAS-GCaMP7b*; *Ir25a*2 [Benton et al. 2009]; *TrpA1(A)-GAL4;Ir25a*2; *UAS-syt-GCaMP6s*; *MB247-dsRed*; *R24E06-AD;R14E06-DBD* (SS01735), *R24E06-AD;VT045565-DBD* (SS01996), *R14E06-AD;R24E06-DBD* (SS01715) from M. Zlatic; *ChAT-GAL4;UAS-GFP* (BDSC 6793); *Gad1-EGFP* (BDSC 59304); *Vmat-EGFP* (BDSC 60263); *UAS-TrpA1-RNAi* (BDSC 36780).

**FLY-4** All mutant lines are homozygous viable and have been characterized previously in other contexts.

**FLY-5** Stocks were maintained on standard medium (cornmeal, agar, yeast, corn syrup) at room temperature (approximately 23 °C).

**FLY-6** For experiments, adult males and virgin females of the relevant genotypes were placed in collection cages containing grape agar and yeast paste.

**FLY-7** Cages were kept at 23 °C and 60% relative humidity on a 12 h:12 h light:dark cycle and transferred to fresh medium every two days.

**FLY-8** Second-instar larvae, staged by spiracle morphology, were used for all experiments.

---

## BEH — Temperature behavioural assay

**BEH-1** Second-instar larvae were placed on the temperature stage inside a dark enclosure to exclude visual input.

**BEH-2** Ten to fifteen animals were recorded simultaneously for 20 min at 4 frames per second with a CCD camera.

**BEH-3** Occasional collisions between animals were identified and excluded from the analysis. [TODO: the criterion is not stated — see G-7]

**BEH-4** The stage consisted of a copper block with a 100 × 100 × 4 mm well filled with 2% agar containing 0.1% activated charcoal to increase contrast.

**BEH-5** The stage was heated and cooled by four Peltier devices backed by water blocks, through which antifreeze was circulated and cooled by a benchtop chiller (VWR).

**BEH-6** Peltier output was regulated by a proportional–integral–derivative controller using feedback from thermocouples mounted in the stage.

**BEH-7** Temperature was oscillated sinusoidally with a period of 60 s and an amplitude of ±1 °C about the median temperature.

**BEH-8** Behaviour was analysed with the MAGAT Analyzer software package [Gershow et al. 2012].

**BEH-9** For each larva in each frame, a midline spanning the length of the animal was constructed and segmented into 11 points; the positions of these points in consecutive frames were used to derive speed, direction of motion and head angle.

**BEH-10** Trajectories were then segmented into runs and turns in MATLAB (MathWorks) as described previously [Hernandez-Nunez et al. 2021].

**BEH-11** Only trajectories lasting longer than 5 min were analysed.

---

## MET — Behavioural metrics

**MET-1** Each frame was classified as turning or running.

**MET-2** For each larva, the recording was folded onto the 60 s period of the temperature oscillation, and each time point within the cycle was assigned the category that occurred most often across cycles.

**MET-3** For each of the four phases of the cycle, the fraction of time turning was computed as the mean of the binary state over a ±3 s window centred on a fixed time point: warming, 17 s; peak, 34 s; cooling, 48 s; trough, 4 s, with t = 0 at the temperature minimum.

**MET-4** The time point for the warming phase was chosen near the peak of the turning response of Canton-S larvae in the T_mid = 31 °C experiment, and that for the cooling phase near the peak of the turning response at T_mid = 23 °C. *(Changed from the previous draft, which gave 30 °C and 22 °C and did not say whether these were median or extreme temperatures. The crosswalk must be re-run against this claim.)*

**MET-5** For the two static phases, the time points were chosen at the temperature maximum and minimum, with an additional 4 s offset applied to account for the latency of the behavioural response. The same time windows were applied to all experiments.

**MET-6** Change during heating was defined as the difference between the warming and trough values.

**MET-7** Change during cooling was defined as the difference between the cooling and peak values.

**MET-8** For display, the per-larva time series were pooled and the fraction of larvae turning was computed at each time point, then smoothed with a five-point running mean.

**MET-9** Smoothing was applied for display only and not before quantification.

**MET-10** The state term is defined as turning at the peak minus turning at the trough (Fig. 1G). *(Asserted in the Fig. 1 legend, not in Methods.)*

---

## OPT — Optogenetic experiments

**OPT-1** Larvae carrying a GAL4 driver together with *UAS-CsChrimson* were reared in complete darkness in cages containing 2% agar and yeast paste supplemented with 0.5 mM all-*trans*-retinal.

**OPT-2** For experiments, animals were placed on the temperature stage held at a constant 18 °C and illuminated with modulated red light.

**OPT-3** A custom LED matrix (λ = 650 nm) mounted above the stage provided uniform illumination with a maximum irradiance of 1.5 W m⁻².

**OPT-4** Illumination was modulated sinusoidally with the same period as the thermal stimulus under custom hardware and software control (LabVIEW).

**OPT-5** Behaviour was analysed as for the temperature assay.

---

## IMG — Confocal microscopy and calcium imaging

**IMG-1** Imaging was performed on a spinning-disk confocal system (Nikon Instruments, Andor) with a 40×/1.4 NA oil-immersion objective.

**IMG-2** For calcium imaging, second-instar larvae were washed three times in distilled water and partially immobilized under a glass coverslip.

**IMG-3** Larvae were mounted on a copper stage with a steel plate, and temperature was regulated by a Peltier device with water cooling as in the behavioural assay.

**IMG-4** Temperature ramps of 1 °C were delivered at 0.1 °C s⁻¹, held for 20 s and returned at the same rate.

**IMG-5** Volumetric imaging was performed by stepping in z with a piezo manipulator over a range of 40 μm with 20 steps at a 100 Hz plane rate, giving 5 volumes per second. *(Resolved in this draft; 20 planes × 5 volumes s⁻¹ = 100 planes s⁻¹, internally consistent. Implied z step 2 μm.)*

**IMG-6** Volumes were maximum-projected onto a single plane for quantification.

**IMG-7** Motion correction and neuron tracking were performed with custom-built software in MATLAB, and regions of interest were defined from maximum projections.

**IMG-8** For Fig. 5E,F, motion correction, the correlation image and the regions of interest were generated with CaImAn [Giovannucci et al. 2019] for display; these did not differ from the output of the custom code. [TODO: Fig. 5 has panels A–D only; the correlation images appear in Fig. S4 — see G-8. CaImAn version still unstated — see G-3.]

**IMG-9** Raw traces were corrected for bleaching by fitting a double-exponential decay to the fluorescence of non-responding neurons.

**IMG-10** Background was subtracted using an area adjacent to the expressing tissue.

**IMG-11** ΔF/F0 was computed with F0 taken as the 5th percentile of the whole fluorescence trace for each region of interest. *(Resolved in this draft: whole trace, not a pre-stimulus window.)*

**IMG-12** Base temperatures used for the 1 °C ramp series were 18, 20, 22, 24, 26 and 28 °C. *(Asserted in the Fig. 4 legend.)*

---

## IHC — Immunohistochemistry

**IHC-1** For labelling LPBTs, brains of second-instar larvae carrying *TrpA1(C)-Gal4* and *UAS-mCD8::GFP* were dissected and fixed in electron-microscopy-grade 2% formaldehyde in phosphate-buffered saline (PBS) for 1 h.

**IHC-2** Tissues were washed three times for 1 h in PBS with 0.3% Triton X-100 (PBSTX).

**IHC-3** Tissues were blocked in PBSTX with 5% normal goat serum (NGS) for 30 min.

**IHC-4** Preparations were incubated with rotation at 4 °C over two nights in PBSTX containing 5% NGS, chicken anti-GFP (Aves Labs, 1:4000) and mouse anti-nc82 (Developmental Studies Hybridoma Bank, 1:40).

**IHC-5** Primary antibody staining was followed by three 20-min washes in PBSTX.

**IHC-6** Tissues were then incubated in goat anti-chicken Alexa Fluor 488 and goat anti-mouse Alexa Fluor 568 secondary antibodies (A-11039 and A-17004, ThermoFisher Scientific; 1:800 and 1:500 respectively) in PBSTX with 5% NGS at 4 °C over two nights.

**IHC-7** Samples were mounted in SlowFade (Invitrogen Molecular Probes).

**IHC-8** Samples were imaged on a Zeiss LSM 900 laser scanning confocal microscope.

**IHC-9** Images were analysed using Arivis (Zeiss) and Fiji.

**IHC-10** [retired] The supplementary preparation using ChAT, Gad1 or Vmat reporters no longer appears in the figures. The three reporter stocks remain in FLY-3 — see G-9.

---

## CON — Connectomics

**CON-1** LPBTs were identified in a complete central nervous system from a 6-h-old Canton-S × *w*1118 (BDSC 5905) larva acquired by serial-section transmission electron microscopy at a resolution of 3.8 × 3.8 × 50 nm [Winding et al. 2023].

**CON-2** The wiring diagram was mapped using CATMAID [Saalfeld et al. 2009].

**CON-3** All neurons had been traced previously and synapse counts estimated.

**CON-4** LPBTs were identified by morphological similarity and position among neurons downstream of the dorsal organ cool and warm cells.

**CON-5** The neurons so identified were used to select split-GAL4 drivers from an established collection [Meissner et al. 2025].

**CON-6** A threshold of five synapses was used to define synaptic partners.

**CON-7** The input fractions in Fig. 5C include all synapses identified in the connectome.

**CON-8** The connectome was reconstructed from a first-instar animal whereas all physiological and behavioural experiments used second-instar larvae.

**CON-9** Thermosensory projection neurons tPN 7 and tPN 4 account for 40% and 20% of input synapses respectively onto LPBT 1 and LPBT 2. *(Fig. 5C legend; check against the connectome query in code.)*

---

## STAT — Statistics

**STAT-1** Each behavioural experiment was performed independently on at least three separate days and gave consistent results.

**STAT-2** The replication unit throughout is the individual larva, and sample sizes are given in the figures and figure legends.

**STAT-3** No statistical method was used to predetermine sample size.

**STAT-4** Investigators were not blinded to genotype, but all behavioural segmentation and all calcium-imaging source extraction were performed automatically by software without manual intervention.

**STAT-5** Because the per-animal measures are bounded proportions with mass at the extremes, normality was not assumed.

**STAT-6** Confidence intervals on means were obtained by nonparametric bootstrap over animals (20,000 resamples, percentile method).

**STAT-7** Comparisons between genotypes at a given median or base temperature used two-sided Mann–Whitney *U* tests, with the rank-biserial correlation *r* reported as an effect size.

**STAT-8** Comparisons of paired measures within the same animal, and tests of a single measure against zero, used Wilcoxon signed-rank tests.

**STAT-9** Where a family of related comparisons was made across temperatures or across genotypes, *p* values were corrected within that family by the Holm–Bonferroni procedure, and corrected values are reported.

**STAT-10** [retired] The previous draft flagged the Fig. 4F test as unstated. The Methods still name no test for the calcium-imaging comparisons, and the Fig. 4F legend names none either — see G-5.

**STAT-11** To test whether the dependence of a behavioural measure on median temperature differed between genotypes, ordinary least-squares models were fitted with a genotype by median-temperature interaction term.

**STAT-12** In addition, an additive model was compared with a full interaction model by analysis of variance treating median temperature as a categorical factor, which makes no assumption of linearity.

**STAT-13** Both results are reported.

**STAT-14** The crossover temperature, defined as the median temperature at which turning during warming and during cooling are equal, was estimated from the zero crossing of a linear fit to the difference between them, with confidence intervals obtained by bootstrap stratified by temperature condition (5000 resamples).

**STAT-15** In box plots, the centre line shows the median and the box the interquartile range; whiskers extend to the most extreme observation within 1.5 times the interquartile range of the box edges, and all individual animals are shown as points.

**STAT-16** Throughout, * denotes *p* < 0.05, ** *p* < 0.01 and *** *p* < 0.001, and ns indicates *p* ≥ 0.05.

**STAT-17** Analyses were performed in MATLAB (R2025b, MathWorks) and Python (3.9.12) using NumPy, SciPy, pandas and statsmodels. [TODO: package versions — see G-6]

---

## FIG — Quantitative claims in Results and legends

These are results, not methods. Every one must fall out of the code exactly.

**FIG-1** Warming- and cooling-evoked turning balance near T_mid = 27.4 °C in Canton-S (95% CI 27.0 to 27.9), from linear fits. *(Stated in both Results and the Fig. 1 legend; the legend attributes the fit to Fig. 1C, Results to the same fit — confirm which contrast the fit is taken over, since Fig. 1E is the warming contrast.)*

**FIG-2** The difference between *TrpA1* mutants and wild type in warming-evoked turning becomes significant around 25 °C.

**FIG-3** Pooled across genotypes, A intact gives +0.340 (n = 303 larvae) and A absent −0.170 (n = 452), p = 7.2 × 10⁻⁴⁰, Mann–Whitney *U*, rank-biserial *r* = +0.57.

**FIG-4** *AB*-KO/*BC*-KO is indistinguishable from CS (p = 0.056); *AB*-KO/*AD*-KO differs from CS (p = 3.5 × 10⁻⁴).

**FIG-5** RNAi knockdown with *TrpA1(WT)-GAL4*, *TrpA1(A)-GAL4* or *TrpA1(C)-GAL4* abolished the warming increase (all p ≤ 4 × 10⁻⁴ vs Canton-S); *Akh-GAL4* did not (p = 0.54).

**FIG-6** Fig. 4F: responses differed between genotypes at 18, 26 and 28 °C, but not at 20, 22 or 24 °C.

**FIG-7** Fig. S1 sample sizes: *w*1118 n = 36 at T_mid = 24 °C and n = 84 at 29 °C; *TrpA1*ins n = 59 at 24 °C and n = 62 at 29 °C.

**FIG-8** Fig. S3 sample sizes: n = 5, 8 and 5 animals for the three split-GAL4 lines. Fig. S4: n = 5 preparations.

**FIG-9** Presynaptic terminal calcium reached Δf/f = 1.2 at ramp onset and declined to approximately 20% of peak by the end of the plateau.

---

## DATA — Data and code availability

**DATA-1** The data and code used for the manuscript will be made available through public repositories. [TODO: no accession or DOI yet — see G-10]

---

## Appendix A — Constants asserted in the text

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
| MET-4 | Warming window chosen from | T_mid = 31 °C | |
| MET-4 | Cooling window chosen from | T_mid = 23 °C | |
| MET-5 | Static-phase latency offset | 4 s | |
| MET-8 | Display smoothing | 5-point running mean | |
| OPT-1 | All-*trans*-retinal | 0.5 mM | |
| OPT-2 | Base temperature | 18 °C | |
| OPT-3 | LED wavelength | 650 nm | |
| OPT-3 | Maximum irradiance | 1.5 W m⁻² | |
| IMG-4 | Ramp amplitude | 1 °C | |
| IMG-4 | Ramp rate | 0.1 °C s⁻¹ | |
| IMG-4 | Hold duration | 20 s | |
| IMG-5 | z range / steps / plane rate | 40 μm, 20 steps, 100 Hz | |
| IMG-5 | Volume rate | 5 volumes s⁻¹ | |
| IMG-9 | Bleaching model | double exponential | |
| IMG-11 | F0 definition | 5th percentile, whole trace | |
| IMG-12 | Ramp base temperatures | 18, 20, 22, 24, 26, 28 °C | |
| CON-1 | EM resolution | 3.8 × 3.8 × 50 nm | |
| CON-6 | Synaptic-partner threshold | 5 synapses | |
| CON-9 | tPN 7 / tPN 4 input fraction | 40% / 20% | |
| STAT-6 | Bootstrap resamples (CIs) | 20,000, percentile | |
| STAT-14 | Bootstrap resamples (crossover) | 5,000, stratified | |
| STAT-9 | Multiple-comparison correction | Holm–Bonferroni, within family | |
| STAT-15 | Whisker rule | 1.5 × IQR | |
| FIG-1 | Crossover temperature | 27.4 °C (95% CI 27.0–27.9) | |
| FIG-3 | Pooled effect, A intact / absent | +0.340 (n=303) / −0.170 (n=452) | |
| FIG-3 | Pooled p, rank-biserial r | 7.2 × 10⁻⁴⁰, r = +0.57 | |
| FIG-9 | Peak terminal Δf/f | 1.2 | |

---

## Appendix B — Open gaps

Closed since the previous version: **G-1** (window selection, now MET-4/MET-5),
**G-2** (piezo geometry, now IMG-5), **G-4** (F0 window, now IMG-11),
**G-8 old** (missing BDSC numbers), **G-9 old** (stock-list citations, all six
now cited in FLY-3).

Gaps the repository or the analysis environment can resolve:

| Gap | Claim | What is needed | Likely source |
|---|---|---|---|
| G-3 | IMG-8 | CaImAn version | environment file / lockfile |
| G-5 | STAT-10, FIG-6 | Which test produces the Fig. 4F genotype comparisons — Methods and legend both omit it | Fig. 4F analysis script |
| G-6 | STAT-17 | NumPy, SciPy, pandas, statsmodels versions (Python itself is now given as 3.9.12) | environment file / lockfile |
| G-7 | BEH-3 | The collision-detection and exclusion criterion, which the text does not state | segmentation code |
| G-11 | FIG-1 | Whether the 27.4 °C crossover is fit over the Fig. 1C phase means or the Fig. 1E/1F contrasts | crossover script |

Gaps that require the authors, not the code:

| Gap | Claim | What is needed |
|---|---|---|
| G-8 | IMG-8 | "Fig. 5E,F" has no panels E or F; the correlation images are in Fig. S4. Fix the cross-reference |
| G-9 | FLY-3, IHC-10 | *ChAT-GAL4;UAS-GFP*, *Gad1-EGFP* and *Vmat-EGFP* are listed but no figure or method now uses them. Either restore the experiment or cut the stocks |
| G-10 | DATA-1 | Repository accession / DOI; "will be made available" is not sufficient for Science |
| G-12 | CON-8 | Confirm first- vs second-instar wording |
