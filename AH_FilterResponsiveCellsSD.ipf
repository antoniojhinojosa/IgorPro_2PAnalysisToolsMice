#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//Filters for responsive cells during No Opto stimulus. No Opto preceeds Opto.
//Averages QAs across trials.
//Stimulus period is exactly the defined by timewave.
//baseline period is the ISI removing the first 4 seconds after No Opto presentation (start of trial).
//baseline period defined after the No Opto Stimulus (2 in the trial).
//Filters the traces with Avg during Stimulus > Avg baseline + 3*SD baseline.


function FilterResponsiveROIQASD(QA, timex, avg_time, prepostStim)

wave QA
wave timex
wave avg_time
variable prepostStim
variable NumTimexTrial = 4, OptoIni = 2, NoOptoIni = 0
variable Delay = 0.5
Variable FilterOn = 1		//0 to remove the SD filter temporarily

wave QA_Nor_oriFil
Duplicate/o QA QA_Nor_oriFil
variable i, j
variable delta=DimDelta(QA, 0) 
variable nStim = dimsize(timex,0)
variable nROI = dimsize(QA,1)
String wavename = NameofWave(QA)

wave QAROI
variable trialsize =dimsize(avg_time,0)

if (nROI==0)
	nROI=1
endif

duplicate/o avg_time AVG_QA
wave AVGTrial_QA, AVGTrial_QA2
make/o/n=(trialsize) AVGTrial_QA
setscale/P x,0,delta, AVGTrial_QA
Variable/g nullROI = 0
for (j=0; j<nROI; j+=1)
	duplicate/o/R=[][j] QA QAROI
	AVG_QA=0
//Trial average
	for (i=0; i<nStim; i+=NumTimexTrial)
		//Cut trials
		variable start = x2pnt(QAROI, timex[i]-prepostStim)	
		variable stop = x2pnt(QAROI, timex[i+(NumTimexTrial-1)]+prepostStim) 
		duplicate/o/R=[start, stop][] QAROI tempQA
		setscale/P x,0,delta, tempQA
		
//NaNs to 0 to do the trial average
		tempQA = numtype(tempQA)==2 ? 0 : tempQA
		AVG_QA += tempQA[p]
	endfor
	
	AVG_QA /=(nStim/2)
	setscale/P x,0,delta, AVG_QA
	
//Measure STDev in No Opto bit
	times(avg_time)
	wave timex0
	variable startbase = x2pnt(AVG_QA, timex0[NoOptoIni]-(PrepostStim-4))
	variable stopbase = x2pnt(AVG_QA, timex0[NoOptoIni])
	variable startStim = x2pnt(AVG_QA, timex0[NoOptoIni]+Delay)
	variable stopStim = x2pnt(AVG_QA, timex0[NoOptoIni+1]+Delay)
	
	wavestats/Q/r=[startbase, stopbase] AVG_QA
	variable baseStDev= V_sdev
	variable baseAvg = V_avg
	wavestats/Q/r=[startStim, stopStim] AVG_QA
	variable StimStDev= V_sdev
	variable StimAvg = V_Avg
	
	Variable StDevFactor = 3
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells. Delete to Remove filter temporarily
	if (StimAvg <= baseStDev*StDevFactor+baseAvg && FilterOn == 1)
		AVGTrial_QA[][j+1]= nan
		QA_Nor_oriFil[][j]= nan
		nullROI+=1
	endif
endfor

DeletePoints/M=1 0,1, AVGTrial_QA
setscale/P x,0,delta, AVGTrial_QA

Killwaves AVGTrial_QA2, AVG_QA, QAROI, timex0

END

//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI.
//Input: Loco and No Loco QA trial averages and timewave of one trial.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 1.5 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Done in Opto and No Opto, and for Loco and No Loco waves.
//Output= two waves (Loco and No Loco) with all the variables: ROIData.

function CalculateAmplitudeANDAI (AVG_QALoco, AVG_QANoLoco, avg_time)
	
	wave AVG_QALoco
	wave AVG_QANoLoco
	wave avg_time
	times(avg_time)
	wave timex0
	Rename timex0, timexAvg
	wave timexAvg
	variable delta =dimdelta(avg_time,0)
	variable i,j
	
	//Trial variables
	variable Delay = 0.5, AmpWindow = 2
	variable PrePostStimulus = 10
	variable NumTimexTrial = 4, OptoTimexIni = 2, NoOptoTimexIni = 0
	
	//Loops Loco/NoLoco Opto/NoOpto
	Make/O/N=2/T ConditionList ={Nameofwave(AVG_QALoco), NameofWave(AVG_QANoLoco)}
	Make/O/N=2/T ConditionList2 ={"Loco", "NoLoco"}
	Variable ConditionListLength= dimsize(ConditionList, 0)
	
for (i=0; i<ConditionListLength; i+=1)
	String AVG_QAString = ConditionList[i]
	String ROIDataString = "ROIData" + ConditionList2[i]
	String nullROIString = "nullROIAI" + ConditionList2[i]
	wave AVG_QA
	duplicate/o $AVG_QAString, AVG_QA
	setscale/P x,0,delta, AVG_QA
	variable nROI = dimsize(AVG_QA,1)
	make/o/d/n=(nROI,11) ROIData
	variable nullROIAI=0

	for (j=0; j<nROI; j+=1)	
	
			duplicate/o/R=[][j] AVG_QA temp_stim
			Variable temp_stimAvg = mean(temp_stim)
			
			if (numtype(temp_stimAvg)!=2)
			//Calculate SD in initial ISI
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]-(Prepoststimulus-1), timexAvg[NoOptoTimexIni]) temp_stim
				Variable SDBase = V_sdev
			//Opto
				//Calculate Average responses
				wavestats/Q/R=(timexAvg[OptoTimexIni]+Delay, timexAvg[OptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgOpto_A = (V_avg)
				variable MaxOpto_A = (V_max)
				wavestats/Q/R=(timexAvg[OptoTimexIni+1]+Delay-AmpWindow, timexAvg[OptoTimexIni+1]+Delay) temp_stim
				variable AvgOpto_B = (V_avg)
				variable MaxOpto_B = (V_max)
				variable AIOpto = ((AvgOpto_A-AvgOpto_B)/(AvgOpto_A+AvgOpto_B))

				ROIData[j][0] = AvgOpto_A
				ROIData[j][1] = MaxOpto_A
				ROIData[j][2] = AvgOpto_B
				ROIData[j][3] = MaxOpto_B
				ROIData[j][4] = AIOpto
				
				SetDimLabel 1, 0, AvgIni_Opto, ROIData
				SetDimLabel 1, 1, MaxIni_Opto, ROIData
				SetDimLabel 1, 2, AvgFin_Opto, ROIData
				SetDimLabel 1, 3, MaxFin_Opto, ROIData
				SetDimLabel 1, 4, AIOpto, ROIData
		
		//No Opto
		
			//Calculate Average responses
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]+Delay, timexAvg[NoOptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgNoOpto_A = (V_avg)
				variable MaxNoOpto_A = (V_max)
				wavestats/Q/R=(timexAvg[NoOptoTimexIni+1]+Delay-AmpWindow, timexAvg[NoOptoTimexIni+1]+Delay) temp_stim
				variable AvgNoOpto_B = (V_avg)
				variable MaxNoOpto_B = (V_max)
				variable AINoOpto = ((AvgNoOpto_A-AvgNoOpto_B)/(AvgNoOpto_A+AvgNoOpto_B))

				ROIData[j][5] = AvgNoOpto_A
				ROIData[j][6] = MaxNoOpto_A
				ROIData[j][7] = AvgNoOpto_B
				ROIData[j][8] = MaxNoOpto_B
				ROIData[j][9] = AINoOpto
				ROIData[j][10] = SDBase
				
				SetDimLabel 1, 5, AvgIni_NoOpto, ROIData
				SetDimLabel 1, 6, MaxIni_NoOpto, ROIData
				SetDimLabel 1, 7, AvgFin_NoOpto, ROIData
				SetDimLabel 1, 8, MaxFin_NoOpto, ROIData
				SetDimLabel 1, 9, AI_NoOpto, ROIData
				SetDimLabel 1, 10, SDBaseline, ROIData
				
			//Restrict to AI between 1 and -1
				if(AIOpto > 1 || AIOpto < -1 || AINoOpto < -1 || AINoOpto > 1)
					ROIData [j][*] = NaN
					NullROIAI += 1
				endif
				
			else
				ROIData [j][*] = NaN
			endif
			
	endfor
	
	Rename ROIData, $ROIDataString
	Variable/g $nullROIString = nullROIAI
	Variable ROIDataAvg = mean(ROIData)
endfor

killwaves/Z temp_stim, AVG_QA, timexAvg, ConditionList, ConditionList2
	
end