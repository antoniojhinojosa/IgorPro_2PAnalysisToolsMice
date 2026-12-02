# Igor Pro analysis of locomotion and visual adaptation

This repository contains Igor Pro procedures for analysing two-photon calcium imaging and treadmill recordings from mouse primary visual cortex in [*The locomoting state selectively amplifies activity of sensitizing neurons in primary visual cortex*](https://doi.org/10.7554/eLife.110088) (Hinojosa et al., eLife). The workflow groups visual stimulus trials by behavioural state and optogenetic condition, then calculates response measures for each region of interest (ROI).

## Run the analysis

1. Open the core Igor Pro procedures listed below.
2. In the Igor data folder for the recording, load the per-field-of-view calcium traces (`QA_Nor_oriN`) and locomotion traces (`Loco_oriN`). Here, `N` is the field-of-view number. `LoadingSuite2P()` in [`LoadingImagesSuite2P.ipf`](LoadingImagesSuite2P.ipf) can prepare these waves from registered ScanImage TIFFs, Suite2p ROI masks (`Suite2P_out.mat`), and the channel 3 locomotion TIFFs. Set `pathroot` in the loader to the recording directory. The loader uses `AutoLoadScanImage` from the **Sarfia** package for Igor Pro.
3. Make the stimulus waveform and trial timing available as `timewave_ori` and `timex_ori`, or as `timewave_oriN` and `timex_oriN` when using per-field timing. Load the `ExpConditions` wave with LED intensity, stimulus size, and contrast for each field of view.
4. Run `AnalysisHabituation()` from the Igor command line. The procedure finds fields of view by their `QA_Nor_oriN` waves. The supplied configuration expects interleaved control and light-on trials, shared stimulus timing, and a 10-second stimulus.

## Core Igor procedures

| File | Role |
| --- | --- |
| [`AHLoadingImagesVIPSST.ipf`](AHLoadingImagesVIPSST.ipf) | Runs `AnalysisHabituation()` and saves the outputs for each field of view. |
| [`20210929_RemoveOpto.ipf`](20210929_RemoveOpto.ipf) | Uses `removeOpto2()` to make control-only copies of the calcium and stimulus waves for responsivity classification. |
| [`AH_SortLocoTrials.ipf`](AH_SortLocoTrials.ipf) | Uses `SortLocoTrialsTreadmill()` to group trials by treadmill speed and keep control and light-on trials separate. |
| [`AH_FilterResponsiveCellsSD.ipf`](AH_FilterResponsiveCellsSD.ipf) | Classifies responsivity by correlation with the stimulus, computes condition-specific trial averages, and calculates response amplitude, adaptation index, and speed summaries. |
| [`Ch2_V1.ipf`](Ch2_V1.ipf) | Identifies stimulus onset and offset from the stimulus waveform using `times()`. |

To use the Suite2p loader, also open [`LoadingImagesSuite2P.ipf`](LoadingImagesSuite2P.ipf), [`LL_DFF0_V1.ipf`](LL_DFF0_V1.ipf) for ROI trace extraction and ΔF/F₀ calculation, and [`AverageScanimageChannel.ipf`](AverageScanimageChannel.ipf) for locomotion signal extraction and conversion to cm/s. Use the procedure versions listed here when loading the workflow, since some alternative files define functions with the same names.

## Main outputs

| Igor wave | Contents |
| --- | --- |
| `Responsivity_oriN` | One control-trial responsivity label per original ROI in imaging order (`Pos`, `Neg`, `NS`, or `Invalid`). |
| `QA_Norx2_AvgLocoN`, `QA_Norx2_AvgNoLocoN` | Trial-averaged ROI traces for locomotion and rest, with control and light-on averages stored in separate time segments. |
| `ROIData_oriLocoN`, `ROIData_oriNoLocoN` | Per-ROI response amplitudes and adaptation indices by optogenetic condition, with locomotion speed and recording metadata. |

The traces and per-ROI summaries for a behavioural state are retained when the recording has usable trials for that state.
