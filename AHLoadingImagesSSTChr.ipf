#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This Pipeline analyses Scanimage experiments with Adaptation protocol with Optogenetics.
//Input: Loco trace, QA, timewave, timex and ExpConditions. They must be loaded before hand
//or use LoadingSuite2P function.
//1. Traces are divided according to change with Opto in Increasing, decreasing and Non sign.
//2. Not responsive cells during No Opto periods are removed.
//1. Traces are divided in Locomotion and no Locomotion periods and Opto No Opto separated.
//3. Amplitudes and adaptive index are calculated and placed in ROIData from the raw traces positively correlated.
//Output: 	Trial averages (Inc, Dec, NS with Loco), timex and timewave (Loco and No Loco)
			//ROIData (Inc, Dec, NS with Loco)

Function AnalysisSSTChr()
	//Load experiments preprocessed with Suite2P
	//LoadingSuite2P()
	
	variable optoonoff = 1			//1 if there is Opto condition, 0 if there isn't
	variable varISI = 1 	//1 if there is variable ISI, 0 if is constant
	variable CorrectBaseline = 1
	variable prepostStim = 5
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
		
//Calculate Avg_time
		duplicate/o/R=[x2pnt($DFF0Str2,timex_ori[0]-prepostStim),x2pnt($DFF0Str2,timex_ori[1]+prepostStim)][] timewave_ori avg_time1
		duplicate/o/R=[x2pnt($DFF0Str2,timex_ori[2]-prepostStim),x2pnt($DFF0Str2,timex_ori[3]+prepostStim)][] timewave_ori avg_time2
		variable delta = dimdelta(avg_time1,0)
		//num. of frames for a stim and the pre and poststim. To solve the trial average problem.
		variable halftime = round((2*prepostStim + stimTime)*1/delta)+1
		variable avg_time1len = dimsize(avg_time1,0)
		if(avg_time1len < halftime)
			variable diff = halftime - avg_time1len
			insertpoints/V=(avg_time1[avg_time1len-1]) avg_time1len, diff, avg_time1
		elseif(avg_time1len > halftime)
			diff = avg_time1len - halftime
			deletepoints avg_time1len-1, diff, avg_time1
		endif
		variable avg_time2len = dimsize(avg_time2,0)
		if(avg_time2len < halftime)
			diff = halftime - avg_time2len
			insertpoints/V=(avg_time2[avg_time2len-1]) avg_time2len, diff, avg_time2
		elseif(avg_time2len > halftime)
			diff = avg_time2len - halftime
			deletepoints avg_time2len-1, diff, avg_time2
		endif
		concatenate/o/np=0 {avg_time1, avg_time2}, avg_time

		setscale/P x,0,delta, avg_time
		

		if(optoonoff == 1)

			SplitOptoNoOptoTimex (timex_ori)
			wave timex_O0, timex_O1
//Classify ROI according to Opto change (from raw trace)
			
			AvgTrialSeparateOpto($DFF0Str2, timex_O0, timex_O1, avg_time, prepostStim)
			String OptoTestString = "OptoTestROI" + num2str(i) 
			wave OptoTestROI
			rename OptoTestROI, $OptoTestString
		
//Filter stimulus correlation
			removeOpto2($DFF0Str2, timex_ori, timewave_ori)
			wave timewaveO0
			wave QAO0
			Correlation_linear(timewaveO0, $DFF0Str2, QAO0)
		elseif(optoonoff == 0)
			Correlation_linear(timewave_ori, $DFF0Str2, $DFF0Str2)
		endif

        // Store NoOpto Pos/Neg/NS/Invalid in original ROI-column order.
        // Requires the updated Correlation_linear that produces Responsivity.
        Wave/T/Z Responsivity
        if (!WaveExists(Responsivity))
            Abort "Correlation_linear did not create Responsivity; load the updated AH_FilterResponsiveCellsSD procedure."
        endif
        if (numpnts(Responsivity) != DimSize($DFF0Str2, 1))
            Abort "Responsivity length differs from the number of ROI columns."
        endif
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

//Filter Responsive ROIs and calculate average of trials
	//Increase
	variable nROI = dimsize($DFF0Str2,1)
	if (dimsize($timexL1O0,0) > 1 && dimsize($timexL1O1,0) > 1)
		FilterResponsiveROIQASD(All, $timexL1O0, $timexL1O1, avg_time, prepostStim, stimTime, CorrectBaseline)
		wave AVGTrial_QA
		SeparateTrialAvgOpto(AVGTrial_QA, All, $OptoTestString)
		wave QA_OptoInc, QA_OptoDec, QA_OptoNS
	endif
		String QA_Nor_FilInc = "QA_Nor_FilInc" + num2str(i)
		String QA_Nor_AvgInc = "QA_Norx2_AvgInc" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROIInc = nullROI
		if(nullROIInc < nROI && exists("AvgTrial_QA_OptoInc") == 1)
			Rename AVGTrial_QA_OptoInc, $QA_Nor_AvgInc
			//Correct baseline if necesary
			if(CorrectBaseline == 1)
				RecalculateBaseline($QA_Nor_AvgInc, avg_time)
			endif
		endif
		
	//Decrease and NS

		String QA_Nor_FilDec = "QA_Nor_FilDec" + num2str(i)
		String QA_Nor_AvgDec = "QA_Norx2_AvgDec" + num2str(i)
		String QA_Nor_AvgNS = "QA_Norx2_AvgNS" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROIDec = nullROI
		if(nullROIDec < nROI && exists("AvgTrial_QA_OptoDec") == 1)
			Rename AVGTrial_QA_OptoDec, $QA_Nor_AvgDec
			Rename AVGTrial_QA_OptoNS, $QA_Nor_AvgNS
			//Correct baseline if necesary
			if(CorrectBaseline == 1)
				RecalculateBaseline($QA_Nor_AvgDec, avg_time)
			endif
		endif
		
	//Get Amp and AI from each ROI
		String ROIDataIncName = "ROIData_oriInc" + num2str(i)
		String ROIDataDecName = "ROIData_oriDec" + num2str(i)
		String ROIDataNSName = "ROIData_oriNS" + num2str(i)

		CalculateAmpANDAI2 (QA_OptoInc,  QA_OptoDec, QA_OptoNS, $timexL1O0, $timexL1O1)
		wave ROIDataInc, ROIDataDec, ROIDataNS
		
	//Filter for Opto effect
		//FilterOptoResp(ROIDataInc, $QA_Nor_AvgInc, $QA_Nor_FilDec)
		NVAR h = h
		Variable NullOpto = 1 //h for Opto filter, 1 for No Opto filter
		
	//Add experiment data to ROIData
		InsertPoints/M=1/V=(nan) 0,5, ROIDataInc, ROIDataDec, ROIDataNS
		SetDimLabel 1, 0, Date, ROIDataInc, ROIDataDec, ROIDataNS
		SetDimLabel 1, 1, ROI, ROIDataInc, ROIDataDec, ROIDataNS
		SetDimLabel 1, 2, LEDInt, ROIDataInc, ROIDataDec, ROIDataNS
		SetDimLabel 1, 3, Size, ROIDataInc, ROIDataDec, ROIDataNS
		SetDimLabel 1, 4, Contrast, ROIDataInc, ROIDataDec, ROIDataNS
		String FolderName = GetDataFolder(0)
		Variable Year = str2num(FolderName[1,4]), Month = str2num(FolderName[5,6]), Day = str2num(FolderName[7,8])
		ROIDataInc[][0]=date2secs(Year,Month,Day)
		ROIDataDec[][0]=date2secs(Year,Month,Day)
		ROIDataNS[][0] = date2secs(Year,Month,Day)
		ROIDataInc[][1]= i
		ROIDataDec[][1]= i
		ROIDataNS[][1]= i
		
		String Conditions = "ExpConditions"
		wave ExpCon = $Conditions
		ROIDataInc[][2]= ExpCon[i-1][0]	//LEDIntensity
		ROIDataInc[][3]= ExpCon[i-1][1]	//Size
		ROIDataInc[][4]= ExpCon[i-1][2] //Contrast
		ROIDataDec[][2]= ExpCon[i-1][0]	//LEDIntensity
		ROIDataDec[][3]= ExpCon[i-1][1]	//Size
		ROIDataDec[][4]= ExpCon[i-1][2] //Contrast
		ROIDataNS[][2]= ExpCon[i-1][0]	//LEDIntensity
		ROIDataNS[][3]= ExpCon[i-1][1]	//Size
		ROIDataNS[][4]= ExpCon[i-1][2] //Contrast
		
	//Filter by AI values
		FilterAIValue($QA_Nor_AvgInc, ROIDataInc)
		FilterAIValue($QA_Nor_AvgDec, ROIDataDec)
		FilterAIValue($QA_Nor_AvgNS, ROIDataNS)
		
		Rename ROIDataInc, $ROIDataIncName
		Rename ROIDataDec, $ROIDataDecName
		Rename ROIDataNS, $ROIDataNSName
		
		String nullROIAIIncString = "nullROIAIInc"
		String nullROIAIDecString = "nullROIAIDec"
		NVAR nullROIAIInc
		NVAR nullROIAIDec
		nullROIInc += nullROIInc
		nullROIDec += nullROIDec
		

	//Kill waves
		if (dimsize($timexL1O0,0) <= 1)
			Killwaves/z $timexL1O0, $timexL1O1, $QAL1O0, $QAL1O1
		endif
		if (dimsize($timexL0O0,0) <= 1)
			Killwaves/z $timexL0O0, $timexL0O1, $QAL0O0, $QAL0O1
		endif
		
		
		if(nullROIInc >= nROI || NullOpto == 0)
			Killwaves/z $QA_Nor_AvgInc, $QA_Nor_FilInc, $ROIDataIncName
		endif
		
		if(nullROIDec >= nROI)
			Killwaves/z $QA_Nor_AvgDec, $QA_Nor_FilDec, $ROIDataDecName
		endif
		killvariables/z nullROIInc, nullROIDec, nullROIAIInc, nullROIAIDec
	endfor

//Kill waves
	killwaves/Z Ch3Loco_Av, destFrame, DFF_S2p, ExcluderegMovie, Histo, QA_NP_S2p, QA_S2p, ROI, tempFrame, tempFrameMovie, tempMovie, W_StatsTTest
	killwaves/z tempQA, tempQATrial, temptimeTrial, AVGTrial_QA, All, timewaveO0, timewaveO0, QAO0 avg_time1, avg_time2, timex_O0, timex_O1
	killwaves/z ROI_list_Corr_neg, ROI_list_Corr_NS, ROI_list_Corr_pos, ROI_list, Responsivity
	killwaves/z QA_OptoDec, QA_OptoInc,QA_OptoNS, IniAmpO0, IniAmpO1, QA_OptoInc, QA_OptoDec, QA_OptoNS
	killvariables/A
end
