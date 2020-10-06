#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

function average(Ch3Loco)
	wave Ch3Loco
	wave avg
	variable i
	variable size = DimSize(Ch3Loco,2)
	make/o/n=(size) avg
	for(I=0;i<size;i+=1)
		duplicate/O/R=[0,*][0, *][i] Ch3Loco, frame_i
		avg[i] = mean(frame_i)
	endfor
	make/o/n=(size) empty
	empty[][0]=nan
	concatenate/o {empty,Avg}, Ch3Loco_Av
	//SetScale/P x 0,0.09152,"", Ch4Stim_Av
	Duplicate/o/R=[*][1] Ch3Loco_Av Ch3Loco_AvUni
	Redimension/n=(-1) Ch3Loco_AvUni
	
	variable locomin
	variable jj
	variable LenLoco=dimsize(Ch3Loco_AvUni,0)
	//wave w_OffLoco
	make/o/n=(dimsize(Ch3Loco_AvUni,0)) w_OffLoco
	wavestats/q/m=1 Ch3Loco_AvUni
	//Offset at the minimum. Keep it out as there are loco traces with locomotion all the way.
//	locomin=V_min
//	For (jj=0;jj<LenLoco;jj+=1)
//			w_OffLoco[jj]=(Ch3Loco_AvUni[jj]-locomin)*0.4
//	endfor
//	Ch3Loco_AvUni=w_OffLoco
	
	
	killwaves Avg
	Killwaves empty
	Killwaves frame_i
	killwaves w_OffLoco
end

function pearsoncorrelation(TracesNorm, Ch4Stim_Av)
	wave TracesNorm
	wave Ch4Stim_Av
	wave CorrelLoco
	wave Ch4Stim_Av2
	variable i
	variable size = DimSize(TracesNorm,1)
	duplicate/o/r=[0, *][1] Ch4Stim_Av, Ch4Stim_Av2
	make/o/n=(size) CorrelLoco
	for(I=0;i<size;i+=1)
		duplicate/O/R=[0, *][i] TracesNorm, frame_i
		CorrelLoco[i] = Statscorrelation(frame_i, Ch4Stim_Av2)
	endfor
	killwaves Ch4Stim_Av2
	killwaves frame_i
end


function SumFrame(wave Ch3Loco)
	wave sumfr
	variable i
	variable size = DimSize(Ch3Loco,2)
	make/free/o/n=(size) sumfr
	for(i=0;i<size;i+=1)
		duplicate/free/O/R=[0,*][0, *][i] Ch3Loco, frame_i
		sumfr[i] = sum(frame_i)
	endfor
	make/free/o/n=(size) empty
	empty[][0]=nan
	concatenate/o {empty,sumfr}, Ch3Loco_Av
	Duplicate/o/R=[*][1] Ch3Loco_Av Ch3Loco_AvUni
	Redimension/n=(-1) Ch3Loco_AvUni
	
	variable locomin
	variable jj
	variable LenLoco=dimsize(Ch3Loco_AvUni,0)
	//wave w_OffLoco
	make/free/o/n=(dimsize(Ch3Loco_AvUni,0)) w_OffLoco
	wavestats/q/m=1 Ch3Loco_AvUni
	//Offset at the minimum. Keep it out as there are loco traces with locomotion all the way.
//	locomin=V_min
//	For (jj=0;jj<LenLoco;jj+=1)
//			w_OffLoco[jj]=(Ch3Loco_AvUni[jj]-locomin)*0.4
//	endfor
//	Ch3Loco_AvUni=w_OffLoco
	
end