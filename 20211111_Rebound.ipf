#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//Recalculate the baseline to make it 0
//Measure rebound response

Function ReboundFix(wave QA_Avg, wave avg_time, string ROIVal)
	
	variable QASize = dimsize(QA_Avg,0)
	variable NumROI = dimsize(QA_Avg,1)
	variable delay = 0.5
	variable AmpWindow = 2
	duplicate/o QA_Avg, QA_AvgNewBas
	variable i
	make/n=(NumROI,3) ROIDataNeg
	setdimlabel 1,0,IniAmp,ROIDataNeg
	setdimlabel 1,1,FinAmp,ROIDataNeg
	setdimlabel 1,2,Rebound,ROIDataNeg
	
	times(avg_time)
	wave timex0
	
	for(i=0;i<NumROI;i+=1)
		
		duplicate/o/r=[][i] QA_Avg, thisROI
		
		//Recalculate baseline
		variable baseStart = x2pnt(QA_Avg,timex0(0)-5)
		variable baseStop = x2pnt(QA_Avg,timex0(0))
		
		wavestats/q/r=[baseStart, baseStop] thisROI
		variable BaselineAvg = V_avg
		QA_AvgNewBas[][i] += -BaselineAvg
		
		//Calculate amplitudes
		duplicate/o/r=[][i] QA_AvgNewBas, thisROI
		
		variable IniStart = x2pnt(QA_Avg,timex0(0)+Delay)
		variable IniStop = x2pnt(QA_Avg,timex0(0)+AmpWindow+Delay)
		wavestats/q/r=[IniStart, IniStop] thisROI
		ROIDataNeg[i][0] = V_Avg
		
		variable FinStart = x2pnt(QA_Avg,timex0(1)-AmpWindow-Delay)
		variable FinStop = x2pnt(QA_Avg,timex0(1)+Delay)
		wavestats/q/r=[FinStart, FinStop] thisROI
		ROIDataNeg[i][1] = V_Avg
		
		
		
		//Calculate rebound response
		variable ReboundStart = x2pnt(QA_Avg,timex0(1)+Delay)
		variable ReboundStop = x2pnt(QA_Avg,timex0(1)+AmpWindow+Delay)
		
		wavestats/q/r=[ReboundStart, ReboundStop] thisROI
		
		ROIDataNeg[i][2] = V_Avg
		
		
	endfor
	
	killwaves thisROI
	string QA_AvgNewSt = "QA_AvgNewBas" + ROIVal
	string ROIDataNegSt = "ROIDataNeg" + ROIVal
	Rename QA_AvgNewBas, $QA_AvgNewSt
	Rename ROIDataNeg, $ROIDataNegSt
	
END