
# EEG Analysis Pipeline (MATLAB)

A compact MATLAB toolkit for end‑to‑end EEG processing, segmentation, visualization, and reporting.  
This README is generated directly from the repository archive and documents the available functions and a suggested workflow.

> **Note**: The repository contents were provided as a compressed archive; file names are listed below. If some details differ in your local copy, adjust accordingly.

## Repository Contents

```
func_inputChanloc.m
channelInfo.mat
func_topoPlotFreq.m
func_topogVideo.m
func_interpolate.m
func_P300_plot.m
func_markBadChans.m
func_topoPlotMv.m
func_cognitiveOverallSheet.m
func_cognitiveSecondsSheet.m
func_psdSecondsSheets.m
func_psdSeconds.m
func_P300_sheet.m
func_segmentation_sheet_group.m
func_loadData.m
func_segmentation_sheet.m
func_segmentation.m
```

## Features at a Glance
- **Data I/O**: Load recordings and channel metadata.
- **Preprocessing**: Bad channel marking, interpolation.
- **Segmentation**: Epoching by conditions/time windows; group and per‑subject variants.
- **Spectral Analysis**: Power spectral density (per‑second and summary sheets).
- **ERP**: P300 plotting and reporting.
- **Topography**: Static topomaps (µV, frequency bands) and animated topography videos.
- **Reporting**: Auto‑generated Excel‑style “sheets” summarizing cognitive and PSD metrics.

## Quick Start

1. **Clone / Extract**
   ```bash
   git clone <this-repo-url>
   # or extract the provided archive next to your MATLAB project
   ```

2. **Start MATLAB & Add Path**
   ```matlab
   repoDir = 'path/to/eeg_analysis_pipeline';
   addpath(genpath(repoDir));
   ```

3. **Dependencies**
   - MATLAB R20xx+
   - Recommended: EEGLAB (for channel locations and common EEG utilities)
   - A channel locations file is included: `channelInfo.mat` (see *Channel Locations* below).

4. **Minimal Example** (adapt to your filenames/variables)
   ```matlab
   % 1) Load recording(s)
   data = func_loadData('path/to/eeg_file.ext'); % adjust to your loader’s expected input

   % 2) Provide/verify channel locations
   chanlocs = func_inputChanloc('channelInfo.mat'); % or your own .mat/.ced

   % 3) Mark and fix channels
   badIdx = func_markBadChans(data, chanlocs);
   data   = func_interpolate(data, chanlocs, badIdx);

   % 4) Segment
   epochs = func_segmentation(data, 'timewin', [-0.2 0.8], 'conds', {{'A','B'}});

   % 5) Spectral / ERP
   psd   = func_psdSeconds(epochs, 'fs', 250, 'bands', {{'theta',[4 7]},{'alpha',[8 12]}});
   func_P300_plot(epochs, 'chan', 'Pz', 'twin', [0 600]);

   % 6) Topography
   func_topoPlotMv(epochs, 300);           % µV topomap at 300 ms
   func_topoPlotFreq(data, 'alpha');       % band topomap
   func_topogVideo(epochs, 'twin', [0 600],'fps',20); % animated topo

   % 7) Reporting (Excel-like sheets)
   func_psdSecondsSheets(psd, 'out','reports/psd_seconds.xlsx');
   func_P300_sheet(epochs, 'out','reports/p300.xlsx');
   func_cognitiveSecondsSheet(epochs, 'out','reports/cognitive_sec.xlsx');
   func_cognitiveOverallSheet(epochs, 'out','reports/cognitive_overall.xlsx');
   func_segmentation_sheet(epochs, 'out','reports/segmentation.xlsx');
   func_segmentation_sheet_group({epochs}, 'out','reports/segmentation_group.xlsx'); % across subjects
   ```

## Function Index

### Data & Channels
- **`func_loadData.m`** — Load EEG data from file(s). Define the expected formats (e.g., EDF/SET) in the function or wrap EEGLAB I/O.
- **`func_inputChanloc.m`** — Load or set channel location structures (e.g., from `channelInfo.mat`, `.ced`, `.locs`).  
- **`channelInfo.mat`** — Channel metadata bundle (labels/XYZ/etc.).

### Preprocessing
- **`func_markBadChans.m`** — Detect or manually flag noisy/flat channels; returns indices/labels.
- **`func_interpolate.m`** — Interpolate bad channels using the head‑model topology; requires valid `chanlocs`.

### Segmentation & Sheets
- **`func_segmentation.m`** — Epoch continuous data into trials by events/time windows.
- **`func_segmentation_sheet.m`** — Export per‑subject segmentation summary (counts, rejection rates, etc.).
- **`func_segmentation_sheet_group.m`** — Aggregate segmentation stats across subjects.

### Spectral Analysis & Reports
- **`func_psdSeconds.m`** — Compute PSD on a per‑second basis or defined windows.
- **`func_psdSecondsSheets.m`** — Export PSD summaries to spreadsheet(s) for QA/analysis.

### ERP (P300) & Reports
- **`func_P300_plot.m`** — Plot P300 waveforms by channel/condition/time window.
- **`func_P300_sheet.m`** — Export P300 metrics (e.g., peak amplitude/latency) to a sheet.

### Cognition‑Oriented Reports
- **`func_cognitiveSecondsSheet.m`** — Per‑second cognitive metrics (define in code: e.g., vigilance, workload proxies).
- **`func_cognitiveOverallSheet.m`** — Overall cognitive summary per recording/condition.

### Topography & Visualization
- **`func_topoPlotMv.m`** — Static topomap in microvolts at a given latency or average window.
- **`func_topoPlotFreq.m`** — Frequency‑band topomap (e.g., theta/alpha/beta).
- **`func_topogVideo.m`** — Animated topography over time; export as .avi/.mp4 as implemented.

## Data Expectations

- **Input**: multi‑channel EEG (Fs, channel labels) and events/markers if epoching by condition.
- **Channel locations**: use the provided `channelInfo.mat` or your own file. Ensure labels match data channels.
- **Outputs**: figures (`.fig`/`.png`), videos (`.avi`/`.mp4`), and spreadsheet reports (`.xlsx`/`.csv`) depending on function arguments.

## Suggested Workflow

1. **Load & Label** → `func_loadData`, `func_inputChanloc`  
2. **QA & Repair** → `func_markBadChans`, `func_interpolate`  
3. **Epoch** → `func_segmentation` (+ per‑subject / group sheets)  
4. **Analyze** → `func_psdSeconds`, `func_P300_plot` (+ export sheets)  
5. **Visualize** → `func_topoPlotMv`, `func_topoPlotFreq`, `func_topogVideo`  
6. **Report** → `*_sheet.m` utilities to generate deliverables

## Folder Structure (recommended)

```
eeg_analysis_pipeline/
├─ data/                % raw EEG files (not tracked)
├─ chanlocs/            % channel location files (e.g., channelInfo.mat)
├─ scripts/             % your study-specific runners
├─ reports/             % exported sheets and summaries
├─ figures/             % plots/topomaps
├─ videos/              % animated topography exports
└─ src/                 % the functions from this repo (added to path)
```

## Reproducibility Tips
- Fix a MATLAB version and EEGLAB snapshot in your project notes.
- Save RNG state before bootstrap/ICA steps (`rng(42,'twister')`).
- Persist preprocessing decisions (bad channel lists, filter params) alongside reports.
- Log all function inputs/outputs (e.g., `diary` or a custom logger).

## Contributing
1. Open an issue describing the change.
2. Create a feature branch.
3. Add tests or a minimal script showing correct behavior.
4. Submit a PR with before/after plots or tables when relevant.

## License
Add your chosen license (e.g., MIT) in `LICENSE`.

## Citation
If this toolkit supports a publication, add the citation here. Otherwise, cite the repository:

```
Your Name (20XX). EEG Analysis Pipeline (MATLAB). GitHub repository.
```

---

_Last updated: 2025-11-01_
