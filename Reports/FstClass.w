&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\FstClass.w
         
  Description: Calculates the number of 1st Class insureds for group and individuals. 
               
       Author: Wassim EL-DEEK
 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "FstClass.txt"
&SCOPED-DEFINE REP_DESC     "1st Class Insureds"
&SCOPED-DEFINE REP_TABLE    polcom
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Reports\"
&SCOPED-DEFINE PROG_NAME    "FstClass"
&SCOPED-DEFINE REP_TEMP     ""



{incl\ExcelDef.i}
{INCL\MAKEREP.I}

/* Local Variable Definitions ---          */

DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LC_INDNUMB          AS INT          NO-UNDO.
DEF VAR LC_GRPNUMB          AS INT          NO-UNDO.
DEF VAR TheLim              AS INT          NO-UNDO INIT 40.
DEF VAR I                   AS INT          NO-UNDO INIT 0.
DEF VAR J                   AS INT          NO-UNDO INIT 0.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC-STATUS LC-DESC Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC-STATUS LC-DESC 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 17 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Calculate" 
     SIZE 17 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC-DESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC-STATUS AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 41 BY .95
     BGCOLOR 7 FGCOLOR 14 FONT 6 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64 BY 3.67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC-STATUS AT ROW 1.95 COL 2 COLON-ALIGNED NO-LABEL
     LC-DESC AT ROW 3.33 COL 1.6 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 1.95 COL 48 HELP
          "Generate Report"
     Btn_Cancel AT ROW 3.38 COL 48
     RECT-3 AT ROW 1.19 COL 2.4
     SPACE(0.99) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "1st Class Insureds"
         CANCEL-BUTTON Btn_Cancel.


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
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* 1st Class Insureds */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* 1st Class Insureds */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* 1st Class Insureds */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Calculate */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN I = 0
          J = 0.  
    
   RUN Generate.
   ASSIGN LC-STATUS:SCREEN-VALUE = "Done.".
   ASSIGN LC_Work = "Calculation Done" + {&Rep_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "ReCalculate...".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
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
   
 
   
   {incl\ExclProc.i}
   
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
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
  DISPLAY LC-STATUS LC-DESC 
      WITH FRAME Main-Dlg.
  ENABLE LC-STATUS LC-DESC Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-DLG:
    ASSIGN LC-STATUS:SCREEN-VALUE = "Calculating...Pls. Wait.".
    
    FOR EACH PRODUCT WHERE PRODUCT.CATEGORY = "H" AND PRODUCT.GROUP_POL = FALSE NO-LOCK,
        EACH POLCOM WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT AND POLCOM.REC_TYPE = "1"
                        AND POLCOM.STATUS_CODE = "I" NO-LOCK,
        EACH MSMADEP WHERE MSMADEP.PRODUCT = PRODUCT.PRODUCT AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO
                        AND SUBSTRING(MSMADEP.IP_Class,2,1) <= "1" NO-LOCK:
        
        ASSIGN I = I + 1.
        RUN SET_PROGRESSBAR.
    END.
    
    
    FOR EACH PRODUCT WHERE PRODUCT.CATEGORY = "H" AND PRODUCT.GROUP_POL = TRUE NO-LOCK,
    EACH POLCOM WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT AND POLCOM.REC_TYPE = "1"
                    AND POLCOM.STATUS_CODE = "I" NO-LOCK,
    EACH MSMADEP WHERE MSMADEP.PRODUCT = "_GR" AND MSMADEP.POLICY_NO = POLCOM.PROPOSAL
                    AND SUBSTRING(MSMADEP.IP_Class,1,1) <= "1" NO-LOCK:
    
        ASSIGN J = J + 1.
        RUN SET_PROGRESSBAR.
    END.
    
    ASSIGN LC_INDNUMB = I
           LC_GRPNUMB = J. 
     
    MESSAGE "1st Class Individual Insured No.: " LC_INDNUMB SKIP
            "1st Class Group Insured No.: " LC_GRPNUMB .
    
   RETURN "". 
   
      
  APPLY "CHOOSE" TO Btn_Cancel.
   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_ProgressBar Main-Dlg 
PROCEDURE Set_ProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   IF LENGTH(LC-DESC) >= TheLim THEN DO:
        ASSIGN LC-DESC = "".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG. 
   END.
   ELSE DO:
        ASSIGN LC-DESC = LC-DESC + ">".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG.
   END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

                      
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


