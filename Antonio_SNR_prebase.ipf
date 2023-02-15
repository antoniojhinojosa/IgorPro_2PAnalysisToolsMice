#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//function wholeTrace_SNRprebase(wave inputQA, wave stimwave, wave AIlist, variable timewindow, variable SNR_threshold)
//THIS VERSION FOR PROTOCOLS USED APRIL/MAY 2021.  
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//The noise is measured from the prestimulus baseline (NOT trial-to-trial variability as in wholeTrace_SNRTtoT function).
  
//It is is much more tailored to the specifics of the protocols and doesn't employ the previous trick of having paired opto/no_opto stimuli 
//being analogous to pAIred contrat increment and decreent stimuli. 
//TThere is still some heritage opto suffixes
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//inputQA is the matrix of ROI responses
//timewave is the wave of showing when stimuli were presented (synched with QA wave).  MAKE SURE THIS IS IN PERCENT CONTRAST.
//timewindow is the time over which SNR is measured (one timewindow before and one timewindow after are compared)
//SNR_threshold is the value of SNR considered significant (usually 2).
//Graphical output is three graphs: one shows SNR vs AI for contrast increase, other for contrast decrease (all without Opto) and a third the cumulative histograms.
//The approach is to measure snr for *every* time point (the wSNR wave) and then find the maximum SNR in the timewindow period immediately after a transition in the stimulus.
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


function wholeTrace_SNRprebase(wave inputQA, wave stimwave, wave AIlist, variable timewindow, variable SNR_threshold)

	variable nStim = 20 //TOTAL Number of stimulus episodes in protocol, counting both increments and decrements BUT ONLY FOM THE BASELINE contrast. 10 pAIrs = 20 nStim
	variable nTest = 5 //test steps from zero contrast.  These come after (nStim/ntest) standard stim from baseline
	variable numberdec
	//variable nTransitions = 2* nStim
	Make/O transitions = {1,1,0,0,1,1,0,0}  //The order of up and down transitions in the protocol after any corrections below. 1 is UP. 0 is DOWN.
	Make/O transitionsForSNR = {0,1,0,2,0,1,0,2} //0 is don't count; 1 count as an UP transition; 2 count as a down transition
	Make/O transitionsForAI = {0,1,0,0,0,1,0,0}
	
	variable nRois = dimsize(inputQA,1)
	variable deltat = DimDelta(inputQA, 0)
	variable npnts = dimsize(inputQA,0)
	variable signal, noise, baselineNoise
	Variable npntsWindow = floor(timewindow/deltat) 
	Variable npntsout=(round(nROIs/numberdec))
	npntsout = 0
	
	Duplicate/O inputQA, w, wSNR, wSignal, wVariance
	Duplicate/O stimwave, timewave
	
	variable a, b, AI, AITemp, SNRTemp, signalTemp 
	Make/O/D/N=(nTest) TestUP, TestAI //These waves are for timing and AI of the test steps from zero contrast 
	Make/O/D/N=(nStim*2, nROIs) AIs//This wave contAIns an AI measurement for each stimulus in the protocol contAIning nStim stimuli
	Make/O/D/N=(nROIs) AI_opto, AI_NoOpto, AMP_NoOpto, AMP_opto, SNR_UP_opto, SNR_UP_NoOpto, SNR_DOWN_opto, SNR_DOWN_NoOpto
	Make/O/D/N=(nStim/2) signals_UP_ROI, signals_DOWN_ROI
	Make/O/D/N=(nROIs) signals_UP, signals_DOWN, noise_UP, noise_DOWN
	Make/O/D/N=(npntsout, 3) AI_AMPs_UP_3D, AI_AMPs_DOWN_3D 
	make/o/n=(npntsout) temp1, means1, SEMs1, temp2, means2, SEMs2, temp3, means3, SEMs3, temp4, means4, SEMs4, temp5, means5, SEMs5 
	
	Make/O/D/N=((nStim*2), nROIs) signals, SNRs //Because for each stimulus you can measure both the UP and DOWN transition 
	
	string waveName = NameofWave(inputQA)
	String waveName_AIs = wavename + "_AIs"
	String waveName_AI_opto = wavename + "_AI_opto"
	String waveName_AI_UP_opto = wavename + "_AI_UP_opto"
	String waveName_AI_DOWN_opto = wavename + "_AI_DOWN_opto"
	String waveName_AI_NoOpto = wavename + "_AI_NoOpto"
	String waveName_SNRs = wavename + "_SNRs"
	String waveName_SNR_UP_opto = wavename + "_SNR_UP_opto"
	String waveName_SNR_UP_NoOpto = wavename + "_SNR_UP_NoOpto"
	String waveName_SNR_DOWN_opto = wavename + "_SNR_DOWN_opto"
	String waveName_SNR_DOWN_NoOpto = wavename + "_SNR_DOWN_NoOpto"
	
	variable isOFF = 0
	variable i,j,k, count	
	variable transitionsIndex
	
//Remove the 0->80 step from timewave and response wave by making those points nan
	for (i=0; i<(numpnts(timewave));i+=1)
		if ((timewave[i]-timewave[i-1]) > 41)
			timewave[i, i+(10/deltat)]=nan //, timewave, w
			i=(i-(10/deltat) + 1)
		endif
	endfor

	//Construct a wave (times_up_down) that contAIns all the times that the stimulus goes UP and DOWN.  One on-ff pAIr is half a cycle.
	//The first crossing of the threshold is up and the stimulus is going on.  UP and DOWN alternate.
	variable thresholdUP = 50//(wavemax(timewave)-wavemin(timewave))/2   Detect 40-80 transitions in either direction
	variable thresholdDOWN = 30 //Detect 0-40 transitions. Detect 0-40 transitions in either direction 
	Make/O/D/N=0 times_up
	Make/O/D/N=0 times_down
	Findlevels/Q/D=times_up timewave, thresholdUP
	Findlevels/Q/D=times_down timewave, thresholdDOWN
	
	Findlevels/Q/EDGE=1/D=Alltimes_UP stimwave, thresholdUP
	
	Make/O/D/N=(2*numpnts(times_up)) times_up_down
	variable counter=0
	for(i=0; i<(numpnts(times_up_down)/4); i+=1)  //This works because CI and CD stimuli in pAIrs.  CD not in pAIr neglected.
		times_up_down[(i*8)]=times_down[(i*4)]
		times_up_down[(i*8)+1]=times_up[(i*4)]
		times_up_down[(i*8)+2]=times_up[(i*4)+1]
		times_up_down[(i*8)+3]=times_down[(i*4)+1]
		times_up_down[(i*8)+4]=times_down[(i*4)+2]
		times_up_down[(i*8)+5]=times_up[(i*4)+2]
		times_up_down[(i*8)+6]=times_up[(i*4)+3]
		times_up_down[(i*8)+7]=times_down[(i*4)+3]
	endfor
	
	variable stimdurn=times_up[1]-times_up[0]

	//Get an AI estimate for each stimulus transition of each ROI.  Note that all will be used!  Depends on transitions for AI vector.  See next chunk.
	for (i=0;i<nRois;i+=1) //loop over ROIS
		duplicate/o/rmd=[][i] w, singleROI
		for (j=0;j<nStim*2;j+=1) //loop over cycles
			duplicate/o/r=[x2pnt(singleROI, (times_up_down[j]-(stimdurn/2))), x2pnt(singleROI,(times_up_down[j+1])+(stimdurn/2))] singleROI, singleStim
			redimension/N=-1 singleROI, singleStim
			SetScale/P x, -(stimdurn/2),deltat,"", singleStim
			a = mean(singleStim, 0.5, 2.5) - mean(singleStim, -2, 0)  //Note that the prestimulus baseline is subtracted.  Offset for on phase is 0.5 s.
			baselineNoise = sqrt(variance(singleStim, -(stimdurn/2), 0))
			b = mean(singleStim, 8, 10) - mean(singleStim, -2, 0)
			if (a>0 && b>0)
				AI=(a-b)/(a+b)
			else
				AI=nan
			endif
			AIs[j][i]=AI
			WAVE singleStim=$""
		endfor //j=nStim
	endfor //i=nROIs
	
	//For each ROI make an estimate of the average AI.  The transitions chosen according to the TransitionsForAI vector.   
	//Only include of -1 < AI < 1.  Otherwise that ROI is given AI = nan.
	//Note that when there is no opto in expt the opto is the first in the stimulus pAIr sequence, currently the CI.So noOpto is contrast going down.
	for (i=0;i<nRois;i+=1) //loop over ROIS
		AI=0
		count=0
		for (j=0;j<(numpnts(times_up_down)); j+=1)
			transitionsIndex =  mod(j, 8)
			if(transitionsForAI[transitionsIndex]==1)
				if( (AIs[j][i] > -1)  && (AIs[j][i] < 1) )
					AI+= AIs[j][i]
					count+=1
				endif
			endif
		endfor 
		AI_opto[i] = AI/count	
	endfor
	
	
	//Make a wave, wSNR_POP, that calculates a sliding SNR for WHOLE POPULATION based on noise in preceeding time window.	
	Make/O/N=(npnts) wSNR_POP, wVAR_POP 
	Make/O/N=(nROIs) Signal_temp, Var_temp
	
	//Make a wave, wSNR_POP_pos, that calculates a sliding SNR for ROIs with AI>0 based on noise in preceeding time window.	
	Make/O/N=(npnts) wSNR_POP_pos, wVAR_POP_pos 
	Make/O/N=(nROIs) Signal_temp_pos, Var_temp_pos
	
	//Make a wave, wSNR_POP_neg, that calculates a sliding SNR for ROIs with AI<0 based on noise in preceeding time window.	
	Make/O/N=(npnts) wSNR_POP_neg, wVAR_POP_neg 
	Make/O/N=(nROIs) Signal_temp_neg, Var_temp_neg
	

	//Make a wave, wSNR, that calculates a sliding SNR for each ROI comparing periods of length timewindow	
	for (i=0;i<nRois;i+=1)
		Duplicate/O/rmd=[][i] w, wSNRTemp
		Redimension/N=-1 wSNRTemp 
		for(j=0; j<npnts; j+=1)
			signal =  abs(mean(wSNRTemp,(j*deltat),((j+npntsWindow)*deltat)) - mean(wSNRTemp,((j-npntsWindow)*deltat), (j*deltat)))
			//This may not be the best way to calculate noise because it overestimates noise for contrast decreases compared to increases.
			noise = sqrt(variance(wSNRTemp,((j-npntsWindow)*deltat), (j*deltat)))
			wSNR[j][i] = (signal)/(noise)  //This is actually d', where d' = signal/sd of noise.  SNR = (d')^2.
			wSignal[j][i]=signal
			wVariance[j][i]=noise^2
		endfor //j=npnts
	endfor //i=NROIs	
	
	variable dt = timewindow/2
	//Get a signal measure for each stimulus trial of each ROI.  This is the maximum response over one timewindow after stimulus went up or down
	for (i=0;i<nRois;i+=1) //loop over ROIS
		duplicate/o/rmd=[][i] w, singleROI_signal
		redimension/n=-1 singleROI_signal
		for (j=0;j<(nStim*2);j+=1) //loop over cycles
			duplicate/o/r=[x2pnt(singleROI_signal, (times_up_down[j] -dt)), x2pnt(singleROI_signal,(times_up_down[j])+dt)] singleROI_signal, singleStim_signal
			//duplicate/o/r=[x2pnt(wSNR_POP, (times_up_down[j]-dt)), x2pnt(wSNR_POP,(times_up_down[j])+dt)] wSNR_POP, singleStim_SNR_POP
			signals[j][i]=sqrt(wavemax(singleStim_signal)^2)
			//SNR_POP+=wavemax(singleStim_SNR_POP)
		endfor //j=nStim       
	endfor //i=nROIs	
	
	//SNR(wSignal, "wSNR2")
	
	MatrixOP/O Signal_temp=sumCols(wSignal)
	Redimension/N=(nROIs) Signal_temp
	Signal_temp/=nROIs
	MatrixOP/O Var_temp=varCols(wSignal)
	Redimension/N=(nROIs) Var_temp
	
	Variable SNR_POP
	//variable dt = timewindow/2
	//Get a SNR measure for each stimulus trial of each ROI.  This is the maximum SNR over one timewindow after stimulus went up or down
	for (i=0;i<nRois;i+=1) //loop over ROIS
		duplicate/o/rmd=[][i] wSNR, singleROI_SNR
		redimension/n=-1 singleROI_SNR
		for (j=0;j<(nStim*2);j+=1) //loop over cycles
			duplicate/o/r=[x2pnt(singleROI_SNR, (times_up_down[j] -dt)), x2pnt(singleROI_SNR,(times_up_down[j])+dt)] singleROI_SNR, singleStim_SNR
			duplicate/o/r=[x2pnt(wSNR_POP, (times_up_down[j]-dt)), x2pnt(wSNR_POP,(times_up_down[j])+dt)] wSNR_POP, singleStim_SNR_POP
			SNRs[j][i]=wavemax(singleStim_SNR)
			SNR_POP+=wavemax(singleStim_SNR_POP)
		endfor //j=nStim       
	endfor //i=nROIs
	SNR_POP/=nStim
	//print "SNR of whole population = " + num2str(SNR_POP) +"\r"	
	
	//For each ROI make a separate estimate of the average signal and its variance for UP and DOWN transitions
	variable countUP, countDOWN
	for (i=0;i<nRois;i+=1) //loop over ROIS
		signalTemp = 0
		signals_UP[i]=0
		signals_DOWN[i]=0	
		countUP=0
		countDOWN=0	
		for (j=0;j<(numpnts(times_up_down)); j+=1) //loop over even numbered cycles cycles NB. First cycle (indexed zero) is with Opto
			transitionsIndex =  mod(j, 8)
			if((transitionsForSNR[transitionsIndex]==1))
				//signals_UP_ROI[countUP] = signals[j][i] 
				SNR_UP_opto[i] += SNRs[j][i]
				countUP+=1
			elseif((transitionsForSNR[transitionsIndex]==2))
				//signals_DOWN_ROI[countDOWN] = signals[j][i] 
				SNR_DOWN_opto[i] += SNRs[j][i]
				countDOWN+=1 //
			endif
		endfor
	
	endfor
	SNR_DOWN_opto/=countDOWN
	SNR_UP_opto/=countUP
	
	Duplicate/O AI_opto, AI_UP_opto, AI_DOWN_opto			
	//Now sift through the AI_UP and AI_DOWN waves to only count the ROIs in wich these responses are above threshold SNR
	for (i=0;i<nRois;i+=1) //loop over ROIS
		if(SNR_UP_opto[i] < SNR_threshold)
			AI_UP_opto[i] = nan
		endif
		if(SNR_DOWN_opto[i] < SNR_threshold)
			AI_DOWN_opto[i] = nan
		endif
	endfor	

	Duplicate/O SNRs, $waveName_SNRs
	Duplicate/O SNR_UP_opto, $waveName_SNR_UP_opto
	Duplicate/O SNR_DOWN_opto, $waveName_SNR_DOWN_opto

	Duplicate/O AIs, $waveName_AIs
	Duplicate/O AI_opto, $waveName_AI_opto

	//Now don't count those ROIs for which the SNR is nan
	for (i=0;i<nRois;i+=1)
		if(NumType(SNR_UP_opto[i]) == 2) 
			AI_UP_opto[i]=nan
		endif
		if(NumType(SNR_DOWN_opto[i]) == 2) 
			AI_DOWN_opto[i]=nan
		endif
	endfor //i=nROIs
	Duplicate/O AI_UP_opto, $waveName_AI_UP_opto
	Duplicate/O AI_DOWN_opto, $waveName_AI_DOWN_opto
	
	//Show relation between SNR for contrast increase and AI of that cell
	Display/k=1   $waveName_SNR_UP_opto vs $waveName_AI_UP_opto
	ModifyGraph mode=3,marker=19,rgb=(1,26214,0),gFont="Helvetica",gfSize=14,axisEnab(left)={0.05,1},axisEnab(bottom)={0.05,1}
	ShowTools/A arrow
	SetDrawEnv xcoord= bottom,ycoord= left,linefgc= (1,16019,65535),dash= 1,linethick= 2.00;DelayUpdate
	SetAxis/A/N=1/E=1 left;DelayUpdate
	SetAxis bottom -1,1
	DrawLine -1,(SNR_threshold),1,(SNR_threshold)
	Label left "SNR (contrast increase)";DelayUpdate
	Label bottom "Adpative Index"
	SetDrawEnv xcoord= bottom,dash= 1;DelayUpdate
	DrawLine 0,0.986885245901639,0,-0.00327868852459016
	HideTools/A

	//Show relation between SNR for contrast decrease and AI of that cell
	Display/k=1  $waveName_SNR_DOWN_opto vs $waveName_AI_DOWN_opto
	ModifyGraph mode=3,marker=19,rgb=(52428,1,1),gFont="Helvetica",gfSize=14,axisEnab(left)={0.05,1},axisEnab(bottom)={0.05,1}
	ShowTools/A arrow
	SetDrawEnv xcoord= bottom,ycoord= left,linefgc= (1,16019,65535),dash= 1,linethick= 2.00;DelayUpdate
	SetAxis/A/N=1/E=1 left;DelayUpdate
	SetAxis bottom -1,1
	DrawLine -1,(SNR_threshold),1,(SNR_threshold)
	Label left "SNR (contrast decrease)";DelayUpdate
	Label bottom "Adpative Index"
	SetDrawEnv xcoord= bottom,dash= 1;DelayUpdate
	DrawLine 0,0.986885245901639,0,-0.00327868852459016
	HideTools/A
	
	
•Make/N=80/O AI_UP_Hist;DelayUpdate
•Histogram/CUM/P/C/B={-1,0.025,80} AI_UP_opto,AI_UP_Hist;DelayUpdate
•Display/K=1 AI_UP_Hist
•ModifyGraph mode=0,hbFill=2,useNegPat=1,hBarNegFill=2,useBarStrokeRGB=1, gFont="Helvetica",gfSize=14, axisEnab(left)={0.05,1},axisEnab(bottom)={0.05,1}
•ModifyGraph rgb=(1,26214,0),lsize(AI_UP_Hist)=2
•Label left "Probability Density";DelayUpdate
•Label bottom "Adaptive Index";DelayUpdate
•ShowTools/A arrow
•SetDrawEnv xcoord= bottom,dash= 1;DelayUpdate
•DrawLine 0,0.954802259887006,0,-0.0225988700564972
•SetDrawEnv linethick= 2.00
•HideTools/A
	
•Make/N=80/O AI_DOWN_Hist;DelayUpdate
•Histogram/CUM/P/C/B={-1,0.025,80} AI_DOWN_opto,AI_DOWN_Hist;DelayUpdate
AppendToGraph AI_DOWN_Hist
•ModifyGraph mode=0,hbFill=2,useNegPat=1,hBarNegFill=2,useBarStrokeRGB=1,gFont="Helvetica",gfSize=14 
•ModifyGraph lsize=2,rgb(AI_DOWN_Hist)=(52428,1,1) 
FindValue /V=0/T=0.05 AI_UP_Hist
TextBox/C/A=RT/N=text0/F=0 ("CI, fraction with AI < 0: " + num2str(AI_UP_Hist[39]))
FindValue /V=0/T=0.05 AI_DOWN_Hist
TextBox/C/A=RB/N=text1/F=0 ("CD, fraction with AI < 0: " + num2str(AI_DOWN_Hist[39]))
•SetDrawEnv xcoord= bottom,dash= 1;DelayUpdate
•DrawLine 0,0.954802259887006,0,-0.0225988700564972
•SetDrawEnv linethick= 2.00
HideTools

PopAvgCycle(wSNR, "SNR", 109.8, 5)


	//cleanup
	KillWaves/Z singleROI,singleROI_SNR,singleStim_SNR, wSNRTemp, singleStim 
	KillWaves/Z temp1, temp2, temp3, temp4, temp5, SEMs1, SEMs2, SEMs3, SEMs4, SEMs5, Signal_temp, Var_temp, W_StatsTTest
	KillWaves/Z means1, means2, means3, means4, means5
	
End
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


