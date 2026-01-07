&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-Acq NO-UNDO LIKE CODES.
DEFINE TEMP-TABLE T-Com NO-UNDO LIKE CODES.
DEFINE TEMP-TABLE T-NxtCom NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent  AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR  NO-UNDO.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           Commission /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-COm     /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST */
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */

/*DEFINE SHARED TEMP-TABLE T-ALPDPND      NO-UNDO LIKE ALPDPND.*/
{INSUR\PROD\ALP\kyn-smaalp.i}
DEFINE SHARED TEMP-TABLE T-POLCOM   NO-UNDO LIKE POLCOM.
DEFINE SHARED TEMP-TABLE T-POLSPCL  NO-UNDO LIKE POLSPCL.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

{INSUR\PROD\ALPSTR.I "SHARED"}

DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.

DEF VAR LI_MAXAGE       AS INT      NO-UNDO.
DEF VAR LL_ENTRY        AS LOG      NO-UNDO.
DEF VAR LC_SELF         AS CHAR     NO-UNDO.
DEF VAR PC_MSG          AS CHAR     NO-UNDO.
DEF VAR LC_PRE_NAME     AS CHAR     NO-UNDO.
DEF VAR LD_PRE_DATE     AS DATE     NO-UNDO.
DEF VAR LD_PRE_SHARES   AS DEC      NO-UNDO.
DEF VAR LI_PRE_AGE      AS INT      NO-UNDO.
DEF VAR LR_COMID        AS RECID   NO-UNDO.
DEF VAR LR_ACQID        AS RECID   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME Acq-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-Acq T-Com T-NxtCom

/* Definitions for BROWSE Acq-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Acq-BRW T-Acq.Code T-Acq.Eng_Short ~
T-Acq.Frn_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Acq-BRW 
&Scoped-define QUERY-STRING-Acq-BRW FOR EACH T-Acq NO-LOCK
&Scoped-define OPEN-QUERY-Acq-BRW OPEN QUERY Acq-BRW FOR EACH T-Acq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Acq-BRW T-Acq
&Scoped-define FIRST-TABLE-IN-QUERY-Acq-BRW T-Acq


/* Definitions for BROWSE Com-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Com-BRW T-Com.Code T-Com.Eng_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Com-BRW 
&Scoped-define QUERY-STRING-Com-BRW FOR EACH T-Com NO-LOCK
&Scoped-define OPEN-QUERY-Com-BRW OPEN QUERY Com-BRW FOR EACH T-Com NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Com-BRW T-Com
&Scoped-define FIRST-TABLE-IN-QUERY-Com-BRW T-Com


/* Definitions for BROWSE NxtCom-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-NxtCom-BRW T-NxtCom.Code T-NxtCom.Eng_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-NxtCom-BRW 
&Scoped-define QUERY-STRING-NxtCom-BRW FOR EACH T-NxtCom NO-LOCK
&Scoped-define OPEN-QUERY-NxtCom-BRW OPEN QUERY NxtCom-BRW FOR EACH T-NxtCom NO-LOCK.
&Scoped-define TABLES-IN-QUERY-NxtCom-BRW T-NxtCom
&Scoped-define FIRST-TABLE-IN-QUERY-NxtCom-BRW T-NxtCom


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS NxtCom-BRW li_ComYr ld_sop RECT-153 RECT-154 
&Scoped-Define DISPLAYED-OBJECTS li_ComYr ld_sop 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 li_ComYr ld_sop 
&Scoped-define List-5 NxtCom-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE ld_sop AS DECIMAL FORMAT "->,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "State of Portfolio" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE ld_totcom AS DECIMAL FORMAT "->,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE li_ComYr AS INTEGER FORMAT ">9" INITIAL 0 
     LABEL "Commission / Acquisition Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 50 BY 3.29.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.2 BY 3.29.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Acq-BRW FOR 
      T-Acq SCROLLING.

DEFINE QUERY Com-BRW FOR 
      T-Com SCROLLING.

DEFINE QUERY NxtCom-BRW FOR 
      T-NxtCom SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Acq-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Acq-BRW MAIN-WIN _STRUCTURED
  QUERY Acq-BRW NO-LOCK DISPLAY
      T-Acq.Code COLUMN-LABEL "Year" FORMAT "X(7)":U
      T-Acq.Eng_Short COLUMN-LABEL "Acquisition %" FORMAT "X(15)":U
      T-Acq.Frn_Short COLUMN-LABEL "% Prm" FORMAT "X(6)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 35.8 BY 5.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.

DEFINE BROWSE Com-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Com-BRW MAIN-WIN _STRUCTURED
  QUERY Com-BRW NO-LOCK DISPLAY
      T-Com.Code COLUMN-LABEL "Year" FORMAT "X(7)":U
      T-Com.Eng_Short COLUMN-LABEL "Commission %" FORMAT "X(17)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 29.6 BY 5.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.

DEFINE BROWSE NxtCom-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS NxtCom-BRW MAIN-WIN _STRUCTURED
  QUERY NxtCom-BRW NO-LOCK DISPLAY
      T-NxtCom.Code COLUMN-LABEL "Year" FORMAT "X(7)":U
      T-NxtCom.Eng_Short COLUMN-LABEL "Amount" FORMAT "X(15)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 28 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Com-BRW AT ROW 5.81 COL 5.4 HELP
          "Select Reord"
     Acq-BRW AT ROW 5.76 COL 41.8 HELP
          "Select Reord"
     NxtCom-BRW AT ROW 2.24 COL 93 HELP
          "Select Reord"
     li_ComYr AT ROW 2.1 COL 41 COLON-ALIGNED
     ld_sop AT ROW 3.52 COL 31.4 COLON-ALIGNED
     ld_totcom AT ROW 9.43 COL 99.4 COLON-ALIGNED
     RECT-153 AT ROW 1.67 COL 6
     RECT-154 AT ROW 8.81 COL 92.6
     "Premium Commission Amount" VIEW-AS TEXT
          SIZE 36.8 BY .67 AT ROW 1.38 COL 88.4
          BGCOLOR 4 FGCOLOR 15 FONT 5
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.1 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-Acq T "?" NO-UNDO ims CODES
      TABLE: T-Com T "?" NO-UNDO ims CODES
      TABLE: T-NxtCom T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Commission Informations"
         COLUMN             = 23
         ROW                = 5.52
         HEIGHT             = 20.76
         WIDTH              = 128.4
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB Com-BRW 1 MAIN-FRAME */
/* BROWSE-TAB Acq-BRW Com-BRW MAIN-FRAME */
/* BROWSE-TAB NxtCom-BRW Acq-BRW MAIN-FRAME */
/* SETTINGS FOR BROWSE Acq-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE Com-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ld_sop IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR FILL-IN ld_totcom IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN li_ComYr IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR BROWSE NxtCom-BRW IN FRAME MAIN-FRAME
   5                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Acq-BRW
/* Query rebuild information for BROWSE Acq-BRW
     _TblList          = "Temp-Tables.T-Acq"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-Acq.Code
"T-Acq.Code" "Year" "X(7)" "character" ? ? ? ? ? ? no "Year" no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-Acq.Eng_Short
"T-Acq.Eng_Short" "Acquisition %" "X(15)" "character" ? ? ? ? ? ? no "Acquisition Rate" no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-Acq.Frn_Short
"T-Acq.Frn_Short" "% Prm" "X(6)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE Acq-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Com-BRW
/* Query rebuild information for BROWSE Com-BRW
     _TblList          = "Temp-Tables.T-Com"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-Com.Code
"T-Com.Code" "Year" "X(7)" "character" ? ? ? ? ? ? no "Year" no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-Com.Eng_Short
"T-Com.Eng_Short" "Commission %" "X(17)" "character" ? ? ? ? ? ? no "Commission Rate" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE Com-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE NxtCom-BRW
/* Query rebuild information for BROWSE NxtCom-BRW
     _TblList          = "Temp-Tables.T-NxtCom"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-NxtCom.Code
"T-NxtCom.Code" "Year" "X(7)" "character" ? ? ? ? ? ? no "Commission Year" no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-NxtCom.Eng_Short
"T-NxtCom.Eng_Short" "Amount" "X(15)" "character" ? ? ? ? ? ? no "Commission Amount" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE NxtCom-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Commission Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Commission Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Acq-BRW
&Scoped-define SELF-NAME Acq-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Acq-BRW MAIN-WIN
ON ENTRY OF Acq-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Com-BRW
&Scoped-define SELF-NAME Com-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Com-BRW MAIN-WIN
ON ENTRY OF Com-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_sop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_sop MAIN-WIN
ON LEAVE OF ld_sop IN FRAME MAIN-FRAME /* State of Portfolio */
DO:
  ASSIGN {&self-name}
         T-SMAALP.SoPortFolio = {&self-name}.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ld_totcom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ld_totcom MAIN-WIN
ON LEAVE OF ld_totcom IN FRAME MAIN-FRAME /* Total */
DO:
  ASSIGN {&self-name}
         T-SMAALP.SoPortFolio = {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME li_ComYr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_ComYr MAIN-WIN
ON LEAVE OF li_ComYr IN FRAME MAIN-FRAME /* Commission / Acquisition Year */
DO:
  ASSIGN {&self-name}
         T-SMAALP.ComEntry = {&self-name}
         T-SMAALP.AcqEntry = {&self-name}.

  RUN REPOSITION-QRY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME NxtCom-BRW
&Scoped-define SELF-NAME NxtCom-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL NxtCom-BRW MAIN-WIN
ON ENTRY OF NxtCom-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Acq-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
          APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.
/*
ON ENTRY ANYWHERE DO:
   LH_LASTENTRY = SELF.
END.
*/
/**** to apply leave on the radio buttons, combo boxes, check boxes**********/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   RUN InitializeVariables.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO:
       APPLY "ENTRY" TO FRAME MAIN-FRAME.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF P_ACTION = "VIEW" THEN RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY li_ComYr ld_sop 
      WITH FRAME MAIN-FRAME.
  ENABLE NxtCom-BRW li_ComYr ld_sop RECT-153 RECT-154 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Brw MAIN-WIN 
PROCEDURE Fill_Brw :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR li_cnt AS INT NO-UNDO.
IF AVAILABLE T-smaalp THEN DO:
    ASSIGN ld_totcom = 0.
    DO li_cnt = 1 TO NUM-ENTRIES(T-smaalp.ComRates,","):
       IF ENTRY(li_cnt,T-smaalp.ComRates,",") <> "" THEN DO:
           CREATE T-Com.
           ASSIGN T-Com.CODE      = ENTRY(1,ENTRY(li_cnt,T-smaalp.ComRates,","),":")
                  T-Com.eng_short = (IF num-entries(T-smaalp.ComRates) > 1 THEN ENTRY(2,ENTRY(li_cnt,T-smaalp.ComRates,","),":") ELSE "0").
       END.
    END.

    DO li_cnt = 1 TO NUM-ENTRIES(t-smaalp.AcqRates,","):
       IF ENTRY(li_cnt,t-smaalp.AcqRates,",") <> "" THEN DO:
           CREATE T-Acq.
           ASSIGN T-Acq.code     = ENTRY(1,ENTRY(li_cnt,t-smaalp.AcqRates,","),":")
                  T-Acq.eng_short = (IF num-entries(t-smaalp.AcqRates) > 1 THEN ENTRY(2,ENTRY(li_cnt,t-smaalp.AcqRates,","),":") ELSE "0")
                  T-Acq.Frn_short = (IF num-entries(t-smaalp.AcqRates) > 2 THEN 
                                     (IF ENTRY(3,ENTRY(li_cnt,t-smaalp.AcqRates,","),":") = "y" THEN "Yes" ELSE "No")
                                      ELSE "No").
       END.
    END.

     DO li_cnt = 1 TO NUM-ENTRIES(T-smaalp.pol_acc_no,"|"): 
       IF ENTRY(li_cnt,T-smaalp.pol_acc_no,"|") <> "" THEN DO:
           CREATE T-NxtCom.
           ASSIGN T-NxtCom.CODE      = ENTRY(1,ENTRY(li_cnt,T-smaalp.pol_acc_no,"|"),":")
                  T-NxtCom.eng_short = (IF num-entries(T-smaalp.pol_acc_no,"|") > 1 THEN ENTRY(2,ENTRY(li_cnt,T-smaalp.pol_acc_no,"|"),":") ELSE "0").
           ASSIGN ld_totcom = ld_totcom + dec(T-NxtCom.eng_short).
       END.
    END.
    {&OPEN-QUERY-Com-BRW}
    {&OPEN-QUERY-Acq-BRW}
    {&OPEN-QUERY-NxtCom-BRW}
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
   DO WITH FRAME main-frame :
        ASSIGN ld_sop:SCREEN-VALUE   = string(T-SMAALP.SoPortFolio)
               ld_sop
               li_ComYr:SCREEN-VALUE = STRING(T-SMAALP.ComEntry)
               li_ComYr. 
        
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    RUN FILL_brw.
    DISPLAY ld_totcom WITH FRAME MAIN-FRAME.
    
    IF T-polcom.rec_type = "0" AND T-POLCOM.Policy_Seq /*MODULO 100*/ = 0  AND NOT t-stralp.termlifeplan THEN DO:
        ENABLE {&list-4} WITH FRAME MAIN-FRAME.
        /*ASSIGN li_ComYr:BGCOLOR = 15
               li_ComYr:FGCOLOR = ?
               ld_sop:BGCOLOR  = 15
               ld_sop:FGCOLOR  = ?.*/
    END.
    ELSE do:
        DISABLE {&list-4} WITH FRAME MAIN-FRAME.
        ASSIGN li_ComYr:BGCOLOR = 7
               li_ComYr:FGCOLOR = 14
               ld_sop:BGCOLOR  = 7
               ld_sop:FGCOLOR  = 14.
    END.
    IF P_ACTION = "VIEW" THEN DISABLE ALL EXCEPT Acq-BRW Com-BRW WITH FRAME MAIN-FRAME.
    RUN REPOSITION-QRY.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPOSITION-QRY MAIN-WIN 
PROCEDURE REPOSITION-QRY :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  ASSIGN LR_COMID = ?
         LR_ACQID = ?.

  FIND T-Com WHERE T-Com.CODE = STRING(li_ComYr) NO-LOCK NO-ERROR.
  IF AVAILABLE T-COM THEN ASSIGN LR_COMID = RECID(T-COM).
  
  FIND T-Acq WHERE T-Acq.code = STRING(li_ComYr) NO-LOCK NO-ERROR.
  IF AVAILABLE T-Acq THEN ASSIGN LR_ACQID = RECID(T-Acq).

  IF LR_COMID <> ? THEN REPOSITION Com-BRW  TO RECID LR_COMID NO-ERROR.
  IF LR_ACQID <> ? THEN REPOSITION Acq-BRW  TO RECID LR_ACQID NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

