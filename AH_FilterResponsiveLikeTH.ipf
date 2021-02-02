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
variable NumTimexTrial = 4, OptoIni = 0, NoOptoIni = 2
variable Delay = 0.5
Variable FilterOn = 1		//0 to remove the SD filter temporarily
Variable StDevFactor = 2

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
	variable startbase = x2pnt(AVG_QA, timex0[NoOptoIni]-(PrepostStim-6))
	variable stopbase = x2pnt(AVG_QA, timex0[NoOptoIni])
	variable startStim = x2pnt(AVG_QA, timex0[NoOptoIni]+Delay)
	variable stopStim = x2pnt(AVG_QA, timex0[NoOptoIni+1]+Delay)
	
	wavestats/Q/r=[startbase, stopbase] AVG_QA
	variable baseStDev= V_sdev
	variable baseAvg = V_avg
	wavestats/Q/r=[startStim, stopStim] AVG_QA
	variable StimStDev= V_sdev
	variable StimAvg = V_Avg
	
	
	
//Meadure STDev in Opto Bit
	variable startbaseO = x2pnt(AVG_QA, timex0[OptoIni]-(PrepostStim-6))
	variable stopbaseO = x2pnt(AVG_QA, timex0[OptoIni])
	variable startStimO = x2pnt(AVG_QA, timex0[OptoIni]+Delay)
	variable stopStimO = x2pnt(AVG_QA, timex0[OptoIni+1]+Delay)
	
	wavestats/Q/r=[startbaseO, stopbaseO] AVG_QA
	variable baseStDevO= V_sdev
	variable baseAvgO = V_avg
	wavestats/Q/r=[startStimO, stopStimO] AVG_QA
	variable StimStDevO= V_sdev
	variable StimAvgO = V_Avg
	
	//Concatenate all ROIs
	Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
	variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
	make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
	AVGTrial_QA = AVGTrial_QA2
	
	//Eliminate no responsive cells.
	if ((StimAvg <= baseStDev*StDevFactor+baseAvg || StimAvgO <= baseStDevO*StDevFactor+baseAvgO) && FilterOn == 1)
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
	variable NumTimexTrial = 4, OptoTimexIni = 0, NoOptoTimexIni = 2
	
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

//Opto
	//Calculate SD in initial ISI
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]-(Prepoststimulus-6), timexAvg[NoOptoTimexIni]) temp_stim
				Variable SDBase = V_sdev
				Variable Baseline = V_Avg

	//Calculate Average responses
				wavestats/Q/R=(timexAvg[OptoTimexIni]+Delay, timexAvg[OptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgOpto_A = (V_avg)- Baseline
				variable MaxOpto_A = (V_max)- Baseline
				wavestats/Q/R=(timexAvg[OptoTimexIni+1]+Delay-AmpWindow, timexAvg[OptoTimexIni+1]+Delay) temp_stim
				variable AvgOpto_B = (V_avg)- Baseline
				variable MaxOpto_B = (V_max)- Baseline
				variable AIOpto = ((MaxOpto_A-MaxOpto_B)/(MaxOpto_A+MaxOpto_B))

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
	//Calculate SD in initial ISI
				wavestats/Q/R=(timexAvg[OptoTimexIni]-(Prepoststimulus-6), timexAvg[OptoTimexIni]) temp_stim
				variable SDBaseNO = V_sdev
				Variable BaselineNO = V_Avg
				
	//Calculate Average responses
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]+Delay, timexAvg[NoOptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgNoOpto_A = (V_avg)- BaselineNO
				variable MaxNoOpto_A = (V_max)- BaselineNO
				wavestats/Q/R=(timexAvg[NoOptoTimexIni+1]+Delay-AmpWindow, timexAvg[NoOptoTimexIni+1]+Delay) temp_stim
				variable AvgNoOpto_B = (V_avg)- BaselineNO
				variable MaxNoOpto_B = (V_max)- BaselineNO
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

//This function eliminates all the ROIs of FOVs where the Optogenetic has no effect.
//The difference of the initial of final amplitudes must be higher than 3*SD Baseline.

function FilterOptoResp(wave ROIData, wave AVGTrial_QA, wave QA_Nor_oriFil)

	duplicate/o/free/r=()(0) ROIData, AvgIni_Opto
	duplicate/o/free/r=()(2) ROIData, AvgFin_Opto
	duplicate/o/free/r=()(5) ROIData, AvgIni_NoOpto
	duplicate/o/free/r=()(7) ROIData, AvgFin_NoOpto
	duplicate/o/free/r=()(10) ROIData, SDBas
	
	variable nROI = dimsize(ROIData,0)
	variable i
	variable/g h=0
	Variable StDevFactor = 3
	for(i=0;i<nROI;i+=1)
		variable AvgIni_Dif = abs(AvgIni_Opto[i][0]-AvgIni_NoOpto[i][0])
		variable AvgFin_Dif = abs(AvgFin_Opto[i][0]-AvgFin_NoOpto[i][0])
		variable SDBasROI = SDBas[i][0]
		
		if(AvgIni_Dif >= StDevFactor*SDBasROI || AvgFin_Dif >= StDevFactor*SDBasROI)
		
			h=1
			
		elseif(i == nROI-1 && h == 0)
			AVGTrial_QA[][]= nan
			QA_Nor_oriFil[][]= nan
			ROIData[][] = nan
		endif
	endfor
END

//||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||//
//Altered by LL 15/4/2019.  The significance of a given correlation value is now calcualted from the actual distribution of correlation values
//rather than using Rozans assumption that the distrbutioin is flat 
//||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||//
Function Correlation_linear(wave Loco, wave QA)


duplicate/o QA, All

variable sigpvalue = 0.02
variable i


variable Hz = 1/dimdelta(All, 0)


make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_CCvalues
make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_Pvalues


Make/FREE/o/n=0 ROI_list_Corr_NS
Make/FREE/o/n=0 ROI_list_Corr_pos
Make/FREE/o/n=0 ROI_list_Corr_neg

variable LenAll=dimsize(All,0)
variable deltat=dimdelta(All,0)
variable LenROIs=dimsize(All,1)

// Big Loop through all ROIs


FOR (i=0;i<LenROIs;i+=1)
	duplicate/FREE/o/r=[][i] All temp1
	StatsLinearCorrelationTest/ALPH=0.05/Q Loco, temp1
	wave W_StatsLinearCorrelationTest
	List_Corr_LOCO_CCvalues[i]=W_StatsLinearCorrelationTest[1] // 1 for Pearson
	List_Corr_LOCO_Pvalues[i]=W_StatsLinearCorrelationTest[7]  //p value	
ENDFOR

// Devide the ROIs in significantly positively or negatively correlated with locomotion, or not significant
FOR (i=0;i<LenROIs;i+=1)
	if ((List_Corr_LOCO_Pvalues[i] > sigpvalue) && (List_Corr_LOCO_Pvalues[i] < (1-sigpvalue)))
			InsertPoints/M=0 (dimsize(ROI_list_Corr_NS,0)),1, ROI_list_Corr_NS
			ROI_list_Corr_NS[dimsize(ROI_list_Corr_NS,0)-1]=i
	elseif ((List_Corr_LOCO_Pvalues[i] < sigpvalue) && List_Corr_LOCO_CCvalues[i]>=0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_pos,0)),1, ROI_list_Corr_pos
			ROI_list_Corr_pos[dimsize(ROI_list_Corr_pos,0)-1]=i
	elseif ( (List_Corr_LOCO_Pvalues[i]< sigpvalue) && List_Corr_LOCO_CCvalues[i]<0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_neg,0)),1, ROI_list_Corr_neg
			ROI_list_Corr_neg[dimsize(ROI_list_Corr_neg,0)-1]=i
	endif
ENDFOR

//make the traces flat (=1) so that is not picked by the responsive filter later on.
	variable j,k, ROINegNum = dimsize(ROI_list_Corr_neg,0), ROINSNum = dimsize(ROI_list_Corr_NS,0)
	
	for(j=0;j<ROINegNum;j+=1)
		variable thisROI = ROI_List_Corr_neg[j]
		All[][thisROI] = 1
	endfor
	for(k=0;k<ROINSNum;k+=1)
		thisROI = ROI_List_Corr_NS[k]
		All[][thisROI] = 1
	endfor

killwaves W_StatsLinearCorrelationTest
END
///////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////