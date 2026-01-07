&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
  Description: EXTRACTION OF COMMISSIONS FOR SPRING SYSTEM.
       Author: E. BITAR 
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
DEF STREAM R-STREAM.
DEF VAR LL_HALTED AS LOG NO-UNDO.
DEF VAR LC_WORK  AS CHAR NO-UNDO.
DEF VAR LC_TYPE  AS CHAR NO-UNDO.
DEF VAR LC_AGT   AS CHAR NO-UNDO.
DEF VAR LI_DATE  AS INT  NO-UNDO.
DEF VAR LI_AGE   AS INT  NO-UNDO.
DEF VAR LI_DIFF  AS INT  NO-UNDO.
DEF VAR LD_CCAMT AS DEC  NO-UNDO.
DEF VAR LD_RATE  AS DEC  NO-UNDO.
DEF VAR LI_CTR   AS INT  NO-UNDO INIT 0.
DEF TEMP-TABLE COMSEQ    NO-UNDO
    FIELD COM_ORDER AS character
    FIELD COM_REC   AS character  FORMAT "X(120)"
    INDEX COMORDER COM_ORDER.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COLLECTOR

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH COLLECTOR SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg COLLECTOR
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg COLLECTOR


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Status LC_DATED 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_DATED 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Extract" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_DATED AS CHARACTER FORMAT "X(8)" 
     LABEL "Dated" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Extract Button to Start Extracting Commissions For Spring System" 
     LABEL "" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      COLLECTOR SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 1.67 COL 78.6 HELP
          "Generate Report"
     LC_Status AT ROW 1.71 COL 1
     Btn_Cancel AT ROW 2.91 COL 78.6
     LC_DATED AT ROW 3.24 COL 45 RIGHT-ALIGNED AUTO-RETURN 
     SPACE(48.39) SKIP(0.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Extract Commissions For Spring System"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_DATED IN FRAME Main-Dlg
   NO-ENABLE ALIGN-R 1                                                  */
ASSIGN 
       LC_DATED:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.COLLECTOR"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Extract Commissions For Spring System */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Extract Commissions For Spring System */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Extract Commissions For Spring System */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Extract */
DO:
   ASSIGN LC_STATUS = "Press the Extract Button to Start Extracting Commissions For Spring System".
   DISPLAY LC_STATUS WITH FRAME Main-Dlg.
   RUN ExtractFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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

  {&OPEN-QUERY-Main-Dlg}
  GET FIRST Main-Dlg.
  DISPLAY LC_Status LC_DATED 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractFile Main-Dlg 
PROCEDURE ExtractFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR cLifeList       AS CHAR INIT "KYN,KEX,KUN,KBR,KAE,KAR,KBE,KPF,KUP".
DEF VAR LC_NAME         AS CHAR.
DO WITH FRAME Main-Dlg:

FIND LAST COMBRD NO-LOCK.
LI_DATE = COMBRD.BRDDATE.
/* LI_DATE = LI_DATE - 1.*/
LC_DATED = SUBSTR(STRING(LI_DATE),5,2) + "/" + SUBSTR(STRING(LI_DATE),1,4).
DISPLAY {&LIST-1} WITH FRAME MAIN-Dlg.
ASSIGN LC_STATUS = "System is working do not disturb.........".
DISPLAY LC_STATUS WITH FRAME Main-Dlg.

FOR EACH COMBRD WHERE COMBRD.BRDDATE = LI_DATE NO-LOCK:
NEXTREC:
  FOR EACH COMFILE WHERE COMFILE.Agt_Code = COMBRD.Agt_Code 
                     AND COMFILE.ComValue = COMBRD.BrdDate
                     AND COMFILE.Cur_Code = COMBRD.Cur_Code 
                     AND COMFILE.RECTYPE = "0" NO-LOCK,
      EACH SUBFYL  WHERE SUBFYL.SUB_SERNO = COMFILE.ComSerNo 
                     AND LOOKUP(SUBFYL.PRODUCT,cLifeList) <> 0 NO-LOCK,
      EACH POLCOM  WHERE POLCOM.POL_SERNO = SUBFYL.POL_SERNO   NO-LOCK,
      EACH CYRATES WHERE CYRATES.Cur_Code    = "02"
                     AND CYRATES.Cur_Month   = MONTH(SUBFYL.Issued)
                     AND CYRATES.Fiscal_Year = STRING(YEAR(SUBFYL.Issued))
                     NO-LOCK,
      EACH PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK:
        ASSIGN LD_RATE  = CYRATES.Cur_Rate[DAY(SUBFYL.Issued)]
               LD_CCAMT = ROUND((SUBFYL.LC_Net / LD_RATE),2)
               LI_DIFF  = SUBFYL.Inception - POLCOM.Inception
               LC_TYPE  = (IF LI_DIFF < 365 THEN "*     " ELSE "      ")
               LI_AGE   = YEAR(SUBFYL.Inception) - YEAR(POLCOM.Inception)
               LI_AGE   = LI_AGE + (IF MONTH(SUBFYL.Inception) >= MONTH(POLCOM.Inception) THEN 1 ELSE 0)
               LC_AGT   = SUBSTR(COMFILE.Agt_Code,1,1) + SUBSTR(COMFILE.Agt_Code,3,2)
               LC_NAME  = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
               LI_CTR   = LI_CTR + 1.
        IF LI_CTR = 1 THEN DO:
           CREATE COMSEQ.
           ASSIGN COMSEQ.COM_ORDER = ""
                  COMSEQ.COM_REC   = "S-AGT;S-CUR;S-CIF ;S-NAME" +
                                     "                                  ;" +
                                     "S-BR;S-POL  ;ENDNO ;S-FRQ;S-TYPE;S-YY;S-MM;AGE;AMOUNT".
        END.
        CREATE COMSEQ.        
        ASSIGN COMSEQ.COM_ORDER = STRING(LC_AGT,"XXX") + STRING(COMFILE.Cur_Code,"99") 
                                + STRING(POLCOM.PIN,"9999999") + STRING(POLCOM.PRODUCT,"XXX")
                                + STRING(POLCOM.POLICY_NO,"9999999") + STRING(SUBFYL.ENDORS_NO,"999999") 
               COMSEQ.COM_REC   = STRING(LC_AGT,"XXX")
                                + "  ;" + STRING(COMFILE.Cur_Code,"99")
                                + "   ;" + STRING(POLCOM.PIN,"9999999")  
                                + ";"  + STRING(LC_NAME,"X(40)")  
                                + ";" + STRING(POLCOM.PRODUCT,"XXX")    
                                + " ;" + STRING(POLCOM.POLICY_NO,"9999999")  
                                + ";" + STRING(SUBFYL.ENDORS_NO,"999999")  
                                + ";" + SUBFYL.PAY_FRQ  
                                + "    ;" + LC_TYPE   
                                + ";" + STRING(YEAR(SUBFYL.Inception),"9999")  
                                + ";" + STRING(MONTH(SUBFYL.Inception),"99")   
                                + "  ;" + STRING(LI_AGE,"99")  
                                + " ;" + STRING(LD_CCAMT,"-999999.99") + ";  ".  
  END.
END.

LC_WORK = "M:\SPRING\COM\COMSEQ." + SUBSTR(STRING(LI_DATE),5,2).
OUTPUT STREAM R-STREAM TO VALUE(LC_WORK). /*{&PATH-NAME}COMSEQ.*/
FOR EACH COMSEQ USE-INDEX COMORDER NO-LOCK :
   PUT STREAM R-STREAM UNFORMATTED 
      COMSEQ.COM_REC + "  " FORMAT "X(120)" + CHR(10).
/*      WITH FRAME CCC DOWN STREAM-IO WIDTH 140 
 *          NO-BOX NO-LABELS USE-TEXT.*/
END.
OUTPUT  STREAM R-STREAM CLOSE.
ASSIGN LC_STATUS = "Successful termination".
DISPLAY LC_STATUS WITH FRAME Main-Dlg.
RUN util\ViewFilD.w (LC_WORK).
OS-COMMAND "M:\IMS\PROC\CBONUS.BAT".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
 /*  IF iIncrementValue = 0 THEN
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


