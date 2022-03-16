#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

//This function search for waves containing a name in all the folders of an experiment.
//Then it simply counts the number of cells that are responsive in QA_Norx2_AvgLoco and
//Number of total cells in QA_Nor_ori,
//Output: Name of all the waves quantified, Values of responsive or total cells for those waves,
//			sum of all responsive cells, total cells and responsiveness as Resp/Total*100


Function CountResponsiveCells()
    DFREF startingDFR = root:
    
    Variable level = 1
    Variable i, h=0, j, k
    Variable numDataFolders = CountObjectsDFR(startingDFR, 4)
    make/o/t/n=(numDataFolders) ExperimentFolders
    String FolderNameContains = "root:Sess6"
    String WaveNameContains1 = "QA_Norx2_AvgLoco"
    String WaveNameContains2 = "QA_Nor_ori"
    
 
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
	make/o/n=(0) ResponsiveCellWave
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
		if(strsearch(waveName1, WaveNameContains1, 0) == 0)
			String CompletePathWave = Folder + waveName1
			duplicate/o/r=(0)() $CompletePathWave, tempNoNaNs
			MatrixTranspose tempNoNaNs
			redimension/n=-1 tempNoNaNs
			wavetransform zapNaNs, tempNoNaNs
			variable NumRespCells = dimsize(tempNoNaNs, 0)
			
			Redimension/N=(dimsize(ResponsiveCellWave, 0)+1) ResponsiveCellWave	//Appending a new value to an existing wave
			ResponsiveCellWave[dimsize(ResponsiveCellWave,0)-1] = NumRespCells
			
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
	Variable/g MouseTotalCells = sum(TotalCellWave)
	Variable/g MouseResponsiveCells = sum(ResponsiveCellWave)
	Variable/g Responsiveness = (MouseResponsiveCells / MouseTotalCells)*100
//Kill waves
	Sort/A=1 ResponsiveCellFOVNames, ResponsiveCellFOVNames,ResponsiveCellWave
	Sort/A=1 TotalCellFOVNames, TotalCellFOVNames,TotalCellWave
	Killwaves tempNoNaNs, ExperimentFolders

End
