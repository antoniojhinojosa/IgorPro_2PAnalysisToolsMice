   #pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.



//Filters for responsive cells when Opto precedes No Opto


function FilterResponsiveROIQADFF(QA, timex, timewave)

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



function FilterResponsiveROIQASD(QA, timex, timewave)

wave QA
wave timex
wave timewave

wave QA_Nor_oriFil
Duplicate/o QA QA_Nor_oriFil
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
	
	//Measure STDev in No Opto bit
	variable startRest = x2pnt(AVG_QA, timex[1]+5)
	variable stopRest = x2pnt(AVG_QA, timex[2])
	variable startStim = x2pnt(AVG_QA, timex[2]-2.5)
	variable stopStim = x2pnt(AVG_QA, timex[3]+2.5)
	
	wavestats/Q/r=(startRest*delta, stopRest*delta) AVG_QA
	variable RestStDev= V_sdev
	wavestats/Q/r=(startStim*delta, stopStim*delta) AVG_QA
	variable StimStDev= V_sdev
	
	Variable StDevFactor = 1.8
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells
	if (StimStDev <= RestStDev*StDevFactor)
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



function FilterResponsiveROIQASD_Norm(QA, timex, timewave)

wave QA
wave timex
wave timewave

wave QA_Nor_oriFil
Duplicate/o QA QA_Nor_oriFil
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
	
	//Measure STDev in No Opto bit
	variable startRest = x2pnt(AVG_QA, timex[1]+5)
	variable stopRest = x2pnt(AVG_QA, timex[2])
	variable startStim = x2pnt(AVG_QA, timex[2]-2.5)
	variable stopStim = x2pnt(AVG_QA, timex[3]+2.5)
	
	wavestats/Q/r=(startRest*delta, stopRest*delta) AVG_QA
	variable RestStDev= V_sdev
	wavestats/Q/r=(startStim*delta, stopStim*delta) AVG_QA
	variable StimStDev= V_sdev
	
	Variable StDevFactor = 1.8
	
	//Normalize to No Opto Maximum
	variable StimNoOptoMax = V_max
	AVG_QA/=StimNoOptoMax
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells
	if (StimStDev <= RestStDev*StDevFactor)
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



function CalculateAverageANDAI (AVG_QA, timex)
	
	wave AVG_QA
	wave timex
	variable delta =dimdelta(AVG_QA,0)
	variable i
	variable nROI = dimsize (AVG_QA,1)
	wave ROIData
	make/o/n=(nROI,10) ROIData
	
for (i=0; i<nROI; i+=1)
//Opto
	//Extract Opto response
		variable start = timex[0]-4		
		variable stop = timex[1]+4
		duplicate/o/R=[x2pnt(AVG_QA,start),x2pnt(AVG_QA,stop)][i] AVG_QA temp_stim
	//Calculate baseline as the period right before the stimulus goes on.
		//wavestats/Q/R=(start, start+3.5) temp_stim
		//variable baseline = V_avg
		
	//Calculate Average responses
		wavestats/Q/R=(start+4.5, start+6.5) temp_stim
		variable AvgOpto_A = (V_avg)
		variable MaxOpto_A = (V_max)
		wavestats/Q/R=(start+12.5, start+14.5) temp_stim
		variable AvgOpto_B = (V_avg)
		variable MaxOpto_B = (V_max)
		variable AIOpto = ((AvgOpto_A-AvgOpto_B)/(AvgOpto_A+AvgOpto_B))

		ROIData[i][0] = AvgOpto_A
		ROIData[i][1] = MaxOpto_A
		ROIData[i][2] = AvgOpto_B
		ROIData[i][3] = MaxOpto_B
		ROIData[i][4] = AIOpto
		
//No Opto
	//Extract No Opto response
		variable start2 = timex[2]-4		
		variable stop2 = timex[3]+4
		duplicate/o/R=[x2pnt(AVG_QA,start2),x2pnt(AVG_QA,stop2)][i] AVG_QA temp_stim
		
	//Calculate Average responses
		wavestats/Q/R=(start2+4.5, start2+6.5) temp_stim
		variable AvgNoOpto_A = (V_avg)
		variable MaxNoOpto_A = (V_max)
		wavestats/Q/R=(start2+12.5, start2+14.5) temp_stim
		variable AvgNoOpto_B = (V_avg)
		variable MaxNoOpto_B = (V_max)
		variable AINoOpto = ((AvgNoOpto_A-AvgNoOpto_B)/(AvgNoOpto_A+AvgNoOpto_B))

		ROIData[i][5] = AvgNoOpto_A
		ROIData[i][6] = MaxNoOpto_A
		ROIData[i][7] = AvgNoOpto_B
		ROIData[i][8] = MaxNoOpto_B
		ROIData[i][9] = AINoOpto
endfor

killwaves temp_stim
	
end

function CalculateBleepAndRebound (AVG_QA, timex)
	
	wave AVG_QA
	wave timex
	variable delta =dimdelta(AVG_QA,0)
	variable i
	variable nROI = dimsize (AVG_QA,1)
	wave ROIData2
	make/o/n=(nROI,6) ROIData2
	
for (i=0; i<nROI; i+=1)
//Opto
	//Extract Opto response
		variable start = timex[0]-4
		variable stop = timex[1]+4
		duplicate/o/R=[x2pnt(AVG_QA,start),x2pnt(AVG_QA,stop)][i] AVG_QA temp_stim
		
	//Calculate baseline as the period right before the stimulus goes on.
		variable startRest = 7
		variable stopRest = timex[0]
		duplicate/o/R=[x2pnt(AVG_QA,startRest),x2pnt(AVG_QA,stopRest)][i] AVG_QA rest
		wavestats/Q rest
		variable threshold = 3
		variable baseline = threshold * V_sdev+V_avg
		
	//Calculate Delay to response
		FindLevels/Q/EDGE=1/N=1/R=(start+4, stop-4) temp_stim, baseline
		wave W_FindLevels
		variable Delay = W_FindLevels [0] -4-start

	//Calculate Rebound average and maximum
		wavestats/Q/R=(start+14.5, start+16.5) temp_stim
		variable AvgOpto_Reb = (V_avg)
		variable MaxOpto_Reb = (V_max)
		

	//Save Variables in wave
		ROIData2[i][0] = Delay
		ROIData2[i][1] = AvgOpto_Reb
		ROIData2[i][2] = MaxOpto_Reb

//No Opto
	//Extract No Opto response
		variable start2 = timex[2]-4		
		variable stop2 = timex[3]+4
		duplicate/o/R=[x2pnt(AVG_QA,start2),x2pnt(AVG_QA,stop2)][i] AVG_QA temp_stim
	
	//Calculate baseline as the period right before the stimulus goes on.
		variable startRest2 = timex[1]+7
		variable stopRest2 = timex[2]
		duplicate/o/R=[x2pnt(AVG_QA,startRest2),x2pnt(AVG_QA,stopRest2)][i] AVG_QA rest2
		wavestats/Q rest2
		variable threshold2 = 3
		variable baseline2 = threshold2 * V_sdev+V_avg
		
	//Calculate Delay to response
		FindLevels/Q/EDGE=1/N=1/R=(start2+4.5, stop2-4) temp_stim, baseline2
		variable Delay2 = W_FindLevels [0] -4 -start2

	//Calculate Rebound average and maximum
		wavestats/Q/R=(start2+14.5, start2+16.5) temp_stim
		variable AvgNoOpto_Reb = (V_avg)
		variable MaxNoOpto_Reb = (V_max)
		

	//Save Variables in wave
		ROIData2[i][3] = Delay2
		ROIData2[i][4] = AvgNoOpto_Reb
		ROIData2[i][5] = MaxNoOpto_Reb
endfor

killwaves temp_stim, W_FindLevels, rest, rest2
	
end


function FilterResponsiveROIQA_SDAVG_Norm(QA, timex, timewave)

wave QA
wave timex
wave timewave

wave QA_Nor_oriFil
Duplicate/o QA QA_Nor_oriFil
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
	
	//Measure Average and STDev in No Opto bit
	variable startRest = x2pnt(AVG_QA, timex[1]+5)
	variable stopRest = x2pnt(AVG_QA, timex[2])
	variable startStim = x2pnt(AVG_QA, timex[2]-2.5)
	variable stopStim = x2pnt(AVG_QA, timex[3]+2.5)
	
	wavestats/Q/r=(startRest*delta, stopRest*delta) AVG_QA
	variable RestStDev= V_sdev
	variable RestAvg = V_avg
	wavestats/Q/r=(startStim*delta, stopStim*delta) AVG_QA
	variable StimStDev= V_sdev
	variable StimAvg = V_avg
	
	Variable StDevFactor = 1.8
	Variable AvgFactor = 2
	
	//Normalize to No Opto Maximum
	variable StimNoOptoMax = V_max
	AVG_QA/=StimNoOptoMax
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells
	if (StimStDev <= RestStDev*StDevFactor)
		AVGTrial_QA[][j+1]= nan
		QA_Nor_oriFil[][j]=nan
	endif
	
	if (StimAvg <= RestAvg*AvgFactor)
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