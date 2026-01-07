&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME DIALOG-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS DIALOG-1 
/*------------------------------------------------------------------------
         File: util\reports.w
  Description: Repoting from Report Builder
   Input Par.: PC_REPLIB
  Output Par.: <none>
       Author: 
      Created: 05/10/1995
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    DEF VAR PC_REPLIB AS CHAR INIT ""      NO-UNDO.
&ELSE
    DEF INPUT PARAMETER PC_REPLIB AS CHAR  NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR R-Library AS CHAR       NO-UNDO.

ASSIGN R-Library = "reports\" + PC_REPLIB.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DIALOG-1

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS R-Report RS-Printer F-NumberCopies R-PageBeg ~
R-PageEnd B-Output R-OutputFile E-Filter R-Include B-Memo R-Memo T-Batch ~
T-Status R-Run Exit Btn_Help 
&Scoped-Define DISPLAYED-OBJECTS R-Report RS-Printer F-NumberCopies ~
R-PageBeg R-PageEnd R-OutputFile E-Filter R-Include R-Memo T-Batch T-Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B-Memo 
     IMAGE-UP FILE "icons/bfile3-u":U
     IMAGE-DOWN FILE "icons/bfile3-d":U
     IMAGE-INSENSITIVE FILE "icons/bfile3-h":U NO-FOCUS
     LABEL "Files ...":L 
     SIZE 8.2 BY 2 TOOLTIP "Browse..."
     BGCOLOR 8 .

DEFINE BUTTON B-Output 
     IMAGE-UP FILE "icons/bfile3-u":U
     IMAGE-DOWN FILE "icons/bfile3-d":U
     IMAGE-INSENSITIVE FILE "icons/bfile3-h":U NO-FOCUS
     LABEL "Files ...":L 
     SIZE 8.2 BY 2.14 TOOLTIP "Browse..."
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help"
     BGCOLOR 8 .

DEFINE BUTTON Exit AUTO-GO 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38 TOOLTIP "Cancel".

DEFINE BUTTON R-Run 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38 TOOLTIP "Run report".

DEFINE VARIABLE R-Report AS CHARACTER FORMAT "X(256)":U 
     LABEL "Report Name" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "","" 
     SIZE 90.8 BY 1
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE E-Filter AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 70.2 BY 3.14
     FGCOLOR 1 .

DEFINE VARIABLE F-NumberCopies AS INTEGER FORMAT ">>,>>>":U INITIAL 0 
     LABEL "Nbr Copies" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1
     FGCOLOR 1 .

DEFINE VARIABLE R-Memo AS CHARACTER FORMAT "X(256)":U 
     LABEL "Memo File" 
     VIEW-AS FILL-IN 
     SIZE 61.4 BY 1
     FGCOLOR 1 .

DEFINE VARIABLE R-OutputFile AS CHARACTER FORMAT "X(256)":U 
     LABEL "Output File" 
     VIEW-AS FILL-IN 
     SIZE 60.2 BY 1.05
     FGCOLOR 1 .

DEFINE VARIABLE R-PageBeg AS INTEGER FORMAT ">>,>>>":U INITIAL 0 
     LABEL "Page From" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1
     FGCOLOR 1 .

DEFINE VARIABLE R-PageEnd AS INTEGER FORMAT ">>,>>>":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1
     FGCOLOR 1 .

DEFINE VARIABLE R-Include AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Use Saved Filter", 1,
"Override Saved Filter", 2,
"Include All Records", 3,
"Prompt by Runtime", 4
     SIZE 23.6 BY 3.24
     BGCOLOR 8 FGCOLOR 1 FONT 4.

DEFINE VARIABLE RS-Printer AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Screen", 1,
"Printer", 2,
"File", 3
     SIZE 11.2 BY 2.76
     BGCOLOR 8 FGCOLOR 1 FONT 4.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105 BY 3.86.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 105 BY 6.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 54.6 BY 3.33.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 49 BY 1.86.

DEFINE VARIABLE T-Batch AS LOGICAL INITIAL no 
     LABEL "Display Errors On Screen":L 
     VIEW-AS TOGGLE-BOX
     SIZE 28.8 BY .95
     FGCOLOR 1 FONT 4.

DEFINE VARIABLE T-Status AS LOGICAL INITIAL no 
     LABEL "Display Print Status Dialog":L 
     VIEW-AS TOGGLE-BOX
     SIZE 29.2 BY .95
     FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DIALOG-1
     R-Report AT ROW 1.29 COL 13.8 COLON-ALIGNED
     RS-Printer AT ROW 3.33 COL 3.6 NO-LABEL
     F-NumberCopies AT ROW 4.05 COL 24.2
     R-PageBeg AT ROW 4.05 COL 60.8
     R-PageEnd AT ROW 4.05 COL 83.8
     B-Output AT ROW 4.29 COL 97.8 HELP
          "Select Output File"
     R-OutputFile AT ROW 5.14 COL 24.4
     E-Filter AT ROW 7.81 COL 35.8 NO-LABEL
     R-Include AT ROW 8.14 COL 3.6 NO-LABEL
     B-Memo AT ROW 11.19 COL 97.8 HELP
          "Select MEMO File"
     R-Memo AT ROW 11.29 COL 25.2
     T-Batch AT ROW 15.24 COL 3.6
     T-Status AT ROW 16.14 COL 3.6
     R-Run AT ROW 16.14 COL 59.8 HELP
          "Generate Report"
     Exit AT ROW 16.14 COL 76 HELP
          "Exit"
     Btn_Help AT ROW 16.14 COL 100.4 HELP
          "Help"
     " Print Options" VIEW-AS TEXT
          SIZE 13.8 BY .67 AT ROW 2.43 COL 4
          FGCOLOR 4 
     RECT-1 AT ROW 2.76 COL 2.2
     " Report Options" VIEW-AS TEXT
          SIZE 16.2 BY .91 AT ROW 7.05 COL 4
          FGCOLOR 4 
     RECT-2 AT ROW 7.48 COL 2.2
     " Filter:" VIEW-AS TEXT
          SIZE 5.8 BY .95 AT ROW 7.81 COL 29.4
     " Runtime Status Options" VIEW-AS TEXT
          SIZE 23.8 BY .71 AT ROW 14 COL 4
          FGCOLOR 4 
     RECT-3 AT ROW 14.43 COL 2.2
     RECT-4 AT ROW 15.86 COL 58.4
     SPACE(0.91) SKIP(0.97)
    WITH VIEW-AS DIALOG-BOX 
         SIDE-LABELS THREE-D  SCROLLABLE 
         TITLE "Select Report to Run":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX DIALOG-1
   UNDERLINE                                                            */
ASSIGN 
       FRAME DIALOG-1:SCROLLABLE       = FALSE.

ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "REPORT-FORM".

ASSIGN 
       E-Filter:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "E-Filter".

/* SETTINGS FOR FILL-IN F-NumberCopies IN FRAME DIALOG-1
   ALIGN-L                                                              */
ASSIGN 
       F-NumberCopies:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "F-NumberCopies".

/* SETTINGS FOR FILL-IN R-Memo IN FRAME DIALOG-1
   ALIGN-L                                                              */
ASSIGN 
       R-Memo:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "R-Memo".

/* SETTINGS FOR FILL-IN R-OutputFile IN FRAME DIALOG-1
   ALIGN-L                                                              */
ASSIGN 
       R-OutputFile:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "R-OutputFile".

/* SETTINGS FOR FILL-IN R-PageBeg IN FRAME DIALOG-1
   ALIGN-L                                                              */
ASSIGN 
       R-PageBeg:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "R-PageBeg".

/* SETTINGS FOR FILL-IN R-PageEnd IN FRAME DIALOG-1
   ALIGN-L                                                              */
ASSIGN 
       R-PageEnd:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "R-PageEnd".

ASSIGN 
       R-Report:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "R-Report".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME DIALOG-1
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME DIALOG-1
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME DIALOG-1
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME DIALOG-1
   NO-ENABLE                                                            */
ASSIGN 
       T-Batch:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "T-Batch".

ASSIGN 
       T-Status:PRIVATE-DATA IN FRAME DIALOG-1     = 
                "T-Status".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME DIALOG-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DIALOG-1 DIALOG-1
ON ENTRY OF FRAME DIALOG-1 /* Select Report to Run */
DO:
  ASSIGN T-Status:screen-value   = "YES"
         R-Report:sensitive      = yes.
  APPLY "VALUE-CHANGED" TO RS-Printer.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-Memo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-Memo DIALOG-1
ON CHOOSE OF B-Memo IN FRAME DIALOG-1 /* Files ... */
DO:
  def var name    as char    no-undo.
def var bPicked as logical no-undo.

  system-dialog get-file
      name
      filters           "*.txt" "*.txt"  /* Filter                */
      default-extension "*.txt"        /* default-extensions     */
      title             "Report Memo Files"
      must-exist
      update bPicked.

  if bPicked then
    R-Memo:screen-value = name.  
      

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-Output
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-Output DIALOG-1
ON CHOOSE OF B-Output IN FRAME DIALOG-1 /* Files ... */
DO:
def var name    as char    no-undo.
def var bPicked as logical no-undo.

  system-dialog get-file
      name
      filters           "*.*" "*.*"  /* Filter                */
      default-extension "*.*"        /* default-extensions     */
      title             "Report Output"
      must-exist
      update bPicked.

  if bPicked then
    R-OutputFile:screen-value = name.  
      

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help DIALOG-1
ON CHOOSE OF Btn_Help IN FRAME DIALOG-1 /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO: 
  RUN help\AppHelp.p(Btn_Help:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME R-Include
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL R-Include DIALOG-1
ON VALUE-CHANGED OF R-Include IN FRAME DIALOG-1
DO:
  E-Filter:sensitive = (r-include:screen-value = "2").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME R-Report
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL R-Report DIALOG-1
ON ENTRY OF R-Report IN FRAME DIALOG-1 /* Report Name */
DO:
  run fill-report-list.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME R-Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL R-Run DIALOG-1
ON CHOOSE OF R-Run IN FRAME DIALOG-1 /* OK */
DO:
def var cPrinter   as char    no-undo.
def var iCopies    as integer no-undo.
def var iBegPage   as integer no-undo.
def var iEndPage   as integer no-undo.
def var lDispError as logical no-undo.
def var lStatus    as logical no-undo.
def var cInclude   as char    no-undo.
def var cConnect   as char    no-undo.

assign
  cPrinter   = if (RS-Printer:screen-value = "1") then "D" else "A"
  iCopies    = INTEGER (F-NumberCopies:screen-value)
  iBegPage   = INTEGER (R-PageBeg:screen-value)
  iEndPage   = INTEGER (R-PageEnd:screen-value)
  lDispError = if (T-Batch:screen-value = "yes") then TRUE else FALSE
  lStatus    = if (T-Status:screen-value = "yes") then TRUE else FALSE
  cInclude   = if      (R-Include:screen-value = "1") then "S" 
               else if (R-Include:screen-value = "2") then "O" 
               else if (R-Include:screen-value = "3") then "E" 
               else "?"
  .
  /*
  cConnect = "-db " + R-DataBase:screen-value.
  if (F-User:screen-value > "") then
    cConnect = cConnect + " -U " + F-User:screen-value.
    
  if (F-Password:screen-value > "") then
    cConnect = cConnect + " -P " + F-Password:screen-value.
  */
  cConnect = "db ims -N " +
             IF INDEX(PROPATH, "C:\") > 0 THEN "DDE" ELSE "SPX".

  
  /****
  run aderb/_printrb.p 
  ( 
    R-library:screen-value,    /* RB-REPORT-LIBRARY      The name of the report library */
    R-Report:screen-value,     /* RB-REPORT-NAME         The name of the report  */
    cConnect,                  /* RB-DB-CONNECTION Progress style connection parms "-db sports -N DDE" */
    cInclude,                  /* RB-INCLUDE-RECORDS     S - saved, O - Override, E - Ignore, ? - Prompt  */
    E-Filter:screen-value,     /* RB-FILTER              Filter/Where expression */
    R-Memo:screen-value,       /* RB-MEMO-FILE           Memo file spec. */
    cPrinter,                  /* RB-PRINT-DESTINATION   "D" -Display on Screen, "A" -Ascii File "?" -Prompt " " -Printer */
    "",                        /* RB-PRINTER-NAME          */
    "",                        /* RB-PRINTER-PORT          */
    R-OutputFile:screen-value, /* RB-OUTPUT-FILE         Output file spec. */
    iCopies,                   /* RB-NUMBER-COPIES       Number of copies to print */
    iBegPage,                  /* RB-BEGIN-PAGE          Begining page number */
    iEndPage,                  /* RB-END-PAGE            Ending page number */
    FALSE,                     /* RB-TEST-PATTERN        */
    R-Report:screen-value      /* RB-WINDOW-TITLE        Title for the report */
    lDispError,                /* RB-DISPLAY-ERRORS      Display Error ? TRUE/FALSE */
    lStatus,                   /* RB-DISPLAY-STATUS      Status ? TRUE/FALSE */
    FALSE,                     /* RB-NOWAIT */
    ""                         /* OTHER-PARAMETERS XXX=YYY~nZZZ=WWW */
   ).
  ****/           
  FRAME DIALOG-1:SENSITIVE = No.
  RUN aderb/_printrb.p (
             R-Library, 
             R-Report:screen-value, 
             cConnect,
             cInclude,
             E-Filter:screen-value,
             R-Memo:screen-value,
             cPrinter,
             "", 
             "", 
             R-OutputFile:screen-value,
             iCopies,
             iBegPage,
             iEndPage,
             FALSE,
             R-Report:screen-value,
             lDispError,
             lStatus,
             FALSE,
             ""
             ).
  FRAME DIALOG-1:SENSITIVE = Yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-Printer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-Printer DIALOG-1
ON VALUE-CHANGED OF RS-Printer IN FRAME DIALOG-1
DO:
  IF RS-Printer:screen-value = '1'     THEN  /* output to screen */
     ASSIGN F-NumberCopies:sensitive = FALSE
            R-PageBeg:sensitive      = TRUE
            R-PageEnd:sensitive      = TRUE
            R-OutputFile:sensitive   = FALSE
            B-Output:sensitive       = FALSE.
  ELSE IF RS-Printer:screen-value = '2' THEN /* Output to Printer */
    ASSIGN  F-NumberCopies:sensitive = TRUE
            R-PageBeg:sensitive      = TRUE
            R-PageEnd:sensitive      = TRUE
            R-OutputFile:sensitive   = FALSE
            B-Output:sensitive       = FALSE.
   ELSE                                      /* Output to File */
   ASSIGN   F-NumberCopies:sensitive = FALSE
            R-PageBeg:sensitive      = FALSE
            R-PageEnd:sensitive      = FALSE   
            R-PageEnd:screen-value   = "0"
            R-PageBeg:screen-value   = "0"
            R-OutputFile:sensitive   = TRUE
            B-Output:sensitive       = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK DIALOG-1 


/* ***************************  Main Block  *************************** */

/* Restore the current-window if it is an icon.                         */
/* Otherwise the dialog box will be hidden                              */
IF CURRENT-WINDOW:WINDOW-STATE = WINDOW-MINIMIZED 
   THEN CURRENT-WINDOW:WINDOW-STATE = WINDOW-NORMAL.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.    
   E-Filter:sensitive IN FRAME {&FRAME-NAME} = (R-Include = 2).
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI DIALOG-1 _DEFAULT-DISABLE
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
  HIDE FRAME DIALOG-1.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI DIALOG-1 _DEFAULT-ENABLE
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
  DISPLAY R-Report RS-Printer F-NumberCopies R-PageBeg R-PageEnd R-OutputFile 
          E-Filter R-Include R-Memo T-Batch T-Status 
      WITH FRAME DIALOG-1.
  ENABLE R-Report RS-Printer F-NumberCopies R-PageBeg R-PageEnd B-Output 
         R-OutputFile E-Filter R-Include B-Memo R-Memo T-Batch T-Status R-Run 
         Exit Btn_Help 
      WITH FRAME DIALOG-1.
  {&OPEN-BROWSERS-IN-QUERY-DIALOG-1}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE fill-report-list DIALOG-1 
PROCEDURE fill-report-list :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME DIALOG-1:

  def var cName  as char    no-undo.
  def var iCount as integer no-undo.
  
  RUN aderb/_getname.p (R-Library,
                        output cName, 
                        output iCount).
  
  ASSIGN R-Report:sensitive    = yes
         R-Report:list-items   = cName
         R-Report:screen-value = ENTRY (1,cName). 
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


