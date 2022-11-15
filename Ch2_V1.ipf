#pragma rtGlobals=3		// Use modern global access method and strict wave access.
//#include "Sarfia"
//#include "Advanced ROI tools"
 

function ch2(flyback,bidirect)

	variable flyback  // if flybackline is discarded this variable should equal 1 otherwise it should be 0
	variable bidirect  // if bidirectional scanning is used insert 1 otherwise insert 0
	variable xx1=128
	
	string list=wavelist("*_Ch2",";","DIMS:3")
	variable count=itemsinlist(list)
	
	variable i, x, y, z,j,k, mspline, linesamp, xx,yy
	string item, notes, ms
	
	for(i=0;i<count;i+=1)
		item=stringfromlist(i,list)
		wave inst=$item
		x=dimsize(inst,0)	
		y=dimsize(inst,1)
		z=dimsize(inst,2)	
		
		notes=note(inst)
		
		ms=notes[(strsearch(notes,"state.acq.msPerLine=",0)+20),(strsearch(notes,"state.acq.fillFraction=",0)-2) ]
		msPline=str2num(ms)
		
		 linesamp=(msPline/x)/1000
		 
		make/FREE/B/U/N=(x,y) mask
		
		for(j=0;j<z;j+=1)
		
		
			duplicate/FREE/o/R=[][][j] inst, temp
			redimension/N=(-1,-1) temp
			
			if(bidirect==0)
			
			imagetransform/R=mask roito1D temp
			wave W_ROI_to_1d
			
			elseif(bidirect==1)
			
				xx = dimsize(temp, 0)		//measure the number of pixels in the image, e.g. 128 pixel per line
				yy = dimsize(temp, 1)		//measure the number of lines in the image e.g. 100 lines
				make/o/FREE/N=(xx) order=x		// make a wave that will be used in the sort command
				make/o/n=(xx*yy) W_ROI_to_1d
				
				for(k=0;k<yy;k+=1)
	
					duplicate/o/FREE/R=[][k] temp, xrow		//duplicate out the each row
					redimension/N=-1 xrow
		
					if((mod(k,2))!=0)
						sort/R order, xrow
					endif
	
					W_ROI_to_1d[(k*xx),((k*xx)+xx)]=xrow[p]
		
				endfor
				
				
			endif
			
			
			
			if(j==0)
				duplicate/o W_ROI_to_1d, out
			
			else
			
			concatenate/o/NP {out, W_ROI_to_1d}, out1
			
			duplicate/o out1, out
			 
			endif
			
			if(flyback==1)
			
				variable ll=dimsize(W_ROI_to_1d,0)
				make/n=(xx1) flybackline=nan /W_ROI_to_1d[ll-1]
				concatenate/o/NP {out, flybackline}, out1
			
				duplicate/o out1, out
			endif
			
		endfor
		
		duplicate/o out timewave
		
		SetScale/P x 0,linesamp,"", timewave
		
		
	endfor
			


end


/////////////////////////////////////////
/////////////////////////////////////////
// to get start and end of each motion protocol
function times(timewave)

	wave timewave
	//variable v_ExpNumber
	//wave w_ExpNumber
	//string s_expNumber = "timex_"+w_ExpNumber[0]
	//string name ="timex_"+ s_expNumber
	wavestats/q timewave
	variable threshold = V_max/2
	findlevels/q/DEST=tim timewave threshold

	
	duplicate/o tim t1, t2
	
	variable k=dimsize(t1,0)
	
	deletepoints 0,1, t1
	deletepoints k,1, t2	

	t1-=t2
	
	thr2pnt(t1,1)
	
	wave thr_2_pnt
	
	duplicate/FREE thr_2_pnt, temp
	temp+=1
	concatenate/NP=0/o {thr_2_pnt,temp}, xs
	sort xs,xs
	
	k=dimsize(xs,0) 
	
	make/o/N=(k+2) timex
	
	variable i
	
	timex[0]=tim[0]
	timex[inf]=tim[inf]
	
	for(i=0;i<(k);i+=1)
	
		timex[i+1]=tim[xs[i]]
		
	endfor
	duplicate/o tim timex0
	killwaves timex, t1, t2, xs, tim, thr_2_pnt
end



//  gives all points greater than a threshold
function thr2pnt(wav, thr)

	wave wav
	variable thr
	duplicate/o wav, thr_2_pnt
	variable k=dimsize(wav,0)
	variable i
	
	for(i=0;i<k;i+=1)
		if(wav[i]>thr)
			thr_2_pnt[i]=i
		else
			thr_2_pnt[i]=nan
		endif
	endfor
	
	wavetransform zapnans thr_2_pnt
	

end