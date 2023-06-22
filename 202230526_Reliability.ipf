#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.


//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI in separate trials.
//Input: QA wave and timex.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 2 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Filter -1>AI<1
//Done in Opto and No Opto.
//Output=  ROIData per trial and trial Avg and SD.

function CalculateAIReliabilityOpto (wave QA, wave timex0)
	
	
	Rename timex0, timexAvg
	wave timexAvg
	variable timexlen = dimsize(timexAvg,0)
	variable delta =dimdelta(QA,0)
	variable i,j
	
	//Trial variables
	variable Delay = 0.5, AmpWindow = 1
	variable PrePostStimulus = 10
	variable NumTimexTrial = 4, OptoTimexIni = 2, NoOptoTimexIni = 0
	variable TrialNum = timexlen/NumTimexTrial
	

	variable nROI = dimsize(QA,1)
	make/o/d/n=(nROI,15,TrialNum) ROIData

	for (j=0; j<nROI; j+=1)
	
			duplicate/o/R=[][j] QA temp_stim
			Variable temp_stimAvg = mean(temp_stim)
			
			if (numtype(temp_stimAvg)!=2)
			
			for(i=0;i<timexlen;i+=4)
			//Calculate SD in initial ISI
				wavestats/Q/R=(timexAvg[i+NoOptoTimexIni]-(Prepoststimulus-1), timexAvg[i+NoOptoTimexIni]) temp_stim
				Variable SDBase = V_sdev
			//Opto

			//Calculate Average responses
				wavestats/Q/R=(timexAvg[i+OptoTimexIni]+Delay, timexAvg[i+OptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgOpto_A = (V_avg)
				variable MaxOpto_A = (V_max)
				wavestats/Q/R=(timexAvg[i+OptoTimexIni+1]-AmpWindow, timexAvg[i+OptoTimexIni+1]) temp_stim
				variable AvgOpto_B = (V_avg)
				variable MaxOpto_B = (V_max)
				variable AIOpto = ((AvgOpto_A-AvgOpto_B)/(AvgOpto_A+AvgOpto_B))
				//Average response in 10s
				wavestats/Q/R=(timexAvg[i+OptoTimexIni]+Delay, timexAvg[i+OptoTimexIni+1]) temp_stim
				variable Avg10Opto = (V_avg)
				

				ROIData[j][0][i/NumTimexTrial] = AvgOpto_A
				ROIData[j][1][i/NumTimexTrial] = MaxOpto_A
				ROIData[j][2][i/NumTimexTrial] = AvgOpto_B
				ROIData[j][3][i/NumTimexTrial] = MaxOpto_B
				ROIData[j][4][i/NumTimexTrial] = Avg10Opto
				ROIData[j][5][i/NumTimexTrial] = AIOpto
				
				SetDimLabel 1, 0, AvgIni_Opto, ROIData
				SetDimLabel 1, 1, MaxIni_Opto, ROIData
				SetDimLabel 1, 2, AvgFin_Opto, ROIData
				SetDimLabel 1, 3, MaxFin_Opto, ROIData
				SetDimLabel 1, 4, AvgAmp_Opto, ROIData
				SetDimLabel 1, 5, AIOpto, ROIData
//No Opto
		
	//Calculate Average responses
				wavestats/Q/R=(timexAvg[i+NoOptoTimexIni]+Delay, timexAvg[i+NoOptoTimexIni]+Delay+AmpWindow) temp_stim
				variable AvgNoOpto_A = (V_avg)
				variable MaxNoOpto_A = (V_max)
				wavestats/Q/R=(timexAvg[i+NoOptoTimexIni+1]-AmpWindow, timexAvg[i+NoOptoTimexIni+1]) temp_stim
				variable AvgNoOpto_B = (V_avg)
				variable MaxNoOpto_B = (V_max)
				variable AINoOpto = ((AvgNoOpto_A-AvgNoOpto_B)/(AvgNoOpto_A+AvgNoOpto_B))
				//Peak response
				wavestats/Q/R=(timexAvg[i+NoOptoTimexIni]+Delay, timexAvg[i+NoOptoTimexIni+1]) temp_stim
				variable Avg10NoOpto = (V_avg)
				

				ROIData[j][6][i/NumTimexTrial] = AvgNoOpto_A
				ROIData[j][7][i/NumTimexTrial] = MaxNoOpto_A
				ROIData[j][8][i/NumTimexTrial] = AvgNoOpto_B
				ROIData[j][9][i/NumTimexTrial] = MaxNoOpto_B
				ROIData[j][10][i/NumTimexTrial] = Avg10NoOpto
				ROIData[j][11][i/NumTimexTrial] = AINoOpto
				//Add Ratio of Amplitudes and Delta AI to ROIData
				
				ROIData[j][12][i/NumTimexTrial] = AvgOpto_A-AvgNoOpto_A
				ROIData[j][13][i/NumTimexTrial] = AvgOpto_B-AvgNoOpto_B
				ROIData[j][14][i/NumTimexTrial] = AIOpto-AINoOpto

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
					ROIData [j][*][i/NumTimexTrial] = NaN
				endif
			endfor
			else
				ROIData [j][*][i/NumTimexTrial] = NaN
			endif
			
endfor

	//Calculate Avg and SD of ROIData
		duplicate/r=[][][0] ROIData, ROIData_TrialAvg
		duplicate ROIData_TrialAvg, ROIData_TrialSD
		
		for(i=0;i<nROI;i+=1)
			for(j=0;j<15;j+=1)
				wavestats/q/rmd=[i][j][] ROIData
				ROIData_TrialAvg[i][j] = V_avg
				ROIData_TrialSD[i][j] = V_sdev
			endfor
		endfor
		redimension/n=(-1,-1) ROIData_TrialSD,ROIData_TrialAvg

killwaves/Z temp_stim, AVG_QA, timexAvg
	
end


//This function calculates initial amplitude, final amplitude (Average and Maximum) and AI in separate trials.
//Input: QA wave and timex.
//Initial amplitude measured during 2 seconds starting 0.5 seconds after onset of stimulus.
//Final amplitude measured during 2 seconds starting 2 seconds before offset of stimulus.
//AI=(Initial Amp- Final Amp)/(Initial Amp + Final Amp)
//Filter -1>AI<1
//Output=  ROIData per trial and trial Avg and SD.

function CalculateAIReliability (wave QA, wave timex0)
	
	
	Rename timex0, timexAvg
	wave timexAvg
	variable timexlen = dimsize(timexAvg,0)
	variable delta =dimdelta(QA,0)
	variable i,j
	
	//Trial variables
	variable Delay = 0.5, AmpWindow = 1
	variable PrePostStimulus = 10
	variable NumTimexTrial = 2
	variable TrialNum = timexlen/NumTimexTrial
	

	variable nROI = dimsize(QA,1)
	make/o/d/n=(nROI,6,TrialNum) ROIData

	for (j=0; j<nROI; j+=1)
	
			duplicate/o/R=[][j] QA temp_stim
			Variable temp_stimAvg = mean(temp_stim)
			
			if (numtype(temp_stimAvg)!=2)
			
			for(i=0;i<timexlen;i+=2)
			//Calculate SD in initial ISI
				wavestats/Q/R=(timexAvg[i]-(Prepoststimulus-1), timexAvg[i]) temp_stim
				Variable SDBase = V_sdev

			//Calculate Average responses
				wavestats/Q/R=(timexAvg[i]+Delay, timexAvg[i]+Delay+AmpWindow) temp_stim
				variable Avg_A = (V_avg)
				variable Max_A = (V_max)
				wavestats/Q/R=(timexAvg[i+1]-AmpWindow, timexAvg[i+1]) temp_stim
				variable Avg_B = (V_avg)
				variable Max_B = (V_max)
				variable AI = ((Avg_A-Avg_B)/(Avg_A+Avg_B))
				//Average response in 10s
				wavestats/Q/R=(timexAvg[i]+Delay, timexAvg[i+1]) temp_stim
				variable Avg10 = (V_avg)
				

				ROIData[j][0][i/NumTimexTrial] = Avg_A
				ROIData[j][1][i/NumTimexTrial] = Max_A
				ROIData[j][2][i/NumTimexTrial] = Avg_B
				ROIData[j][3][i/NumTimexTrial] = Max_B
				ROIData[j][4][i/NumTimexTrial] = Avg10
				ROIData[j][5][i/NumTimexTrial] = AI
				
				SetDimLabel 1, 0, AvgIni, ROIData
				SetDimLabel 1, 1, MaxIni, ROIData
				SetDimLabel 1, 2, AvgFin, ROIData
				SetDimLabel 1, 3, MaxFin, ROIData
				SetDimLabel 1, 4, AvgAmp, ROIData
				SetDimLabel 1, 5, AI, ROIData

	//Restrict to AI between 1 and -1
				if(AI > 1 || AI < -1)
					ROIData [j][*][i/NumTimexTrial] = NaN
				endif
			endfor
			else
				ROIData [j][*][i/NumTimexTrial] = NaN
			endif
			
endfor

	//Calculate Avg and SD of ROIData
		duplicate/r=[][][0] ROIData, ROIData_TrialAvg
		duplicate ROIData_TrialAvg, ROIData_TrialSD
		
		for(i=0;i<nROI;i+=1)
			for(j=0;j<15;j+=1)
				wavestats/q/rmd=[i][j][] ROIData
				ROIData_TrialAvg[i][j] = V_avg
				ROIData_TrialSD[i][j] = V_sdev
			endfor
		endfor
		redimension/n=(-1,-1) ROIData_TrialSD,ROIData_TrialAvg

killwaves/Z temp_stim, AVG_QA, timexAvg
	
end