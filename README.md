# Readme Igor Analysis Tools
## Note
This repository contains research code that I made and is used internally in my group.  
It is not a polished or ready-to-use software package, but I am sharing it to provide  
transparency about my modeling workflow and contributions.
These are the main scripts:

### AHLoadingImagesVIPSST.ipf
Contains the main pipeline to analyse two-photon images from scanimage.

### LoadingImagesSuite2P.ipf
Get QA traces from two-photon images by using the ROI mask obtained from Suite2P.

### AH_SortLocoTrials.ipf
Separate traces in locomotion and rest trials.

### AH_FilterResponsiveCellsSD.ipf
Calculates trial average and adaptive index of each ROI.

### Separate_inc_dec_NS_V2.ipf
Separate neurons based on the effect optogenetic modulation had in them: increase, decrease or non-significant.




