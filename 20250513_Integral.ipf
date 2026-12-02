#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3				// Use modern global access method and strict wave access
#pragma DefaultTab={3,20,4}		// Set default tab width in Igor Pro 9 and later


Function IntegralTraces(wave QA)
	variable i, nROI = dimsize(QA,1)
	make/o/n=(nROI) QA_Integral
	
	for(i=0;i<nROI;i+=1)
		variable stimstart = 10
		variable stimend = 20
		duplicate/o/free/r=[][i] QA, thisROI
		variable areaROI = area(thisROI, stimstart, stimend)
		QA_Integral[i] = areaROI
	endfor

END

Function IntegralTracesBaseline(wave QA)
	variable i, nROI = dimsize(QA,1)
	make/o/n=(nROI) QA_Integral
	
	for(i=0;i<nROI;i+=1)
		variable stimstart = 10
		variable stimend = 20
		duplicate/o/free/r=[][i] QA, thisROI
		wavestats/q/r=(4,9) thisROI
		variable baseline = V_avg
		thisROI += - baseline
		variable areaROI = area(thisROI, stimstart, stimend)
		QA_Integral[i] = areaROI
	endfor

END

//Calculates the initial peak of the avg trial trace
Function InitialPeakTraces(wave QA)
	variable i, nROI = dimsize(QA,1)
	make/o/n=(nROI) AvgAmpPeak
	
	for(i=0;i<nROI;i+=1)
		variable stimstart = 10
		variable stimend = 10.5
		duplicate/o/free/r=[][i] QA, thisROI
		wavestats/r=(stimstart, stimend)/q thisROI
		 AvgAmpPeak [i] = V_avg
	endfor

END