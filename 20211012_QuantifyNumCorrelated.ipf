#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.
//||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||//
//Altered by LL 15/4/2019.  The significance of a given correlation value is now calcualted from the actual distribution of correlation values
//rather than using Rozans assumption that the distrbutioin is flat 
//||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||//
//AH: numbers of + - and NS correlated cells are saved in a wave
Function Correlation_linearAH(LWN, MWN)

string LWN, MWN

string Analysis
Analysis="root:Analysis_"+MWN
newdatafolder $(Analysis)
//setdatafolder $(Analysis)
variable sigpvalue = 0.05
variable nshuffles = 1000
variable pvalue = 0
variable i

////// GUI ///////
string newWaveName
string SPEARorPEAR_select,histograph
variable Hz=5

SetDataFolder root
histograph = "Yes please :)"
Hz = 1/dimsize($MWN, 0)

duplicate/FREE/o $MWN All
duplicate/FREE/o $LWN Loco

wave stim
wave loco_timex

make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_CCvalues
make/FREE/o/n=(dimsize(All,1)) List_Corr_LOCO_Pvalues

Make/FREE/o/n=(nshuffles) RandomWave 
Make/FREE/o/n=(nshuffles) RandomCorValue

Make/FREE/o/n=0 ROI_list_Corr_NS
Make/FREE/o/n=0 ROI_list_Corr_pos
Make/FREE/o/n=0 ROI_list_Corr_neg

variable LenRandom=dimsize(RandomWave,0)
variable LenAll=dimsize(All,0)
variable deltat=dimdelta(All,0)
variable LenROIs=dimsize(All,1)

// Big Loop through all ROIs


FOR (i=0;i<LenROIs;i+=1)
	duplicate/FREE/o/r=[][i] All temp1
	StatsLinearCorrelationTest/ALPH=0.05/Q Loco, temp1
	wave W_StatsLinearCorrelationTest
	List_Corr_LOCO_CCvalues[i]=W_StatsLinearCorrelationTest[1] // 1 for Pearson
	List_Corr_LOCO_Pvalues[i]=W_StatsLinearCorrelationTest[7]  //p value	
ENDFOR

// Devide the ROIs in significantly positively or negatively correlated with locomotion, or not significant
FOR (i=0;i<LenROIs;i+=1)
	if ((List_Corr_LOCO_Pvalues[i] > sigpvalue) && (List_Corr_LOCO_Pvalues[i] < (1-sigpvalue)))
			InsertPoints/M=0 (dimsize(ROI_list_Corr_NS,0)),1, ROI_list_Corr_NS
			ROI_list_Corr_NS[dimsize(ROI_list_Corr_NS,0)-1]=i
	elseif ((List_Corr_LOCO_Pvalues[i] < sigpvalue) && List_Corr_LOCO_CCvalues[i]>=0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_pos,0)),1, ROI_list_Corr_pos
			ROI_list_Corr_pos[dimsize(ROI_list_Corr_pos,0)-1]=i
	elseif ( (List_Corr_LOCO_Pvalues[i]< sigpvalue) && List_Corr_LOCO_CCvalues[i]<0)
			InsertPoints/M=0 (dimsize(ROI_list_Corr_neg,0)),1, ROI_list_Corr_neg
			ROI_list_Corr_neg[dimsize(ROI_list_Corr_neg,0)-1]=i
	endif
ENDFOR


string window_name2=winname(0,2,1)
//killwindow $window_name2
//killwaves W_StatsLinearCorrelationTest, tempRandom, Loco_Corrected

// Put the new waves in the "Analysis" Folder
newWaveName = Analysis + ":"+ MWN
duplicate/o All $newWaveName

newWaveName = Analysis + ":"+ LWN
duplicate/o Loco $newWaveName

newWaveName = Analysis + ":"+ MWN + "_Corr_neg"
duplicate/o ROI_list_Corr_neg $newWaveName

newWaveName = Analysis + ":"+ MWN + "_Corr_pos"
duplicate/o ROI_list_Corr_pos $newWaveName

newWaveName = Analysis + ":"+ MWN + "_Corr_NS"
duplicate/o ROI_list_Corr_NS $newWaveName

newWaveName = Analysis + ":"+ MWN + "_Corr_CC"
duplicate/o List_Corr_LOCO_CCvalues $newWaveName

newWaveName = Analysis + ":"+ MWN + "_Corr_P"
duplicate/o List_Corr_LOCO_Pvalues $newWaveName

if (stringmatch(histograph,"Yes please :)"))
	CorrelationHistPlots(MWN)
endif

SetDataFolder root
//killwaves ROI_list_Corr_neg, ROI_list_Corr_pos, ROI_list_Corr_NS, List_Corr_LOCO_CCvalues, List_Corr_LOCO_Pvalues

END
///////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// This is a function for plotting a histogram for all significant and non-significant correlation coefficient values
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
Function CorrelationHistPlots(MWN)

string MWN

DFREF saveDFR = GetDataFolderDFR()

string Analysis, newWaveName
Analysis="root:Analysis_"+MWN
	setdatafolder $(Analysis)

newWaveName = Analysis + ":"+ MWN + "_Corr_CC"
duplicate/O $newWaveName List_Corr_LOCO_CCvalues
newWaveName = Analysis + ":"+ MWN + "_Corr_P"
duplicate/O $newWaveName List_Corr_LOCO_Pvalues

Make/FREE/o/n=(dimsize(List_Corr_LOCO_CCvalues,0))  List_CCvalues_All
Make/o/n=0  List_Sign_CCvalues_All
variable LenListCC=dimsize(List_Corr_LOCO_CCvalues,0)

variable i,ii,j,jj,k,kk

For (i=0;i<LenListCC;i+=1)
	 List_CCvalues_All[i]=List_Corr_LOCO_CCvalues[i]
	if (List_Corr_LOCO_Pvalues[i]<0.05)
		insertpoints/m=0 dimsize(List_Sign_CCvalues_All,0),1, List_Sign_CCvalues_All
		List_Sign_CCvalues_All[dimsize(List_Sign_CCvalues_All,0)-1]=List_Corr_LOCO_CCvalues[i]
	endif
Endfor


////////////// Plot //////////////
duplicate/FREE/o List_CCvalues_All temp1
newWaveName = MWN + "_H_All"
Make/N=80/O $newWaveName;DelayUpdate
Histogram/B={-1,0.05,40} temp1, $newWaveName

duplicate/o List_Sign_CCvalues_All temp1
newWaveName = MWN + "_H_Sign"
Make/N=80/O $newWaveName;DelayUpdate
Histogram/B={-1,0.05,40} temp1, $newWaveName

//Display/k=1 $newWaveName
//ModifyGraph mode=5,rgb=(0,0,0),hbFill($newWaveName)=2, gfSize=14
//newWaveName = MWN + "_H_All"
//appendtograph $newWaveName
//ModifyGraph mode($newWaveName)=5,rgb($newWaveName)=(0,0,0)
//Label left "Number of observations";DelayUpdate
//Label bottom "Correlation coefficient"
//Legend/C/N=text1/F=0

//killwaves List_Corr_LOCO_CCvalues, List_Corr_LOCO_Pvalues, List_Sign_CCvalues_All

newWaveName = Analysis + ":"+ MWN + "_Corr_CC"
Variable NumTotal = dimsize($newWaveName,0)

newWaveName = Analysis + ":"+ MWN + "_Corr_pos"
Variable NumPos = dimsize($newWaveName,0)

newWaveName = Analysis + ":"+ MWN + "_Corr_neg"
Variable NumNeg = dimsize($newWaveName,0)

newWaveName = Analysis + ":"+ MWN + "_Corr_NS"
Variable NumNS = dimsize($newWaveName,0)


Make/free/n=(1,4) CountWave ={{NumPos},{NumNeg}, {NumNS}, {NumTotal}}

Concatenate/np=0 {CountWave}, root:Correlated_Cells

Setdimlabel 1,0, Positive, root:Correlated_Cells
Setdimlabel 1,1, Negative, root:Correlated_Cells
Setdimlabel 1,2, NS, root:Correlated_Cells
Setdimlabel 1,3, Total, root:Correlated_Cells

SetDataFolder saveDFR

END
///////////////////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////////////////


Function CalculateFraction(wave Correlated_Cells, variable Session, variable Mouse)
	
	duplicate/free/o/r=[][0] Correlated_Cells, PosCells
	Variable SessPos = sum(PosCells)
	duplicate/free/o/r=[][1] Correlated_Cells, NegCells
	Variable SessNeg = sum(NegCells)
	duplicate/free/o/r=[][2] Correlated_Cells, NSCells
	Variable SessNS = sum(NSCells)
	duplicate/free/o/r=[][3] Correlated_Cells, TotalCells
	Variable SessTotal = sum(TotalCells)
	
	Variable FracPos = (SessPos/SessTotal)*100
	Variable FracNeg = (SessNeg/SessTotal)*100
	Variable FracNS = (SessNS/SessTotal)*100
	
	Make/free/n=(1,9) CountWave ={{Mouse},{Session},{SessPos},{SessNeg},{SessNS},{SessTotal},{FracPos},{FracNeg},{FracNS}}
	
	Concatenate/np=0 {CountWave}, Correlated_Fractions
	
	Setdimlabel 1,0, Mouse, Correlated_Fractions
	Setdimlabel 1,1, Session, Correlated_Fractions
	Setdimlabel 1,2, Positive, Correlated_Fractions
	Setdimlabel 1,3, Negative, Correlated_Fractions
	Setdimlabel 1,4, NS, Correlated_Fractions
	Setdimlabel 1,5, Total, Correlated_Fractions
	Setdimlabel 1,6, PositiveFraction, Correlated_Fractions
	Setdimlabel 1,7, NegativeFraction, Correlated_Fractions
	Setdimlabel 1,8, NSFraction, Correlated_Fractions
	

END