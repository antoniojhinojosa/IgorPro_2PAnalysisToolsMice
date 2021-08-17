#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This Pipeline analyses Scanimage experiments with Adaptation protocol with Optogenetics.
//Input: Loco trace, QA, timewave, timex and ExpConditions. They must be loaded before hand.
//1. Traces are divided in Locomotion and no Locomotion periods.
//2. Not responsive cells during No Opto periods are removed.
//3. Amplitudes and adaptive index are calculated and placed in ROIData.
//Output: 	Trial averages (QA and timewave, Loco and No Loco), timex and timewave (Loco and No Loco)
			//ROIData (Loco and No Loco)

Function AnalysisVIPFlip()
	//Load experiments preprocessed with Suite2P
	//LoadingSuite2P()
	
	variable i, j
	String ListofFOV = WaveList("QA_Nor_ori*", ";","")
	wave/t WaveFOV = ListToTextWave(ListofFOV, ";")
	Variable NumFields = dimsize(WaveFov, 0)
	string filename, pathstr, pathstr2, pathROIMask, DFF0Str1, DFF0Str2, LocoChStr, LocoStr

	
	for (j=0;j<NumFields;j+=1)
		String FOVName = WaveFOV[j]
		i = str2num(FOVName[10,strlen(FOVName)])
		DFF0Str2= "QA_Nor_ori" + num2str(i)
		LocoStr= "Loco_ori" + num2str(i)
		wave timewave_ori
		wave timex_ori
//Filter stimulus correlation
		Correlation_linear(timewave_ori, $DFF0Str2)
		wave All
//Sort Loco and no Loco trials
		SortLocoTrialsTreadmill(All,$LocoStr,timex_ori, timewave_ori)
		String QALoco = "QA_Nor_Loco" + num2str(i)
		String QANoLoco = "QA_Nor_NoLoco" + num2str(i)
		String TimewaveLoco = "Timewave_Loco" + num2str(i)
		String TimewaveNoLoco = "Timewave_NoLoco" + num2str(i)
		String timexLoco = "Timex_Loco" + num2str(i)
		String timexNoLoco = "Timex_NoLoco" + num2str(i)
		Rename QA_Loco, $QALoco
		Rename QA_NoLoco, $QANoLoco
		Rename Timewave_loco, $TimewaveLoco
		Rename Timewave_NoLoco, $TimewaveNoLoco
		Rename timex_Loco, $timexLoco
		Rename timex_NoLoco, $timexNoLoco
	
	//Calculate Avg_time
		variable prepostStim = 10
		duplicate/o/R=[x2pnt($DFF0Str2,timex_ori[0]-prepostStim),x2pnt($DFF0Str2,timex_ori[3]+prepostStim)][] timewave_ori avg_time
	
		
	
	//Filter Responsive ROIs and calculate average of trials
	//Loco
	variable nROI = dimsize($DFF0Str2,1)
	if (dimsize($timexLoco,0) > 1)
		FilterResponsiveROIQASD($QALoco, $timexLoco, avg_time, prepostStim)
	endif
		String QA_Nor_FilLoco = "QA_Nor_FilLoco" + num2str(i)
		String QA_Nor_AvgLoco = "QA_Norx2_AvgLoco" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROILoco = nullROI
		if(nullROILoco < nROI)
			Rename QA_Nor_oriFil, $QA_Nor_FilLoco
			Rename AVGTrial_QA, $QA_Nor_AvgLoco
		endif
		
	//No Loco
	if (dimsize($timexNoLoco,0) > 1)
		FilterResponsiveROIQASD($QANoLoco, $timexNoLoco, avg_time, prepostStim)
	endif
		String QA_Nor_FilNoLoco = "QA_Nor_FilNoLoco" + num2str(i)
		String QA_Nor_AvgNoLoco = "QA_Norx2_AvgNoLoco" + num2str(i)
		NVAR nullROI = nullROI
		Variable nullROINoLoco = nullROI
		if(nullROINoLoco < nROI)
			Rename QA_Nor_oriFil, $QA_Nor_FilNoLoco
			Rename AVGTrial_QA, $QA_Nor_AvgNoLoco
		endif
		
	//Get Amp and AI from each ROI
		CalculateAmplitudeANDAI ($QA_Nor_AvgLoco,  $QA_Nor_AvgNoLoco, avg_time)
		wave ROIDataLoco, ROIDataNoLoco
		
	//Filter for Opto effect
		//FilterOptoResp(ROIDataLoco, $QA_Nor_AvgLoco, $QA_Nor_FilNoLoco)
		NVAR h = h
		Variable NullOpto = 1
		
	//Add more data to ROIData
		InsertPoints/M=1/V=(nan) 0,5, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 0, Date, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 1, ROI, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 2, LEDInt, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 3, Size, ROIDataLoco, ROIDataNoLoco
		SetDimLabel 1, 4, Contrast, ROIDataLoco, ROIDataNoLoco
		String FolderName = GetDataFolder(0)
		Variable Year = str2num(FolderName[1,4]), Month = str2num(FolderName[5,6]), Day = str2num(FolderName[7,8])
		ROIDataLoco[][0]=date2secs(Year,Month,Day)
		ROIDataNoLoco[][0]=date2secs(Year,Month,Day)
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
		if (dimsize($timexLoco,0) <= 1)
			Killwaves/z $timewaveLoco, $timexLoco, $QALoco, $QA_Nor_AvgLoco, $QA_Nor_FilLoco, $ROIDataLocoName
		endif
		if (dimsize($timexNoLoco,0) <= 1)
			Killwaves/z $timewaveNoLoco, $timexNoLoco, $QANoLoco, $QA_Nor_AvgNoLoco, $QA_Nor_FilNoLoco, $ROIDataNoLocoName
		endif
		
		
		if(nullROILoco >= nROI || NullOpto == 0)
			Killwaves/z $QA_Nor_AvgLoco, $QA_Nor_FilLoco, $ROIDataLocoName
		endif
		
		if(nullROINoLoco >= nROI)
			Killwaves/z $QA_Nor_AvgNoLoco, $QA_Nor_FilNoLoco, $ROIDataNoLocoName
		endif
		//killvariables nullROILoco, nullROINoLoco, nullROIAILoco, nullROIAINoLoco
	endfor

//Kill waves
	killwaves/Z Ch3Loco_Av, destFrame, DFF_S2p, ExcluderegMovie, Histo, QA_NP_S2p, QA_S2p, ROI, tempFrame, tempFrameMovie, tempMovie
	killwaves/z tempQA, tempQATrial, temptimeTrial, AVGTrial_QA, All
	
	killvariables/A
end
