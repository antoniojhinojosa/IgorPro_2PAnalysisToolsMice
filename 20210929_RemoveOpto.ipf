#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//Remove Opto trials (odd stimulus presentations and subsequent ISI)

Function removeOpto(wave QA, wave timex, wave timewave)

	
	variable dimtimex = dimsize(timex,0)
	variable i
	duplicate/o timewave, timewaveO1
	duplicate/o QA, QAO0
	
	//Going backwards on timex to preserve the timex values in QA wave (and timewave)
	for(i=dimtimex-1; i>0; i+= -4)
		variable startDel = x2pnt(QA,timex(i-3))
		variable stopDel = x2pnt(QA,timex(i-1))
		variable DelLength = stopDel-startDel
		deletepoints startDel, DelLength, QAO0
		deletepoints startDel, DelLength, timewaveO1
	endfor
END

//Remove Opto trials (even stimulus presentations and subsequent ISI)

Function removeOpto2(wave QA, wave timex, wave timewave)

	
	variable dimtimex = dimsize(timex,0)
	variable lengthQA = dimsize(QA,0)
	variable i
	
	duplicate/o timewave, timewaveO0
	duplicate/o QA, QAO0
	
	//Going backwards on timex to preserve the timex values in QA wave (and timewave)
	for(i=dimtimex-1; i>0; i+= -4)
	
			variable startDel = x2pnt(QA,timex(i-1))

		if(i==dimtimex-1)
			variable stopDel = lengthQA
		else
			stopDel = x2pnt(QA,timex(i+1))
		endif
		variable DelLength = stopDel-startDel
		deletepoints startDel, DelLength, QAO0
		deletepoints startDel, DelLength, timewaveO0
		
	endfor
END

Function SplitOptoNoOptoTimex (WAVE timex_ori)
	
	variable nTimex = dimsize(timex_ori,0)
	 duplicate/o timex_ori, timex_O0
	 duplicate/o timex_ori, timex_O1
	variable i
	
	for(i=0;i<nTimex;i+=2)
		 
		 if(mod(i/2,2) == 0)
		 	timex_O1[i,i+1] = NaN
		 else
		 	timex_O0[i,i+1] = NaN
		 endif
	endfor
	wavetransform zapnans timex_O1
	wavetransform zapnans timex_O0
END