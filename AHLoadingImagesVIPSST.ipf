#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This Pipeline analyses Scanimage experiments with Adaptation protocol with Optogenetics.
//Input: Loco trace, QA, timewave, timex and ExpConditions. They must be loaded before hand
//or use LoadingSuite2P function.
//1. Traces are divided in Locomotion and no Locomotion periods and Opto No Opto separated.
//2. All cells are retained; No Opto classification is saved in Responsivity_oriN.
//3. Amplitudes and adaptive index are calculated and placed in ROIData.
//Output: 	Trial averages (QA and timewave, Loco and No Loco), timex and timewave (Loco and No Loco)
			//ROIData (Loco and No Loco)

Function AnalysisHabituation()
	//Load experiments preprocessed with Suite2P
	//LoadingSuite2P()
	
	variable optoonoff = 1	//1 if there is Opto condition, 0 if there isn't
	variable varISI = 0 	//1 if there is variable ISI, 0 if is constant
	variable CorrectBaseline = 0
	variable prepostStim = 10
	variable stimTime = 10
	
	variable i, j
	String ListofFOV = WaveList("QA_Nor_ori*", ";","")
	wave/t WaveFOV = ListToTextWave(ListofFOV, ";")
	Variable NumFields = dimsize(WaveFov, 0)
	string filename, pathstr, pathstr2, pathROIMask, DFF0Str1, DFF0Str2, LocoChStr, LocoStr, timewaveStr, timexStr

	
	for (j=0;j<NumFields;j+=1)
		String FOVName = WaveFOV[j]
		i = str2num(FOVName[10,strlen(FOVName)])
		DFF0Str2= "QA_Nor_ori" + num2str(i)
		LocoStr= "Loco_ori" + num2str(i)
		if(varISI == 1)
			timewaveStr= "timewave_ori" + num2str(i)
			timexStr = "timex_ori" + num2str(i)
			wave timewave_ori = $timewaveStr
			wave timex_ori = $timexStr
		elseif(varISI == 0)
			wave timewave_ori
			wave timex_ori
		endif
//Filter stimulus correlation
		if(optoonoff == 1)
			removeOpto2($DFF0Str2, timex_ori,timewave_ori)
			wave timewaveO0
			wave QAO0
			Correlation_linear(timewaveO0, $DFF0Str2, QAO0)
		elseif(optoonoff == 0)
			Correlation_linear(timewave_ori, $DFF0Str2, $DFF0Str2)
		endif	
		
        // Persist one classification per original ROI for this FOV.
        Wave/T Responsivity
        String ResponsivityName = "Responsivity_ori" + num2str(i)
        Duplicate/O Responsivity, $ResponsivityName

		wave All
//Sort Loco and no Loco trials
		SortLocoTrialsTreadmill(All,$LocoStr,timex_ori, optoonoff, prepostStim)
		String QAL0O0 = "QA_Nor_L0O0_" + num2str(i)
		String QAL0O1 = "QA_Nor_L0O1_" + num2str(i)
		String QAL1O0 = "QA_Nor_L1O0_" + num2str(i)
		String QAL1O1 = "QA_Nor_L1O1_" + num2str(i)
		
		String timexL0O0 = "timex_L0O0_" + num2str(i)
		String timexL0O1 = "timex_L0O1_" + num2str(i)
		String timexL1O0 = "timex_L1O0_" + num2str(i)
		String timexL1O1 = "timex_L1O1_" + num2str(i)
		Rename QA_L0O0, $QAL0O0
		Rename QA_L0O1, $QAL0O1
		Rename QA_L1O0, $QAL1O0
		Rename QA_L1O1, $QAL1O1

		Rename timex_L0O0, $timexL0O0
		Rename timex_L0O1, $timexL0O1
		Rename timex_L1O0, $timexL1O0
		Rename timex_L1O1, $timexL1O1
	
//Calculate Avg_time
		duplicate/o/R=[x2pnt($DFF0Str2,timex_ori[0]-prepostStim),x2pnt($DFF0Str2,timex_ori[1]+prepostStim)][] timewave_ori avg_time1
		duplicate/o/R=[x2pnt($DFF0Str2,timex_ori[2]-prepostStim),x2pnt($DFF0Str2,timex_ori[3]+prepostStim)][] timewave_ori avg_time2
		variable delta = dimdelta(avg_time1,0)
		//num. of frames for a stim and the pre and poststim. To solve the trial average problem.
		variable halftime = round((2*prepostStim + stimTime)*1/delta)+1
		variable avg_time1len = dimsize(avg_time1,0)
		if(avg_time1len < halftime)
			insertpoints/V=(avg_time1[avg_time1len-1]) avg_time1len, 1, avg_time1
		elseif(avg_time1len > halftime)
			variable diftemp1 = avg_time1len-halftime
			deletepoints avg_time1len-diftemp1, diftemp1, avg_time1
		endif
		variable avg_time2len = dimsize(avg_time2,0)
		if(avg_time2len < halftime)
			insertpoints/V=(avg_time2[avg_time2len-1]) avg_time2len, 1, avg_time2
		elseif(avg_time2len > halftime)
			variable diftemp2 = avg_time2len-halftime
			deletepoints avg_time2len-diftemp2, diftemp2, avg_time2
		endif
		concatenate/o/np=0 {avg_time1, avg_time2}, avg_time
		setscale/P x,0,delta, avg_time

//Filter Responsive ROIs and calculate average of trials
	//Loco
	variable nROI = dimsize($DFF0Str2,1)
	if (dimsize($timexL1O0,0) > 1 && dimsize($timexL1O1,0) > 1)
		FilterResponsiveROIQASD(All, $timexL1O0, $timexL1O1, avg_time, prepostStim, StimTime, correctbaseline)
	endif
		String QA_Nor_FilLoco = "QA_Nor_FilLoco" + num2str(i)
		String QA_Nor_AvgLoco = "QA_Norx2_AvgLoco" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROILoco = nullROI
		if(nullROILoco < nROI && exists("AvgTrial_QA") == 1)
			Rename AVGTrial_QA, $QA_Nor_AvgLoco
			//Correct baseline if necesary
			if(CorrectBaseline == 1)
				RecalculateBaseline($QA_Nor_AvgLoco, avg_time)
			endif
		endif
		
	//No Loco
	if (dimsize($timexL0O0,0) > 1 && dimsize($timexL0O1,0) > 1)
		FilterResponsiveROIQASD(All, $timexL0O0, $timexL0O1, avg_time, prepostStim, StimTime, Correctbaseline)
	endif
		String QA_Nor_FilNoLoco = "QA_Nor_FilNoLoco" + num2str(i)
		String QA_Nor_AvgNoLoco = "QA_Norx2_AvgNoLoco" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROINoLoco = nullROI
		if(nullROINoLoco < nROI && exists("AvgTrial_QA") == 1)
			Rename AVGTrial_QA, $QA_Nor_AvgNoLoco
			//Correct baseline if necesary
			if(CorrectBaseline == 1)
				RecalculateBaseline($QA_Nor_AvgNoLoco, avg_time)
			endif
		elseif	(exists("AvgTrial_QA") == 0)
			//No Loco absent
			variable trialtime = dimsize(avg_time, 0)
			make/o/d/n=(nROI,trialtime) $QA_Nor_AvgNoLoco =nan
			nullROINoLoco = nROI
		endif
		
	//Get Amp and AI from each ROI
		CalculateAmplitudeANDAI ($QA_Nor_AvgLoco,  $QA_Nor_AvgNoLoco, avg_time, prepostStim)
		wave ROIDataLoco, ROIDataNoLoco
		
	//Filter for Opto effect
		//FilterOptoResp(ROIDataLoco, $QA_Nor_AvgLoco, $QA_Nor_FilNoLoco)
		NVAR h = h
		Variable NullOpto = 1 //h for Opto filter, 1 for No Opto filter
		
	//Add more data to ROIData
		InsertPoints/M=1/V=(nan) 0,5, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 0, Speed, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 1, ROI, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 2, TimeAccele15, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 3, Onsets, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 4, Contrast, ROIDataLoco, ROIDataNoLoco
		String FolderName = GetDataFolder(0)
		Variable Year = str2num(FolderName[1,4]), Month = str2num(FolderName[5,6]), Day = str2num(FolderName[7,8])
		ROIDataLoco[][1]= i
		ROIDataNoLoco[][1]= i
		String Conditions = "ExpConditions"
		wave ExpCon = $Conditions
		ROIDataLoco[][2]= ExpCon[i-1][0]	//LEDIntensity
		ROIDataLoco[][3]= ExpCon[i-1][1]	//Size
		ROIDataLoco[][4]= ExpCon[i-1][2] //Contrast
		ROIDataNoLoco[][2]= ExpCon[i-1][0]	//LEDIntensity
		ROIDataNoLoco[][3]= ExpCon[i-1][1]	//Size
		ROIDataNoLoco[][4]= ExpCon[i-1][2] //Contrast
		
	//Calculate Speed
		CalculateSpeed (ROIDataLoco, $LocoStr, $timexL1O0)
		CalculateSpeed (ROIDataNoLoco, $LocoStr, $timexL0O0)
		
	//Rename	
		String ROIDataLocoName = "ROIData_oriLoco" + num2str(i)
		String ROIDataNoLocoName = "ROIData_oriNoLoco" + num2str(i)
		Rename ROIDataLoco, $ROIDataLocoName
		Rename ROIDataNoLoco, $ROIDataNoLocoName
		
		String nullROIAILocoString = "nullROIAILoco"
		String nullROIAINoLocoString = "nullROIAINoLoco"
		NVAR nullROIAILoco
		NVAR nullROIAINoLoco
		nullROILoco += nullROIAILoco
		nullROINoLoco += nullROIAINoLoco
		

	//Kill waves
		if (dimsize($timexL1O0,0) <= 1)
			Killwaves/z $timexL1O0, $timexL1O1, $QAL1O0, $QAL1O1, $QA_Nor_AvgLoco, $QA_Nor_FilLoco, $ROIDataLocoName
		endif
		if (dimsize($timexL0O0,0) <= 1)
			Killwaves/z $timexL0O0, $timexL0O1, $QAL0O0, $QAL0O1, $QA_Nor_AvgNoLoco, $QA_Nor_FilNoLoco, $ROIDataNoLocoName
		endif
		
		
		if(nullROILoco >= nROI || NullOpto == 0)
			Killwaves/z $QA_Nor_AvgLoco, $QA_Nor_FilLoco, $ROIDataLocoName
		endif
		
		if(nullROINoLoco >= nROI)
			Killwaves/z $QA_Nor_AvgNoLoco, $QA_Nor_FilNoLoco, $ROIDataNoLocoName
		endif
		killvariables/z nullROILoco, nullROINoLoco, nullROIAILoco, nullROIAINoLoco
	endfor

//Kill waves
	killwaves/Z Ch3Loco_Av, destFrame, DFF_S2p, ExcluderegMovie, Histo, QA_NP_S2p, QA_S2p, ROI, tempFrame, tempFrameMovie, tempMovie
	killwaves/z tempQA, tempQATrial, temptimeTrial, AVGTrial_QA, All, timewaveO0, QAO0 avg_time1, avg_time2
	killwaves/z ROI_list_Corr_neg, ROI_list_Corr_NS, ROI_list_Corr_pos, Responsivity
	killvariables/A
end
