#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

function FilterResponsiveROIQA(QA, timex, timewave)

wave QA
wave timex
wave timewave

wave QA_Nor_oriFil
Duplicate QA QA_Nor_oriFil
variable i, j
variable delta=DimDelta(QA, 0) 
variable thisROI, nStim = dimsize(timex,0), nROI = dimsize(QA,1)
String wavename = NameofWave(QA) 

wave QAROI
duplicate/o/R=[x2pnt(QA,timex[0]-10),x2pnt(QA,timex[3]+10)][] timewave avg_time
setscale/P x,0,delta, avg_time
variable trialsize =dimsize(avg_time,0)

if (nROI==0)
	nROI=1
endif

duplicate/o avg_time AVG_QA
AVG_QA=0
wave AVGTrial_QA, AVGTrial_QA2
make/o/n=(trialsize) AVGTrial_QA
setscale/P x,0,delta, AVGTrial_QA
AVGTrial_qa2 = AVGTrial_QA

for (j=0; j<nROI; j+=1)
	duplicate/o/R=[][j] QA QAROI

	for (i=0; i<nStim; i+=4)
		//Cut trials
		variable start = x2pnt(QAROI, timex[i]-10)	
		variable stop = x2pnt(QAROI, timex[i+3]+10) 
		duplicate/o/R=[start, stop][] QAROI tempQA
		setscale/P x,0,delta, tempQA
		AVG_QA += tempQA[p]
	endfor
	
	//Average of Repetitions
	AVG_QA /=(nStim/4)
	setscale/P x,0,delta, AVG_QA
	
	//Measure average in No Opto bit
	variable startNoOpto = x2pnt(AVG_QA, timex[2])
	variable stopNoOpto = x2pnt(AVG_QA, timex[3])
	duplicate/o/R=[startNoOpto, stopNoOpto][] AVG_QA NoOptoResp
	setscale/P x,0,delta, NoOptoResp
	Variable MeanResp=mean(NoOptoResp)
	Variable MeanThreshold = 0.05
	
	wave MeanRespWave
	make/o/n=(nROI) MeanRespWave
	MeanRespWave[j]= MeanResp
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells
	if (MeanResp <= MeanThreshold)
		AVGTrial_QA[][j+1]= nan
		QA_Nor_oriFil[][j]=nan
	endif
	

	//AVGTrial_QA [][j] = AVG_QA This would be the proper/straight way of doing it but after the 
	//AVG_QA=0



endfor

DeletePoints/M=1 0,1, AVGTrial_QA
setscale/P x,0,delta, AVGTrial_QA

Killwaves AVGTrial_QA2, AVG_QA, QAROI

END