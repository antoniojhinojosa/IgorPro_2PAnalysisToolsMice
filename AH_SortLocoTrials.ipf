#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function creates two separated waves containing the trials with Loco and with No Loco.
//Just to be used with loco data in cm/s.
//Variables of different conditions labeled with L0 or L1 for Loco and O0 AND O1 for Opto.
//A trial is considered every 4 timex: NumTimexTrial=4.
//No Opto preceeds Opto as noted by NoOptoIni and OptoIni.
//Avg Speed is calculated during Stimulus presentation.
//Loco trial: Avg speed > 1 cm/s Opto of Loco, No Loco trial: < 1 cm/s avg speed (Both In Opto AND No Opto).
//Periods with mixed Loco and No Loco are replaced by NaNs.
//Stopping 2 s is allowed.
//NumTimexTrial = NumTimexCond when there is no Opto
//Output: QA and timex of Loco and No Loco periods and Opto and No Opto separated.


function SortLocoTrialsTreadmill(wave QA,wave Loco,wave timex, variable optoonoff, variable PrestimX)

variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
variable ExpLength = dimsize(QA,0)
String wavename = NameofWave(Loco)
variable NumTimexTrial
if(optoonoff == 1)
	NumTimexTrial = 4
elseif(optoonoff == 0)
	NumTimexTrial = 2
endif
	
variable NumTimexCond = 2
variable LocoPermissivity = 0.2 	//In % of stimulus length 0.2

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
	for(i=0; i<nStim; i+=NumTimexTrial)
		if(Opto == 0 && optoonoff == 1)
			Variable Onset = i+NoOptoIni
		elseif(Opto == 1 && optoonoff == 1)
			Onset = i+OptoIni
		elseif(optoonoff == 0)
			Onset = i
		endif
		
		variable start = x2pnt(loco_bin, timex[Onset])	
		variable stop = x2pnt(loco_bin, timex[Onset+1]) 
		duplicate/o/R=[start, stop] loco_bin trialLocobin
		wavestats/q trialLocobin
		variable sumLoco = V_sum
		variable EndCond = Onset+NumTimexCond
		variable EndTrial = Onset+NumTimexTrial-1
		
			
		//Sort QA Loco and No Loco
		variable TrialLength = dimsize(trialLocobin,0)
		variable LocoThr = Triallength-TrialLength*LocoPermissivity
		variable NoLocoThr = TrialLength*LocoPermissivity
		variable start_trial = timex[Onset]-PrestimX
			if(start_trial<0)
				start_trial = 0
			endif
				
		if(EndCond<nStim)
			variable stop_cond = timex[EndCond]-PrestimX
			variable stop_trial = timex[EndTrial]+PrestimX
		elseif(EndCond==nStim)
			EndTrial = Onset+1
			stop_cond = pnt2x(QA, ExpLength-1)
			stop_trial = pnt2x(QA, ExpLength-1)
		endif
	
		//Loco: Remove No Loco and mixed
		Variable LocoOutTrials
		if (sumLoco<LocoThr)
			QA_Loco[x2pnt(QA_Loco, start_trial),x2pnt(QA_Loco, stop_trial)][] = NaN
			timex_Loco[Onset, EndTrial] = NaN
		elseif(EndCond<nStim && NumTimexTrial != NumTimexCond)
			QA_Loco[x2pnt(QA_Loco, stop_cond),x2pnt(QA_Loco, stop_trial)][] = NaN
			timex_Loco[EndCond, EndTrial] = NaN
			
		endif 
	
		//No Loco: Remove Loco and Mixed
		Variable NoLocoOutTrials
		if (sumLoco>NoLocoThr)
			QA_noLoco[x2pnt(QA_noLoco, start_trial),x2pnt(QA_noLoco, stop_trial)][] = NaN
			timex_NoLoco[Onset, EndTrial] = NaN
		elseif(EndCond<nStim && NumTimexTrial != NumTimexCond)
			QA_noLoco[x2pnt(QA_noLoco, stop_cond),x2pnt(QA_noLoco, stop_trial)][] = NaN
			timex_NoLoco[EndCond, EndTrial] = NaN
		endif

	endfor
	
	//Rename Opto and No Opto and trim initial stimulus
	if(Opto == 0)
		if(NumTimexTrial != NumTimexCond)
			QA_Loco[x2pnt(QA_Loco, timex[OptoIni]-PrestimX),x2pnt(QA_Loco, timex[OptoIni+1]+PrestimX)][] = NaN
			QA_noLoco[x2pnt(QA_noLoco, timex[OptoIni]-PrestimX),x2pnt(QA_noLoco, timex[OptoIni+1]+PrestimX)][] = NaN
			timex_Loco[OptoIni,OptoIni+1] = NaN
			timex_NoLoco[OptoIni,OptoIni+1] = NaN
		endif
		
		duplicate/o QA_Loco, QA_L1O0
		duplicate/o QA_NoLoco, QA_L0O0
		Wavetransform ZapNaNs, timex_Loco
		Wavetransform ZapNaNs, timex_NoLoco
		duplicate/o timex_Loco, timex_L1O0
		duplicate/o timex_NoLoco, timex_L0O0
	elseif(Opto == 1)
		if(NumTimexTrial != NumTimexCond)
			QA_Loco[x2pnt(QA_Loco, timex[NoOptoIni]-PrestimX),x2pnt(QA_Loco, timex[NoOptoIni+1]+PrestimX)][] = NaN
			QA_noLoco[x2pnt(QA_noLoco, timex[NoOptoIni]-PrestimX),x2pnt(QA_noLoco, timex[NoOptoIni+1]+PrestimX)][] = NaN
			timex_Loco[NoOptoIni,NoOptoIni+1] = NaN
			timex_NoLoco[NoOptoIni,NoOptoIni+1] = NaN
		endif
		duplicate/o QA_Loco, QA_L1O1
		duplicate/o QA_NoLoco, QA_L0O1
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
variable locothreshold= 3 // in cm/s 3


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


