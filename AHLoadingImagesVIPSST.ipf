#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

Function AnalysisVIPFlip()
	variable i, NumFields=6
	variable startingField=6
	string filename, pathstr, pathstr2, RegPlaneStr, pathROIMask, DFF0Str1, DFF0Str2, LocoChStr, LocoStr, RegPlaneStr2, RegPlaneStr3

	
	for (i=startingField;i<=NumFields;i+=1)
	
//	//Load registered planes
//		pathstr2 = "C:Data:VIP SST Project:Teodora:2020_02_18"
//		pathstr= pathstr2 + ":" + num2str(i)
//	
//		if (i < 10)
//			filename = "ori_0000"
//		elseif ( i >= 10)
//			filename = "ori_000"
//		endif
//		
//		RegPlaneStr= filename + num2str(i) + "_Ch1_nr.tif"
//		AutoLoadScanImage(pathstr, RegPlaneStr)
//		Killdatafolder Tag0
		
	//Load ROIs
//		pathROIMask = pathstr + ":Suite2P_out.mat"
//		MLLoadWave/Q/O/M=2/Y=4/E/V/S pathROIMask
//		string ROIMask= "ROIMask_ori" + num2str(i)
//		Rename ROIWave, $ROIMask
		
	//Calculate DFF0
//		RegPlaneStr= filename + num2str(i) + "_Ch1_nr"
//		DFF0($ROIMask, $RegPlaneStr)
		DFF0Str2= "QA_Nor_ori" + num2str(i)
		DFF0Str1= filename + num2str(i) + "_Ch1_nr_DFF0"
		Rename $DFF0Str1, $DFF0Str2
	
	//Load raw images and calculate loco trace
//		LocoChStr = filename + num2str(i) + "_Ch3.tif"
//		AutoLoadScanImage(pathstr2, LocoChStr)
		LocoChStr = filename + num2str(i) + "_Ch3"
//		average($LocoChStr)
		LocoStr= "Loco_ori" + num2str(i)
		Rename Ch3Loco_AvUni, $LocoStr
	
	//SetScale
//		variable delta = 0.1647446457990115
//		SetScale/P x 0, delta,"", $LocoStr
//		SetScale/P x 0, delta,"", $DFF0Str2
		
	//SortTrials by Locomotion
		String timewaveOri ="timewave_ori"
		String timexOri = "timex_ori"
		SortLocoTrials($DFF0Str2,$LocoStr,$timexOri, $timewaveOri)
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
	
	//Filter Responsive ROIs and calculate average of trials
		FilterResponsiveROIQASD_Norm($QALoco, $timexLoco, $TimewaveLoco)
		String QA_Nor_LocoFil = "QA_Nor_LocoFil" + num2str(i)
		String QA_Nor_Avg = "QA_Nor_AvgTrNor" + num2str(i)
		Rename QA_Nor_oriFil, $QA_Nor_LocoFil
		Rename AVGTrial_QA, $QA_Nor_Avg
	
	//Get data from ROI
		CalculateAverageANDAI ($QA_Nor_Avg, $timexLoco)
		String ROIData = "ROIData_ori" + num2str(i)
		Rename ROIData, $ROIData
//////////////////////////////////////////////////////////////////////////////////////
		CalculateBleepAndRebound ($QA_Nor_Avg, $timexLoco)
		wave ROIData2
		Concatenate/NP=1 {ROIData2}, $ROIData
//////////////////////////////////////////////////////////////////////////////////////		
		InsertPoints/M=1/V=(nan) 0,3, $ROIData
		
	//Kill waves
		RegPlaneStr2= filename + num2str(i) + "_Ch1_nr_sqr"
		RegPlaneStr3= filename + num2str(i) + "_Ch1_nr_sqrROI"
		killwaves/Z $RegPlaneStr, $RegPlaneStr2, $RegPlaneStr3, $LocoChStr
		killdatafolder Tag0
	endfor

//Kill waves
	killwaves/Z Ch3Loco_Av, destFrame, DFF_S2p, ExcluderegMovie, Histo, QA_NP_S2p, QA_S2p, ROI, tempFrame, tempFrameMovie, tempMovie
	killwaves/z tempQA, tempQATrial, temptimeTrial
	
	killwaves/z ROIData2
end
