#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

// This function binarize the locmotio trace. It calculates the sdev of the traces on arolling box of 2.5 sec
// Threshold for locomotion is the average signal
// If the sdev is below thr in a box this means no loco
// if the sdev is above thr in a box  there is loco
//it outputs a wave called loco_bin were 0 means no loco and 1 means loco
// this wave is then used in the next function to make QA with/without loco

function binarizeLocoTreadmill(loco)

wave loco
wave locosmth
//Smooth trace
	duplicate/o loco locosmth
	smooth 5, locosmth

//Make Boxes
	//variable Box
	variable Delta=DimDelta(loco, 0)
	variable BoxSize=3.5
	variable locolength=dimsize(loco,0)
	variable nBox=(locolength*delta)/Boxsize
	//make/o/n=(nBox) avgBox
	
//Classify every point as loco or no loco
	variable i
	duplicate/o loco loco_bin
	loco_bin=0
	
	for (i=0; i<(nBox-1); i+=1)
		wavestats/Q/r=(i*BoxSize, (i+1)*BoxSize) loco
		variable locopoint= V_avg
		variable locoThreshold=5
		
		if(locopoint > locoThreshold)
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=1
		elseif(locopoint < locoThreshold)
			loco_bin[x2pnt(loco_bin,i*BoxSize),x2pnt(loco_bin,(i+1)*BoxSize)]=0
		endif
	endfor
	
killwaves locosmth
end


function sortLocoNoloco_QA(QA,loco,timewave,timex)
////////////////////
// This function splits a population into two population wave:
// one contains all the trials with locomotion (QA_loco)
// one contains the trials without locomotion (QA_noLoco)
// trials with a mixture of loco/noloco are rejected
// a trial contains a stimulus with opto followed by a stimulus without opto

	wave QA, loco, timewave, timex
	binarizeLocoTreadmill(loco)
	wave loco_bin
	variable delta=DimDelta(QA, 0) 
	
	variable thisROI, thisStim, nStim = dimsize(timex,0), nROI = dimsize(QA,1)
	String wavename = NameofWave(QA)
	make/o/n=(0,nROI) QA_loco
	make/o/n=(0,nROI) QA_noloco
	make/o/n=(0) timewave_loco
	make/o/n=(0) timewave_noloco
	
	setscale/P x,0,delta,QA_loco
	setscale/P x,0,delta,QA_noloco
	
	setscale/P x,0,delta,timewave_loco
	setscale/P x,0,delta,timewave_noloco
	
	for (thisStim=0; thisStim<nStim; thisStim+=4)
		
		////opto		 
		variable start_opto = timex[thisStim]
		variable stop_opto = timex[thisStim+1]
				
		duplicate/o/R=[x2pnt(QA,start_opto),x2pnt(QA,stop_opto)][] QA trial_temp_opto
		setscale/P x,0,delta, trial_temp_opto
				
		duplicate/o/R=[x2pnt(timewave,start_opto),x2pnt(timewave,stop_opto)] timewave trial_time_opto
		setscale/P x,0,delta, trial_time_opto
				
		duplicate/o/R=[x2pnt(loco_bin,start_opto),x2pnt(loco_bin,stop_opto)] loco_bin trial_loco_bin_opto
		setscale/P x,0,delta, trial_loco_bin_opto
		
		wavestats/q trial_loco_bin_opto
		variable amountLoco_opto = V_sum
		//print 	amountLoco_opto
		
		////noOpto
		variable start_noopto = timex[thisStim+2]		
		variable stop_noopto = timex[thisStim+3]
				
		duplicate/o/R=[x2pnt(QA,start_noopto),x2pnt(QA,stop_noopto)][] QA trial_temp_noopto
		setscale/P x,0,delta, trial_temp_noopto
				
		duplicate/o/R=[x2pnt(timewave,start_noopto),x2pnt(timewave,stop_noopto)] timewave trial_time_noopto
		setscale/P x,0,delta, trial_time_noopto
				
		duplicate/o/R=[x2pnt(loco_bin,start_noopto),x2pnt(loco_bin,stop_noopto)] loco_bin trial_loco_bin_noopto
		setscale/P x,0,delta, trial_loco_bin_noopto
		
		wavestats/q trial_loco_bin_noopto
		variable amountLoco_noopto = V_sum
		//print 	amountLoco_noopto
		variable totalLoco = (amountLoco_noopto+amountLoco_opto)
		
		//////create QA_loco that only contains trial with full loco
		if (totalLoco >= 100)
			variable start_trial = timex[thisStim]-10		
			variable stop_trial = timex[thisStim+3]+10
				
		duplicate/o/R=[x2pnt(QA,start_trial),x2pnt(QA,stop_trial)][] QA trial_temp
		setscale/P x,0,delta, trial_temp
		duplicate/o/R=[x2pnt(timewave,start_trial),x2pnt(timewave,stop_trial)] timewave trial_time_loco
		setscale/P x,0,delta, trial_time_loco
		
		concatenate/np=0 {trial_temp}, QA_loco
		waveclear trial_temp
		
		concatenate/np=0 {trial_time_loco}, Timewave_loco
		waveclear trial_time_loco
		
		endif
	
		//////create QA_noloco that only contains trial without loco
		if (totalLoco <= 2)
			 start_trial = timex[thisStim]-10
			 stop_trial = timex[thisStim+3]+10
				
		duplicate/o/R=[x2pnt(QA,start_trial),x2pnt(QA,stop_trial)][] QA trial_temp
		setscale/P x,0,delta, trial_temp
		duplicate/o/R=[x2pnt(timewave,start_trial),x2pnt(timewave,stop_trial)] timewave trial_time_noloco
		setscale/P x,0,delta, trial_time_noloco
		
		concatenate/np=0 {trial_temp}, QA_noloco
		waveclear trial_temp
		
		concatenate/np=0 {trial_time_noloco}, Timewave_noLoco
		waveclear trial_time_noloco
		
		endif
		
		
	endfor
string nameLoco = wavename + "_Loco"
duplicate/o QA_loco $nameLoco
string namenoLoco = wavename + "_noLoco"
duplicate/o QA_noloco $namenoLoco

killwaves trial_temp, trial_time_loco
killwaves trial_loco_bin_noopto, trial_loco_bin_opto, trial_temp_noopto, trial_temp_opto, trial_time_loco, trial_time_noopto, trial_time_opto, trial_temp, trial_time_loco

END