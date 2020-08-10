#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.




function SortLocoTrials(QA, Loco, timex, timewave)

wave QA
wave Loco
wave timex
wave timewave
variable i
variable delta=DimDelta(Loco, 0)
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(Loco) 

make/o/n=(0,nROI) QA_loco
setscale/P x,0,delta,QA_loco
make/o/n=(0,nROI) QA_noloco
setscale/P x,0,delta,QA_noloco
make/o/n=(0) timewave_loco
setscale/P x,0,delta,timewave_loco
make/o/n=(0) timewave_noloco
setscale/P x,0,delta,timewave_noloco
//make/o/n=(nStim/2) SpeedWave

for (i=0; i<nStim; i+=4)
	Variable OptoOnset = i
	Variable NoOptoOnset = i+2
	
	//Opto average Speed
	variable startOpto = x2pnt(Loco, timex[OptoOnset])	
	variable stopOpto = x2pnt(Loco, timex[OptoOnset+1]) 
	duplicate/o/R=[startOpto, stopOpto] Loco tempLocoOpto
	setscale/P x,0,delta, tempLocoOpto
	wavestats/q tempLocoOpto
	variable avgLocoOpto = V_avg
	
	//No Opto average Speed
	variable startNoOpto = x2pnt(Loco, timex[NoOptoOnset])
	variable stopNoOpto = x2pnt(Loco, timex[NoOptoOnset+1])
	duplicate/o/R=[startNoOpto, stopNoOpto] Loco tempLocoNoOpto
	setscale/P x,0,delta, tempLocoNoOpto
	wavestats/q tempLocoNoOpto
	variable avgLocoNoOpto = V_avg
	
//	SpeedWave[(2*i/4)]=avgLocoOpto
//	SpeedWave[(2*i/4)+1]=avgLocoNoOpto
	
	//Sort QA Loco and No Loco
	variable LocoThr = 20
	variable NoLocoThr = 7
	variable ISI = x2pnt(Loco, timex[i+2])-x2pnt(Loco, timex[i+1])
	
//Correction prestim of different size than ISI. Error when first trial is not loco.
	variable start = x2pnt(Loco, timex[i]) - ISI/2
		if (i==0)
			start=0
		endif
		
	variable stop = x2pnt(Loco, timex[i+3]) + ISI/2
	
	//Loco
	if (avgLocoOpto>=LocoThr && avgLocoNoOpto>=LocoThr)
		duplicate/o/R=[start, stop] QA tempQATrial
		duplicate/o/R=[start, stop] timewave temptimeTrial
		concatenate/np=0 {tempQATrial}, QA_loco
		waveclear tempQATrial
		concatenate/np=0 {temptimeTrial}, timewave_loco
		waveclear temptimeTrial
	endif 
	//No Loco
	if (avgLocoOpto<=NoLocoThr && avgLocoNoOpto<=NoLocoThr)
		duplicate/o/R=[start, stop] QA tempQATrial
		duplicate/o/R=[start, stop] timewave temptimeTrial
		
		concatenate/np=0 {tempQATrial}, QA_Noloco
		//waveclear tempQATrial
		concatenate/np=0 {temptimeTrial}, timewave_Noloco
		//waveclear temptimeTrial
	endif

endfor
//Caculate loco noloco timex
Rename timex_ori, timex_oriori
times(timewave_loco)
Rename timex_ori, timex_Loco
times(timewave_Noloco)
Rename timex_ori, timex_NoLoco
Rename timex_oriori, timex_ori

//Killing waves
variable QALocoDim2 = dimsize(QA_Loco,0)
variable QANoLocoDim = dimsize(QA_NOLoco, 0)
if (QALocoDim2 == 0)
	killwaves QA_loco, timewave_loco
endif
if (QANoLocoDim == 0)
	killwaves QA_Noloco, timewave_Noloco
endif

killwaves tempLocoNoOpto, tempLocoOpto, tempQAtrial, temptimeTrial

end