#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.


Function FastSlowComponent(wave AvgQA_Sess1, wave AvgQA_Sess6, wave avg_time)

	times(avg_time)
	wave timex0
	variable delta = dimdelta(AvgQA_Sess1,0)
	
	variable AmpWindow = 2
	variable BaseWindow = 5
	variable Middle = dimsize(AvgQA_Sess1,0)/2
	variable length = dimsize(AvgQA_Sess1,0)
	variable StartBase = x2pnt(AvgQA_Sess1,timex0[0]-BaseWindow)
	variable StopBase = x2pnt(AvgQA_Sess1,timex0[0])
	variable StartAmpO0 = x2pnt(AvgQA_Sess1,timex0[1]-AmpWindow)
	variable StopAmpO0 = x2pnt(AvgQA_Sess1,timex0[1])
	variable StartAmpO1 = x2pnt(AvgQA_Sess1,timex0[3]-AmpWindow)
	variable StopAmpO1 = x2pnt(AvgQA_Sess1,timex0[3])
	
	//0 the baseline
	wavestats/q/R=[StartBase,StopBase] AvgQA_Sess1
	
	duplicate AvgQA_Sess1, AvgQA_Sess1_Base0
	
	AvgQA_Sess1_Base0 -= V_avg
	
	wavestats/q/R=[StartBase,StopBase] AvgQA_Sess6
	
	duplicate AvgQA_Sess6, AvgQA_Sess6_Base0
	
	AvgQA_Sess6_Base0 -= V_avg
	
	
	//Calculate Final Amplitudes
		//Sess1
	wavestats/Q/R=[StartAmpO0, StopAmpO0] AvgQA_Sess1_Base0
	
	variable FAmpO0Sess1 = V_Avg
	
	wavestats/Q/R=[StartAmpO1, StopAmpO1] AvgQA_Sess1_Base0
	
	variable FAmpO1Sess1 = V_Avg
	
	
		//Sess6
	wavestats/Q/R=[StartAmpO0, StopAmpO0] AvgQA_Sess6_Base0
	
	variable FAmpO0Sess6 = V_Avg
	
	wavestats/Q/R=[StartAmpO1, StopAmpO1] AvgQA_Sess6_Base0
	
	variable FAmpO1Sess6 = V_Avg
	
	
	//Calculate Slow component
	
	duplicate/r=[Middle+1, length] AvgQA_Sess6_Base0, Slow_O1_Sess6
	
	duplicate/r=[Middle+1, length] AvgQA_Sess6_Base0, Slow_O0_Sess1
	duplicate/r=[Middle+1, length] AvgQA_Sess6_Base0, Slow_O1_Sess1
	
	Slow_O0_Sess1 *= (FAmpO0Sess1/FAmpO0Sess6)
	Slow_O1_Sess1 *= (FAmpO1Sess1/FAmpO1Sess6)
	
	
	//Calculate Fast component
	
	duplicate/r=[0, Middle] AvgQA_Sess1_Base0, AvgQA_O0_Sess1
	duplicate/r=[Middle+1, length] AvgQA_Sess1_Base0, AvgQA_O1_Sess1
	
	duplicate/r=[0, Middle] AvgQA_Sess1_Base0, Fast_O0_Sess1
	duplicate/r=[Middle+1, length] AvgQA_Sess1_Base0, Fast_O1_Sess1
	
	Fast_O0_Sess1 = AvgQA_O0_Sess1 - Slow_O0_Sess1
	
	Fast_O1_Sess1 = AvgQA_O1_Sess1 - Slow_O1_Sess1
	
	setscale/P x,0,delta, Slow_O1_Sess6,Slow_O1_Sess1,AvgQA_O1_Sess1, Fast_O1_Sess1, Slow_O0_Sess1
	killwaves timex0
	
END