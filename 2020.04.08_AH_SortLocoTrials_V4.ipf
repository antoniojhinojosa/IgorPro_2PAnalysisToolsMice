#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function creates two separated waves containing the trials with Loco and with No Loco.
//Just to be used with Cylindrical treadmill data.
//A trial is considered every 4 timex: NumTimexTrial=4.
//Opto preceeds No Opto.
//Avg Speed is calculated during Stimulus presentation.
//Loco trial: Avg speed >20 Opto of Loco, No Loco trial: < 7 avg speed(Both In Opto AND No Opto).
//Periods with mixed Loco and No Loco are replaced by NaNs.
//Output: QA, timewave and timex of Loco and No Loco periods separated.


function SortLocoTrialsTreadmill(QA, Loco, timex, timewave)

wave QA
wave Loco
wave timex
wave timewave
variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(Loco)
variable NumTimexTrial = 4
variable PrestimX =0.1

duplicate/o QA QA_loco
duplicate/o QA QA_noloco
duplicate/o timewave timewave_loco
duplicate/o timewave timewave_noloco

//Loop through all trials to classify them as Loco or No Loco
for (i=0; i<nStim; i+=NumTimexTrial)
	Variable OptoOnset = i
	Variable NoOptoOnset = i+2
	
	//Opto average Speed
	variable startOpto = x2pnt(Loco, timex[OptoOnset])	
	variable stopOpto = x2pnt(Loco, timex[OptoOnset+1]) 
	duplicate/o/R=[startOpto, stopOpto] Loco tempLocoOpto
	wavestats/q tempLocoOpto
	variable avgLocoOpto = V_avg
	
	//No Opto average Speed
	variable startNoOpto = x2pnt(Loco, timex[NoOptoOnset])
	variable stopNoOpto = x2pnt(Loco, timex[NoOptoOnset+1])
	duplicate/o/R=[startNoOpto, stopNoOpto] Loco tempLocoNoOpto
	wavestats/q tempLocoNoOpto
	variable avgLocoNoOpto = V_avg
	
	//Sort QA Loco and No Loco
	variable LocoThr = 20
	variable NoLocoThr = 7
	variable start_trial = timex[i]-PrestimX		
	variable stop_trial = timex[i+3]+PrestimX
	
	//Loco
	if (avgLocoOpto<LocoThr || avgLocoNoOpto<LocoThr)
		QA_Loco[x2pnt(QA_Loco, start_trial),x2pnt(QA_Loco, stop_trial)][] = NaN
		timewave_Loco[x2pnt(timewave_Loco, start_trial), x2pnt(timewave_Loco, stop_trial)] = NaN
	endif 
	
	//No Loco
	if (avgLocoOpto>NoLocoThr || avgLocoNoOpto>NoLocoThr)
		QA_noLoco[x2pnt(QA_noLoco, start_trial),x2pnt(QA_noLoco, stop_trial)][] = NaN
		timewave_noLoco[x2pnt(timewave_noLoco, start_trial), x2pnt(timewave_noLoco, stop_trial)] = NaN
	endif

endfor
//Caculate loco noloco timex
times(timewave_loco)
Rename timex0, timex_Loco
times(timewave_Noloco)
Rename timex0, timex_NoLoco

killwaves tempLocoNoOpto, tempLocoOpto

end