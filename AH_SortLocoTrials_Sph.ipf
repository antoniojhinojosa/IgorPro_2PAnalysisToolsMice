6#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function creates two separated waves containing the trials with Loco and with No Loco.
//Just to be used with Spherical treadmill data.
//A trial is considered every 4 timex: NumTimexTrial=4.
//Opto preceeds No Opto.
//Loco period (Box of 2.5 sec): avg speed>20, No Loco period: avg speed<20. 
//Loco trial: 60 Opto of Loco, No Loco trial: <2 s of Loco(Both In Opto and No Opto).
//Periods with mixed Loco and No Loco are replaced by NaNs.

function SortLocoTrialsTreadmill(QA, Loco, timex, timewave)

wave QA
wave Loco
wave timex
wave timewave

binarizeLoco(loco)
wave loco_bin
variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
variable NumTimexTrial = 4
variable PrestimX =0.1
variable OptoTimex = 0, NoOptoTimex = 2
String wavename = NameofWave(Loco)

duplicate/o QA QA_loco
duplicate/o QA QA_noloco
duplicate/o timewave timewave_loco
duplicate/o timewave timewave_noloco

//Loop through all trials to classify them as Loco or No Loco
for (i=0; i<nStim; i+=NumTimexTrial)
	//Cut trials and calculate time locomoting from Loco_Bin
		//For Opto
	Variable OnsetOpto = timex[i+OptoTimex]
	Variable OffsetOpto = timex[i+OptoTimex+1]
	
	duplicate/o/R=[x2pnt(loco_bin,OnsetOpto),x2pnt(loco_bin,OffsetOpto)] loco_bin trial_Opto_bin
	setscale/P x,0,delta, trial_Opto_bin
	
	wavestats/q trial_Opto_bin
	variable LocoTotalTimeOpto = V_sum
		//For No Opto

	Variable OnsetNoOpto = timex[i+NoOptoTimex]
	Variable OffsetNoOpto = timex[i+NoOptoTimex+1]
	
	duplicate/o/R=[x2pnt(loco_bin,OnsetNoOpto),x2pnt(loco_bin,OffsetNoOpto)] loco_bin trial_NoOpto_bin
	setscale/P x,0,delta, trial_NoOpto_bin
	
	wavestats/q trial_NoOpto_bin
	variable LocoTotalTimeNoOpto = V_sum

	//Sort Loco and no Loco trials
	variable start_trial = timex[i]-PrestimX		
	variable stop_trial = timex[i+3]+PrestimX
	
	if (LocoTotalTimeOpto < 60 || LocoTotalTimeNoOpto < 60)
		QA_Loco[x2pnt(QA_Loco, start_trial),x2pnt(QA_Loco, stop_trial)][] = NaN
		timewave_Loco[x2pnt(timewave_Loco, start_trial), x2pnt(timewave_Loco, stop_trial)] = NaN
	endif
	
	if (LocoTotalTimeOpto >= 2 || LocoTotalTimeNoOpto >= 2)
		QA_noLoco[x2pnt(QA_noLoco, start_trial),x2pnt(QA_noLoco, stop_trial)][] = NaN
		timewave_noLoco[x2pnt(timewave_noLoco, start_trial), x2pnt(timewave_noLoco, stop_trial)] = NaN
	endif
	
endfor

//Timex of loco and no loco timewaves

wave timex_Loco, timex_NoLoco
times(timewave_loco)
wave time0
Rename timex0, timex_Loco
times(timewave_Noloco)
Rename timex0, timex_NoLoco

killwaves loco_bin, trial_Opto_bin, trial_NoOpto_bin
END


//Transforms the signal from the spheric treadmill into a binary wave with loco (1) and no loco (0) events
//Considers time periods of 2.5 seconds (BoxSize)
//0 is the mode in the histogram calculated. 
//In consequence, No locomotion periods are needed.


function binarizeLoco(loco)

wave loco
wave locosmth
//Smooth trace
	duplicate/o loco locosmth
	smooth 5, locosmth

//Make Boxes
	//variable Box
	variable Delta=DimDelta(loco, 0)
	variable BoxSize=2.5
	variable locolength=dimsize(loco,0)
	variable nBox=(locolength*delta)/Boxsize
	nBox = round(nBox)

//Histogram for mode calculation
	variable mode
	Make/N=100/O loco_Hist
	Histogram/B=1 locosmth,loco_Hist
	wavestats/Q loco_Hist
	mode=v_maxloc

//Set mode to 0 and make absolute values
	duplicate/o locosmth loco_abs
	loco_abs-=mode
	loco_abs=abs(loco_abs)

	
//Classify every point as loco or no loco
	variable i
	duplicate/o loco loco_bin
	loco_bin=0
	
	for (i=0; i<=(nBox-1); i+=1)
		wavestats/Q/r=(i*BoxSize, (i+1)*BoxSize) loco_abs
		variable locopoint= V_avg
		variable modefactor=20
		
		if(locopoint > modefactor && i<(nBox-1))
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=1
		elseif(locopoint < modefactor && i<(nBox-1))
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=0
		endif
		
				//Correction for imprecission of timex (loco_bin out of range). I put 0 because
				//there will never be stimulus at the end
		if(i >= (nBox-1))
			loco_bin[x2pnt(loco_bin,i*BoxSize), (locolength-1)]=0
		endif	
			
	endfor
	killwaves locosmth, loco_Hist
end
