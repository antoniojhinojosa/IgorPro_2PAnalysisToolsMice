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


function SortLocoTrialsTreadmill(wave QA,wave Loco,wave timex)

variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(Loco)
variable NumTimexTrial = 4
variable PrestimX = 10
variable LocoPermissivity = 0.2 	//In % of stimulus length

//OptoNoOpto Definition
Variable Opto
Variable NoOptoIni = 0, OptoIni = 2


//Binarize Loco trace
binarizeLoco(loco)
wave loco_bin


//Loop through all trials to classify them as Loco or No Loco
for (Opto=0; Opto<2; Opto+=1)

	duplicate/o/free QA QA_loco
	duplicate/o/free QA QA_noloco
	duplicate/o/free timex timex_loco
	duplicate/o/free timex timex_noloco
	
//Calculate sum of Speed bins in Opto and No Opto
	for(i=0; i<=nStim; i+=NumTimexTrial)
		if(Opto == 0)
			Variable Onset = i+NoOptoIni
		else
			Onset = i+OptoIni
		endif
		
		variable start = x2pnt(loco_bin, timex[Onset])	
		variable stop = x2pnt(loco_bin, timex[Onset+1]) 
		duplicate/o/R=[start, stop] loco_bin trialLocobin
		wavestats/q trialLocobin
		variable sumLoco = V_sum
		
			
		//Sort QA Loco and No Loco
		variable TrialLength = dimsize(trialLocobin,0)
		variable LocoThr = Triallength-TrialLength*LocoPermissivity
		variable NoLocoThr = TrialLength*LocoPermissivity
		variable start_trial = timex[Onset]-PrestimX	
		variable stop_cond = timex[Onset+2]-PrestimX
		variable stop_trial = timex[Onset+3]+PrestimX
	
		//Loco: Remove No Loco and mixed
		Variable LocoOutTrials
		if (sumLoco<LocoThr)
			QA_Loco[x2pnt(QA_Loco, start_trial),x2pnt(QA_Loco, stop_trial)][] = NaN
			timex_Loco[Onset, Onset+3] = NaN
		else
			QA_Loco[x2pnt(QA_Loco, stop_cond),x2pnt(QA_Loco, stop_trial)][] = NaN
			timex_Loco[Onset+2, Onset+3] = NaN
			
		endif 
	
		//No Loco: Remove Loco and Mixed
		Variable NoLocoOutTrials
		if (sumLoco>NoLocoThr)
			QA_noLoco[x2pnt(QA_noLoco, start_trial),x2pnt(QA_noLoco, stop_trial)][] = NaN
			timex_NoLoco[Onset, Onset+3] = NaN
		else
			QA_noLoco[x2pnt(QA_noLoco, stop_cond),x2pnt(QA_noLoco, stop_trial)][] = NaN
			timex_NoLoco[Onset+2, Onset+3] = NaN
		endif

	endfor
	
	//Rename Opto and No Opto
	if(Opto == 0)
		duplicate/o QA_Loco, QA_L1O0
		duplicate/o QA_NoLoco, QA_L0O0
		timex_Loco[OptoIni,OptoIni+1] = NaN
		timex_NoLoco[OptoIni,OptoIni+1] = NaN
		Wavetransform ZapNaNs, timex_Loco
		Wavetransform ZapNaNs, timex_NoLoco
		duplicate/o timex_Loco, timex_L1O0
		duplicate/o timex_NoLoco, timex_L0O0
	elseif(Opto == 1)
		duplicate/o QA_Loco, QA_L1O1
		duplicate/o QA_NoLoco, QA_L0O1
		timex_Loco[NoOptoIni,NoOptoIni+1] = NaN
		timex_NoLoco[NoOptoIni,NoOptoIni+1] = NaN
		Wavetransform ZapNaNs, timex_Loco
		Wavetransform ZapNaNs, timex_NoLoco
		duplicate/o timex_Loco, timex_L1O1
		duplicate/o timex_NoLoco, timex_L0O1

	endif

endfor


killwaves trialLocobin, loco_bin

end


function binarizeLoco(loco)

wave loco
variable locothreshold=1 // in cm/s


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
