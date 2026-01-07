&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME PropStamps
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS PropStamps 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEFINE VARIABLE LL_work AS LOGICAL    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CmbYear CmbMonth TCmbMonth BN_Print ~
Btn_Cancel RECT-2 
&Scoped-Define DISPLAYED-OBJECTS CmbYear CmbMonth TCmbMonth 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR PropStamps AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_Print DEFAULT  NO-CONVERT-3D-COLORS
     LABEL "RUN" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 7.4 BY 2.1
     BGCOLOR 8 .

DEFINE VARIABLE CmbMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "From Month" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     DROP-DOWN-LIST
     SIZE 19 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CmbYear AS CHARACTER FORMAT "X(4)":U 
     LABEL "Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 11.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TCmbMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Month" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     DROP-DOWN-LIST
     SIZE 19 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71 BY 3.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-Dlg
     CmbYear AT ROW 3.91 COL 14 COLON-ALIGNED
     CmbMonth AT ROW 5.57 COL 14 COLON-ALIGNED
     TCmbMonth AT ROW 5.57 COL 47.4 COLON-ALIGNED
     BN_Print AT ROW 7.29 COL 57.4
     Btn_Cancel AT ROW 1 COL 65.6
     RECT-2 AT ROW 3.43 COL 1.8
     " Proportional Stamps Differences" VIEW-AS TEXT
          SIZE 54.4 BY 1.1 AT ROW 2.57 COL 9.2
          FGCOLOR 1 FONT 24
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 80 BY 11.24.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW PropStamps ASSIGN
         HIDDEN             = YES
         TITLE              = "Proportional Stamps"
         HEIGHT             = 7.76
         WIDTH              = 73.4
         MAX-HEIGHT         = 33.91
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.91
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW PropStamps
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-Dlg
   Custom                                                               */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(PropStamps)
THEN PropStamps:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME PropStamps
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PropStamps PropStamps
ON END-ERROR OF PropStamps /* Proportional Stamps */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PropStamps PropStamps
ON WINDOW-CLOSE OF PropStamps /* Proportional Stamps */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Print PropStamps
ON CHOOSE OF BN_Print IN FRAME MAIN-Dlg /* RUN */
DO:
   IF CmbMonth <> "" AND TCmbMonth <> "" THEN DO:
    
        LL_Work = no.
       MESSAGE "Sure you want to Proceed"
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
               TITLE "Please Confirm..."
                      UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN NO-APPLY.
       SESSION:SET-WAIT-STATE ("General").
       RUN ReportLogic.
       SESSION:SET-WAIT-STATE ("").
   END.
   ELSE DO:
       MESSAGE "Please Fill The Data Before Running" VIEW-AS ALERT-BOX.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel PropStamps
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-Dlg /* Close */
DO:
    APPLY "WINDOW-CLOSE" TO PropStamps.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth PropStamps
ON ENTRY OF CmbMonth IN FRAME MAIN-Dlg /* From Month */
DO:
   DEF VAR Li_Month AS INT     NO-UNDO.
   DEF VAR Lc_Month AS CHAR    NO-UNDO INIT "".

   IF INTEGER(CmbYear:SCREEN-VALUE) = YEAR(TODAY) AND MONTH(TODAY) > 1 THEN DO:

      DO Li_Month = 1 TO MONTH(TODAY):
             Lc_Month = Lc_Month + "," + ENTRY(Li_Month, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      END.
   END.   
   ELSE   
      Lc_Month = ",January,February,March,April,May,June,July,August,September,October,November,December".
   
   IF CmbMonth:LIST-ITEMS <> SUBSTR(Lc_Month,2) THEN
       ASSIGN   CmbMonth:LIST-ITEMS   = SUBSTR(Lc_Month,2)
                CmbMonth:SCREEN-VALUE = CmbMonth:ENTRY (1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth PropStamps
ON LEAVE OF CmbMonth IN FRAME MAIN-Dlg /* From Month */
DO:
  ASSIGN CmbMonth CmbYear.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear PropStamps
ON VALUE-CHANGED OF CmbYear IN FRAME MAIN-Dlg /* Year */
DO:
 APPLY "ENTRY" TO CmbMonth.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TCmbMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TCmbMonth PropStamps
ON ENTRY OF TCmbMonth IN FRAME MAIN-Dlg /* To Month */
DO:
   DEF VAR Li_Month AS INT     NO-UNDO.
   DEF VAR Lc_Month AS CHAR    NO-UNDO INIT "".

   IF INTEGER(CmbYear:SCREEN-VALUE) = YEAR(TODAY) AND MONTH(TODAY) > 1 THEN DO:

      DO Li_Month = 1 TO MONTH(TODAY):
         Lc_Month = Lc_Month + "," + ENTRY(Li_Month, 
                   "January,February,March,April,May,June,July,August,September,October,November,December",
                   ",").
      END.
   END.   
   ELSE   
      Lc_Month = ",January,February,March,April,May,June,July,August,September,October,November,December".
   
   if TCmbMonth:LIST-ITEMS <> SUBSTR(Lc_Month,2) THEN
       Assign   TCmbMonth:LIST-ITEMS   = SUBSTR(Lc_Month,2)
                TCmbMonth:SCREEN-VALUE = TCmbMonth:Entry (1).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TCmbMonth PropStamps
ON LEAVE OF TCmbMonth IN FRAME MAIN-Dlg /* To Month */
DO:
  ASSIGN TCmbMonth .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK PropStamps 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
     IF MONTH(TODAY) > 1 THEN
       Assign CmbYear:list-items    = string(year(today),"9999") + "," + string(year(today) - 1,"9999")
              Cmbyear:screen-value  = string(year(today),"9999"). 
     ELSE
       Assign CmbYear:list-items   = string(year(today) - 1,"9999") + "," + string(year(today) - 2,"9999")
              Cmbyear:screen-value = string(year(today) - 1,"9999").

  RUN enable_UI.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI PropStamps  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(PropStamps)
  THEN DELETE WIDGET PropStamps.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI PropStamps  _DEFAULT-ENABLE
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
  DISPLAY CmbYear CmbMonth TCmbMonth 
      WITH FRAME MAIN-Dlg IN WINDOW PropStamps.
  ENABLE CmbYear CmbMonth TCmbMonth BN_Print Btn_Cancel RECT-2 
      WITH FRAME MAIN-Dlg IN WINDOW PropStamps.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-Dlg}
  VIEW PropStamps.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic PropStamps 
PROCEDURE ReportLogic :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

def var dStamps       LIKE subfyl.lc_stamps NO-UNDO.
def var dDiff         LIKE subfyl.lc_stamps NO-UNDO.
def var dPosDif       LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dNegDif       LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dMthDif       LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dNegMthDif    LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dAllDif       LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dNegAllDif    LIKE subfyl.lc_stamps NO-UNDO.
DEF VAR dResDif       LIKE subfyl.lc_stamps NO-UNDO.

DEF VAR LC_Work   AS CHAR NO-UNDO.
DEF VAR dFromDate AS DATE NO-UNDO.
DEF VAR dToDate   AS DATE NO-UNDO.
DEF VAR fmonth    AS INT  NO-UNDO.
DEF VAR tmonth    AS INT  NO-UNDO.

DO WITH FRAME MAIN-Dlg:
  FMonth = LOOKUP(CmbMonth,CmbMonth:LIST-ITEMS) .
  TMonth = LOOKUP(TCmbMonth,TCmbMonth:LIST-ITEMS) .
END.
ASSIGN LC_Work = "c:\ims\sna\ProStamFrom" + STRING(FMonth)
                                 + STRING(CmbYear) 
                                 + ".txt".
IF INT(FMonth) > 1 THEN
      ASSIGN dFromDate =  DATE(INT(FMonth) - 1 , 01 , INT(CmbYear)).
IF int(fmonth) = 1 THEN
      ASSIGN dFromDate =  DATE(12 , 01 , INT(CmbYear) - 1 ).

OUTPUT to VALUE (LC_WOrk).

REPEAT: 
    
    IF dToDate > DATE(INT(TMonth) ,01,INT(CmbYear)) THEN LEAVE.
    RUN lib\AddMth.p(INPUT-OUTPUT dFromDate, 1).
    dToDate = dFromDate.
    RUN lib\AddMth.p(INPUT-OUTPUT dToDate, 1).
    DISPLAY "MONTH: " + SUBSTR(STRING(dFromDate,"99/99/9999"),4) FORMAT  "X(20)"
    WITH FRAME MMM DOWN NO-LABELS WIDTH 240.
    ASSIGN dMthDif = 0
    dNegMthDif = 0.
    FOR EACH journal NO-LOCK:
    ASSIGN dPosDif = 0
    dNegDif = 0.
    FOR EACH subfyl WHERE SUBFYL.Sub_Journal = journal.sub_journal
    AND subfyl.Issued >= dFromDate
    AND subfyl.Issued <  dToDate 
    AND subfyl.lc_Stamps <> 0 NO-LOCK:
            dStamps = ABSOLUTE(subfyl.lc_stamps).
            RUN lib\RoundUp.p (1000, INPUT-OUTPUT dStamps).
            ASSIGN dStamps = (IF subfyl.lc_stamps < 0 THEN - dStamps ELSE dStamps)
            dDiff   = dStamps - subfyl.lc_stamps.
            IF dStamps > 0 THEN
            dPosDif = dPosDif + dDiff.
            ELSE
            dNegDif = dNegDif + dDiff.
            /*
            display trim(subfyl.product) + "/" + trim(string(subfyl.policy_no))
            format "X(15)"
            subfyl.lc_net
            subfyl.lc_charges
            subfyl.lc_cost
            subfyl.lc_stamps
            dStamps COLUMN-LABEL "New Stamps"
            dDiff   COLUMN-LABEL "Difference"
            with frame xxx down stream-io width 240.
            pause 0.
            */
        END.
            ASSIGN dMthDif    = dMthDif + dPosDif
            dNegMthDif = dNegMthDif + dNegDif
            dResDif    = dPosDif + dNegDif.
            DISPLAY JOURNAL.Sub_Journal + " - "  + JOURNAL.Descr FORMAT "X(35)"
            COLUMN-LABEL "J O U R N A L"
            dPosDif  AT 40 COLUMN-LABEL "(+) Difference"
            dNegDif        COLUMN-LABEL "(-) Difference"
            dResDif        COLUMN-LABEL "Total Difference"
                  WITH FRAME ttt DOWN  STREAM-IO WIDTH 240.
     END.
        ASSIGN dAllDif = dAllDif + dMthDif
        dNegAllDif = dNegAllDif + dNegMthDif
        dResDif = dMthDif + dNegMthDif.
        DISPLAY "MONTH " + SUBSTR(STRING(dFromDate,"99/99/9999"),4)+
        " DIFFERENCE" FORMAT "X(24)" TO 35
        dMthDif AT 40
        dNegMthDif
        dResDif
    WITH FRAME ggg DOWN NO-LABELS STREAM-IO WIDTH 240.
 END.
 dResDif = dAllDif + dNegAllDif.
 DISPLAY "TOTAL DIFFERENCE" TO 35
           dAllDif AT 40
           dNegAllDif
           dResDif
      WITH FRAME ALLFRAME DOWN NO-LABELS STREAM-IO WIDTH 240.
 OUTPUT CLOSE.
 RUN util\ViewFilD.w (LC_WORK).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

