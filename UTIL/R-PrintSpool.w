&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: util\R-Print.w
  Description: Report Builder Print Interface
       Author: E. Irani
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     no
&IF DEFINED(UIB_is_Running) NE 0 &THEN
  {incl\UIBisRUN.i}
  DEF VAR PC_Library      AS CHAR NO-UNDO INIT "DEV\ELIE-I\REPORTS.PRL".
  DEF VAR PC_RepName      AS CHAR NO-UNDO INIT "RuntimeMessages".
  DEF VAR PC_RepDesc      AS CHAR NO-UNDO INIT "Runtime Messages".
  DEF VAR PC_FilterType   AS CHAR NO-UNDO INIT "O".
  DEF VAR PC_Filter       AS CHAR NO-UNDO INIT "".
  DEF VAR PC_Parameters   AS CHAR NO-UNDO INIT "Subtitle = ".
  DEF VAR PI_NBCOPIES     AS INT  NO-UNDO INIT 0.
&ELSE
  DEF INPUT PARAMETER PC_Library      AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PC_RepName      AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PC_RepDesc      AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PC_FilterType   AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PC_Filter       AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PC_Parameters   AS CHAR NO-UNDO.
  DEF INPUT PARAMETER PI_NBCOPIES     AS INT  NO-UNDO.
 &IF "{&MENU_RUN}" = "yes" &THEN
  {incl\process.i}
 &ENDIF
&ENDIF

/* Local Variable Definitions ---                                  */
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LC_PrinterList      AS CHAR NO-UNDO.
DEF VAR LC_PortList         AS CHAR NO-UNDO.
DEFINE VARIABLE Ll_Printer AS LOGICAL    NO-UNDO.
DEFINE VARIABLE Ll_Spool AS LOGICAL    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_AddSpool cboPrinters optDestination ~
Btn_EmptySpool Btn_PrintSpool optPrintRange txtCopies LI_ToPage LI_FromPage ~
Btn_Print Btn_Cancel LC_Status 
&Scoped-Define DISPLAYED-OBJECTS cboPrinters optDestination txtWhere ~
optPrintRange txtCopies LI_ToPage LI_FromPage LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LI_ToPage LI_FromPage 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Status 
       MENU-ITEM m_Print        LABEL "Print"         
       MENU-ITEM m_Cancel       LABEL "Cancel"        .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_AddSpool 
     LABEL "Add To Spool" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_EmptySpool 
     LABEL "Empty Spool" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_PDF 
     LABEL "Print to PD&F" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "&Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_PrintSpool 
     LABEL "Print Spool" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE cboPrinters AS CHARACTER FORMAT "X(256)":U 
     LABEL "Na&me" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 51 BY 1 TOOLTIP "Select Printer"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER INITIAL "Press the Print button to start generating the report." 
     VIEW-AS EDITOR
     SIZE 79.2 BY 1.14
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_FromPage AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "-   From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_ToPage AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE txtCopies AS INTEGER FORMAT ">>9":U INITIAL 1 
     LABEL "&nbr." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1 TOOLTIP "How many Copies?"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE txtWhere AS CHARACTER FORMAT "X(256)":U 
     LABEL "Where" 
     VIEW-AS FILL-IN 
     SIZE 51 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE optDestination AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Sc&reen", 1,
"Prin&ter", 2
     SIZE 13.4 BY 2.57 TOOLTIP "Preview before Printing?" NO-UNDO.

DEFINE VARIABLE optPrintRange AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&All", 1,
"Pa&ges", 2
     SIZE 10 BY 1.95 TOOLTIP "Select Print Range" NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62 BY 2.86.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62 BY 3.57.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.4 BY 3.57.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 2.86.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.2 BY 8.33.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_AddSpool AT ROW 1.81 COL 83.6 HELP
          "Generate Report"
     cboPrinters AT ROW 1.95 COL 9 COLON-ALIGNED
     optDestination AT ROW 2.19 COL 67 NO-LABEL
     Btn_EmptySpool AT ROW 3.1 COL 83.6 HELP
          "Generate Report"
     txtWhere AT ROW 3.38 COL 9 COLON-ALIGNED
     Btn_PDF AT ROW 4.43 COL 83.6 HELP
          "Generate Report"
     Btn_PrintSpool AT ROW 5.81 COL 83.4
     optPrintRange AT ROW 5.86 COL 8 NO-LABEL
     txtCopies AT ROW 6.67 COL 70 COLON-ALIGNED
     LI_ToPage AT ROW 6.76 COL 45.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_FromPage AT ROW 6.81 COL 25.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_Print AT ROW 7.1 COL 83.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 8.38 COL 83.4
     LC_Status AT ROW 8.52 COL 2 NO-LABEL
     RECT-13 AT ROW 1.48 COL 64.4
     RECT-1 AT ROW 5.38 COL 2
     RECT-14 AT ROW 5.38 COL 64.4
     RECT-12 AT ROW 1.48 COL 2
     RECT-15 AT ROW 1.43 COL 81.8
     "Copies" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 5.14 COL 65.6
     "Print Range" VIEW-AS TEXT
          SIZE 12 BY .62 AT ROW 5.14 COL 4
     "Printer" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 1.24 COL 4
     "Destination" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 1.24 COL 66
     SPACE(23.99) SKIP(8.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Print"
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

/* SETTINGS FOR BUTTON Btn_PDF IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Btn_PDF:HIDDEN IN FRAME Main-Dlg           = TRUE.

ASSIGN 
       LC_Status:POPUP-MENU IN FRAME Main-Dlg       = MENU POPUP-MENU-LC_Status:HANDLE
       LC_Status:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LI_FromPage IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_ToPage IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN txtWhere IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Print */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Print */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Print */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_AddSpool
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AddSpool Main-Dlg
ON CHOOSE OF Btn_AddSpool IN FRAME Main-Dlg /* Add To Spool */
DO:
   RUN ValidateForm.
   ASSIGN Ll_Printer = NO
          Ll_Spool   = YES.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Status:SCREEN-VALUE = "Generating report. Please wait...".
   IF GL_Network THEN DO:
      RUN Generate.
   END.
   ELSE DO:
      MESSAGE "Non Network Based Session Cannot Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN LC_Status:SCREEN-VALUE = "Done."
          LC_Work = "Generated Report: " + REPLACE(PC_RepDesc, ",", " ")
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   APPLY "CHOOSE" TO BTN_CANCEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_EmptySpool
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_EmptySpool Main-Dlg
ON CHOOSE OF Btn_EmptySpool IN FRAME Main-Dlg /* Empty Spool */
DO:
    FOR EACH RBREPORT WHERE (RBREPORT.RB-TAG = GC_STATION):
        DELETE RBREPORT.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PDF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PDF Main-Dlg
ON CHOOSE OF Btn_PDF IN FRAME Main-Dlg /* Print to PDF */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Status:SCREEN-VALUE = "Generating report. Please wait...".
   IF GL_Network THEN DO:
      RUN Generate.
   END.
   ELSE DO:
      MESSAGE "Non Network Based Session Cannot Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN LC_Status:SCREEN-VALUE = "Done."
          LC_Work = "Generated Report: " + REPLACE(PC_RepDesc, ",", " ")
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   APPLY "CHOOSE" TO BTN_CANCEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   ASSIGN Ll_Printer = YES
          Ll_Spool   = NO.
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Status:SCREEN-VALUE = "Generating report. Please wait...".
   IF GL_Network THEN DO:
      RUN Generate.
   END.
   ELSE DO:
      MESSAGE "Non Network Based Session Cannot Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN LC_Status:SCREEN-VALUE = "Done."
          LC_Work = "Generated Report: " + REPLACE(PC_RepDesc, ",", " ")
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   APPLY "CHOOSE" TO BTN_CANCEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_PrintSpool
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_PrintSpool Main-Dlg
ON CHOOSE OF Btn_PrintSpool IN FRAME Main-Dlg /* Print Spool */
DO:
   RUN ValidateForm.
   ASSIGN Ll_Printer = YES
          Ll_Spool   = YES.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Status:SCREEN-VALUE = "Generating report. Please wait...".
   IF GL_Network THEN DO:
      RUN Generate.
   END.
   ELSE DO:
      MESSAGE "Non Network Based Session Cannot Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN LC_Status:SCREEN-VALUE = "Done."
          LC_Work = "Generated Report: " + REPLACE(PC_RepDesc, ",", " ")
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   APPLY "CHOOSE" TO BTN_CANCEL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cboPrinters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cboPrinters Main-Dlg
ON VALUE-CHANGED OF cboPrinters IN FRAME Main-Dlg /* Name */
DO:
    txtWhere:screen-value = ENTRY (LOOKUP (cboPrinters:Screen-Value, LC_PrinterList), LC_PortList).
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FromPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPage Main-Dlg
ON LEAVE OF LI_FromPage IN FRAME Main-Dlg /* -   From */
DO:
    IF LI_FromPage:screen-value <> "" THEN DO:
        optPrintRange:screen-value = "2".
        IF INTEGER (LI_ToPage:screen-value) < INTEGER (LI_FromPage:screen-value) THEN
            LI_ToPage:screen-value = LI_FromPage:screen-value.
    END.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ToPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPage Main-Dlg
ON LEAVE OF LI_ToPage IN FRAME Main-Dlg /* To */
DO:
    IF INTEGER (LI_ToPage:screen-value) < INTEGER (LI_FromPage:screen-value) THEN
       LI_ToPage:screen-value = LI_FromPage:screen-value.
    ELSE 
       IF INTEGER (LI_FromPage:screen-value) = 0 THEN DO:
          ASSIGN LI_FromPage:screen-value = "1"
                 optPrintRange:screen-value = "2".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Cancel Main-Dlg
ON CHOOSE OF MENU-ITEM m_Cancel /* Cancel */
DO:
   IF Btn_Cancel:SENSITIVE IN FRAME Main-Dlg THEN
      APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print Main-Dlg
ON CHOOSE OF MENU-ITEM m_Print /* Print */
DO:
   IF Btn_Print:SENSITIVE IN FRAME Main-Dlg THEN
      APPLY "CHOOSE" TO Btn_Print.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME optPrintRange
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL optPrintRange Main-Dlg
ON VALUE-CHANGED OF optPrintRange IN FRAME Main-Dlg
DO:
    IF optPrintRange:screen-value = "1" THEN
        ASSIGN LI_FromPage:screen-value = ""
               LI_ToPage:screen-value = "".
    ELSE
        ASSIGN LI_FromPage:screen-value = "1"
               LI_ToPage:screen-value = "1".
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
   RUN INIT.
   RUN enable_UI.
   RUN PostInit.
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
  DISPLAY cboPrinters optDestination txtWhere optPrintRange txtCopies LI_ToPage 
          LI_FromPage LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Btn_AddSpool cboPrinters optDestination Btn_EmptySpool Btn_PrintSpool 
         optPrintRange txtCopies LI_ToPage LI_FromPage Btn_Print Btn_Cancel 
         LC_Status 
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
DEF VAR LC_Printer      AS CHAR NO-UNDO.
DEF VAR LC_PRINTDEST    AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LI_From         AS INT  NO-UNDO.
DEF VAR LI_To           AS INT  NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.

/*Claudia
    The Ll_Spool and the Ll_Printer have been added in order to know if it's a spool or not i.e. if we will
    add the policies in a queue and then print them all out....i.e L_Spool = true and L_Printer = true.
    if not one can print a policy not in a queue and still keep the queue for later.
*/


DO WITH FRAME MAIN-DLG:
    /* Set the report parameters: */
    ASSIGN LI_From = 1
           LI_To = 999999
           LC_PrintDest = IF (optDestination = 1 AND NOT(Ll_Spool)) THEN "D" ELSE ""
           LC_Printer = cboPrinters  /* use "?" to let the user select or "" to use the default printer */
           LI_Copies = txtCopies.
    IF optPrintRange = 2 THEN
       ASSIGN LI_From = LI_FromPage
              LI_To   = LI_ToPage.
    
    /* Call the report engine routine: */


    RUN REPORTS\R-PrintSpool.p (PC_Library, PC_RepName, 
                           PC_FilterType, PC_Filter, 
                           LC_Printer,
                           PC_Parameters, 
                           PC_RepDesc, 
                           LC_PrintDest, 
                           LI_Copies, 
                           LI_From, LI_To,
                           Ll_Printer,Ll_Spool).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init Main-Dlg 
PROCEDURE Init :
/*------------------------------------------------------------------------------
  Purpose:     Initialises the environment.
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Printer          AS CHAR NO-UNDO.
DEF VAR LC_Port             AS CHAR NO-UNDO.
DEF VAR LI_PrinterCount     AS INT  NO-UNDO.
DEF VAR I                   AS INT  NO-UNDO.
DEF VAR LL_Success          AS LOG  NO-UNDO.

DO WITH FRAME MAIN-DLG:
    ASSIGN FRAME MAIN-DLG:TITLE = "Print " + PC_RepDesc
           cboPrinters:list-items = " ".
    RUN aderb\_prlist.p (OUTPUT LC_PrinterList, OUTPUT LC_PortList, OUTPUT LI_PrinterCount).
    REPEAT I = 1 TO LI_PrinterCount:
        ASSIGN LC_Printer = ENTRY (I, LC_PrinterList)
               LC_Port = ENTRY (I, LC_PortList)
               cboPrinters:LIST-ITEMS = STRING(cboPrinters:LIST-ITEMS) +
                                        LC_Printer +
                                        (IF I=LI_PrinterCount THEN "" ELSE ",").
    END.
    
    /* Get default printer: */
    RUN aderb\_prdef.p (OUTPUT LC_Printer, OUTPUT LC_Port, OUTPUT LL_Success).
    IF LL_Success THEN DO:
        ASSIGN cboPrinters:screen-value = LC_Printer
               txtWhere:screen-value = LC_Port
               cboPrinters 
               txtWhere.
    END.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PostInit Main-Dlg 
PROCEDURE PostInit :
/*------------------------------------------------------------------------------
  Purpose:     Do initialisation after the UI has been enabled
  Parameters:  <none>
  Notes:       by Elie R. Irani
------------------------------------------------------------------------------*/
  /* Initialise the copies field */
  IF PI_NBCOPIES <> 0 THEN DO WITH FRAME MAIN-DLG:
      ASSIGN txtCopies:screen-value = STRING (PI_NBCOPIES)
             txtCopies:sensitive = no.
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
    /* Validation code goes here... If an error is encountered RETURN "ERROR" */
    /* Assign all widgets on the form */
    ASSIGN
        cboPrinters
        txtWhere
        LI_FromPage
        LI_ToPage
        txtCopies
        optPrintRange
        optDestination.
    IF txtCopies < 1 THEN
       ASSIGN TxtCopies = 1
              TxtCopies:SCREEN-VALUE = "1".
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

