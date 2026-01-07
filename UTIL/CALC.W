&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME WINDOW-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS WINDOW-3 
/*------------------------------------------------------------------------
  File: 
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(Uib_is_Running) NE 0 &THEN
 def var val as char initial "0." no-undo.
&ELSE
 def input parameter val as char no-undo.
&ENDIF

/* Local Variable Definitions ---                                       */

def var mem  as decimal no-undo.

def var len  as int no-undo.
def var temp as char no-undo.

Def Var ans as logical no-undo.
Def Var texto as char no-undo.

Def var pt as char initial "0,1,2,3,4,5,6,7,8,9" no-undo.
Def var opt as char initial "+,*,/,-,^" no-undo.
Def var topt as char initial "Sqrt,=,%,enter,&Ok" no-undo.
Def var egal as char initial "=,enter" no-undo.
Def var memoire as char initial "M+,M-" no-undo.

Def var Key as decimal no-undo.
Def var Res as decimal no-undo.
Def var Nb as decimal no-undo.
Def var Tkey as integer no-undo.
Def var Anb as char no-undo.
Def var Ldec as logical no-undo.
Def var op as char no-undo.
Def var Sres as char no-undo.
Def var cle as char no-undo.

Def var Repete as logical no-undo.
Def var Rop as char no-undo.
Def var RNb as Char no-undo.
Def var Rres as decimal no-undo.
Def var neg as logical no-undo.

def var ret-val as char no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME FRAME-A

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS SELECT-1 BN-1 BN-2 BN-3 BN-Division BN-back ~
BN-Memclear BN-Inv BN-4 BN-5 BN-6 BN-Multiply BN-percent BN-MemAdd BN-Clear ~
BN-7 BN-8 BN-9 BN-Subtraction BN-Power BN-Memsubtract BN-ClearAll BN-0 ~
BN-dec B-Equal BN-Adition BN-Sqrt BN-MemRecall Btn_OK Btn_Cancel B-list 
&Scoped-Define DISPLAYED-OBJECTS SELECT-1 Number Operator 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR WINDOW-3 AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B-Equal 
     LABEL "=":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-list 
     LABEL "=>":L 
     SIZE 7.2 BY 1.

DEFINE BUTTON BN-0 
     LABEL "0":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-1 
     LABEL "1":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-2 
     LABEL "2":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-3 
     LABEL "3":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-4 
     LABEL "4":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-5 
     LABEL "5":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-6 
     LABEL "6":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-7 
     LABEL "7":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-8 
     LABEL "8":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-9 
     LABEL "9":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-Adition 
     LABEL "+":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-back 
     LABEL "<<":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Clear 
     LABEL "C":L 
     SIZE 5.6 BY 1.86.

DEFINE BUTTON BN-ClearAll 
     LABEL "CA":L 
     SIZE 5.6 BY 1.86.

DEFINE BUTTON BN-dec 
     LABEL ".":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-Division 
     LABEL "/":L 
     SIZE 5.6 BY 1.24
     FONT 11.

DEFINE BUTTON BN-Inv 
     LABEL "+/-":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON BN-MemAdd 
     LABEL "M+":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Memclear 
     LABEL "MC":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-MemRecall 
     LABEL "MR":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Memsubtract 
     LABEL "M-":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Multiply 
     LABEL "*":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-percent 
     LABEL "%":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Power 
     LABEL "^":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Sqrt 
     LABEL "Sqrt":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN-Subtraction 
     LABEL "-":L 
     SIZE 5.6 BY 1.24
     FONT 8.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "&Cancel":L 
     SIZE 11.2 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "&Ok":L 
     SIZE 7.2 BY 1
     BGCOLOR 8 .

DEFINE VARIABLE Memory-Light AS CHARACTER FORMAT "X":U INITIAL "M" 
     VIEW-AS FILL-IN 
     SIZE 3 BY 1.24
     BGCOLOR 4 FGCOLOR 15 FONT 0 NO-UNDO.

DEFINE VARIABLE Number AS CHARACTER FORMAT "X(20)" 
     VIEW-AS FILL-IN 
     SIZE 34.2 BY 1.24 TOOLTIP "Result Screen"
     BGCOLOR 0 FGCOLOR 10 FONT 0 NO-UNDO.

DEFINE VARIABLE Operator AS CHARACTER FORMAT "X(1)":U 
     VIEW-AS FILL-IN 
     SIZE 3 BY 1.24 NO-UNDO.

DEFINE VARIABLE Repeat-Light AS CHARACTER FORMAT "X":U INITIAL "M" 
     VIEW-AS FILL-IN 
     SIZE 2.8 BY 1
     BGCOLOR 1 FGCOLOR 15 FONT 2 NO-UNDO.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.4 BY 5.71.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.4 BY 1.67
     BGCOLOR 8 .

DEFINE VARIABLE SELECT-1 AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 46 BY 8.1 TOOLTIP "Paper Roll"
     FONT 2 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME FRAME-A
     SELECT-1 AT ROW 1.48 COL 45.6 NO-LABEL
     Memory-Light AT ROW 1.62 COL 2.6 NO-LABEL
     Number AT ROW 1.62 COL 6.4 NO-LABEL
     Operator AT ROW 1.62 COL 39.4 COLON-ALIGNED NO-LABEL
     BN-1 AT ROW 3.52 COL 3.6
     BN-2 AT ROW 3.52 COL 9.2
     BN-3 AT ROW 3.52 COL 14.8
     BN-Division AT ROW 3.52 COL 21.4
     BN-back AT ROW 3.52 COL 27
     BN-Memclear AT ROW 3.52 COL 32.6
     BN-Inv AT ROW 3.52 COL 38.2
     BN-4 AT ROW 4.76 COL 3.6
     BN-5 AT ROW 4.76 COL 9.2
     BN-6 AT ROW 4.76 COL 14.8
     BN-Multiply AT ROW 4.76 COL 21.4
     BN-percent AT ROW 4.76 COL 27
     BN-MemAdd AT ROW 4.76 COL 32.6
     BN-Clear AT ROW 4.76 COL 38.2
     BN-7 AT ROW 6 COL 3.6
     BN-8 AT ROW 6 COL 9.2
     BN-9 AT ROW 6 COL 14.8
     BN-Subtraction AT ROW 6 COL 21.4
     BN-Power AT ROW 6 COL 27
     BN-Memsubtract AT ROW 6 COL 32.6
     BN-ClearAll AT ROW 6.62 COL 38.2
     BN-0 AT ROW 7.24 COL 3.6
     BN-dec AT ROW 7.24 COL 9.2
     B-Equal AT ROW 7.24 COL 14.8
     BN-Adition AT ROW 7.24 COL 21.4
     BN-Sqrt AT ROW 7.24 COL 27
     BN-MemRecall AT ROW 7.24 COL 32.6
     Btn_OK AT ROW 9.05 COL 2.4
     Btn_Cancel AT ROW 9.05 COL 11
     Repeat-Light AT ROW 9.05 COL 26 NO-LABEL
     B-list AT ROW 9.05 COL 37.6
     RECT-22 AT ROW 1.43 COL 1.8
     RECT-19 AT ROW 3.19 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS TOP-ONLY THREE-D 
         AT COL 1 ROW 1
         SIZE 92.2 BY 9.62
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Allow: Basic,Window
   Frames: 1
   Add Fields to: Neither
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW WINDOW-3 ASSIGN
         HIDDEN             = YES
         TITLE              = "Data Quest Calculator"
         HEIGHT             = 9.62
         WIDTH              = 92.2
         MAX-HEIGHT         = 10.91
         MAX-WIDTH          = 92.2
         VIRTUAL-HEIGHT     = 10.91
         VIRTUAL-WIDTH      = 92.2
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW WINDOW-3
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME FRAME-A
   UNDERLINE                                                            */
ASSIGN 
       FRAME FRAME-A:RESIZABLE        = TRUE.

/* SETTINGS FOR FILL-IN Memory-Light IN FRAME FRAME-A
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       Memory-Light:HIDDEN IN FRAME FRAME-A           = TRUE.

/* SETTINGS FOR FILL-IN Number IN FRAME FRAME-A
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Operator IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Repeat-Light IN FRAME FRAME-A
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       Repeat-Light:HIDDEN IN FRAME FRAME-A           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(WINDOW-3)
THEN WINDOW-3:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME FRAME-A
/* Query rebuild information for FRAME FRAME-A
     _Query            is NOT OPENED
*/  /* FRAME FRAME-A */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME B-list
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-list WINDOW-3
ON CHOOSE OF B-list IN FRAME FRAME-A /* => */
DO:
  /*
  if window-3:width = 45 then 
  do:
    window-3:width = 92.
    self:label = "<=".
  end.
  else if window-3:width = 92 then 
  do:
    window-3:width = 45.
    self:label = "=>".
  end.
*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-Clear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Clear WINDOW-3
ON CHOOSE OF BN-Clear IN FRAME FRAME-A /* C */
DO:
/*  run calculate ("c").*/
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-ClearAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-ClearAll WINDOW-3
ON CHOOSE OF BN-ClearAll IN FRAME FRAME-A /* CA */
DO:
/*  run calculate ("a").*/
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN-Sqrt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Sqrt WINDOW-3
ON CHOOSE OF BN-Sqrt IN FRAME FRAME-A /* Sqrt */
DO:
 /* run calculate ("ST").
  number:screen-value = string(num).
  old-val = num.
  num = 0.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK WINDOW-3
ON CHOOSE OF Btn_OK IN FRAME FRAME-A /* Ok */
DO:
  apply "close" to this-procedure.
  return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SELECT-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SELECT-1 WINDOW-3
ON LEFT-MOUSE-DBLCLICK OF SELECT-1 IN FRAME FRAME-A
DO:
  Do with Frame FRAME-A:
     If index(Select-1:screen-value,"--") = 0 then
     Do:     
       Anb = Select-1:screen-value.
       Anb = Substring (Anb , 5).
       Anb = Left-trim(Anb). 
       if Substring(Anb,length(Anb)) = "%" then Anb = Substring (Anb , 1 , length(Anb) - 1).
       Tkey = 1.
       Anb = String(Decimal(Anb)).
       If Index(Anb,"-") <> 0 then Do:
                                      Neg = True.
                                      Anb = Substring (Anb, 2, length(Anb)).
                                   End.   
       else Neg = False.
       If Decimal(Anb) > - 1 and Decimal(Anb) < 1 then Anb = "0" + Anb.
       Nb = Decimal(Anb).
       If Nb = 0 then Anb = "0.".
       Ans = Select-1:Scroll-to-item(Select-1:Num-items). 
       If Neg  then Anb = "-" + Anb.
       If Index(Anb , ".") = 0 then Anb = Anb + ".".
       Run Numbers(Anb).
       Nb = 0.
       Ldec = False.
       Repete = False.
       Repeat-light:Hidden = True.       
     End.  
  End.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK WINDOW-3 


/* ***************************  Main Block  *************************** */

Run Initialisation.
ASSIGN  Tkey = 1
        Anb = val
        Ldec = False
        mem = 0
        Texto = ""
        Repete = False
        Neg = False.

&IF DEFINED(Uib_is_Running) NE 0 &THEN
 Run Numbers("0.").
&ELSE
  Nb = 0.
  If index(Anb,".") = 0 then Anb = Anb  + ".".
  Run Numbers(Anb).
&ENDIF

on choose of BN-0 , BN-1 , BN-2 , BN-3 , 
             BN-4 , BN-5 , BN-6 , BN-7 , 
             BN-8 , BN-9 , BN-dec,
             B-Equal , BN-Adition , BN-dec , BN-Division , BN-Multiply , BN-percent , BN-Subtraction ,
             BN-percent , BN-power , BN-Sqrt , BN-back , BN-Memadd , BN-Memsubtract , BN-Memrecall , 
             BN-Memclear , BN-Clearall , BN-Clear ,  BN-Inv
do:
   /* keypressed = self:label. 
   message keypressed. */
   run calculate (self:label).
end.

on ANY-key anywhere 
do:
    if key-label(lastkey) = "F1" then 
    do:
       apply "choose" to Btn_OK in frame frame-a.
       return no-apply.
    end.
    run calculate (Keylabel(last-key)).
    return no-apply.
end.  
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* These events will close the window and terminate the procedure.      */
/* (NOTE: this will override any user-defined triggers previously       */
/*  defined on the window.)                                             */
ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.
ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   /* current-window:width = 45. */
   RUN enable_UI.
   /*number:screen-value = "0.".*/
  
   SELECT-1:delimiter = ":".
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

If index(Anb,".") = length(Anb) then Anb = Substring (Anb, 1 , length(Anb) - 1).
return Anb.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Affichtot WINDOW-3 
PROCEDURE Affichtot :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  
Do with frame {&frame-name}:
  Ans = Select-1:add-last("----------------------------").
  Texto = "    " + String(Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").
  Ans = Select-1:add-last(Texto).
End.
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE calculate WINDOW-3 
PROCEDURE calculate :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
Def input parameter keypressed as char.
 do with frame {&frame-name}:
    if lookup(Keypressed , pt) > 0 then 
       do:
          if Nb = 0 then Do:
                            If Ldec then Do: 
                                           Anb = Anb + Keypressed.
                                           Nb = Decimal (Anb).
                                         End.
                            else Do:            
                                    Nb = Decimal(keypressed).
                                    Anb = string(nb) + ".".
                                 End.   
                         End.   
          else do:
                  If Length(Anb) < 18 then 
                  Do:
                    if not Ldec then do:
                                      Anb = Right-trim(Anb,".").
                                      Anb = Anb + Keypressed + ".".
                                     end.                                    
                    else Anb = Anb + Keypressed.                  
                    Nb = Decimal (Anb).
                  End.  
               end. 
          Run Numbers(Anb).
          Tkey = 1.
       end.        
    if keypressed = "." then 
       Do:
         if not Ldec then Ldec = True.            
         If Tkey <> 1 or Nb = 0 then do: 
                                        Anb = "0.".
                                        nb = Decimal (Anb).
                                     end.   
       end.   
    if (Keypressed = "<<" or keypressed = "backspace") then 
     Do: 
       If Anb <> "0." then
       Do:
         If Index(Anb,".") <> Length(Anb) then Ldec = True.
         else if length(Anb) < 3 then Ldec = False.
         if (R-index(Anb,".") = length(Anb) ) and Ldec then Ldec = False.
         if Ldec then Anb = Substring (Anb , 1, length(Anb) - 1 ).
         else Do:
                 Anb = Substring(Anb , 1 , length(Anb) - 2).
                 If Anb = "" then Anb = "0".
                 Anb = Anb + ".".
              End.
         Nb = Decimal (Anb).
         Run Numbers(Anb).
       end.
       else Ldec = False.              
       Tkey = 1.     
     end.    
    If lookup(Keypressed , opt) > 0 then     /*   + ou * ou - ou / ou ^   */
       Do:
          Operator:screen-value = Keypressed.
          Case Tkey:
             when 2 then 
              Do:
                 If op = Keypressed then Do: 
                                            Repete = True.
                                            Repeat-light:Screen-value = "K".
                                            Repeat-light:Hidden = False.
                                            Rop = op.
                                         End.   
                 else Do:
                         Repete = False.
                         Repeat-light:Hidden = True.
                      End.   
                 op = Keypressed.
              End.    
             when 3 then 
               Do:
                  Repete = False.
                  Repeat-light:Hidden = True.
                  Res = Decimal (anb).
                  Nb = 0.
                  Ldec = False.
                  op = keypressed.                  
               end.
             Otherwise  
              Do:            
                Repete = False.
                Repeat-light:Hidden = True.
                If op = "" then 
                    Do:
                       Texto = "    " + String (Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").     
                       op = keypressed.                 
                    End.
                else Texto = op + "   " + String (Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").  
                Ans = Select-1:add-last(Texto).
                Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                Run operations (Anb). 
                op = Keypressed.
                nb = 0.
                Run testlong.
                Ldec = false.
              End. 
          End Case.
          Tkey = 2.
       End.
    If Keypressed = "+/-" then
      Do:
         Nb = - 1 * Decimal(Anb). 
         Anb = String(Nb).
         If index (Anb , ".") = 0 then Anb = Anb + ".".
         Nb = 0.
         Ldec = False.
         Run Numbers(Anb).
         If tkey = 2 then do:
                            Res = - 1 * Res. 
                            Tkey = 2.
                          End.  
         else Tkey = 1.
      End.   
    If Lookup(Keypressed , Topt) > 0 then   /*  Sqrt ou = ou % ou enter ou Ok   */                       
       Do:
         Operator:screen-value = "".
         If Tkey = 3 and (Lookup(Keypressed , egal) > 0) and not Repete then.  
         else                     
           if keypressed = "sqrt" then 
                Do:                
                   If op <> " " and Tkey <> 2 then Run Operations (Anb).
                   else Res = Decimal(Anb).
                   if Res >= 0 then
                     Do:
                        Res = Sqrt(Res).
                        If op <> "" and Tkey <> 2 then 
                         Do:
                            Texto = op + "   " + String (Nb,"->>,>>>,>>>,>>>,>>9.99").
                            Ans = Select-1:add-last(Texto).
                            Ans = Select-1:add-last("Sqrt").
                            Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                         end.
                        else
                         Do:
                           Texto = "Sqrt" + String (Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").
                           Ans = Select-1:add-last(Texto).
                         End.  
                        Ans = Select-1:Scroll-to-item(Select-1:Num-items).        
                        Run Testlong.
                        Run affichtot.
                        Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                     End.
                   else do: 
                           Number:screen-value = "Invalid Value".     
                           Anb = "".
                           Run initialisation.
                           Tkey = 1.
                        end.  
                   Run Initialisation.
                   Ldec = False.         
                End.
           else if keypressed = "%" then
            Do:
              Case op:
                  When "" then Res = Decimal(Anb) .
                  Otherwise Run Operations (Anb).
              End Case.
              Res = Res / 100.
              Texto = op + "   " + String(Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99") + "%".
              Ans = Select-1:Scroll-to-item(Select-1:Num-items).   
              Ans = Select-1:add-last(Texto).         
              If nb = 0 then Res = Decimal(Anb) / 100.
              Run testlong.
              Run Affichtot. 
              Ans = Select-1:Scroll-to-item(Select-1:Num-items).                   
              Run Initialisation.
              Ldec = False.
            End.
           else if (Lookup(Keypressed , egal) > 0) and Tkey = 2 then
                Do:
                   Run Affichtot.
                   Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                   Run initialisation.
                   Ldec = False.
                End.
           else if (Lookup(Keypressed , egal) > 0 ) then 
               Do:         
                If op <> " " or ( op = "" and Repete) then
                Do:
                  If op = "" and Repete then Do:
                                                Op = Rop.
                                                Anb = RNb.
                                                Res = Rres.
                                                Run Operations (Rnb).
                                             End.   
                  else Do: 
                          Rnb = Anb.
                          Run Operations (Anb). 
                       End.   
                  Texto = op + "   " + String (Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").  
                  Ans = select-1:Add-last(Texto).
                  Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                  Run testlong.          
                  Run Affichtot.
                  Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                  if Repete then Rres = Res.
                  Run Initialisation.
                  Ldec = False.
                End. 
               else if op = " " then 
                  Do:
                     If Decimal(Anb) = 0 then Do:
                                                 Anb = "0.".
                                                 Run Numbers(Anb).
                                              End.   
                     Texto = "    " + String(Decimal(Anb),"->>,>>>,>>>,>>>,>>9.99").                               
                     Ans = Select-1:add-last(Texto).
                     Ans = Select-1:Scroll-to-item(Select-1:Num-items).
                  End.   
               End. 
         Tkey = 3.       
       end.                        
    If Lookup(Keypressed , memoire) > 0  then
     Do:
        If keypressed = "M+" then Mem = Mem + Decimal (Anb).
        else Mem = Mem - Decimal (Anb).
        IF mem <> 0 then 
          Do:
             Memory-light:Hidden = False.
             Memory-light:screen-value = "M".
          end.
        else Memory-light:Hidden = True.  
        Nb = 0.
        Ldec = False.
     End.   
    If Keypressed = "MR" then 
       Do:
          Tkey = 1.
          If Index(String(mem),".") = 0 then Ldec = False.
          else Ldec = True.
          If Ldec then Anb = String (mem).
          else Anb = String(mem) + ".".
          Nb = 0.
          Ldec = False.
          Run Numbers(Anb).
       End.
    If Keypressed = "MC" then Do:
                                mem = 0.
                                Memory-light:Hidden = True.
                              End.  
    If Keypressed = "CA" then 
       Do:
          Run Initialisation.
          Repete = False.
          Repeat-light:Hidden = True.
          Tkey = 1.  
          Anb = "0.".
          Ldec = False.
          Run Numbers (Anb).
          Operator:screen-value = " ".
       End.
    If Keypressed = "C" then
       Do: 
          Nb = 0.
          Anb = "0.".
          Ldec = False.
          Run Numbers (Anb).
       End.                 
 end.    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI WINDOW-3 _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(WINDOW-3)
  THEN DELETE WIDGET WINDOW-3.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI WINDOW-3 _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY SELECT-1 Number Operator 
      WITH FRAME FRAME-A IN WINDOW WINDOW-3.
  ENABLE SELECT-1 BN-1 BN-2 BN-3 BN-Division BN-back BN-Memclear BN-Inv BN-4 
         BN-5 BN-6 BN-Multiply BN-percent BN-MemAdd BN-Clear BN-7 BN-8 BN-9 
         BN-Subtraction BN-Power BN-Memsubtract BN-ClearAll BN-0 BN-dec B-Equal 
         BN-Adition BN-Sqrt BN-MemRecall Btn_OK Btn_Cancel B-list 
      WITH FRAME FRAME-A IN WINDOW WINDOW-3.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-A}
  VIEW WINDOW-3.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initialisation WINDOW-3 
PROCEDURE initialisation :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
ASSIGN op = ""
       Res = 0
       Nb = 0.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Numbers WINDOW-3 
PROCEDURE Numbers :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
def input parameter affich as char.

do with frame {&frame-name}:
          len = length(affich).
          if len >= 20 then leave.
          temp = fill(" ",20).
          overlay(temp, (21 - len), len) = affich.
          number = temp.              
          display number with frame {&frame-name}.
end.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE operations WINDOW-3 
PROCEDURE operations :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
Def Input parameter Num as char.

Do with frame {&frame-name}:
Case op:
    when "+" then Res = Res + Decimal (Num).
    when "-" then do:
                    if Res <> 0 then Res = Res - Decimal(Num).
                    else res = Decimal(Num).
                  end.                       
    when "/" then do:
                    if Decimal(Num) <> 0 and res <> 0 then res = Res / Decimal(Num).
                    else 
                      Do:
                        If Decimal(Num) = 0 then
                          Do:
                             Number:screen-value = "Invalid Value".     
                             Anb = "".
                             Run initialisation.
                             Tkey = 1.
                          End.   
                        else res = Decimal(Num).
                      End.  
                  end.  
    when "*" then Do:
                     If Res = 0 then Res = Decimal(Num).
                     else Res = Res * Decimal(Num).
                  End.   
    when "^" then If Res = 0 then Res = Decimal(Num).                           
                  else Res = Exp(Res , Decimal(Num)).    
End Case.  
End.
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE testlong WINDOW-3 
PROCEDURE testlong :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------*/

do with frame {&frame-name}:

 If length(string(res)) < 18 then
  Do:
     Sres = String(Res).
     If index(Sres,".") = 0 then Ldec = False.
     else Ldec = True.
     If not Ldec then Anb = SRes + ".".
     else Anb = SRes.
     If res < 1 and res > 0 and Anb <> "0."  then Anb = "0" + Anb.     
     else if res > -1 and res < 0 then 
     Do:
        Anb = Substring (Anb, 2).
        Anb = "-0" + Anb.
     End.  
     Run Numbers(Anb).
  End.    
 else Do:
        Number:screen-value = "Value too large". 
        Operator:screen-value = " ".    
        Anb = "". 
        Run initialisation.
        Ldec = False.
        Tkey = 1.             
     end.   
end.
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


