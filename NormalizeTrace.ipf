#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3				// Use modern global access method and strict wave access
#pragma DefaultTab={3,20,4}		// Set default tab width in Igor Pro 9 and later

Function NormalizeROI(wave QA)
	
	variable i, nROI = dimsize(QA,1)
	String name_norm = NameofWave(QA) + "_norm"
	Duplicate QA, QA_Norm
	
	for(i=0;i<nROI;i+=1)
		duplicate/free/r=[][i] QA, thisROI
		wavestats/q thisROI
		variable Amax = V_max
		QA_Norm[][i] /= Amax
	endfor
	
	Rename QA_Norm, $name_norm
	
	
END