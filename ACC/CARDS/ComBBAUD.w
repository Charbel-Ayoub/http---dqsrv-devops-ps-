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
DEF VAR LL_HALTED   AS LOG NO-UNDO.
DEF VAR LC_PROGRAM AS CHAR NO-UNDO.
DEF VAR LC_WORK  AS CHAR NO-UNDO.
DEF VAR LC_TYPE  AS CHAR NO-UNDO.
DEF VAR LC_AGT   AS CHAR NO-UNDO.
DEF VAR LI_DATE  AS INT  NO-UNDO.
DEF VAR LI_CTR   AS INT  NO-UNDO INIT 0.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COLLECTOR

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define QUERY-STRING-Main-Dlg FOR EACH COLLECTOR SHARE-LOCK
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH COLLECTOR SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg COLLECTOR
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg COLLECTOR


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print Btn_Cancel CB_BANK 
&Scoped-Define DISPLAYED-OBJECTS LC_Status LC_DATED CB_BANK 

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

DEFINE VARIABLE CB_BANK AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "BankID" 
     DROP-DOWN-LIST
     SIZE 16 BY 1
     BGCOLOR 14 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_DATED AS CHARACTER FORMAT "x(8)" 
     LABEL "For" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1.1
     BGCOLOR 15 FGCOLOR 1 FONT 10 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Extract Button to Start Extracting Commissions For ???" 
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
     LC_DATED AT ROW 3.24 COL 35.8 COLON-ALIGNED AUTO-RETURN 
     CB_BANK AT ROW 3.38 COL 4 COLON-ALIGNED NO-LABEL
     SPACE(72.19) SKIP(4.34)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Extract Bank Charges"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_DATED IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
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
ON END-ERROR OF FRAME Main-Dlg /* Extract Bank Charges */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Extract Bank Charges */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Extract Bank Charges */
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
   ASSIGN LC_STATUS = "Press the Extract Button to Start Extracting Commissions".
   DISPLAY LC_STATUS WITH FRAME Main-Dlg.
   RUN ExtractFile.
   ASSIGN LC_STATUS = "Processing Done.........".
   DISPLAY LC_STATUS WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_BANK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_BANK Main-Dlg
ON VALUE-CHANGED OF CB_BANK IN FRAME Main-Dlg
DO:
ASSIGN {&self-name}.
ASSIGN LC_STATUS = "Press the Extract Button to Start Extracting Commissions for ".
  CASE CB_BANK:
     when "BBA" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "BBAC"
                             LC_AGT    = "D061".
                END.   
     when "AUD"  THEN DO: ASSIGN LC_STATUS = LC_STATUS + "AUDI"
                             LC_AGT    = "D060".
                END.   
     when "ALD"  THEN DO: ASSIGN LC_STATUS = LC_STATUS + "ALLIED"
                             LC_AGT    = "D057".
                END.             
     when "ABN"  THEN DO: ASSIGN LC_STATUS = LC_STATUS + "ABN AMRO"
                             LC_AGT    = "D054".
                END.   
     when "BRB"  THEN DO: ASSIGN LC_STATUS = LC_STATUS + "BRB"
                             LC_AGT    = "D056".
                END.   
     WHEN "CRB" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "CRB"
                             LC_AGT = "D055".
     END.
/* Added by Patricia on 14/07/2005        Start */ 
     WHEN  "FNB" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "FNB"
                                 LC_AGT    = "K004".
                END.
    WHEN  "BOB" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "BOB"
                                LC_AGT    = "K002".
                END.
 /* Added by Patricia on 14/07/2005        End */ 

      WHEN  "LGB" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "LGB"
                                  LC_AGT    = "K006".
                 END.
      WHEN  "LSB" THEN DO: ASSIGN LC_STATUS = LC_STATUS + "LSB"
                                  LC_AGT    = "K005".
                 END.
     OTHERWISE  DO:
         MESSAGE "Program Not Yet Implemented!" SKIP(1)
                 "Call DataQuest"
           VIEW-AS ALERT-BOX INFORMATION.
           RETURN.
     END.
  END CASE.
DISPLAY LC_STATUS WITH FRAME Main-Dlg.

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
   FOR EACH CCARDSP WHERE ENTRY(1,CCARDSP.OtherData) <> "000" no-lock:
       CB_BANK:LIST-ITEMS = CB_BANK:LIST-ITEMS + "," + CC_ID.
       LC_Work = LC_Work + "," + CC_ID.
   END.
   ASSIGN LC_Work = SUBSTR(LC_Work,2)
          CB_BANK:LIST-ITEMS = LC_Work.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY LC_Status LC_DATED CB_BANK 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print Btn_Cancel CB_BANK 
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
DO WITH FRAME Main-Dlg:
def var lc_date as char no-undo.
FIND LAST COMBRD NO-LOCK.
LI_DATE = COMBRD.BRDDATE.
LC_DATED = SUBSTR(STRING(LI_DATE),5,2) + "/" + SUBSTR(STRING(LI_DATE),1,4).
LC_DATE = SUBSTR(STRING(LI_DATE),1,4) + SUBSTR(STRING(LI_DATE),5,2).
DISPLAY {&LIST-1} WITH FRAME MAIN-Dlg.
ASSIGN LC_STATUS = "System is working do not disturb.........".
DISPLAY LC_STATUS WITH FRAME Main-Dlg.
case CB_BANK:
   when "BBA" then LC_Program = "acc\cards\sna\BBACOM.P".
   when "AUD" then LC_Program = "acc\cards\sna\AUDCOM.P".
   when "ALD" then LC_Program = "acc\cards\sna\ALDCOM.P".
   when "BRB" then LC_Program = "acc\cards\sna\BRBCOM.P".
   when "CRB" then LC_Program = "acc\cards\sna\CRBCOM.P".
   when "ABN" then LC_Program = "acc\cards\sna\ABNCOM.P".
   WHEN "FNB" THEN LC_Program = "acc\cards\sna\FNBCOM.P".
   WHEN "BOB" THEN LC_Program = "acc\cards\sna\BOBCOM.P".
   WHEN "LGB" THEN LC_Program = "acc\cards\sna\LGBCOM.P".
   WHEN "LSB" THEN LC_Program = "acc\cards\sna\LSBCOM.P".


END CASE.   
 
SESSION:SET-WAIT-STATE("GENERAL").
RUN VALUE(LC_Program) (LC_DATE, LC_AGT).
IF CB_BANK = "FNB"  THEN DO:
    LC_AGT = "D058".
    LC_Program = "acc\cards\sna\FNBCOM.P".
    RUN VALUE(LC_Program) (LC_DATE, LC_AGT).
END.
SESSION:SET-WAIT-STATE("").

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

