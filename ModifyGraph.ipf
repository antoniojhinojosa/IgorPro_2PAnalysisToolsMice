#pragma TextEncoding = "UTF-8"
#pragma rtGlobals=3		// Use modern global access method and strict wave access.

Function ModifyGraphAH(windowName, width, height)
    String windowName       // e.g., "Graph0_PCM"
    Variable width, height  // In points
   
    GetWindow $windowName, wsize
    MoveWindow /W=$windowName  V_left, V_top, V_left+width, V_top+height
    //Axis Color
    ModifyGraph axRGB(left)=(65535,65535,65535), axRGB(bottom)=(65535,65535,65535)
    //Axis Label
    ModifyGraph alblRGB(left)=(65535,65535,65535), alblRGB(bottom)=(65535,65535,65535)
    //Axis tick marks
    ModifyGraph tickRGB(left)=(65535,65535,65535), tickRGB(bottom)=(65535,65535,65535)
    //Axis tick labels
    ModifyGraph tlblRGB(left)=(65535,65535,65535), tlblRGB(bottom)=(65535,65535,65535)
    //Window background
    ModifyGraph wbRGB=(0,0,0)
    //Graph Background
    ModifyGraph gbRGB=(0,0,0)
    //Trace Color
    //ModifyGraph rgb=(65535,65535,65535)
    
    //Axis label
    Label left "Amplitude\\Z12"
    //Label bottom "Adaptive Index\\Z12"
    
End

//Turn Graphs white for paper figure and change dimensions

Function GraphWhiteFig(windowName, width, height)
	String windowName       // e.g., "Graph0_PCM"
    Variable width, height  // In points
   
    GetWindow $windowName, wsize
    MoveWindow /W=$windowName  V_left, V_top, V_left+width, V_top+height

    //Axis Color
    ModifyGraph axRGB(left)=(0,0,0), axRGB(bottom)=(0,0,0)
    //Axis Label
    ModifyGraph alblRGB(left)=(0,0,0), alblRGB(bottom)=(0,0,0)
    //Axis tick marks
    ModifyGraph tickRGB(left)=(0,0,0), tickRGB(bottom)=(0,0,0)
    //Axis tick labels
    ModifyGraph tlblRGB(left)=(0,0,0), tlblRGB(bottom)=(0,0,0)
    //Window background
    ModifyGraph wbRGB=(65535,65535,65535)
    //Graph Background
    ModifyGraph gbRGB=(65535,65535,65535)
    
END


//Turn Graphs black for lab meeting

Function GraphBlackLab(windowName)
	String windowName       // e.g., "Graph0_PCM"
 
   
    GetWindow $windowName, wsize

    //Axis Color
    ModifyGraph axRGB(left)=(65535,65535,65535), axRGB(bottom)=(65535,65535,65535)
    //Axis Label
    ModifyGraph alblRGB(left)=(65535,65535,65535), alblRGB(bottom)=(65535,65535,65535)
    //Axis tick marks
    ModifyGraph tickRGB(left)=(65535,65535,65535), tickRGB(bottom)=(65535,65535,65535)
    //Axis tick labels
    ModifyGraph tlblRGB(left)=(65535,65535,65535), tlblRGB(bottom)=(65535,65535,65535)
    //Window background
    ModifyGraph wbRGB=(0,0,0)
    //Graph Background
    ModifyGraph gbRGB=(0,0,0)
    //Graph Stroke
    ModifyGraph mrkStrokeRGB=(65535,65535,65535)
    SetDrawEnv linefgc= (65535,65535,65535)
    
END