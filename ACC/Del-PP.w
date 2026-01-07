&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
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
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/
{incl\SYSVAR.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRun.i}
&ENDIF

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEF VAR LC_DOCNO AS CHAR NO-UNDO.
DEF VAR MAIN-REC AS RECID NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-2 Btn_OK FI_Refno B_Cancel EDITOR-1 ~
FI_Name FI_Cur FI_AMT 
&Scoped-Define DISPLAYED-OBJECTS FI_Refno EDITOR-1 FI_Name FI_Cur FI_AMT 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE EDITOR-1 AS CHARACTER INITIAL "Attention:                This is a Critical Operation, Deletes Unpaid Partial Payments & Reverses its Accounting Documents." 
     VIEW-AS EDITOR
     SIZE 31.8 BY 6.95
     BGCOLOR 15 FGCOLOR 12 FONT 26 NO-UNDO.

DEFINE VARIABLE FI_AMT AS DECIMAL FORMAT "->>>,>>>,>>9.99":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 20.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE FI_Cur AS CHARACTER FORMAT "X(4)":U 
     LABEL "Amount/FC" 
      VIEW-AS TEXT 
     SIZE 8.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE FI_Name AS CHARACTER FORMAT "X(60)":U 
     LABEL "Name" 
      VIEW-AS TEXT 
     SIZE 51.2 BY .95
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE FI_Refno AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Refer Nbr." 
     VIEW-AS FILL-IN 
     SIZE 17.6 BY 1 NO-UNDO.

DEFINE IMAGE IMAGE-2
     FILENAME "adeicon\advisor":U
     SIZE 30.8 BY 7.05.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Btn_OK AT ROW 1.24 COL 49
     FI_Refno AT ROW 2.29 COL 22.4 COLON-ALIGNED
     B_Cancel AT ROW 2.48 COL 49
     EDITOR-1 AT ROW 6.76 COL 33 NO-LABEL
     FI_Name AT ROW 4.29 COL 11 COLON-ALIGNED
     FI_Cur AT ROW 5.48 COL 11 COLON-ALIGNED
     FI_AMT AT ROW 5.48 COL 19.6 COLON-ALIGNED NO-LABEL
     IMAGE-2 AT ROW 6.71 COL 2.4
     SPACE(33.39) SKIP(0.61)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<Delete Partial Payment>"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON B_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* <Delete Partial Payment> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* OK */
DO:
  IF FI_REFNO <> 0 THEN DO:
    RUN DeletePP.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY. 
    ASSIGN  MAIN-REC = RECID(GLDOCHDR).
    BTN_OK:SENSITIVE = NO.
    RUN REVERSE-DOC.
  END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Frame
ON CHOOSE OF B_Cancel IN FRAME Main-Frame /* Cancel */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FI_Refno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FI_Refno Main-Frame
ON ENTRY OF FI_Refno IN FRAME Main-Frame /* Refer Nbr. */
DO:
  ASSIGN FI_REFNO = 0
         FI_REFNO:SCREEN-VALUE = "0"
         FI_NAME:SCREEN-VALUE  = ""
         FI_CUR:SCREEN-VALUE   = ""
         FI_AMT:SCREEN-VALUE   = ""
         BTN_OK:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FI_Refno Main-Frame
ON LEAVE OF FI_Refno IN FRAME Main-Frame /* Refer Nbr. */
DO:
ASSIGN {&SELF-NAME}.
FIND UNPAID WHERE UNPAID.ReferCode = "PAR#"
             AND  UNPAID.SerialNo  = FI_REFNO NO-ERROR.
IF NOT AVAILABLE UNPAID THEN DO:
   MESSAGE "INVALID ENTRY" VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.              
FIND PERSONS WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   MESSAGE "SOMETHING WRONG NO PERSONS RECORD WAS FOUND FOR PIN:" UNPAID.PIN
       VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.              
FIND CURRENCY WHERE CURRENCY.CUR_CODE = UNPAID.CUR_CODE NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN DO:
   MESSAGE "SOMETHING WRONG NO CURRENCY RECORD WAS FOUND FOR CUR:" UNPAID.CUR_CODE
       VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.              
FIND first CFLOWSTL WHERE CFLOWSTL.ReferCode = "PAR#" 
               AND  CFLOWSTL.SerialNo  = FI_REFNO NO-ERROR.
IF NOT AVAILABLE CFLOWSTL THEN DO:
   MESSAGE "ERROR - Could Not Find CFLOWSTL" VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.              
FIND CFLOWDET WHERE CFLOWDET.CFYear = YEAR(TODAY)
                AND CFLOWDET.CFDocNo = CFLOWSTL.CFDocNo.
IF NOT AVAILABLE CFLOWDET THEN DO:
   MESSAGE "ERROR - Could Not Find CFLOWDET" VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.              
ASSIGN LC_DOCNO = STRING(CFLOWSTL.CFDocNo,"9999999999").
FIND CFLOWTRN WHERE CFLOWTRN.CFYear = YEAR(TODAY)
                AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo.
IF NOT AVAILABLE CFLOWTRN THEN DO:
   MESSAGE "ERROR - Could Not Find CFLOWTRN" VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END. 
FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(YEAR(TODAY))
                AND GLDOCHDR.Station_No  = INT(SUBSTR(LC_DOCNO,1,3))
                AND GLDOCHDR.Doc_No      = INT(SUBSTR(LC_DOCNO,4))  
              NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN DO:
   MESSAGE "NO GLDOCHDR RECORD WAS FOUND FOR " LC_DOCNO.
   RETURN NO-APPLY.
END.
ASSIGN FI_NAME:SCREEN-VALUE =  TRIM(PERSONS.FIRSTNAME) + " " + TRIM(PERSONS.FATHER) + " " + TRIM(PERSONS.FAMILY)
       FI_CUR:SCREEN-VALUE = CURRENCY.Cur_Short
       FI_AMT:SCREEN-VALUE = STRING(UNPAID.TotalFC,"->>,>>>,>>>,>>9.99")
       BTN_OK:SENSITIVE = YES.
APPLY "ENTRY" TO BTN_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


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
  APPLY "ENTRY" TO FI_REFNO.
  WAIT-FOR CHOOSE OF B_Cancel.
  RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeletePP Main-Frame 
PROCEDURE DeletePP :
/*------------------------------------------------------------------------------
  Purpose:delete partial payment record in case if it still unpaid.     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
IF UNPAID.PRM_STATUS = "P" THEN DO:
   MESSAGE "Can't Delete (PAID) Partial Payment" VIEW-AS ALERT-BOX.
   RETURN NO-APPLY.
END.
MESSAGE "Do you really want to delete this Partial Payment?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "" UPDATE choice AS LOGICAL. 
CASE choice: 
   WHEN TRUE THEN /* Yes */ 
    DO: 
      FOR EACH ARRHES WHERE ARRHES.POL_SERNO =  FI_REFNO: 
        DELETE ARRHES.
      END.              
         DELETE UNPAID.
         DELETE CFLOWDET.
         DELETE CFLOWTRN.
         DELETE CFLOWSTL.
    END. 
   WHEN FALSE THEN /* No */ 
    DO: 
        MESSAGE "Deletion canceled." 
              VIEW-AS ALERT-BOX INFORMATION BUTTONS OK. 
       RETURN "ERROR". 
    END. 
END CASE. 
RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame _DEFAULT-ENABLE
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
  DISPLAY FI_Refno EDITOR-1 FI_Name FI_Cur FI_AMT 
      WITH FRAME Main-Frame.
  ENABLE IMAGE-2 Btn_OK FI_Refno B_Cancel EDITOR-1 FI_Name FI_Cur FI_AMT 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REVERSE-DOC Main-Frame 
PROCEDURE REVERSE-DOC :
DEF VAR NEW-DOCNO AS CHAR  NO-UNDO.
DEF VAR LC_WORK   AS CHAR  NO-UNDO.
DEF VAR REV-RECID AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN acc\gl\Doc-Revr.p (MAIN-REC, OUTPUT NEW-DOCNO, OUTPUT REV-RECID).
   LC_Work = RETURN-VALUE.
   IF LC_WORK = "ERROR" THEN DO:
      MESSAGE "DOC REVESE ERROR"
       VIEW-AS ALERT-BOX.
      RETURN NO-APPLY. 
   END. 
   MESSAGE LC_DOCNO + " was Reversed by" SKIP
           "Doc# " + NEW-DOCNO
      VIEW-AS ALERT-BOX INFORMATION.
END.
MESSAGE "Normal End Of Job" VIEW-AS ALERT-BOX.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


