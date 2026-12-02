#pragma rtGlobals=1		// Use modern global access method.


//LL 1/5/2020
///////////////////////////////////////////////////////
///////////////////////////////////////////////////////
Function Binning(data, n)
	wave data
	variable n
	
	wave w_binned
	variable npoints, rest, newp
	
	npoints=numpnts(data)
	
	rest=mod(npoints, n)
	
	
	//if(rest)
		//Abort "Wrong number of points"
	//endif
	
	newp=npoints/n
	
	duplicate/o data, redim
	
	redimension /n=(n,newp) redim
	
	matrixop/o w_binned=sumcols(redim)/n
	
	redimension /n=(newp) w_binned
	
End
///////////////////////////////////////////////////////	

//This function reduces number of points in a wave and the corresponding SEM wave.
//Outputs are copies of these waves with suffix "_bx" or "bx_SEM" where x is the value of nBin below). 
//waveIn is the wave to be binned.
//WaveinError is the corresponding SEM wave.
//nSamples was the n for calculating SEM from SD.
//nBin is the number of points to be averged into each bin.
//////////////////////////////////////////////////////////////////////////////////////////////////////////////

Function BinningWithErrorWave(wavein, waveinError, nSamples, nBin)
	wave wavein, waveinError 
	variable nSamples, nBin
	
	Variable npointsIn, npointsOut 
	String waveBaseName = NameOfWave(wavein)
	
	String AvgOutName = waveBaseName + "_b" + num2str(nBin)
	String ErrorOutName = waveBaseName + "_b" + num2str(nBin) + "_SEM"
	
	//Assume errors are SEMs.  nSamples is the n when calculating the SEM = SD/sqrt(nSamples)
	//Remember s3 = sqrt(s1^2 + s2^2)
	//WAVE w_binned
	
	variable npoints, rest, newp
	
	npointsIn=numpnts(wavein)
	npointsOut= floor(npointsIn/nBin)
	
	//Make/O/N=(npointsOut) w_binned, w_binned_error
	
	//rest=mod(npoints, n)
	//if(rest)
		//Abort "Wrong number of points"
	//endif
		
	duplicate/o wavein, redim	
	redimension /n=(nBin,npointsOut) redim	
	matrixop/o w_binned=sumcols(redim)/nBin
	redimension /n=(npointsout) w_binned
	
	duplicate/o waveinError, waveoutError, redim2
	waveoutError*=sqrt(nSamples) //convert SEM to SD
	waveoutError*=waveoutError //convert SD to variance
	redimension /n=(nBin,npointsOut) waveoutError	
	matrixop/o w_binned_error=sumcols(waveoutError)/nBin //Sum of variances
	redimension /n=(npointsout) w_binned_error
	w_binned_error=sqrt(w_binned_error) //New SD
	w_binned_error/=sqrt(nSamples) //New SEM
	
	Duplicate/O w_binned, $AvgOutName
	Duplicate/O w_binned_error, $ErrorOutName
	
	Killwaves w_binned, w_binned_error
		
End	
	
//////////////////////////////////////////////////////////////////////////////////////////////////////////////



Function BinningMakeError(wavein, nBin)
	wave wavein
	variable nBin
	
	Variable npointsIn, npointsOut 
	String waveBaseName = NameOfWave(wavein)
	
	String AvgOutName = waveBaseName + "_b" + num2str(nBin)
	String ErrorOutName = waveBaseName + "_b" + num2str(nBin) + "_SEM"
	
	//Assume errors are SEMs.  nSamples is the n when calculating the SEM = SD/sqrt(nSamples)
	//Remember s3 = sqrt(s1^2 + s2^2)
	//WAVE w_binned
	
	variable npoints, rest, newp
	
	npointsIn=numpnts(wavein)
	npointsOut= floor(npointsIn/nBin)
		
	duplicate/o wavein, redim	
	redimension /n=(nBin,npointsOut) redim	
	matrixop/o w_b_avg=sumcols(redim)/nBin
	redimension /n=(npointsout) w_b_avg
	matrixop/o w_b_sem=varcols(redim)
	w_b_sem = sqrt(w_b_sem/nBin)
	redimension /n=(npointsout) w_b_sem
	
	//duplicate/o waveinError, waveoutError, redim2
	//waveoutError*=sqrt(nSamples) //convert SEM to SD
	//waveoutError*=waveoutError //convert SD to variance
	//redimension /n=(nBin,npointsOut) waveoutError	
	//matrixop/o w_binned_error=sumcols(waveoutError)/nBin //Sum of variances
	//redimension /n=(npointsout) w_binned_error
	//w_binned_error=sqrt(w_binned_error) //New SD
	//w_binned_error/=sqrt(nSamples) //New SEM
	
	Duplicate/O w_b_avg, $AvgOutName
	Duplicate/O w_b_sem, $ErrorOutName
	//Duplicate/O w_binned_error, $ErrorOutName
	
	//Killwaves w_binned, w_binned_error
		
End	
	
//////////////////////////////////////////////////////////////////////////////////////////////////////////////		

		



Function CombineTwoMeans(mean1, sem1, n1, mean2, sem2, n2)
	
	variable mean1, sem1, n1, mean2, sem2, n2
	variable sd1, sd2, var1, var2
	
	variable meanout, semout, nout, sdout, varout 
	
	nout = n1+n2
	meanout = (mean1*n1 + mean2*n2)/nout
	
	sd1=sem1*sqrt(n1)
	sd2=sem2*sqrt(n2)
	
	var1=sd1^2
	var2=sd2^2
	
	varout = (var1+var2)/2
	sdout=sqrt(varout)
	semout = sdout/sqrt(nout)
	
		
	print "Mean = " + num2str(meanout) + ";    sem = " + num2str(semout) + ";     ntotal = " + num2str(nout) 
		
End	
	
//////////////////////////////////////////////////////////////////////////////////////////////////////////////		
	
	
	Function CombineTwoWaveswithSEMs(mean1, sem1, n1, mean2, sem2, n2, outName)
	
	Wave mean1, sem1, mean2, sem2
	variable n1, n2
	String outName
	
	variable i, j, sd1, sd2, var1, var2, npnts=numpnts(mean1)
	variable nout = n1+n2
	
	Duplicate/O mean1, meanout, semout, sdout, varout
	
	//String waveBaseName1 = NameOfWave(mean1)
	String AvgOutName = outName + "_m"
	String ErrorOutName = outName + "_SEM"
	String SDOutName = outName + "_SD"
	
	
	for(i=0; i< npnts; i+=1)
		nout = n1+n2
		meanout[i] = (mean1[i]*n1 + mean2[i]*n2)/nout
	
		sd1=sem1[i]//*sqrt(n1)
		sd2=sem2[i]//*sqrt(n2)
	
		var1=sd1^2
		var2=sd2^2
	
		varout[i] = (var1+var2)/2
		sdout[i]=sqrt(varout[i])
		semout[i] = sdout[i]/sqrt(nout)	
	endfor
	
	Duplicate/O meanout, $AvgOutName
	Duplicate/O semout, $ErrorOutName
	Duplicate/O sdout, $SDOutName
		
	Killwaves meanout, semout, sdout, varout
		
End	
	
//////////////////////////////////////////////////////////////////////////////////////////////////////////////		


Function CombineTwoWaveswithSEMs_andns(mean1, sem1, nobs1, mean2, sem2, nobs2, outName)
	
	Wave mean1, sem1, mean2, sem2, nobs1, nobs2
	String outName
	
	variable i, j, sd1, sd2, var1, var2, npnts=numpnts(mean1)
	variable n1=numpnts(nobs1)
	variable n2=numpnts(nobs2)
	variable nout = n1+n2
	
	Duplicate/O mean1, meanout, semout, sdout, varout
	
	//String waveBaseName1 = NameOfWave(mean1)
	String AvgOutName = outName + "_m"
	String ErrorOutName = outName + "_SEM"
	String SDOutName = outName + "_SD"
	
	
	for(i=0; i< npnts; i+=1)
		nout = n1+n2
		meanout[i] = (mean1[i]*n1 + mean2[i]*n2)/nout
	
		sd1=sem1[i]//*sqrt(n1)
		sd2=sem2[i]//*sqrt(n2)
	
		var1=sd1^2
		var2=sd2^2
	
		varout[i] = (var1+var2)/2
		sdout[i]=sqrt(varout[i])
		semout[i] = sdout[i]/sqrt(nout)	
	endfor
	
	Duplicate/O meanout, $AvgOutName
	Duplicate/O semout, $ErrorOutName
	Duplicate/O sdout, $SDOutName
		
	Killwaves meanout, semout, sdout, varout
		
End	
	
//////////////////////////////////////////////////////////////////////////////////////////////////////////////		



Function RatioTwoWaveswithSEMs(mean1, sem1, n1, mean2, sem2, n2, outName)
	
	Wave mean1, sem1, mean2, sem2
	variable n1, n2
	String outName
	
	variable i, j, sd1, sd2, var1, var2, npnts=numpnts(mean1)
	variable nout = n1+n2
	
	Duplicate/O mean1, meanout, semout, sdout, varout, CVout
	
	//String waveBaseName1 = NameOfWave(mean1)
	String RatioOutName = outName + "_R"
	String ErrorOutName = outName + "_SEM"
	String SDOutName = outName + "_SD"
	
	
	for(i=0; i< npnts; i+=1)
		nout = n1+n2
		meanout[i] = (mean1[i]/mean2[i])
	
		sd1=sem1[i]*sqrt(n1)
		sd2=sem2[i]*sqrt(n2)
	
		var1=sd1^2
		var2=sd2^2
		
		CVout[i] = sqrt((var1/mean1[i]) + (var2/mean2[i]))
		
		//varout[i] = (var1+var2)/2
		//varout[i] = sqrt((var1+var2))
		varout[i] = CVout[i]*meanout[i]
		sdout[i]=sqrt(varout[i])
		semout[i] = sdout[i]/sqrt(nout)	
	endfor
	
	Duplicate/O meanout, $RatioOutName
	Duplicate/O semout, $ErrorOutName
	Duplicate/O sdout, $SDOutName
		
	Killwaves meanout, semout, sdout, varout
		
End	
	

//////////////////////////////////////////////////////////////////////////////////////////////////////////////	

Function Order_pair(wavein1, wavein2)
wave wavein1, wavein2

String waveoutName1= NameofWave(wavein1) + "_o"
String waveoutName2= NameofWave(wavein2) + "_o"

Duplicate/O wavein1, tempWave1
Duplicate/O wavein2, tempWave2

Sort tempwave1, tempwave1, tempwave2;DelayUpdate

Duplicate/O tempwave1, $waveoutName1
Duplicate/O tempwave2, $waveoutName2

Killwaves tempwave1, tempwave2
End
///////////////////////////////////////////


//////////////////////////////////////////////////////////////////////////////////////////////////////////////	

Function Order_Bin_pair(wavein1, wavein2, numberdec)
wave wavein1, wavein2
variable numberdec

String meanoutName1= NameofWave(wavein1) + "_b"+num2str(numberdec)+"_means"
String SEMoutName1= NameofWave(wavein1) + "_b"+num2str(numberdec)+"_SEM"
String meanoutName2= NameofWave(wavein2) + "_b"+num2str(numberdec)+"_means"
String SEMoutName2= NameofWave(wavein2) + "_b"+num2str(numberdec)+"_SEM"

variable i =0, dim, res, j, npntsout, npntsin
npntsin=dimsize(wavein1,0)

npntsout=(round(npntsin/numberdec)) 
make/o/n=(npntsout) temp1, means1, SEMs1, temp2, means2, SEMs2
make/o/n=(numberdec) temp1, temp2

//setscale /i x,dimoffset(wv,0),dimdelta(wv,0)*dim,waveunits(wv,0) means, SEMs

Duplicate/O wavein1, sorttemp1
Duplicate/O wavein2, sorttemp2
sort sorttemp1, sorttemp1, sorttemp2

for(i=0; i<npntsout; i+=1)
	temp1 = sorttemp1[(p+i*numberdec)]
	WaveStats/Q temp1 
	means1[i]=V_avg
	SEMs1[i]=V_sem
	temp2 = sorttemp2[(p+i*numberdec)]
	WaveStats/Q temp2 
	means2[i]=V_avg
	SEMs2[i]=V_sem
endfor

Duplicate/O means1, $meanoutName1
Duplicate/O SEMs1, $SEMoutName1
Duplicate/O means2, $meanoutName2
Duplicate/O SEMs2, $SEMoutName2

Display/K=1 $meanoutName2 vs $meanoutName1
SetAxis/A
ModifyGraph mode=3,marker=19
ErrorBars $meanoutName2 XY,wave=($SEMoutName1,$SEMoutName1),wave=($SEMoutName2,$SEMoutName2)

Killwaves temp1, temp2, means1, SEMs1, sorttemp1, sorttemp2, means2, SEMs2
End
///////////////////////////////////////////

Function Bin(wv,number)
wave wv
variable number


variable ii =0, dim, res, jj, pnts
dim=dimsize(wv,0)


pnts=(round(dim/number)) 
make/o/n=(pnts) result
setscale /i x,dimoffset(wv,0),dimdelta(wv,0)*dim,waveunits(wv,0) result

do

	res=0
	for(jj=ii*number;jj<(ii+1)*number;jj+=1)
		if(wv[jj]>0)
			res +=1
		endif
	
	endfor

	result[ii]=res

ii += 1
while (ii<pnts)

result /=(dimdelta(wv,0)*number)	//y scaling




end
///////////////////////////////////////////








Function Avg(ideal,reconstructed, levels,[from,to])

wave ideal, reconstructed, levels
variable from, to

variable ii, pnts, levelcount=0, jj, nlevels

	
nlevels=numpnts(levels)//how many discrete values?
duplicate /o levels M_Avg, M_SD, M_Count
M_Count=0
M_Avg=0
M_SD=0

if(paramisdefault(from))
	from = 0
endif

if(paramisdefault(to))
	pnts=numpnts(ideal)
else
	pnts=to
endif


for(ii=0;ii<nlevels;ii+=1)
	for(jj=from;jj<pnts;jj+=1)

		if(ideal[jj]==levels[ii])
		
			m_avg[ii]+=reconstructed[jj]
			M_Count[ii]+=1
		
		endif

	EndFor
EndFor

m_avg/=m_count

for(ii=0;ii<nlevels;ii+=1)				//calculating SD
	for(jj=from;jj<pnts;jj+=1)

		if(ideal[jj]==levels[ii])
		
			M_SD[ii]+=(m_avg[ii]-reconstructed[jj])^2
				
		endif

	EndFor
EndFor

for(ii=0;ii<nlevels;ii+=1)

	M_SD[ii]=sqrt(M_SD[ii]*(1/(M_count[ii]-1)))

EndFOr



end