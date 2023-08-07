#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//Filters for responsive cells during No Opto stimulus
//No Opto preceeds Opto as described by NoOptoIni and OptoIni variables
//Averages QAs across trials separately Opto and NoOpto.
//Stimulus period is exactly the defined by timewave.
//baseline period is the ISI removing the first 4 seconds after No Opto presentation (start of trial).
//baseline period defined after the No Opto Stimulus (2 in the trial).
//Filters the traces with Avg during Stimulus > Avg baseline + 3*SD baseline, in No Opto.
//A 0.5 s delay is added when considering the initial response. 


function FilterResponsiveROIQASD(wave QA,wave timexO0, wave timexO1,wave avg_time,variable prepostStim, variable StimTime)

	variable NumTimexCond = 2, NoOptoIni = 0, OptoIni = 2
	variable Delay = 0.5
	Variable FilterOn = 0 	//0 to remove the SD filter temporarily
	
	variable i, j
	variable delta=DimDelta(QA, 0)
	variable halftime = round((2*prepostStim + StimTime)*1/delta)+1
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
	
	variable startAvg = 0	
	variable stopAvg = halftime-1
	duplicate/o/free/r=[startAvg, stopAvg] avg_time AVG_QAO0
	duplicate/o/free AVG_QAO0, AVG_QAO1
	variable condsize = dimsize(AVG_QAO1,0)
	
	wave AVGTrial_QA, AVGTrial_QA2
	make/o/n=(trialsize) AVGTrial_QA
	setscale/P x,0,delta, AVGTrial_QA
	Variable/g nullROI = 0
	for (j=0; j<nROI; j+=1)
		duplicate/o/R=[][j] QA QAROI
		AVG_QAO0=0
		AVG_QAO1=0
	
	//Trial average in Opto and NoOpto and joining both in the average
	//NoOpto = O0
		for (i=0; i<nStimO0; i+=NumTimexCond)
			//Cut trials
			variable start = x2pnt(QA, timexO0[i]-prepostStim)	
			variable stop = x2pnt(QA, timexO0[i+(NumTimexCond-1)]+prepostStim) 
			duplicate/o/R=[start, stop][] QAROI tempQA
			setscale/P x,0,delta, tempQA
			//num. of frames for a stim and the pre and poststim. To solve the trial average problem.
			variable tempQAlen = dimsize(tempQA,0)
			if(tempQAlen < halftime)
				insertpoints/V=(tempQA[tempQAlen-1]) tempQAlen, 1, tempQA
			elseif(tempQAlen > halftime)
				deletepoints tempQAlen-1, 1, tempQA
			endif
	
			AVG_QAO0 += tempQA[p]
		endfor
		AVG_QAO0 /=(nStimO0/2)
		setscale/P x,0,delta, AVG_QAO0
		
	//Opto = O1
		for (i=0; i<nStimO1; i+=NumTimexCond)
			//Cut trials
			start = x2pnt(QAROI, timexO1[i]-prepostStim)	
			stop = x2pnt(QAROI, timexO1[i+(NumTimexCond-1)]+prepostStim) 
			duplicate/o/R=[start, stop][] QAROI tempQA1
			setscale/P x,0,delta, tempQA1
			//num. of frames for a stim and the pre and poststim. To solve the trial average problem.
			variable tempQA1len = dimsize(tempQA1,0)
			if(tempQA1len < halftime)
				insertpoints/V=(tempQA1[tempQA1len-1]) tempQA1len, 1, tempQA1
			elseif(tempQA1len > halftime)
				deletepoints tempQA1len-1, 1, tempQA1
			endif
	
	
	
			AVG_QAO1 += tempQA1[p]
		endfor
		AVG_QAO1 /=(nStimO1/2)
		setscale/P x,0,delta, AVG_QAO1
		
	//Concatenate Opto with NoOpto
		if( NoOptoIni < OptoIni)
			concatenate/o/np=0 {AVG_QAO0,AVG_QAO1}, AVG_QA
		elseif (NoOptoIni > OptoIni)
			concatenate/o/np=0 {AVG_QAO1, AVG_QAO0}, AVG_QA
		endif
		
	//Measure STDev in No Opto bit
		if(prepostStim > 9)
			variable startbase = x2pnt(AVG_QA, timex0[NoOptoIni]-(prepostStim-4))
		elseif (prepostStim < 9)
			startbase = x2pnt(AVG_QA, timex0[NoOptoIni]-(prepostStim))
		endif
		
		variable stopbase = x2pnt(AVG_QA, timex0[NoOptoIni])
		variable startStim = x2pnt(AVG_QA, timex0[NoOptoIni]+Delay)
		variable stopStim = x2pnt(AVG_QA, timex0[NoOptoIni+1])
	
	//Measure STDev in Opto bit
		variable startOpto = x2pnt(AVG_QA, timex0[OptoIni]+Delay)
		variable stopOpto = x2pnt(AVG_QA, timex0[OptoIni+1])
	
		
		
		wavestats/Q/r=[startbase, stopbase] AVG_QA
		variable baseStDev= V_sdev
		variable baseAvg = V_avg
		Variable StDevFactor = 3
		
		wavestats/Q/r=[startStim, stopStim] AVG_QA
		variable StimStDev= V_sdev
		variable StimAvg = V_Avg
		wavestats/Q/r=[startOpto, stopOpto] AVG_QA
		variable OptoStDev= V_sdev
		variable OptoAvg = V_avg
		
	//Correct baseline
	
		AVG_QA += -baseAvg
	
	
	//Concatenate all ROIs
		Concatenate/o/np=1 {AVGTrial_QA, AVG_QA} , AVGTrial_QA2
		variable ROIgrowsize = dimsize(AVGTrial_QA2,1)
		make/o/n=(trialsize,ROIgrowsize) AVGTrial_QA
		AVGTrial_QA = AVGTrial_QA2
		
		//Eliminate no responsive cells.
		if (StimAvg <= baseStDev*StDevFactor+baseAvg && FilterOn == 1) //&& OptoAvg <= baseStDev*StDevFactor+baseAvg
			AVGTrial_QA[][j+1]= nan
			nullROI+=1
		endif
	endfor
	
	DeletePoints/M=1 0,1, AVGTrial_QA
	setscale/P x,0,delta, AVGTrial_QA
	
	Killwaves AVGTrial_QA2, AVG_QA, QAROI, timex0, tempQA1

END

//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI.
//Input: Loco and No Loco QA trial averages and timewave of one trial.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 2 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Filter -1>AI<1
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
	variable Delay = 0.5, AmpWindow = 1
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
	make/o/d/n=(nROI,15) ROIData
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
				wavestats/Q/R=(timexAvg[OptoTimexIni+1]-AmpWindow, timexAvg[OptoTimexIni+1]) temp_stim
				variable AvgOpto_B = (V_avg)
				variable MaxOpto_B = (V_max)
				variable AIOpto = ((AvgOpto_A-AvgOpto_B)/(AvgOpto_A+AvgOpto_B))
				//Average response in 10s
				wavestats/Q/R=(timexAvg[OptoTimexIni]+Delay, timexAvg[OptoTimexIni+1]) temp_stim
				variable Avg10Opto = (V_avg)
				

				ROIData[j][0] = AvgOpto_A
				ROIData[j][1] = MaxOpto_A
				ROIData[j][2] = AvgOpto_B
				ROIData[j][3] = MaxOpto_B
				ROIData[j][4] = Avg10Opto
				ROIData[j][5] = AIOpto
				
				SetDimLabel 1, 0, AvgIni_Opto, ROIData
				SetDimLabel 1, 1, MaxIni_Opto, ROIData
				SetDimLabel 1, 2, AvgFin_Opto, ROIData
				SetDimLabel 1, 3, MaxFin_Opto, ROIData
				SetDimLabel 1, 4, AvgAmp_Opto, ROIData
				SetDimLabel 1, 5, AIOpto, ROIData
//No Opto
		
	//Calculate Average responses
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]+Delay, timexAvg[NoOptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgNoOpto_A = (V_avg)
				variable MaxNoOpto_A = (V_max)
				wavestats/Q/R=(timexAvg[NoOptoTimexIni+1]-AmpWindow, timexAvg[NoOptoTimexIni+1]) temp_stim
				variable AvgNoOpto_B = (V_avg)
				variable MaxNoOpto_B = (V_max)
				variable AINoOpto = ((AvgNoOpto_A-AvgNoOpto_B)/(AvgNoOpto_A+AvgNoOpto_B))
				//Peak response
				wavestats/Q/R=(timexAvg[NoOptoTimexIni]+Delay, timexAvg[NoOptoTimexIni+1]) temp_stim
				variable Avg10NoOpto = (V_avg)
				

				ROIData[j][6] = AvgNoOpto_A
				ROIData[j][7] = MaxNoOpto_A
				ROIData[j][8] = AvgNoOpto_B
				ROIData[j][9] = MaxNoOpto_B
				ROIData[j][10] = Avg10NoOpto
				ROIData[j][11] = AINoOpto
				//Add Ratio of Amplitudes and Delta AI to ROIData
				
				ROIData[j][12] = AvgOpto_A-AvgNoOpto_A
				ROIData[j][13] = AvgOpto_B-AvgNoOpto_B
				ROIData[j][14] = AIOpto-AINoOpto

				SetDimLabel 1, 6, AvgIni_NoOpto, ROIData
				SetDimLabel 1, 7, MaxIni_NoOpto, ROIData
				SetDimLabel 1, 8, AvgFin_NoOpto, ROIData
				SetDimLabel 1, 9, MaxFin_NoOpto, ROIData
				SetDimLabel 1, 10, AvgAmp_NoOpto, ROIData
				SetDimLabel 1, 11, AI_NoOpto, ROIData
				SetDimLabel 1, 12, DeltaIniAmp, ROIData
				SetDimLabel 1, 13, DeltaFinAmp, ROIData
				SetDimLabel 1, 14, DeltaAI, ROIData
				
			
	//Restrict to AI between 1 and -1
				if(AIOpto > 1 || AIOpto < -1 || AINoOpto < -1 || AINoOpto > 1)
					ROIData [j][*] = NaN
					if(i == 0)
						AVG_QALoco[][j] = NaN
					elseif(i == 1)
						AVG_QANoLoco[][j] = NaN
					endif	
					NullROIAI += 1
				endif
				
			else
				ROIData [j][*] = NaN
				if(i == 0)
					AVG_QALoco[][j] = NaN
				elseif(i == 1)
					AVG_QANoLoco[][j] = NaN
				endif	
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
	duplicate/o/free/r=()(6) ROIData, AvgIni_NoOpto
	duplicate/o/free/r=()(8) ROIData, AvgFin_NoOpto
	duplicate/o/free/r=()(12) ROIData, SDBas
	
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
Function Correlation_linear(wave Loco, wave QA, wave NoOptoQA)


duplicate/o QA, All

variable sigpvalue = 0.02
variable i


variable Hz = 1/dimdelta(All, 0)


make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_CCvalues
make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_Pvalues


Make/o/n=0 ROI_list_Corr_NS
Make/o/n=0 ROI_list_Corr_pos
Make/o/n=0 ROI_list_Corr_neg

variable LenAll=dimsize(All,0)
variable deltat=dimdelta(All,0)
variable LenROIs=dimsize(All,1)

Make/o/n=(3,LenROIs) ROI_list =0

// Big Loop through all ROIs


FOR (i=0;i<LenROIs;i+=1)
	duplicate/FREE/o/r=[][i] NoOptoQA temp1
	StatsLinearCorrelationTest/ALPH=0.05/Q Loco, temp1
	wave W_StatsLinearCorrelationTest
	List_Corr_LOCO_CCvalues[i]=W_StatsLinearCorrelationTest[1] // 1 for Pearson
	List_Corr_LOCO_Pvalues[i]=W_StatsLinearCorrelationTest[7]  //p value	
ENDFOR

// Devide the ROIs in significantly positively or negatively correlated with locomotion, or not significant
FOR (i=0;i<LenROIs;i+=1)
	if ((List_Corr_LOCO_Pvalues[i] > sigpvalue))
			InsertPoints/M=0 (dimsize(ROI_list_Corr_NS,0)),1, ROI_list_Corr_NS
			ROI_list_Corr_NS[dimsize(ROI_list_Corr_NS,0)-1]=i
			ROI_list[1][i] = 1
	elseif ((List_Corr_LOCO_Pvalues[i] <= sigpvalue) && List_Corr_LOCO_CCvalues[i]>=0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_pos,0)),1, ROI_list_Corr_pos
			ROI_list_Corr_pos[dimsize(ROI_list_Corr_pos,0)-1]=i
			ROI_list[0][i] = 1
	elseif ( (List_Corr_LOCO_Pvalues[i]<= sigpvalue) && List_Corr_LOCO_CCvalues[i]<0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_neg,0)),1, ROI_list_Corr_neg
			ROI_list_Corr_neg[dimsize(ROI_list_Corr_neg,0)-1]=i
			ROI_list[2][i] = 1
	endif
ENDFOR

//make the traces flat (=1) so that is not picked by the responsive filter later on.
	variable j,k, ROINegNum = dimsize(ROI_list_Corr_neg,0), ROINSNum = dimsize(ROI_list_Corr_NS,0)
	variable ROIPosNum = dimsize(ROI_list_Corr_pos,0)
	
	for(j=0;j<ROINegNum;j+=1)
		variable thisROI = ROI_List_Corr_Neg[j]
		All[][thisROI] = NaN
	endfor
	for(k=0;k<ROINSNum;k+=1)
		thisROI = ROI_List_Corr_NS[k]
		All[][thisROI] = NaN
	endfor

killwaves W_StatsLinearCorrelationTest
END
///////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////


//Recalculate the baseline in AVG_QA to make it 0

Function RecalculateBaseline(wave QA_Avg, wave avg_time)
	
	variable QASize = dimsize(QA_Avg,0)
	variable NumROI = dimsize(QA_Avg,1)
	variable i
	times(avg_time)
	wave timex0

	for(i=0;i<NumROI;i+=1)
		
		duplicate/o/r=[][i] QA_Avg, thisROI
		
		//Recalculate baseline
		variable baseStart = x2pnt(QA_Avg, 0)
		variable baseStop = x2pnt(QA_Avg,timex0(0))
		
		wavestats/q/r=[baseStart, baseStop] thisROI
		variable BaselineMin = V_avg-V_Sem
		QA_Avg[][i] += -BaselineMin
	endfor
	
	killwaves thisROI
	
END



Function CalculateTimewaveTrial(wave timex_ori, wave timewave_ori, wave DFF0Str2, variable prepostStim, variable StimTime)
	
	
	//Calculate Avg_time
		duplicate/o/R=[x2pnt(DFF0Str2,timex_ori[0]-prepostStim),x2pnt(DFF0Str2,timex_ori[1]+prepostStim)][] timewave_ori avg_time1
		duplicate/o/R=[x2pnt(DFF0Str2,timex_ori[2]-prepostStim),x2pnt(DFF0Str2,timex_ori[3]+prepostStim)][] timewave_ori avg_time2
		variable delta = dimdelta(avg_time1,0)
		//num. of frames for a stim and the pre and poststim. To solve the trial average problem.
		variable halftime = round((2*prepostStim + stimTime)*1/delta)+1
		variable avg_time1len = dimsize(avg_time1,0)
		if(avg_time1len < halftime)
			insertpoints/V=(avg_time1[avg_time1len-1]) avg_time1len, 1, avg_time1
		elseif(avg_time1len > halftime)
			deletepoints avg_time1len-1, 1, avg_time1
		endif
		variable avg_time2len = dimsize(avg_time2,0)
		if(avg_time2len < halftime)
			insertpoints/V=(avg_time2[avg_time2len-1]) avg_time2len, 1, avg_time2
		elseif(avg_time2len > halftime)
			deletepoints avg_time2len-1, 1, avg_time2
		endif
		concatenate/o/np=0 {avg_time1, avg_time2}, avg_time
		setscale/P x,0,delta, avg_time
		
		killwaves avg_time1, avg_time2
END