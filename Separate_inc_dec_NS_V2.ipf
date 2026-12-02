#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.
#include <Percentile and Box Plot>

//This procedures calculates the trial averages and separate them according to their change with Opto.
//The categories are NS, Increase and decrease.
//Separation done with a TTest on the initial amplitude values in each trial. Not paired.
//No Opto preceeds Opto as described by NoOptoIni and OptoIni variables
//Averages QAs across trials separately Opto and NoOpto.
//Stimulus period is exactly the defined by timewave.
//Optional filter added based on SD, activate with FilterOn.
//baseline period is the ISI removing the first 4 seconds after No Opto presentation (start of trial).
//baseline period defined after the No Opto Stimulus (2 in the trial).
//Filters the traces with Avg during Stimulus > Avg baseline + 3*SD baseline, in No Opto.
//A 0.5 s delay is added when considering the initial response. 


function AvgTrialSeparateOpto(wave QA,wave timexO0, wave timexO1,wave avg_time,variable prepostStim)

variable NumTimexCond = 2, NoOptoIni = 0, OptoIni = 2
variable Delay = 0.5
variable AmpWindow = 2
Variable FilterOn = 0	//0 to remove the SD filter temporarily
Variable Pthreshold = 0.05
 	
variable i, j
variable delta=DimDelta(QA, 0) 
variable nStimO0 = dimsize(timexO0,0)
variable nStimO1 = dimsize(timexO1,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(QA)

wave QAROI
variable trialsize =dimsize(avg_time,0)

if (nROI==0)
	nROI=1
endif

times(avg_time)
wave timex0

variable startAvg = x2pnt(QA, timex0[0]-prepostStim)	
variable stopAvg = x2pnt(QA, timex0[1]+prepostStim) 
duplicate/o/free/r=[startAvg, stopAvg] avg_time AVG_QAO0
duplicate/o/free AVG_QAO0, AVG_QAO1
variable condsize = dimsize(AVG_QAO1,0)
//Correct for timex inconsistencies
if(condsize != trialsize/2 )
	Redimension/N=(condsize-1) AVG_QAO1
endif

Variable/g nullROI = 0

make/o/n=(nROI) OptoTestROI
duplicate QA, QA_OptoInc
duplicate QA, QA_OptoDec
duplicate QA, QA_OptoNS

//This loop goes through each ROI
for (j=0; j<nROI; j+=1)
	duplicate/o/R=[][j] QA QAROI
	AVG_QAO0=0
	AVG_QAO1=0

//Trial average in Opto and NoOpto and joining both in the average
//NoOpto = O0
	make/o/n=(nStimO0/2) IniAmpO0
	make/o/n=(nStimO1/2) IniAmpO1
	
	for (i=0; i<nStimO0; i+=NumTimexCond)
		//Cut trials
		variable start = x2pnt(QA, timexO0[i]-prepostStim)	
		variable stop = x2pnt(QA, timexO0[i+(NumTimexCond-1)]+prepostStim)
		
		variable startIni = x2pnt(QA, timexO0[i]+Delay)	
		variable stopIni = x2pnt(QA, timexO0[i]+Delay+AmpWindow)
		
		duplicate/o/R=[start, stop][] QAROI tempQA
		setscale/P x,0,delta, tempQA
		variable baseline_start00= x2pnt(QA, timexO0[i]-5)
		variable baseline_end00= x2pnt(QA, timexO0[i])
		///o/R=[startIni1, stopIni1][] QAROI IniAmptempO1
		wavestats/q/R=[baseline_start00, baseline_end00] QAROI
		variable baseline00 =V_Avg 
		
		duplicate/o/R=[startIni, stopIni][] QAROI IniAmptempO0
		wavestats/q IniAmptempO0
		
		IniAmpO0[i/2] = V_Avg-baseline00
		
		AVG_QAO0 += tempQA[p]
	endfor
	AVG_QAO0 /=(nStimO0/2)
	setscale/P x,0,delta, AVG_QAO0
	
//Opto = O1
	for (i=0; i<nStimO1; i+=NumTimexCond)
		//Cut trials
		start = x2pnt(QAROI, timexO1[i]-prepostStim)	
		stop = x2pnt(QAROI, timexO1[i+(NumTimexCond-1)]+prepostStim) 
		duplicate/free/o/R=[start, stop][] QAROI tempQA1
		setscale/P x,0,delta, tempQA1
		
		variable baseline_start= x2pnt(QA, timexO1[i]-5)
		variable baseline_end= x2pnt(QA, timexO1[i])
		wavestats/q/R=[baseline_start, baseline_end] QAROI
		variable baseline =V_Avg
		
		
		variable startIni1 = x2pnt(QA, timexO1[i]+Delay)	
		variable stopIni1 = x2pnt(QA, timexO1[i]+Delay+AmpWindow)
		
		duplicate/o/R=[startIni1, stopIni1][] QAROI IniAmptempO1
		wavestats/q IniAmptempO1
		
		IniAmpO1[i/2] = V_Avg-baseline
		

		AVG_QAO1 += tempQA1[p]
	endfor
	

//Calculate T-test for initial amplitude in all Trials
StatsTTest/ALPH=(Pthreshold)/q  IniAmpO0,IniAmpO1

wave W_StatsTTest

	if (W_StatsTTest[%Accept] == 1)
		OptoTestROI[j] = 0
		QA_OptoInc[][j] = NaN 
		QA_OptoDec[][j] = NaN
	endif
	
	if (W_StatsTTest[%Accept] == 0)
		QA_OptoNS[][j] = NaN
		if (W_StatsTTest[%avg1] > W_StatsTTest[%avg2])
			OptoTestROI[j] = -1
			QA_OptoInc[][j] = NaN
			else 
				OptoTestROI[j] = 1
				QA_OptoDec[][j] = NaN
		endif
	endif			


		
	AVG_QAO1 /=(nStimO1/2)
	setscale/P x,0,delta, AVG_QAO1
	
	if( NoOptoIni < OptoIni)
		concatenate/o/np=0 {AVG_QAO0,AVG_QAO1}, AVG_QA
	elseif (NoOptoIni > OptoIni)
		concatenate/o/np=0 {AVG_QAO1, AVG_QAO0}, AVG_QA
	endif
	
//Measure STDev in No Opto bit
	variable startbase = x2pnt(AVG_QA, timex0[NoOptoIni]-(PrepostStim-4))
	variable stopbase = x2pnt(AVG_QA, timex0[NoOptoIni])
	variable startStim = x2pnt(AVG_QA, timex0[NoOptoIni]+Delay)
	variable stopStim = x2pnt(AVG_QA, timex0[NoOptoIni+1])

//Measure STDev in Opto bit
	variable startOpto = x2pnt(AVG_QA, timex0[OptoIni]+Delay)
	variable stopOpto = x2pnt(AVG_QA, timex0[OptoIni+1])

	
	
	wavestats/Q/r=[startbase, stopbase] AVG_QA
	variable baseStDev= V_sdev
	variable baseAvg = V_avg
	wavestats/Q/r=[startStim, stopStim] AVG_QA
	variable StimStDev= V_sdev
	variable StimAvg = V_Avg
	wavestats/Q/r=[startOpto, stopOpto] AVG_QA
	variable OptoStDev= V_sdev
	variable OptoAvg = V_avg
	

	
	Variable StDevFactor = 3
	
	//Concatenate all ROIs
	Concatenate/np=1 {AVG_QA} , AVGTrial_QA
	
	//Eliminate no responsive cells.
	if (StimAvg <= baseStDev*StDevFactor+baseAvg && FilterOn == 1) //&& OptoAvg <= baseStDev*StDevFactor+baseAvg
		AVGTrial_QA[][j+1]= nan
		nullROI+=1
	endif
endfor

Killwaves QAROI, timex0, AVG_QA, AVGTrial_QA, IniAmptempO0, IniAmptempO1, tempQA1

END

//This funtion splits TrialAvgQA and QA wave into increase, decrease and ns with opto.
 
Function SeparateTrialAvgOpto(wave AVGTrial_QA, wave QA, wave OptoTestROI)
	
	variable nROI = dimsize(AVGTrial_QA,1)
	duplicate/o AVGTrial_QA, AVGTrial_QA_OptoInc
	duplicate/o AVGTrial_QA, AVGTrial_QA_OptoDec
	duplicate/o AVGTrial_QA, AVGTrial_QA_OptoNS
	
	duplicate/o QA, QA_OptoInc
	duplicate/o QA, QA_OptoDec
	duplicate/o QA, QA_OptoNS
	
	variable i
	
	for(i=0;i<nROI;i+=1)
		if (OptoTestROI[i] == 0)
			AVGTrial_QA_OptoInc[][i] = NaN 
			AVGTrial_QA_OptoDec[][i] = NaN
			QA_OptoInc[][i] = NaN 
			QA_OptoDec[][i] = NaN
		endif
		
		if (OptoTestROI[i] == -1)
			AVGTrial_QA_OptoInc[][i] = NaN 
			AVGTrial_QA_OptoNS[][i] = NaN
			QA_OptoInc[][i] = NaN 
			QA_OptoNS[][i] = NaN

		endif
		
		if (OptoTestROI[i] == 1)
			AVGTrial_QA_OptoNS[][i] = NaN 
			AVGTrial_QA_OptoDec[][i] = NaN
			QA_OptoNS[][i] = NaN 
			QA_OptoDec[][i] = NaN
		endif
	endfor

END
//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI. It does it substracting the baseline of the ISI of each tr
//Input:QA traces of Inc, Dec and NS; and timewave.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 2 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Also calculates the amplitude ratio (Opto/NoOpto) and AI Delta (Opto-NoOpto)
//Done in Opto and No Opto, and for Increasing, Decreasing and Non significant waves.
//Output= Three waves (Inc, Dec, NS) with all the variables: ROIData.

function CalculateAmpANDAI2(wave QAInc,wave QADec,wave QANS,wave timex_L1O0,wave timex_L1O1)
	
	variable delta =dimdelta(QAInc,0)
	variable i,j,k,l
	
	//Trial variables
	variable Delay = 1, AmpWindow = 2
	variable BaseWindow = 5
	variable TrialNum_O0 = dimsize(timex_L1O0,0)
	variable TrialNum_O1 = dimsize(timex_L1O1,0)
	
//Loops Inc/Dec Opto/NoOpto
	Make/O/N=2/T ConditionList ={Nameofwave(QAInc), NameofWave(QADec), NameofWave(QANS)}
	Make/O/N=2/T ConditionList2 ={"Inc", "Dec", "NS"}
	Variable ConditionListLength= dimsize(ConditionList, 0)
	
for (i=0; i<ConditionListLength; i+=1)
	String AVG_QAString = ConditionList[i]
	String ROIDataString = "ROIData" + ConditionList2[i]
	String nullROIString = "nullROIAI" + ConditionList2[i]
	wave AVG_QA
	duplicate/o $AVG_QAString, AVG_QA
	setscale/P x,0,delta, AVG_QA
	variable nROI = dimsize(AVG_QA,1)
	make/o/d/n=(nROI,15) ROIData
	ROIData = NaN
	
	variable nullROIAI=0
	make/free/o/d/n=(TrialNum_O1/2) AvgBase_O1,AvgOpto_A, MaxOpto_A,AvgOpto_B,MaxOpto_B,AIOpto,Avg10Opto
	make/free/o/d/n=(TrialNum_O0/2) AVgBase_O0, AvgNoOpto_A, MaxNoOpto_A, AvgNoOpto_B, MaxNoOpto_B, Avg10NoOpto, AINoOpto
	
	for (j=0; j<nROI; j+=1)
	
			duplicate/o/R=[][j] AVG_QA temp_stim
			Variable temp_stimAvg = mean(temp_stim)
			
			if (numtype(temp_stimAvg)!=2)
			
	//Opto
			for(k=0; k<TrialNum_O1; k+=2)
			
			//Calculate SD
				wavestats/Q/R=(timex_L1O1[k]- BaseWindow, timex_L1O1[k]) temp_stim
				AvgBase_O1[k/2] = V_avg
			
			//Calculate Amplitude and AI
				wavestats/Q/R=(timex_L1O1[k]+Delay, timex_L1O1[k]+Delay+AmpWindow) temp_stim
				AvgOpto_A[k/2] = (V_avg - AvgBase_O1[k/2])
				MaxOpto_A[k/2] = (V_max - AvgBase_O1[k/2])
				wavestats/Q/R=(timex_L1O1[k+1]-AmpWindow, timex_L1O1[k+1]) temp_stim
				AvgOpto_B[k/2] = (V_avg - AvgBase_O1[k/2])
				MaxOpto_B[k/2] = (V_max - AvgBase_O1[k/2])
				AIOpto[k/2] = ((AvgOpto_A[k/2]-AvgOpto_B[k/2])/(AvgOpto_A[k/2]+AvgOpto_B[k/2]))
				//Average response in 10s
				wavestats/Q/R=(timex_L1O1[k]+Delay, timex_L1O1[k+1]) temp_stim
				Avg10Opto[k/2] = (V_avg - AvgBase_O1)
			endfor

				ROIData[j][0] = mean(AvgOpto_A)
				ROIData[j][1] = mean(MaxOpto_A)
				ROIData[j][2] = mean(AvgOpto_B)
				ROIData[j][3] = mean(MaxOpto_B)
				ROIData[j][4] = mean(Avg10Opto)
				ROIData[j][5] = mean(AIOpto)
				
				SetDimLabel 1, 0, AvgIni_Opto, ROIData
				SetDimLabel 1, 1, MaxIni_Opto, ROIData
				SetDimLabel 1, 2, AvgFin_Opto, ROIData
				SetDimLabel 1, 3, MaxFin_Opto, ROIData
				SetDimLabel 1, 4, AvgAmp_Opto, ROIData
				SetDimLabel 1, 5, AI_Opto, ROIData
			
	//No Opto
			for(l=0; l<TrialNum_O0; l+=2)

			//Calculate SD
				wavestats/Q/R=(timex_L1O0[l]- BaseWindow, timex_L1O0[l]) temp_stim
				AVgBase_O0[l/2] = V_avg
		
			//Calculate Amplitude and AI
				wavestats/Q/R=(timex_L1O0[l]+Delay, timex_L1O0[l]+Delay+AmpWindow) temp_stim
				AvgNoOpto_A[l/2] = (V_avg - AvgBase_O0[l/2])
				MaxNoOpto_A[l/2] = (V_max - AvgBase_O0[l/2])
				wavestats/Q/R=(timex_L1O0[l+1]-AmpWindow, timex_L1O0[l+1]) temp_stim
				AvgNoOpto_B[l/2] = (V_avg - AvgBase_O0[l/2])
				MaxNoOpto_B[l/2] = (V_max - AvgBase_O0[l/2])
				AINoOpto[l/2] = ((AvgNoOpto_A[l/2]-AvgNoOpto_B[l/2])/(AvgNoOpto_A[l/2]+AvgNoOpto_B[l/2]))
			//Average response in 10s
				wavestats/Q/R=(timex_L1O0[l]+Delay, timex_L1O0[l+1]) temp_stim
				Avg10NoOpto[l/2] = (V_avg - AvgBase_O0[l/2])
			endfor

				ROIData[j][6] = mean(AvgNoOpto_A)
				ROIData[j][7] = mean(MaxNoOpto_A)
				ROIData[j][8] = mean(AvgNoOpto_B)
				ROIData[j][9] = mean(MaxNoOpto_B)
				ROIData[j][10] = mean(Avg10NoOpto)
				ROIData[j][11] = mean(AINoOpto)
				
				//Add Delta of Amplitudes and Delta AI to ROIData
				
				ROIData[j][12] = mean(AvgOpto_A)-mean(AvgNoOpto_A)
				ROIData[j][13] = mean(AvgOpto_B)-mean(AvgNoOpto_B)
				ROIData[j][14] = mean(AIOpto)-mean(AINoOpto)
				
				SetDimLabel 1, 6, AvgIni_NoOpto, ROIData
				SetDimLabel 1, 7, MaxIni_NoOpto, ROIData
				SetDimLabel 1, 8, AvgFin_NoOpto, ROIData
				SetDimLabel 1, 9, MaxFin_NoOpto, ROIData
				SetDimLabel 1, 10, AvgAmp_NoOpto, ROIData
				SetDimLabel 1, 11, AI_NoOpto, ROIData
				SetDimLabel 1, 12, DeltaIniAmp, ROIData
				SetDimLabel 1, 13, DeltaFinAmp, ROIData
				SetDimLabel 1, 14, DeltaAI, ROIData
				
			endif
			
	endfor
	
	Rename ROIData, $ROIDataString
	Variable/g $nullROIString = nullROIAI
	Variable ROIDataAvg = mean(ROIData)
endfor

killwaves/Z temp_stim, AVG_QA, timexAvg, ConditionList, ConditionList2
	
end


//This function filters Avg QA and ROIData according to AI -1>AI<1

Function FilterAIValue(wave QA_Avg, wave ROIData)

	variable nROI = dimsize(QA_Avg,1)
	variable i
	
	for(i=0;i<nROI;i+=1)
		variable AIOpto = ROIData[i][%AI_Opto]
		variable AINoOpto = ROIData[i][%AI_NoOpto]
		//Restrict to AI between 1 and -1.
		if(AIOpto > 1 || AIOpto < -1 || AINoOpto < -1 || AINoOpto > 1)
			ROIData [i][*] = NaN
			QA_Avg[][i] = NaN
		endif
	endfor
END


//This function filters Avg QA and ROIData according to AI >0<
//It also prepares the data to deconvolve for the model: avg, sem and separate opto noopto.

Function FilterAIValueDepSen(wave QA_Avg, wave ROIData)

	variable nROI = dimsize(QA_Avg,1)
	variable i
	duplicate QA_Avg, QA_Avg_Dep
	duplicate QA_Avg, QA_Avg_Sen
	duplicate QA_Avg, QA_Avg_NA
	
	for(i=0;i<nROI;i+=1)
		variable AINoOpto = ROIData[i][%AI_NoOpto]
		//Separate Depressors from sensitizers
		if(AINoOpto < -0.3)
			QA_Avg_Dep[][i] = NaN
			QA_Avg_NA[][i] = NaN
		elseif (AINoOpto > 0.10)
			QA_Avg_Sen[][i] = NaN
			QA_Avg_NA[][i] = NaN
		else
			QA_Avg_Dep[][i] = NaN
			QA_Avg_Sen[][i] = NaN
		endif
	endfor
	removenanscolumns(QA_Avg_Dep)
	removenanscolumns(QA_Avg_NA)
	removenanscolumns(QA_Avg_Sen)
	
	//Create Avg and SEM trace
	variable delta = dimdelta(QA_Avg,0)
	matrixop/o QA_Norx2_Dep_Avg = (averageCols(QA_Avg_Dep^t))^t
	matrixop/o QA_Norx2_Dep_SEM = (sqrt(varCols(QA_Avg_Dep^t))/sqrt(numrows(QA_Avg_Dep^t)))^t
	matrixop/o QA_Norx2_NA_Avg = (averageCols(QA_Avg_NA^t))^t
	matrixop/o QA_Norx2_NA_SEM = (sqrt(varCols(QA_Avg_NA^t))/sqrt(numrows(QA_Avg_NA^t)))^t
	matrixop/o QA_Norx2_Sen_Avg = (averageCols(QA_Avg_Sen^t))^t
	matrixop/o QA_Norx2_Sen_SEM = (sqrt(varCols(QA_Avg_Sen^t))/sqrt(numrows(QA_Avg_Sen^t)))^t
	setscale/P x,0,delta, QA_Norx2_Dep_Avg,QA_Norx2_Dep_SEM,QA_Norx2_NA_Avg,QA_Norx2_NA_SEM,QA_Norx2_Sen_Avg,QA_Norx2_Sen_SEM
	
	
	//Cut opto and no opto
	variable QASize = dimsize(QA_Avg,0)
	
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_Avg, QA_Norx2_Dep_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_SEM, QA_Norx2_Dep_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_Avg, QA_Norx2_NA_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_SEM, QA_Norx2_NA_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_Avg, QA_Norx2_Sen_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_SEM, QA_Norx2_Sen_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_SEM
	
	setscale/P x,0,delta, QA_Norx2_Dep_Avg_Opto, QA_Norx2_Dep_SEM_Opto, QA_Norx2_NA_Avg_Opto, QA_Norx2_NA_SEM_Opto, QA_Norx2_Sen_Avg_Opto, QA_Norx2_Sen_SEM_Opto
END

//This function filters Avg QA and ROIData according to AI and divides them in 3 quantiles.
//It also prepares the data to deconvolve for the model: avg, sem and separate opto noopto.


Function FilterAIPerDepSen2(wave QA_Avg, wave ROIData)

	variable nROI = dimsize(QA_Avg,1)
	variable i
	variable AI_NoOpto, AI_NoOptoCol = 18
	variable QASize = dimsize(QA_Avg,0)
	duplicate QA_Avg, QA_Avg_Dep
	duplicate QA_Avg, QA_Avg_Sen
	duplicate QA_Avg, QA_Avg_NA
	duplicate ROIData, ROIData_Dep
	duplicate ROIData, ROIData_Sen
	duplicate ROIData, ROIData_NA
	QA_Avg_Dep[][] = NaN
	QA_Avg_Sen[][] = NaN
	QA_Avg_NA[][] = NaN
	ROIData_Dep[][] = NaN
	ROIData_Sen[][] = NaN
	ROIData_NA[][] = NaN


	duplicate/r=[][AI_NoOptoCol] ROIData, AI_NoOptoWave
	variable  QAthird = round(nROI/3)
	 
	sort AI_NoOptoWave, AI_NoOptoWave
	variable Per_33v = AI_NoOptoWave[QAthird-1]
	variable Per_66v = AI_NoOptoWave[2*QAthird-1]
	
	for(i=0;i<nROI;i+=1)
		Variable AINoOpto = ROIData[i][%AI_NoOpto]
		//Separate Depressors from sensitizers
		if(AINoOpto <= Per_33v)
		
			QA_Avg_Sen[][i] = QA_Avg[p][i]
			ROIData_Sen[i][] = ROIData[i][q]
			
		endif
		if (AINoOpto <= Per_66v && AINoOpto > Per_33v)
		
			QA_Avg_NA[][i] = QA_Avg[p][i]
			ROIData_NA[i][] = ROIData[i][q]
			
		endif
			
		if (AINoOpto > Per_66v)

			QA_Avg_Dep[][i] = QA_Avg[p][i]
			ROIData_Dep[i][] = ROIData[i][q]
			
		endif
	endfor
	removenanscolumns(QA_Avg_Dep)
	removenanscolumns(QA_Avg_NA)
	removenanscolumns(QA_Avg_Sen)
	removenansrows(ROIData_Dep)
	removenansrows(ROIData_NA)
	removenansrows(ROIData_Sen)
	
	
	//Create Avg and SEM trace
	variable delta = dimdelta(QA_Avg,0)
	matrixop/o QA_Norx2_Dep_Avg = (averageCols(QA_Avg_Dep^t))^t
	matrixop/o QA_Norx2_Dep_SEM = (sqrt(varCols(QA_Avg_Dep^t))/sqrt(numrows(QA_Avg_Dep^t)))^t
	matrixop/o QA_Norx2_NA_Avg = (averageCols(QA_Avg_NA^t))^t
	matrixop/o QA_Norx2_NA_SEM = (sqrt(varCols(QA_Avg_NA^t))/sqrt(numrows(QA_Avg_NA^t)))^t
	matrixop/o QA_Norx2_Sen_Avg = (averageCols(QA_Avg_Sen^t))^t
	matrixop/o QA_Norx2_Sen_SEM = (sqrt(varCols(QA_Avg_Sen^t))/sqrt(numrows(QA_Avg_Sen^t)))^t
	setscale/P x,0,delta, QA_Norx2_Dep_Avg,QA_Norx2_Dep_SEM,QA_Norx2_NA_Avg,QA_Norx2_NA_SEM,QA_Norx2_Sen_Avg,QA_Norx2_Sen_SEM
	
	
	//Cut opto and no opto
	
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_Avg, QA_Norx2_Dep_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_SEM, QA_Norx2_Dep_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_Avg, QA_Norx2_NA_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_SEM, QA_Norx2_NA_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_Avg, QA_Norx2_Sen_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_SEM, QA_Norx2_Sen_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_SEM
	
	setscale/P x,0,delta, QA_Norx2_Dep_Avg_Opto, QA_Norx2_Dep_SEM_Opto, QA_Norx2_NA_Avg_Opto, QA_Norx2_NA_SEM_Opto, QA_Norx2_Sen_Avg_Opto, QA_Norx2_Sen_SEM_Opto

END


//20260809 This function sorts QA waves and data based on AI in 3 tertiles: Sensitizers, Intermediate and Depressors
//Adjust working directory before using.dup

Function SortDepSen(wave QA_Avg, wave ROIData, wave AI)

	variable nROI = dimsize(QA_Avg,1)
	variable i
	variable AI_NoOpto
	variable QASize = dimsize(QA_Avg,0)
	string workingdir = "root:AllDataLoco:"
	duplicate QA_Avg, QA_Avg_Dep
	duplicate QA_Avg, QA_Avg_Sen
	duplicate QA_Avg, QA_Avg_NA
	duplicate ROIData, ROIData_Dep
	duplicate ROIData, ROIData_Sen
	duplicate ROIData, ROIData_NA
	QA_Avg_Dep[][] = NaN
	QA_Avg_Sen[][] = NaN
	QA_Avg_NA[][] = NaN
	ROIData_Dep[][] = NaN
	ROIData_Sen[][] = NaN
	ROIData_NA[][] = NaN


	variable  QAthird = round(nROI/3)
	
	duplicate/free AI, AI_NoOptoWave 
	sort AI_NoOptoWave, AI_NoOptoWave
	variable Per_33v = AI_NoOptoWave[QAthird-1]
	variable Per_66v = AI_NoOptoWave[2*QAthird-1]
	
	for(i=0;i<nROI;i+=1)
		Variable AINoOpto = AI[i]
		//Separate Depressors from sensitizers
		if(AINoOpto <= Per_33v)
		
			QA_Avg_Sen[][i] = QA_Avg[p][i]
			ROIData_Sen[i][] = ROIData[i][q]
			
		endif
		if (AINoOpto <= Per_66v && AINoOpto > Per_33v)
		
			QA_Avg_NA[][i] = QA_Avg[p][i]
			ROIData_NA[i][] = ROIData[i][q]
			
		endif
			
		if (AINoOpto > Per_66v)

			QA_Avg_Dep[][i] = QA_Avg[p][i]
			ROIData_Dep[i][] = ROIData[i][q]
			
		endif
	endfor
	removenanscolumns(QA_Avg_Dep)
	removenanscolumns(QA_Avg_NA)
	removenanscolumns(QA_Avg_Sen)
	removenansrows(ROIData_Dep)
	removenansrows(ROIData_NA)
	removenansrows(ROIData_Sen)
	
	
	//Create Avg and SEM trace
	variable delta = dimdelta(QA_Avg,0)
	matrixop/o QA_Norx2_Dep_Avg = (averageCols(QA_Avg_Dep^t))^t
	matrixop/o QA_Norx2_Dep_SEM = (sqrt(varCols(QA_Avg_Dep^t))/sqrt(numrows(QA_Avg_Dep^t)))^t
	matrixop/o QA_Norx2_NA_Avg = (averageCols(QA_Avg_NA^t))^t
	matrixop/o QA_Norx2_NA_SEM = (sqrt(varCols(QA_Avg_NA^t))/sqrt(numrows(QA_Avg_NA^t)))^t
	matrixop/o QA_Norx2_Sen_Avg = (averageCols(QA_Avg_Sen^t))^t
	matrixop/o QA_Norx2_Sen_SEM = (sqrt(varCols(QA_Avg_Sen^t))/sqrt(numrows(QA_Avg_Sen^t)))^t
	setscale/P x,0,delta, QA_Norx2_Dep_Avg,QA_Norx2_Dep_SEM,QA_Norx2_NA_Avg,QA_Norx2_NA_SEM,QA_Norx2_Sen_Avg,QA_Norx2_Sen_SEM
	
	
	//Cut opto and no opto
	
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_Avg, QA_Norx2_Dep_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Dep_SEM, QA_Norx2_Dep_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Dep_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_Avg, QA_Norx2_NA_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_NA_SEM, QA_Norx2_NA_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_NA_SEM
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_Avg, QA_Norx2_Sen_Avg_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_Avg
	duplicate/r=[QASize/2,QASize-1] QA_Norx2_Sen_SEM, QA_Norx2_Sen_SEM_Opto
	DeletePoints QASize/2,QASize/2, QA_Norx2_Sen_SEM
	
	setscale/P x,0,delta, QA_Norx2_Dep_Avg_Opto, QA_Norx2_Dep_SEM_Opto, QA_Norx2_NA_Avg_Opto, QA_Norx2_NA_SEM_Opto, QA_Norx2_Sen_Avg_Opto, QA_Norx2_Sen_SEM_Opto
	
	//Calculate average and sem of variables
	variable AvgAmpCol = 17, IntegralCol = 22
	Make/N=3/D AvgAmp_SenNADep_Avg,AvgAmp_SenNADep_SEM
	Make/N=3/D Integral_SenNADep_Avg,Integral_SenNADep_SEM
	
	//AvgAmp
	duplicate/free/r=[][AvgAmpCol] ROIData_Sen, AvgAmp_Sen
	wavestats/q AvgAmp_Sen
	AvgAmp_SenNADep_Avg[0] = V_avg
	AvgAmp_SenNADep_SEM[0] = V_sem
	
	
	duplicate/free/r=[][AvgAmpCol] ROIData_NA, AvgAmp_NA
	wavestats/q AvgAmp_NA
	AvgAmp_SenNADep_Avg[1] = V_avg
	AvgAmp_SenNADep_SEM[1] = V_sem
	
	
	duplicate/free/r=[][AvgAmpCol] ROIData_Dep, AvgAmp_Dep
	wavestats/q AvgAmp_Dep
	AvgAmp_SenNADep_Avg[2] = V_avg
	AvgAmp_SenNADep_SEM[2] = V_sem
	
	//Integral
	//duplicate/free/r=[][IntegralCol] ROIData_Sen, Integral_Sen
	IntegralTraces(QA_Avg_Sen)
	wave QA_integral
	//Rename QA_integral, Integral_Sen
	wavestats/q QA_integral
	Integral_SenNADep_Avg[0] = V_avg
	Integral_SenNADep_SEM[0] = V_sem
	
	IntegralTraces(QA_Avg_NA)
	//Rename QA_integral, Integral_NA
	wavestats/q QA_integral
	Integral_SenNADep_Avg[1] = V_avg
	Integral_SenNADep_SEM[1] = V_sem
	
	IntegralTraces(QA_Avg_Dep)
	//Rename QA_integral, Integral_Dep
	wavestats/q QA_integral
	Integral_SenNADep_Avg[2] = V_avg
	Integral_SenNADep_SEM[2] = V_sem
	
	//Move Waves to Folder
	string QAname = Nameofwave(QA_Avg)
	variable NameLen = strlen(QAname)
	QAname = QAname[6,NameLen]
	string foldername = workingdir + QAname
	NewDataFolder $foldername
	//string RefQAname = "*" + QAname
	
	string listofwaves = wavelist("*Sen*", ";", "") + wavelist("*Dep*", ";", "") + wavelist("*NA*", ";", "")
	variable k, numwaves = itemsinlist(listofwaves)
	
	for(k=0;k<numwaves;k+=1)
		
		
		string thiswave = StringFromList(k, listofwaves)
		string thisfolder = foldername + ":" + thiswave
		
		if(waveexists($thiswave) == 1)
			MoveWave $thiswave, $thisfolder
		endif
		
	endfor	
	
END

//This function filters Avg QA and ROIData according to Speed
//It also prepares the data to deconvolve for the model: avg, sem and separate opto noopto.

Function FilterSpeedValue(wave QA_Avg, wave ROIData)

	variable nROI = dimsize(QA_Avg,1)
	variable i,j
	variable delta = dimdelta(QA_Avg,0)
	
	variable nBins = 8
	variable Binwidth = 7.5
	variable StartPoint = 6
	Make/O/N=(nBins) AmpAvg_Bins = 0
	Make/O/N=(nBins) AmpSEM_Bins = 0
	Make/O/N=(nBins) SpeedUpThr = 0
	Make/O/N=(nBins) SpeedLowThr = 0
	string NameQA = "QA_Avg_Bin", NameData = "ROIData_Bin"

	for(j=0;j<nBins;j+=1)
	
		string thisNameQA = NameQA + num2str(j)
		string thisNameData = NameData + num2str(j)
		duplicate/o QA_Avg, $thisNameQA
		duplicate/o ROIData, $thisNameData
		wave thisQA = $thisNameQA
		wave thisROIData = $thisNameData
		thisQA = Nan
		thisROIData = Nan
		
	endfor
	string QA_Avg_List = wavelist("QA_Avg_Bin*", ";", "")
	string ROIData_List = wavelist("ROIData_Bin*", ";", "")
	
	for(i=0;i<nROI;i+=1)
		
		variable Speed = ROIData[i][%Speed]
		
		//Separate based on Speed
		for(j=0;j<nBins;j+=1)
		
			variable lowerThr = Startpoint +  Binwidth*j
			variable upperThr = Startpoint +  Binwidth*(j+1)
			
			if(Speed >= lowerThr && Speed < upperThr)
			
				thisNameQA = StringFromList(j, QA_Avg_List)
				thisNameData = StringFromList(j, ROIData_List)
				wave thisQA = $thisNameQA
				wave thisROIData = $thisNameData
				thisQA[][i] = QA_Avg[p][i]
				thisROIData[i][] = ROIData[i][q]
				
			endif
			if(i == 0)
				
				SpeedLowThr[j] = lowerThr
				SpeedUpThr[j] = upperThr
				
			endif
		endfor
	endfor
	

	variable numwaves = itemsInList(QA_Avg_List)
	
	for(j=0;j<numwaves;j+=1)
		thisNameQA = StringFromList(j, QA_Avg_List)
		thisNameData = StringFromList(j, ROIData_List)
		removenanscolumns($thisNameQA)
		removenansrows($thisNameData)
		string newnameAvg = thisNameQA + "_Avg"
		string newnameSEM = thisNameQA + "_SEM"

		wave thisQA = $thisNameQA
		wave thisROIData = $thisNameData
		matrixop/o $newnameAvg = (averageCols(thisQA^t))^t
		matrixop/o $newnameSEM = (sqrt(varCols(thisQA^t))/sqrt(numrows(thisQA^t)))^t
		setscale/P x,0,delta, $newnameAvg
		setscale/P x,0,delta, $newnameSEM
		
		//CalculateAvgAmplitude per Bin
		wavestats/q/rmd=[][17] thisROIData
		AmpAvg_Bins[j] = V_avg
		AmpSEM_Bins[j] = V_sem
		
		
	endfor
	
END


Function BinaryThreshold(wave Noise)
	
	variable numROI = dimsize(Noise,0)
	variable i, Thr = 3
	string name = nameofwave(Noise) + "_bin"
	duplicate/o Noise, Noise_bin 
	
	for(i=0;i<numROI;i+=1)
		
		variable thisROI = Noise[i]
		
		if(thisROI > thr)
		
			Noise_bin[i] = 0
			
		elseif(thisROI <= Thr)
		
			Noise_bin[i] = 1
			
		endif
	endfor
	
	Rename Noise_bin, $name
	
END