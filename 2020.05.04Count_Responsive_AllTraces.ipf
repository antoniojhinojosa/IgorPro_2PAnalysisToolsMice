#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function search for waves containing a name in all the folders of an experiment.
//Then it simply counts the number of cells that are responsive in QA_Norx2_AvgLoco and
//Number of total cells in QA_Nor_ori,
//Output: Name of all the waves quantified, Values of responsive or total cells for those waves,
//			sum of all responsive cells, total cells and responsiveness as Resp/Total*100


Function CountResponsiveCells()
    DFREF startingDFR = root:
    Variable NumberofFOV = 10
    Variable startingFOV = 1
    variable l
    
  for(l = startingFOV;l<=NumberofFOV;l+=1)    
    
    Variable level = 1
    Variable i, h=0, j, k
    Variable numDataFolders = CountObjectsDFR(startingDFR, 4)
    make/o/t/n=(numDataFolders) ExperimentFolders
    String FolderNameContains = "root:session1"
    String WaveNameContains1 = "QA_Norx2_AvgLoco"
  	
    String WaveNameContains2 = "QA_Nor_ori" + num2str(l)
    String WaveNameContains3 = num2str(l)
 
//Loop through all data folders and save their names  
	for(i=0; i<numDataFolders; i+=1)
       String dfName = GetIndexedObjNameDFR(startingDFR, 4, i)
       
       if (strlen(dfName) == 0)
           break
       endif
       
       DFREF dfr = startingDFR:$dfName
       String path = GetDataFolder(1, dfr)
       if(strsearch(path, FolderNameContains, 0) == 0)
       	ExperimentFolders[h] = path
       	h+=1
       endif
  
	endfor
	Deletepoints h, numDataFolders-h, ExperimentFolders
	Sort/A=1 ExperimentFolders, ExperimentFolders
	make/o/n=(0) RespCell
	make/o/t/n=(0)	ResponsiveCellFOVNames
	make/o/n=(0) TotalCellWave
	make/o/t/n=(0) TotalCellFOVNames
	
//Loop through all the data folders to gather data
	for(j=0; j<h; j+=1)
		String Folder = ExperimentFolders[j]
		DFREF testdfr = $Folder
		Variable numWaves = CountObjectsDFR(testdfr, 1)
		
//Loop through all waves
		for(k=0; k<numWaves; k+=1)
			String waveName1 = GetIndexedObjNameDFR(testdfr, 1, k)
//Find responsive cells and save the number to a wave
		if(strsearch(waveName1, WaveNameContains1, 0) == 0 && strsearch(waveName1, WaveNameContains3, Inf, 1) >= 8)
			String CompletePathWave = Folder + waveName1
			duplicate/o/r=(0)() $CompletePathWave, tempNoNaNs
			MatrixTranspose tempNoNaNs
			redimension/n=-1 tempNoNaNs
			wavetransform zapNaNs, tempNoNaNs
			variable NumRespCells = dimsize(tempNoNaNs, 0)
			
			Redimension/N=(dimsize(RespCell, 0)+1) RespCell	//Appending a new value to an existing wave
			RespCell[dimsize(RespCell,0)-1] = NumRespCells
			
			Redimension/N=(dimsize(ResponsiveCellFOVNames, 0)+1) ResponsiveCellFOVNames
			ResponsiveCellFOVNames[dimsize(ResponsiveCellFOVNames,0)-1] = CompletePathWave
			
		elseif(strsearch(waveName1, WaveNameContains2, 0) == 0)
			String CompletePathWave2 = Folder + WaveName1
			variable NumCells = dimsize($CompletePathWave2, 1)
			
			Redimension/N=(dimsize(TotalCellWave, 0)+1) TotalCellWave
			TotalCellWave[dimsize(TotalCellWave,0)-1] = NumCells
			
			Redimension/N=(dimsize(TotalCellFOVNames, 0)+1) TotalCellFOVNames
			TotalCellFOVNames[dimsize(TotalCellFOVNames,0)-1] = CompletePathWave2
			
		endif
		
		endfor
	
	endfor
	Variable MouseTotalCells = sum(TotalCellWave)
	Variable MouseResponsiveCells = sum(RespCell)
	Variable Responsiveness = (MouseResponsiveCells / MouseTotalCells)*100
	Variable NumFOV = dimsize(TotalCellWave,0)
	Variable ResponsiveFOV = MouseResponsiveCells/NumFOV
	
	Make/o/free/n=(1,4) MouseCountWave ={{MouseTotalCells}, {MouseResponsiveCells}, {Responsiveness}, {ResponsiveFOV}}
	
	SetDimLabel 1, 0, TotalCells, MouseCountWave
	SetDimLabel 1, 1, ResponsiveCells, MouseCountWave
	SetDimLabel 1, 2, Responsiveness, MouseCountWave
	SetDimLabel 1, 3, ResponsiveFOV, MouseCountWave
	
	concatenate/np=0 {MouseCountWave}, CellCountWave
	
//Kill waves
	Sort/A=1 ResponsiveCellFOVNames, ResponsiveCellFOVNames,RespCell
	Sort/A=1 TotalCellFOVNames, TotalCellFOVNames,TotalCellWave
	Killwaves tempNoNaNs, ExperimentFolders

	endfor

End


//This function search for waves containing a name in all the folders of an experiment.
//Then it simply counts the number of cells that are responsive in QA_Norx2_AvgLoco, nothing else.
//Output:Values of responsive or total cells for those waves.


Function CountRespCellsSimple()
    DFREF startingDFR = root:
    
    if(exists("RespCell") == 0)
    	make/o/n=(0) RespCell
    endif
      
    
    Variable level = 1
    Variable i, h=0, j, k
    Variable numDataFolders = CountObjectsDFR(startingDFR, 4)
    make/o/t/n=(numDataFolders) ExperimentFolders
    String FolderNameContains = "root:session7"
    String WaveNameContains1 = "QA_Nor_ori" //"QA_Nor_ori""QA_Norx2_AvgLoco"
    
  	
 
//Loop through all data folders and save their names  
	for(i=0; i<numDataFolders; i+=1)
       String dfName = GetIndexedObjNameDFR(startingDFR, 4, i)
       
       if (strlen(dfName) == 0)
           break
       endif
       
       DFREF dfr = startingDFR:$dfName
       String path = GetDataFolder(1, dfr)
       if(strsearch(path, FolderNameContains, 0) == 0)
       	ExperimentFolders[h] = path
       	h+=1
       endif
  
	endfor
	Deletepoints h, numDataFolders-h, ExperimentFolders
	Sort/A=1 ExperimentFolders, ExperimentFolders
	
//Loop through all the data folders to gather data
	for(j=0; j<h; j+=1)
		make/o/T/n=(0) StringWaves
		String Folder = ExperimentFolders[j]
		DFREF testdfr = $Folder
		Variable numWaves = CountObjectsDFR(testdfr, 1)
		
//Loop through all waves
		variable p=0
		for(k=0; k<numWaves; k+=1)
			String waveName1 = GetIndexedObjNameDFR(testdfr, 1, k)
//Find responsive cells and save the number to a wave
		if(strsearch(waveName1, WaveNameContains1, 0) == 0)
			variable NumStrWaves = dimsize(StringWaves,0)
			Redimension/N=(NumStrwaves + 1) StringWaves
			String CompletePathWave = Folder + waveName1
			StringWaves[p] = CompletePathWave
			p+=1
		endif
		endfor
		Sort/A=1 StringWaves, StringWaves
		NumStrWaves = dimsize(StringWaves,0)
		
		for(k=0;k<NumStrWaves;k+=1)
			CompletePathWave = StringWaves[k]
			duplicate/o/r=(0)() $CompletePathWave, tempNoNaNs
			MatrixTranspose tempNoNaNs
			redimension/n=-1 tempNoNaNs
			wavetransform zapNaNs, tempNoNaNs
			variable NumRespCells = dimsize(tempNoNaNs, 0)
			
			Redimension/N=(dimsize(RespCell, 0)+1) RespCell	//Appending a new value to an existing wave
			RespCell[dimsize(RespCell,0)-1] = NumRespCells
		endfor
	
	
//Kill waves
	//Sort/A=1 ResponsiveCellFOVNames, ResponsiveCellFOVNames,RespCell
	Killwaves tempNoNaNs

	endfor
	
	killwaves ExperimentFolders, StringWaves

End


sponsiveCellsSimple()
    DFREF startingDFR = root:
    
    if(exists("RespCell") == 0)
    	make/o/n=(0) RespCell
    endif
      
    
    Variable level = 1
    Variable i, h=0, j, k
    Variable numDataFolders = CountObjectsDFR(startingDFR, 4)
    make/o/t/n=(numDataFolders) ExperimentFolders
    String FolderNameContains = "root:Sess1"
    String WaveNameContains1 = "QA_Norx2_AvgLoco"
    
  	
 
//Loop through all data folders and save their names  
	for(i=0; i<numDataFolders; i+=1)
       String dfName = GetIndexedObjNameDFR(startingDFR, 4, i)
       
       if (strlen(dfName) == 0)
           break
       endif
       
       DFREF dfr = startingDFR:$dfName
       String path = GetDataFolder(1, dfr)
       if(strsearch(path, FolderNameContains, 0) == 0)
       	ExperimentFolders[h] = path
       	h+=1
       endif
  
	endfor
	Deletepoints h, numDataFolders-h, ExperimentFolders
	Sort/A=1 ExperimentFolders, ExperimentFolders
	
//Loop through all the data folders to gather data
	for(j=0; j<h; j+=1)
		make/o/T/n=(0) StringWaves
		String Folder = ExperimentFolders[j]
		DFREF testdfr = $Folder
		Variable numWaves = CountObjectsDFR(testdfr, 1)
		
//Loop through all waves
		variable p=0
		for(k=0; k<numWaves; k+=1)
			String waveName1 = GetIndexedObjNameDFR(testdfr, 1, k)
//Find responsive cells and save the number to a wave
		if(strsearch(waveName1, WaveNameContains1, 0) == 0)
			variable NumStrWaves = dimsize(StringWaves,0)
			Redimension/N=(NumStrwaves + 1) StringWaves
			String CompletePathWave = Folder + waveName1
			StringWaves[p] = CompletePathWave
			p+=1
		endif
		endfor
		Sort/A=1 StringWaves, StringWaves
		NumStrWaves = dimsize(StringWaves,0)
		
		for(k=0;k<NumStrWaves;k+=1)
			CompletePathWave = StringWaves[k]
			duplicate/o/r=(0)() $CompletePathWave, tempNoNaNs
			MatrixTranspose tempNoNaNs
			redimension/n=-1 tempNoNaNs
			wavetransform zapNaNs, tempNoNaNs
			variable NumRespCells = dimsize(tempNoNaNs, 0)
			
			Redimension/N=(dimsize(RespCell, 0)+1) RespCell	//Appending a new value to an existing wave
			RespCell[dimsize(RespCell,0)-1] = NumRespCells
		endfor
	
	
//Kill waves
	//Sort/A=1 ResponsiveCellFOVNames, ResponsiveCellFOVNames,RespCell
	Killwaves tempNoNaNs

	endfor
	
	killwaves ExperimentFolders, StringWaves

End

//Count responsive cells comparing two states like loco and rest.

Function CountRespLocoNoLoco(wave QA_Loco, wave QA_NoLoco)

	variable i, nROI = dimsize(QA_Loco,1)
	make/free/d/n=(7) ROIDataResp
	ROIDataResp = 0
	ROIDataResp[0] = nROI

	for(i=0;i<nROI;i+=1)
		Duplicate/free/o/r=[][i] QA_Loco, thisROI_Loco
		Duplicate/free/o/r=[][i] QA_NoLoco, thisROI_NoLoco
		Variable ROIAvg_Loco = mean(thisROI_Loco)
		Variable ROIAvg_NoLoco = mean(thisROI_NoLoco)
		
		variable locoValid = (numtype(ROIAvg_Loco) == 0)
		variable nolocoValid = (numtype(ROIAvg_NoLoco) == 0)
		
		if (locoValid)
			ROIDataResp[1] += 1 // RespLoco
		endif

		if (nolocoValid)
			ROIDataResp[2] += 1 // RespNoLoco
		endif

		if (locoValid && nolocoValid)
			ROIDataResp[3] += 1 // InBoth
		elseif (locoValid && !nolocoValid)
			ROIDataResp[4] += 1 // OnlyLoco
		elseif (!locoValid && nolocoValid)
			ROIDataResp[5] += 1 // OnlyNoLoco
		else
			ROIDataResp[6] += 1 // InNone
		endif
	endfor

	SetDimLabel 0, 0, TotalCells, ROIDataResp
	SetDimLabel 0, 1, RespLoco, ROIDataResp
	SetDimLabel 0, 2, RespNoLoco, ROIDataResp
	SetDimLabel 0, 3, InBoth, ROIDataResp
	SetDimLabel 0, 4, OnlyLoco, ROIDataResp
	SetDimLabel 0, 5, OnlyNoLoco, ROIDataResp
	SetDimLabel 0, 6, InNone, ROIDataResp
	
	concatenate/np=1 {ROIDataResp}, ROIDataResp_all

End