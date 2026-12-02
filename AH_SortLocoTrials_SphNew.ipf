#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function creates two separated waves containing the trials with Loco and with No Loco.
//Just to be used with Cylindrical treadmill data.
//A trial is considered every 4 timex: NumTimexTrial=4.
//No Opto preceeds Opto.
//Avg Speed is calculated during Stimulus presentation.
//Loco trial: Avg speed >20 Opto of Loco, No Loco trial: < 7 avg speed(Both In Opto AND No Opto).
//Periods with mixed Loco and No Loco are replaced by NaNs.
//Stopping 2 s is allowed.
//Output: QA, timewave and timex of Loco and No Loco periods separated.


function SortLocoTrialsTreadmill2(wave QA,wave Loco,wave timex,wave timewave)

variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(Loco)
variable NumTimexTrial = 4
variable PrestimX =0.1
variable LocoPermissivity = 0.2 	//In % of stimulus length

//OptoNoOpto Definition
Variable Opto
Variable SwitchOpto = 0					//Allows to switch the order when Opto preceeds no opto with abs(Opto-SwitchOpto)

//Correction Spherical treadmill
String loconame = nameofwave(loco)
CorrectWrongTreadmill(loco)
wave locoCorr
Rename locoCorr, $loconame

//Binarize Loco trace
binarizeLoco(locoCorr)
wave loco_bin

duplicate/o QA QA_loco
duplicate/o QA QA_noloco
duplicate/o timewave timewave_loco
duplicate/o timewave timewave_noloco

//Loop through all trials to classify them as Loco or No Loco
for (i=0; i<nStim; i+=NumTimexTrial)

//Calculate sum of Speed bins in Opto and No Opto
	for(Opto=0; Opto<2; Opto+=1)
		
		Variable Onset = i+2*abs(Opto-SwitchOpto)
		
		variable start = x2pnt(loco_bin, timex[Onset])	
		variable stop = x2pnt(loco_bin, timex[Onset+1]) 
		duplicate/o/R=[start, stop] loco_bin trialLocobin
		wavestats/q trialLocobin
		
		if(Opto == 0)
			variable sumLocoNoOpto = V_sum
		elseif(Opto == 1)
			variable sumLocoOpto = V_sum
		endif

	endfor
	
	//Sort QA Loco and No Loco
	variable TrialLength = dimsize(trialLocobin,0)
	variable LocoThr = Triallength-TrialLength*LocoPermissivity
	variable NoLocoThr = TrialLength*LocoPermissivity
	variable start_trial = timex[i]-PrestimX		
	variable stop_trial = timex[i+3]+PrestimX
	
	//Loco: Remove No Loco and mixed
	Variable LocoOutTrials
	if (sumLocoOpto<LocoThr || sumLocoNoOpto<LocoThr)
		QA_Loco[x2pnt(QA_Loco, start_trial),x2pnt(QA_Loco, stop_trial)][] = NaN
		timewave_Loco[x2pnt(timewave_Loco, start_trial), x2pnt(timewave_Loco, stop_trial)] = NaN
		LocoOutTrials += 1
	endif 
	
	//No Loco: Remove Loco and Mixed
	Variable NoLocoOutTrials
	if (sumLocoOpto>NoLocoThr || sumLocoNoOpto>NoLocoThr)
		QA_noLoco[x2pnt(QA_noLoco, start_trial),x2pnt(QA_noLoco, stop_trial)][] = NaN
		timewave_noLoco[x2pnt(timewave_noLoco, start_trial), x2pnt(timewave_noLoco, stop_trial)] = NaN
		NoLocoOutTrials += 1
	endif

endfor

//Calculate loco noloco timex
if(LocoOutTrials < nStim/NumTimexTrial)
	times(timewave_loco)
	Rename timex0, timex_Loco
else
	make/o/N=0 timex_Loco
endif

if(NoLocoOutTrials < nStim/NumTimexTrial)
	times(timewave_Noloco)
	Rename timex0, timex_NoLoco
else
	make/o/n=0 timex_NoLoco
endif

killwaves trialLocobin, loco_bin

end


function binarizeLoco2(loco)

wave loco
variable locothreshold=3

//Corrects high baseline that happens sometimes
//wavestats/q loco
//loco += -V_min

// Make Boxes
	//variable Box
	variable Delta=DimDelta(loco, 0)
	variable BoxSize=1
	variable locolength=dimsize(loco,0)
	variable nBox=(locolength*delta)/Boxsize
	
// Classify every point as loco or no loco
	variable i
	duplicate/o loco loco_bin
	loco_bin=0
	
	for (i=0; i<(nBox-1); i+=1)
		wavestats/Q/r=(i*BoxSize, (i+1)*BoxSize) loco
		variable locoboxAvg= V_avg
		
		if(locoBoxAvg > locothreshold)
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=1
		elseif(locoBoxAvg < locothreshold)
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=0
		endif
	endfor
end


Function CorrectWrongTreadmill(wave loco)
	String loconame = nameofwave(loco)
	variable delta=DimDelta(Loco, 0)
	
	//Baseline definition. Change Avg to 1300 or 900.
	Make/free/o/N=100/O loco_Hist
	Histogram/B=1 loco, loco_hist
	Variable Baseline = 1300
	wavestats/q loco_hist
	
	variable Mode = V_maxloc


	MatrixOp/o locoCorr = abs(loco-Mode)/2 //Mode value normally. 1300 or 900 in case mouse is constantly running
	
	
	//Correction 1: From Scanimage to wrong arduino values
	
//	MatrixOp/free/o locoArd = 0.13949*(Loco-BaselineDif)
	
	//Correction 2: "right" arduino values assuming there is only change in x displacement.
	
//	MatrixOp/o locoCorr = abs((locoArd-127.5)*60/127.5)
	setscale/P x,0,delta, locoCorr
	
	
	String loconame2 = "old_" + loconame
	rename loco, $loconame2
	rename locoCorr, $loconame
end