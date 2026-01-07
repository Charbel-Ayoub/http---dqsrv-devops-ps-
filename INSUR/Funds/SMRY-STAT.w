&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: Insur\Funds\SMRY-STAT.w
  Description: Print Statement of accounts
       Author: J.Roukoz
 
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     YES

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "SMRY-STAT"
&SCOPED-DEFINE REP_DESC     "Statement of accounts"
&SCOPED-DEFINE REP_TABLE    Polcom
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "insur\funds\"
&SCOPED-DEFINE PROG_NAME    "SMRY_STAT.W"
&SCOPED-DEFINE REP_TEMP     ""

DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LL_Stop             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print Btn_Cancel RECT-1 
&Scoped-Define DISPLAYED-OBJECTS Ld_Date LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 Ld_Date 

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
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 74.8 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Ld_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 18.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.8 BY 2.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 1.95 COL 57.8 HELP
          "Generate Report"
     Ld_Date AT ROW 2 COL 9.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Cancel AT ROW 3.71 COL 57.8
     LC_Status AT ROW 6.14 COL 2.2 NO-LABEL
     RECT-1 AT ROW 1.52 COL 3.6
     SPACE(46.59) SKIP(3.90)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print Statements of accounts"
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

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Ld_Date IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print Statements of accounts */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print Statements of accounts */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print Statements of accounts */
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
       ll_stop = TRUE.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Status:SCREEN-VALUE = "Generating report. Please wait..."
          Btn_Cancel:LABEL = "Stop"
          Btn_Print:SENSITIVE = NO.
   Process Events. 
   RUN Generate.
   IF ll_stop THEN ASSIGN LC_Work = "Generated Report stopped: " + {&REP_DESC}.
   ELSE                        
       ASSIGN LC_Status:SCREEN-VALUE = "Done."
              LC_Work = "Generated Report: " + {&REP_DESC}
              Btn_Print:LABEL  = "Reprint".
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:SENSITIVE = YES.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Ld_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ld_Date Main-Dlg
ON LEAVE OF Ld_Date IN FRAME Main-Dlg /* Date */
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

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
Ld_Date = TODAY.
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
  DISPLAY Ld_Date LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print Btn_Cancel RECT-1 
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
DEF VAR Pc_Value  AS CHAR NO-UNDO.
DEF VAR Pl_Cancel AS LOG  NO-UNDO.
DEF VAR LC_file   AS CHAR NO-UNDO.

/*Printing Variables */
DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_report    AS CHAR NO-UNDO.
DEF VAR LC_filter    AS CHAR NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LC_Program   AS CHAR NO-UNDO.

/*LC_file = "c:\ims\SMRY-STAT.txt".
IF Btn_Print:LABEL IN FRAME main-dlg = "Reprint" AND SEARCH (lc_file) <> ? THEN DO:
   RUN util\ViewFilD.w (LC_File).
   RETURN "".
END.

IF SEARCH (lc_file) <> ? THEN OS-DELETE value(lc_file).  */

ASSIGN LC_DocType = "Stat-" + GC_STATION  
       LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
       LC_Report  = "Statement"
       LC_program = "Insur\Reports\Transaction.prl".

/* Call Report Engine Here */
FOR EACH DOCDET   WHERE DOCDET.DocType  BEGINS LC_DocType:
    DELETE DOCDET.
END.             

DO WITH FRAME MAIN-Dlg:
   FOR EACH product WHERE alproduct NO-LOCK,
       EACH polcom  WHERE polcom.rec_type = "1"
                      AND polcom.Status_Code = "I"
                      AND polcom.product = product.product NO-LOCK:
            ASSIGN LC_status:SCREEN-VALUE = polcom.product + "/" + string(polcom.policy_no) + "  (" + polcom.policyname + ")".
            Process Events.
            IF ll_stop THEN do:
               LC_Status:SCREEN-VALUE = "Report Stopped by user...".
               LEAVE.
            END.
            RUN Insur\Funds\Statement2.p (polcom.pol_serno,"S").
   END.
END.

RUN util\R-Print.w (LC_Program,    /* Library Name */
        LC_Report,     /* Report Name */
        lc_report + "...",
        "O",           /* Override Filter */
        LC_Filter,     /* Filter */
        "",            /* Parameters */
        0).            /* #Copies */

/* RUN util\ViewFilD.w (LC_File).*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

