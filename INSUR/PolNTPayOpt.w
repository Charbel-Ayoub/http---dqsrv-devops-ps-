&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\EditBenf.w
Description: Edit Beneficiary String
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PI_POLSERNO AS INT NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
    DEF VAR PI_POLSERNO   AS INT   NO-UNDO.
    ASSIGN Pi_POLSERNO = 182. 
    FIND POLCOM WHERE POLCOM.Pol_SerNo = 182 NO-ERROR.
&ENDIF



/* Local Variable Definitions ---------                                 */
DEF VAR LC_OldValue     AS CHAR NO-UNDO.
DEF VAR LC_NonPay       AS CHAR NO-UNDO.
DEF VAR LL_Cancel       AS LOG  NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_OldNonPayOpt AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RD_NonPayOpt B_DONE B_Cancel RECT-81 RECT-82 
&Scoped-Define DISPLAYED-OBJECTS RD_NonPayOpt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_DONE AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE RD_NonPayOpt AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Automatic Premium Loan(full cover)", "A":U,
"Extended Death Term Cover", "B":U,
"Pure Extented Investment", "C":U
     SIZE 39.2 BY 3.24
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47 BY 4.24.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47 BY 1.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     RD_NonPayOpt AT ROW 2.29 COL 7.4 NO-LABEL
     B_DONE AT ROW 6.38 COL 11 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 6.38 COL 30 HELP
          "Abort Update & Exit"
     RECT-81 AT ROW 1.76 COL 3.6
     RECT-82 AT ROW 6.19 COL 3.6
     "Non Payment Option" VIEW-AS TEXT
          SIZE 21.4 BY .67 AT ROW 1.43 COL 5.8
          FGCOLOR 12 FONT 4
     SPACE(26.39) SKIP(6.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Change Non Payment Option":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Change Non Payment Option */
DO:
  /*
  ASSIGN PC_Value  = LC_Value:SCREEN-VALUE.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value SKIP
           PL_Cancel.
  &ENDIF */
   RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Dlg
ON CHOOSE OF B_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
    /* Cancel all changes and close */
    APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE Main-Dlg
ON CHOOSE OF B_DONE IN FRAME Main-Dlg /* OK */
DO:
    ASSIGN LL_Cancel = NO
           LL_Work   = NO.
    MESSAGE "Are You Sure You Want To Proceed With The Changes?" 
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    
    DO TRANSACTION: /* Updating */
        /* Open the current record for writing */
        FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE SMAALP THEN DO:
            MESSAGE "Record Not Available".
            RETURN NO-APPLY.
        END.
        ASSIGN RD_NonPayOpt.
        /* Check if the value is actually changed */
        IF RD_NonPayOpt <> LC_OldNonPayOpt THEN DO:
            IF INDEX(SMAALP.Ret_Reason,"Non-Payment") > 0 THEN DO:
                ASSIGN SMAALP.Ret_Reason = DQ-SETENTRY("Non-Payment",SMAALP.Ret_Reason,RD_NonPayOpt,"=|").
            END.
            ELSE DO:
                ASSIGN SMAALP.Ret_Reason = SMAALP.Ret_Reason + "|Non-Payment=" + RD_NonPayOpt + "|".
            END.
        END.
        ELSE MESSAGE "No Changes Where Done!"
                     VIEW-AS ALERT-BOX INFORMATION.
    END.

    APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RD_NonPayOpt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RD_NonPayOpt Main-Dlg
ON VALUE-CHANGED OF RD_NonPayOpt IN FRAME Main-Dlg
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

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
    RUN Init_Values.
    RUN enable_UI.
    WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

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
  DISPLAY RD_NonPayOpt 
      WITH FRAME Main-Dlg.
  ENABLE RD_NonPayOpt B_DONE B_Cancel RECT-81 RECT-82 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_NonPay Main-Dlg 
PROCEDURE Fill_NonPay :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
    DEF VAR LI_I        AS INT      NO-UNDO.
    DEF VAR LC_Found    AS CHAR     NO-UNDO.

    ASSIGN LC_NonPay = DQ-LOOKUP("Non-Payment",SMAALP.Ret_reason,"","=|").
    IF LC_NonPay = "" THEN ASSIGN LC_NonPay = "A".

    ASSIGN LC_OldNonPayOpt           = LC_NonPay
           RD_NonPayOpt:SCREEN-VALUE = LC_NonPay
           RD_NonPayOpt.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init_Values Main-Dlg 
PROCEDURE Init_Values :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
    IF PI_PolSerNo <> 0 THEN DO:
        FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
        IF NOT AVAIL POLCOM THEN DO:
            MESSAGE "POLCOM Not Found".
            RETURN  "ERROR".
        END.

        FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
        IF NOT AVAIL SMAALP THEN do:
            MESSAGE "SMAALP Not Found".
            RETURN  "ERROR".
        END.
        RUN Fill_NonPay.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

