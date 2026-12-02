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


function FilterResponsiveROIQASD(wave QA,wave timexO0, wave timexO1,wave avg_time,variable prepostStim, variable StimTime, variable correctbaseline)

	variable NumTimexCond = 2, NoOptoIni = 0, OptoIni = 2
	variable Delay = 1
	Variable FilterOn = 0 	//0 to remove the SD filter temporarily
	Variable StDevFactor = 3
	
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
				variable diftemp = tempQAlen-halftime
				deletepoints tempQAlen-diftemp, diftemp, tempQA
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
		
		wavestats/Q/r=[startStim, stopStim] AVG_QA
		variable StimStDev= V_sdev
		variable StimAvg = V_Avg
		wavestats/Q/r=[startOpto, stopOpto] AVG_QA
		variable OptoStDev= V_sdev
		variable OptoAvg = V_avg
		
	//Correct baseline
		if(correctbaseline == 1)
			AVG_QA += -baseAvg
		endif
	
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

function CalculateAmplitudeANDAI (AVG_QALoco, AVG_QANoLoco, avg_time, PrePostStimulus)
	
	wave AVG_QALoco
	wave AVG_QANoLoco
	wave avg_time
	variable PrePostStimulus
	times(avg_time)
	wave timex0
	Rename timex0, timexAvg
	wave timexAvg
	variable delta =dimdelta(avg_time,0)
	variable i,j
	
	//Trial variables
	variable Delay = 1, AmpWindow = 2 
	variable NoOptoTimexIni = 0, OptoTimexIni = 2
	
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
				//Variable SDBase = V_sdev
				variable AvgBase = V_avg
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
				
				ROIData[j][12] = AvgBase
				ROIData[j][13] = Avg10Opto-Avg10NoOpto
				ROIData[j][14] = AIOpto-AINoOpto
				

				SetDimLabel 1, 6, AvgIni_NoOpto, ROIData
				SetDimLabel 1, 7, MaxIni_NoOpto, ROIData
				SetDimLabel 1, 8, AvgFin_NoOpto, ROIData
				SetDimLabel 1, 9, MaxFin_NoOpto, ROIData
				SetDimLabel 1, 10, AvgAmp_NoOpto, ROIData
				SetDimLabel 1, 11, AI_NoOpto, ROIData
				SetDimLabel 1, 12, BaselineAmp, ROIData
				SetDimLabel 1, 13, DeltaAvgAmp, ROIData
				SetDimLabel 1, 14, DeltaAI, ROIData
				
			
	// Invalid AI must not erase traces or amplitude measurements.
                if(numtype(AIOpto) != 0 || AIOpto > 1 || AIOpto < -1)
                    ROIData[j][5] = NaN
                endif
                if(numtype(AINoOpto) != 0 || AINoOpto > 1 || AINoOpto < -1)
                    ROIData[j][11] = NaN
                endif
                ROIData[j][14] = ROIData[j][5] - ROIData[j][11]

			else
				NullROIAI += 1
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
//Including Pos and Neg Correlated at the moment.
//||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||//
Function Correlation_linear(wave Loco, wave QA, wave NoOptoQA)

    Variable sigpvalue = 0.02
    Variable i, n
    Variable LenROIs = DimSize(QA, 1)
    Variable cc, pval

    // Check inputs before overwriting any output.
    if (DimSize(NoOptoQA, 1) != LenROIs)
        Abort "QA and NoOptoQA have different numbers of ROIs."
    endif
    if (DimSize(NoOptoQA, 0) != numpnts(Loco))
        Abort "NoOptoQA and the stimulus wave have different lengths."
    endif

    Duplicate/O QA, All

    Make/FREE/D/N=(LenROIs) List_Corr_LOCO_CCvalues = NaN
    Make/FREE/D/N=(LenROIs) List_Corr_LOCO_Pvalues = NaN

    Make/O/N=0 ROI_list_Corr_NS
    Make/O/N=0 ROI_list_Corr_pos
    Make/O/N=0 ROI_list_Corr_neg

    Make/O/T/N=(LenROIs) Responsivity = "Invalid"
    Make/O/N=(3, LenROIs) ROI_list = 0

    for (i = 0; i < LenROIs; i += 1)

        // Check the original QA column first.
        Duplicate/FREE/R=[][i] QA originalROI
        Redimension/N=(-1) originalROI
        WaveStats/Q originalROI

        if (V_npnts == 0)
            continue
        endif

        // Extract this ROI from the data used for correlation.
        Duplicate/FREE/R=[][i] NoOptoQA temp1
        Redimension/N=(-1) temp1

        // Retain only paired finite observations.
        Extract/FREE Loco, validStim, \
            (numtype(Loco[p]) == 0) && (numtype(temp1[p]) == 0)
        Extract/FREE temp1, validROI, \
            (numtype(Loco[p]) == 0) && (numtype(temp1[p]) == 0)

        // Correlation requires at least three paired observations
        // and variation in both inputs.
        if (numpnts(validROI) < 3)
            continue
        endif

        WaveStats/Q validStim
        if (numtype(V_sdev) != 0 || V_sdev <= 0)
            continue
        endif

        WaveStats/Q validROI
        if (numtype(V_sdev) != 0 || V_sdev <= 0)
            continue
        endif

        // Clear previous results so they cannot be reused.
        KillWaves/Z W_StatsLinearCorrelationTest

        StatsLinearCorrelationTest/ALPH=0.05/Q validStim, validROI
        Wave W_StatsLinearCorrelationTest

        cc = W_StatsLinearCorrelationTest[1]
        pval = W_StatsLinearCorrelationTest[7]

        // Undefined results must never receive a valid class.
        if (numtype(cc) != 0 || numtype(pval) != 0)
            continue
        endif
        if (abs(cc) > 1 || pval < 0 || pval > 1)
            continue
        endif

        List_Corr_LOCO_CCvalues[i] = cc
        List_Corr_LOCO_Pvalues[i] = pval

        if (pval > sigpvalue)
            n = numpnts(ROI_list_Corr_NS)
            InsertPoints n, 1, ROI_list_Corr_NS
            ROI_list_Corr_NS[n] = i
            ROI_list[1][i] = 1
            Responsivity[i] = "NS"

        elseif (cc >= 0)
            n = numpnts(ROI_list_Corr_pos)
            InsertPoints n, 1, ROI_list_Corr_pos
            ROI_list_Corr_pos[n] = i
            ROI_list[0][i] = 1
            Responsivity[i] = "Pos"

        else
            n = numpnts(ROI_list_Corr_neg)
            InsertPoints n, 1, ROI_list_Corr_neg
            ROI_list_Corr_neg[n] = i
            ROI_list[2][i] = 1
            Responsivity[i] = "Neg"
        endif
    endfor

    KillWaves/Z W_StatsLinearCorrelationTest
End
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




function CalculateChangeLoco (AVG_QA, avg_time)
	
	wave AVG_QA
	wave avg_time
	times(avg_time)
	wave timex0
	Rename timex0, timexAvg
	wave timexAvg
	variable delta =dimdelta(avg_time,0)
	variable i,j
	
	//Trial variables
	variable Delay = 0, AmpWindow = 1
	variable PrePostStimulus = 10
	variable nROI = dimsize(AVG_QA,1)
	make/o/d/n=(nROI,5) LocoData
	variable nullROIAI=0

	for (j=0; j<nROI; j+=1)	
	
			duplicate/o/R=[][j] AVG_QA temp_stim


	//Calculate Average responses
				wavestats/Q/R=(timexAvg[1]-AmpWindow*5, timexAvg[1]) temp_stim
				variable AvgPre = (V_avg)
				variable MinPre = (V_min)
				wavestats/Q/R=(timexAvg[0]+Delay, timexAvg[0]+Delay+AmpWindow/2) temp_stim
				variable AvgPost = (V_avg)
				variable MinPost = (V_min)
				variable StimDif = AvgPre- MinPost


				LocoData[j][0] = AvgPre
				LocoData[j][1] = MinPre
				LocoData[j][2] = AvgPost
				LocoData[j][3] = MinPost
				LocoData[j][4] = StimDif

				
				SetDimLabel 1, 0, AvgPost, LocoData
				SetDimLabel 1, 1, MinPre, LocoData
				SetDimLabel 1, 2, AvgPost, LocoData
				SetDimLabel 1, 3, MinPost, LocoData
				SetDimLabel 1, 4, StimDif, LocoData

	endfor

killwaves/Z temp_stim, timexAvg
	
end

//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI.
//Input: Loco QA trial averages and timewave of one trial.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 2 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Filter -1>AI<1
//Done in Opto and No Opto, and for Loco and No Loco waves.
//Output= two waves (Loco and No Loco) with all the variables: ROIData.


function CalculateSpeed (wave ROIData, wave Loco, wave timexAvg)
	
	variable i,j
	
	//Trial variables
	variable Delay = 1, AmpWindow = 2
	variable PrePostStimulus = 10
	variable NoOptoTimexIni = 0, OptoTimexIni = 2
	variable threshold = 3, count = 0
	variable delta = dimdelta(Loco,0)
	
	variable nTrials = dimsize(timexAvg,0)/2
	variable Speed, Acceleration
		
		for (i=0; i<nTrials*2; i+=2)
				variable stimstart = timexAvg[i]
				variable stimend = timexAvg[i+1]
				duplicate/o/R=(stimstart+Delay, stimend) Loco, thisTrial
			
				//Speed
				
				wavestats/Q thisTrial
				Speed += (V_avg)
				
				//Acceleration
				
				duplicate/o/R=(stimstart-PrePostStimulus+1, stimend-PrePostStimulus/2) Loco, thisTrialOnset
				duplicate/o/free thisTrialOnset, thisTrialOnset_dif
				differentiate thisTrialOnset_dif
				
				thisTrialOnset_dif = (thisTrialOnset_dif+abs(thisTrialOnset_dif))/2
//				variable q75 = 50
//				variable nPointsa = dimsize(thisTrialOnset_dif,0)
				
				Acceleration += mean(thisTrialOnset_dif)
				
				
//				for(j=0; j<nPointsa; j+=1)
//        			
//        			if(thisTrialOnset_dif[j] > q75)
//            			
//            			Acceleration += thisTrialOnset_dif[j]
//            			
//        			endif
//        			
//    			endfor
				
				
				
//				//Onsets
				
				Smooth/S=2 9, thisTrialOnset
				variable nPoints = dimsize(thisTrialOnset,0)
				
				for(j=1; j<nPoints; j+=1)
					wavestats/q/r=[j-2,j-1] thisTrialOnset
					variable preOnset = V_avg
					wavestats/q/r=[j,j+1] thisTrialOnset
					variable postOnset = V_avg
        			// Upward crossing: previous point below, current point at or above
        			if(preOnset < threshold && postOnset >= threshold)
            			count += 1
            			j += 1
        			endif
    			endfor
				
		endfor
			
			Speed /= nTrials
			Acceleration /= nTrials
			count /= nTrials
			
			ROIData[*][0] = Speed
			ROIData[*][2] = Acceleration
			ROIData[*][3] = count
			
			
	
END