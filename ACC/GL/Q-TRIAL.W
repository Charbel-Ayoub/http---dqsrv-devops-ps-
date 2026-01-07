&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\gl\q-trial.w
 Description: Trial Balance Report
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LC_LCY      AS CHAR NO-UNDO.
DEF VAR LC_CCY      AS CHAR NO-UNDO.
DEF VAR LC_Fiscal   AS CHAR NO-UNDO.
DEF VAR LI_Month    AS INT  NO-UNDO.
DEF VAR LD_MinDate  AS DATE NO-UNDO.
DEF VAR LC_Filename AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Date LC_CY LI_Level LL_PrntAll Bn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Date LC_CY LI_Level LL_PrntAll 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Date LC_CY LI_Level LL_PrntAll 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "Print &Trial" 
     SIZE 14 BY 1.24 TOOLTIP "Start Printing"
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel" 
     SIZE 14 BY 1.24 TOOLTIP "Cancel"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Trial Balance at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER FORMAT "9":U INITIAL 5 
     LABEL "Level" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CY AS CHARACTER INITIAL "LC" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local C/y", "LC",
"Control C/y", "CC"
     SIZE 27.8 BY 1.81 TOOLTIP "Select Currency"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrntAll AS LOGICAL INITIAL no 
     LABEL "Print Zero Balance Accounts" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.2 BY 1 TOOLTIP "Activate to Print 0 Balance a/cs"
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LD_Date AT ROW 2.14 COL 17.4 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LC_CY AT ROW 2.14 COL 60 HELP
          "Select Currency of Trial" NO-LABEL
     LI_Level AT ROW 3.38 COL 17.4 COLON-ALIGNED HELP
          "Select Level (0 to 5)" DEBLANK  AUTO-RETURN 
     LL_PrntAll AT ROW 4.62 COL 19.4 HELP
          "Do you want to print Zero Balance Ledgers"
     Bn_Print AT ROW 7.19 COL 29.8 HELP
          "Print Trial Balance"
     Btn_Cancel AT ROW 7.19 COL 44.4
     "Currency:" VIEW-AS TEXT
          SIZE 11 BY .71 AT ROW 2.14 COL 48.8
     SPACE(29.19) SKIP(6.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Trial Balance"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR RADIO-SET LC_CY IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Level IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrntAll IN FRAME MAIN-FRAME
   2                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print Trial */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN acc\gl\r-Trial.p (LI_Month, LC_Fiscal, LC_CY, LI_Level, LL_PrntAll,
                         OUTPUT LC_Filename).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFile.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
RUN lib\GetCYDes.p (Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN LC_CCY = ENTRY(1,LC_Work).
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_LCY = ENTRY(1,LC_Work).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LL_Work = LC_CY:REPLACE(LC_LCY, "LC", "Local C/y")
          LL_Work = LC_CY:REPLACE(LC_CCY, "CC", "Control C/y")
          LD_Date = TODAY.
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LD_Date LC_CY LI_Level LL_PrntAll 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_Date LC_CY LI_Level LL_PrntAll Bn_Print Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST LEDGER NO-LOCK NO-ERROR.
   ASSIGN LD_MinDate = DATE(1,1, INTEGER(LEDGER.Fiscal_Year)).
   IF LD_Date = ? THEN DO:
      RUN ErrorMsg ("Trial Balance Date is Missing!").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   IF LD_Date > TODAY OR
      LD_Date < LD_MinDate THEN DO:
      RUN ErrorMsg ("Invalid Date - Range: " + STRING(LD_MinDate,"99/99/9999") +
                      " - Today.").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   IF LI_Level > 5 THEN DO:
      RUN ErrorMsg ("Invalid Level - Range: 0 to 5.").
      APPLY "ENTRY" TO LI_Level.
      RETURN "ERROR".
   END.
   ASSIGN LC_Fiscal = STRING(YEAR(LD_DATE),"9999")
          LI_Month  = MONTH(LD_Date)
          LI_Month  = (IF LI_Month = MONTH(TODAY) AND
                          YEAR(LD_Date) = YEAR(TODAY) THEN 0 ELSE LI_Month).
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


