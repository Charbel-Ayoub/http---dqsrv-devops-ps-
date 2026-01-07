&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\gl\posting.w
      PURPOSE:  Posting General Accounting Documents
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  June 10, 1997
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"

&SCOPED-DEFINE MODULE           POSTING
&SCOPED-DEFINE MAIN-TABLE       GLDOCHDR
&SCOPED-DEFINE MAIN-KEY         
&SCOPED-DEFINE MAIN-LOG         GLDOCHDR.Fiscal_Year
&SCOPED-DEFINE MAIN-WHERE       WHERE GLDOCHDR.Posted = no AND GLDOCHDR.Balanced = LL_Balanced ~
 AND GLDOCHDR.Doc_Date >= LD_From AND GLDOCHDR.Doc_Date <= LD_To
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              
&SCOPED-DEFINE M-DEL-MSG        " "
&SCOPED-DEFINE MKOFF            
&SCOPED-DEFINE M-NXT-P          
&SCOPED-DEFINE NO_ADD_CODE      yes
&SCOPED-DEFINE NO_EDIT_CODE     yes
&SCOPED-DEFINE NO_DELETE_CODE   yes
&SCOPED-DEFINE NO_VIEW_CODE     yes
&SCOPED-DEFINE PAGE_WIDTH   200
&SCOPED-DEFINE PAGE_LENGTH  66



/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */

/* &SCOPED-DEFINE CHILD-TABLE       */

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       
    &SCOPED-DEFINE CHILD-RELKEY     
    &SCOPED-DEFINE CHILD-KEY        
    &SCOPED-DEFINE CHILD-WHERE      
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    
    /* &SCOPED-DEFINE CHILD-DISPLAY    */
&ENDIF

/* &SCOPED-DEFINE MAIN-VALIDATE        */
&SCOPED-DEFINE MANDATORY-LIST          
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
/* &SCOPED-DEFINE CAPS-LIST            */
/* &SCOPED-DEFINE RETURN-LIST          */


/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Date,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF STREAM REPORT-1.
DEF VAR LC_LOGDIR      AS CHAR  NO-UNDO.
DEF VAR LC_LOGFILE     AS CHAR  NO-UNDO.
DEF VAR LC_FILE        AS CHAR  NO-UNDO.
DEF VAR LC_REF         AS CHAR  NO-UNDO.
DEF VAR LI_STARTED     AS INT   NO-UNDO.
DEF VAR LI_ELAPSED     AS INT   NO-UNDO.
DEF VAR LL_PrvClosed   AS LOG   NO-UNDO.
DEF VAR LC_PrvYear     AS CHAR  NO-UNDO.
DEF VAR LC_Months      AS CHAR  NO-UNDO.
DEF VAR LI_PrvMonth    AS INT   NO-UNDO.
DEF VAR LI_CurMonth    AS INT   NO-UNDO.
DEF VAR GLDOC-REC      AS RECID NO-UNDO.
DEF VAR LL_ReportOnly  AS LOG   NO-UNDO.
DEF VAR LD_First       AS DATE  NO-UNDO.
DEF VAR LD_Last        AS DATE  NO-UNDO.
DEF VAR LD_JrFrom      AS DATE  NO-UNDO.
DEF VAR LD_JrTo        AS DATE  NO-UNDO.
DEF VAR LC_LocalCY     AS CHAR  NO-UNDO.
DEF VAR LC_FilesLoc    AS CHAR  NO-UNDO.
DEF VAR LI_SelMonth    AS INT   NO-UNDO.
DEF VAR LI_NextToPrint AS INT   NO-UNDO.
DEF VAR i              AS INT   NO-UNDO.
DEF VAR LC_DetJournal  AS CHAR  NO-UNDO.


{incl\GetCur.i}

DEF TEMP-TABLE T-YEAR NO-UNDO
    FIELD T-Month   AS INT   FORMAT "99"    LABEL "MM"
    FIELD T-Desc    AS CHAR  FORMAT "X(10)" LABEL "Month"
    FIELD T-Closed  AS LOG   FORMAT "  YES/"   LABEL "Closed"
    FIELD T-Printed AS LOG   FORMAT "  YES/"   LABEL "Printed"
    INDEX T-YEAR IS UNIQUE T-Month.

DEF TEMP-TABLE T-OFACJOR NO-UNDO    LIKE OFACJOR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCHDR OFACJOR CHART T-YEAR

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GLDOCHDR.Doc_Date ~
(STRING (GLDOCHDR.Station_No,"99") + "/" +  STRING (GLDOCHDR.Doc_No,"9999999")) ~
GLDOCHDR.Nbr_Details GLDOCHDR.User_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GLDOCHDR ~
      WHERE GLDOCHDR.Posted = no ~
 AND GLDOCHDR.Balanced = yes ~
 AND GLDOCHDR.Doc_Date >= LD_From ~
 AND GLDOCHDR.Doc_Date <= LD_To NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCHDR ~
      WHERE GLDOCHDR.Posted = no ~
 AND GLDOCHDR.Balanced = yes ~
 AND GLDOCHDR.Doc_Date >= LD_From ~
 AND GLDOCHDR.Doc_Date <= LD_To NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCHDR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCHDR


/* Definitions for BROWSE OFFJ-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-OFFJ-BRW DAY (OFACJOR.OA_Date) ~
" "  + SUBSTR(OFACJOR.GL_No,1,2) CHART.GL_Desc OFACJOR.LC_TotalDB ~
OFACJOR.LC_TotalCR 
&Scoped-define ENABLED-FIELDS-IN-QUERY-OFFJ-BRW 
&Scoped-define QUERY-STRING-OFFJ-BRW FOR EACH OFACJOR ~
      WHERE OFACJOR.OA_Date >= LD_JrFrom ~
 AND OFACJOR.OA_Date <= LD_JrTo NO-LOCK, ~
      EACH CHART OF OFACJOR NO-LOCK
&Scoped-define OPEN-QUERY-OFFJ-BRW OPEN QUERY OFFJ-BRW FOR EACH OFACJOR ~
      WHERE OFACJOR.OA_Date >= LD_JrFrom ~
 AND OFACJOR.OA_Date <= LD_JrTo NO-LOCK, ~
      EACH CHART OF OFACJOR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-OFFJ-BRW OFACJOR CHART
&Scoped-define FIRST-TABLE-IN-QUERY-OFFJ-BRW OFACJOR
&Scoped-define SECOND-TABLE-IN-QUERY-OFFJ-BRW CHART


/* Definitions for BROWSE YEAR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-YEAR-BRW T-YEAR.T-Desc T-Year.T-Closed T-Year.T-Printed   
&Scoped-define ENABLED-FIELDS-IN-QUERY-YEAR-BRW   
&Scoped-define SELF-NAME YEAR-BRW
&Scoped-define QUERY-STRING-YEAR-BRW FOR EACH T-YEAR NO-LOCK
&Scoped-define OPEN-QUERY-YEAR-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-YEAR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-YEAR-BRW T-YEAR
&Scoped-define FIRST-TABLE-IN-QUERY-YEAR-BRW T-YEAR


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done LC_FiscalYear Bn_Close LL_Balanced Bn_Reopen ~
MAIN-BRW LC_Details Bn_Document YEAR-BRW OFFJ-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_FiscalYear LC_CurMonth LD_From ~
LL_Balanced LC_PrvMonth LD_To LC_Details LC_User LC_DocSrc LL_DetJournal 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-4 Bn_CreateJournal Bn_PrintJournal Bn_ConfirmPrinting ~
LL_DetJournal 
&Scoped-define List-5 Bn_TrialBal Bn_TPSOA Bn_TPSum Bn_DailyTrn Bn_GLSOA ~
Bn_Unpaid 
&Scoped-define List-6 LC_Details Bn_Document LC_User LC_DocSrc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Close 
     LABEL "Close Current Month" 
     SIZE 23.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ConfirmPrinting 
     LABEL "Confirm Having Printed the Official Journal" 
     SIZE 41.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_CreateJournal 
     LABEL "Create Official Journal" 
     SIZE 22.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_DailyTrn 
     LABEL "Print Daily Transactions" 
     SIZE 28 BY 1.14 TOOLTIP "Print Trail Transactions"
     FONT 4.

DEFINE BUTTON Bn_Document 
     LABEL "Open &Document" 
     SIZE 20.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_GLSOA 
     LABEL "G/L Statement of Account(s)" 
     SIZE 37.2 BY 1.14 TOOLTIP "Print G/Ledger Statement(s)"
     FONT 4.

DEFINE BUTTON Bn_PostBalanced 
     LABEL "Post Documents" 
     SIZE 23.8 BY 1.14 TOOLTIP "Post Balanced Documents w/o Closing the Month"
     FONT 4.

DEFINE BUTTON Bn_PrintJournal 
     LABEL "Print Official Journal" 
     SIZE 22.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reopen 
     LABEL "Re-Open Previous":L 
     SIZE 23.6 BY 1.14 TOOLTIP "Re-Open Previous Month"
     FONT 4.

DEFINE BUTTON Bn_TPSOA 
     LABEL "3rd-Party Statement of Account(s)" 
     SIZE 37.2 BY 1.14 TOOLTIP "Print 3rd-Party Statement(s)"
     FONT 4.

DEFINE BUTTON Bn_TPSum 
     LABEL "Print 3rd-Party Summary" 
     SIZE 28 BY 1.14 TOOLTIP "Print 3rd-Party A/c Summary"
     FONT 4.

DEFINE BUTTON Bn_TrialBal 
     LABEL "Print Trail Balance" 
     SIZE 28 BY 1.14 TOOLTIP "Print Trail Balance"
     FONT 4.

DEFINE BUTTON Bn_Unpaid 
     LABEL "Print O/S Premiums" 
     SIZE 28 BY 1.14 TOOLTIP "Print Outstanding Premium Bordereaux"
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 94.2 BY 3 TOOLTIP "Document Details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "Current Month" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DocSrc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Source" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 36 BY 1.05 TOOLTIP "Source of Document"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Elapsed AS CHARACTER FORMAT "X(15)":U 
     LABEL "ElapsedTime" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Ended AS CHARACTER FORMAT "X(15)":U 
     LABEL "Ended" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_PrvMonth AS CHARACTER FORMAT "X(256)":U 
     LABEL "Previous Month" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Started AS CHARACTER FORMAT "X(15)":U 
     LABEL "Started" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "From date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 14 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_NbrDone AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "Done" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbrRecords AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "#Doc" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Total Nbr. of Documents"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.6 BY 1.05
     BGCOLOR 8 FGCOLOR 8 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_FiscalYear AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "1111", "1111",
"2222", "2222"
     SIZE 28.6 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Balanced AS LOGICAL INITIAL yes 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Balanced", yes,
"Unbalanced", no
     SIZE 21.6 BY 1.62 TOOLTIP "Select Balanced or Un-Balanced Documents"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 48.4 BY 2.14.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 110.8 BY 1.62.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 96 BY 6.81.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 145 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_DetJournal AS LOGICAL INITIAL no 
     LABEL "Detailed Journal" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.2 BY 1.81.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      GLDOCHDR SCROLLING.

DEFINE QUERY OFFJ-BRW FOR 
      OFACJOR, 
      CHART SCROLLING.

DEFINE QUERY YEAR-BRW FOR 
      T-YEAR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GLDOCHDR.Doc_Date COLUMN-LABEL "Docum. Date" FORMAT "99/99/9999":U
            COLUMN-FGCOLOR 4
      (STRING (GLDOCHDR.Station_No,"99") + "/" +  STRING (GLDOCHDR.Doc_No,"9999999")) COLUMN-LABEL "Folio" FORMAT "x(15)":U
      GLDOCHDR.Nbr_Details COLUMN-LABEL "#Tr" FORMAT ">>9":U
      GLDOCHDR.User_No FORMAT ">>>>>9":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 48.4 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE OFFJ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS OFFJ-BRW MAIN-WIN _STRUCTURED
  QUERY OFFJ-BRW NO-LOCK DISPLAY
      DAY (OFACJOR.OA_Date) COLUMN-LABEL "Day" FORMAT "99":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      " "  + SUBSTR(OFACJOR.GL_No,1,2) COLUMN-LABEL "G/L" FORMAT "X(3)":U
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15
      CHART.GL_Desc COLUMN-LABEL "Ledger Description" FORMAT "X(53)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      OFACJOR.LC_TotalDB COLUMN-LABEL " TOTAL  DEBIT / XXXX" FORMAT ">,>>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      OFACJOR.LC_TotalCR COLUMN-LABEL "TOTAL CREDIT/XXXX" FORMAT ">,>>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 110.8 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE YEAR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS YEAR-BRW MAIN-WIN _FREEFORM
  QUERY YEAR-BRW DISPLAY
      T-YEAR.T-Desc COLUMN-FONT 4 LABEL-BGCOLOR 15 LABEL-FGCOLOR 4
      T-Year.T-Closed  COLUMN-FGCOLOR 12
      T-Year.T-Printed COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 33.4 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Fiscal Year Months Status".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 28.4 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     GLDOCHDR.Fiscal_Year AT ROW 1.43 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1.05
     GLDOCHDR.Station_No AT ROW 1.43 COL 31.4 COLON-ALIGNED
          LABEL "Folio"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
     GLDOCHDR.Doc_No AT ROW 1.43 COL 39.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 19.8 BY 1.05
     B_OK_MAIN AT ROW 8.48 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 8.48 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 8.48 COL 42.8
     BN_Prev_Main AT ROW 8.48 COL 48.4
     BN_Next_Main AT ROW 8.48 COL 54
     BN_Last_Main AT ROW 8.48 COL 59.6
     B_HELP_MAIN AT ROW 8.48 COL 66 HELP
          "Help"
     RECT-1 AT ROW 8.24 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23.81 ROW 4.76
         SIZE 74.4 BY 11.35
         FONT 8
         TITLE "Accounting Posting":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 124.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 129.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 135.4 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 141 HELP
          "Exit this Process"
     LC_FiscalYear AT ROW 1.62 COL 73.4 HELP
          "Select Fiscal year" NO-LABEL
     Bn_PostBalanced AT ROW 1.67 COL 27.2 HELP
          "Post Balanced Documents w/o Closing the Month"
     ORDER-FILL AT ROW 1.67 COL 116.8 COLON-ALIGNED NO-LABEL
     Bn_Close AT ROW 3.19 COL 95.6 HELP
          "Close Current Month"
     LC_CurMonth AT ROW 3.24 COL 71.2 COLON-ALIGNED
     LD_From AT ROW 3.24 COL 130.6 COLON-ALIGNED HELP
          "Enter date to Start Posting at" DEBLANK  AUTO-RETURN 
     LL_Balanced AT ROW 3.48 COL 21.4 HELP
          "Select Balanced or Un-Balanced Documents" NO-LABEL
     Bn_Reopen AT ROW 4.43 COL 95.6 HELP
          "Re-Open Previous Month"
     LC_PrvMonth AT ROW 4.52 COL 71.2 COLON-ALIGNED
     LD_To AT ROW 4.52 COL 130.6 COLON-ALIGNED HELP
          "Enter date to Stop Posting at" DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 5.48 COL 2.6 HELP
          "Select Document"
     GLDOCHDR.Doc_Date AT ROW 5.91 COL 60.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GLDOCHDR.Station_No AT ROW 5.91 COL 82.6 COLON-ALIGNED
          LABEL "Doc#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GLDOCHDR.Doc_No AT ROW 5.91 COL 88.6 COLON-ALIGNED NO-LABEL FORMAT ">>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_NbrDone AT ROW 5.91 COL 111.8 COLON-ALIGNED
     LI_NbrRecords AT ROW 5.91 COL 130.6 COLON-ALIGNED
     LC_Started AT ROW 7 COL 60.2 COLON-ALIGNED
     LC_Ended AT ROW 7 COL 88.4 COLON-ALIGNED
     LC_Elapsed AT ROW 7 COL 126.2 COLON-ALIGNED
     LC_Details AT ROW 8.1 COL 52.4 HELP
          "Document Details" NO-LABEL
     Bn_TrialBal AT ROW 10 COL 52.4 HELP
          "Print Trail Balance"
     Bn_TPSOA AT ROW 10 COL 81 HELP
          "Print 3rd-Party Statement of Account(s)"
     Bn_TPSum AT ROW 10 COL 118.6 HELP
          "Print 3rd-Party A/c Summary"
     Bn_DailyTrn AT ROW 11.19 COL 52.4 HELP
          "Print Trail Transactions"
     Bn_Document AT ROW 11.19 COL 52.4 HELP
          "Open Document"
     Bn_GLSOA AT ROW 11.19 COL 81 HELP
          "Print G/Ledger Statement of Account(s)"
     Bn_Unpaid AT ROW 11.19 COL 118.6 HELP
          "Print 3rd-Party A/c Summary"
     LC_User AT ROW 11.29 COL 79.2 COLON-ALIGNED
     LC_DocSrc AT ROW 11.29 COL 108.6 COLON-ALIGNED
     YEAR-BRW AT ROW 12.86 COL 2.6 HELP
          "Select Month"
     Bn_CreateJournal AT ROW 13.1 COL 58.2 HELP
          "Create Official Journal"
     Bn_PrintJournal AT ROW 13.1 COL 81.8 HELP
          "Print Official Journal"
     Bn_ConfirmPrinting AT ROW 13.1 COL 104.8 HELP
          "Confirm Having Printed the Official Journal"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 148 BY 23.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LL_DetJournal AT ROW 13.33 COL 38.4
     OFFJ-BRW AT ROW 14.57 COL 36.8 HELP
          "Official Journal Details"
     TOOLBAR-RECT AT ROW 1.24 COL 2.6
     RECT-18 AT ROW 12.86 COL 36.8
     RECT-17 AT ROW 3.19 COL 2.6
     RECT-4 AT ROW 5.67 COL 51.6
     "Fiscal year:" VIEW-AS TEXT
          SIZE 12.4 BY 1 AT ROW 1.62 COL 60.6
     "UNPOSTED" VIEW-AS TEXT
          SIZE 17 BY 1.05 AT ROW 3.38 COL 3.8
          FGCOLOR 4 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 148 BY 23.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "General Accounting - Post Documents / Close Month"
         COLUMN             = 8.4
         ROW                = 9.05
         HEIGHT             = 23.38
         WIDTH              = 148
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 25.29
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LD_To MAIN-FRAME */
/* BROWSE-TAB YEAR-BRW LC_DocSrc MAIN-FRAME */
/* BROWSE-TAB OFFJ-BRW LL_DetJournal MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_ConfirmPrinting IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_CreateJournal IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_DailyTrn IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_DailyTrn:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Document IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Bn_GLSOA IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_GLSOA:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_PostBalanced IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintJournal IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_TPSOA IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_TPSOA:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_TPSum IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_TPSum:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_TrialBal IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_TrialBal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Unpaid IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
ASSIGN 
       Bn_Unpaid:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POSTING-MAIN".

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Date IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       GLDOCHDR.Doc_Date:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       GLDOCHDR.Doc_No:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_CurMonth IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Details IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       LC_Details:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_DocSrc IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_Elapsed IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Elapsed:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Ended IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Ended:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PrvMonth IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Started IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Started:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_User IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_To IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrDone IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NbrDone:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_NbrRecords IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NbrRecords:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_DetJournal IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.Station_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       GLDOCHDR.Station_No:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ACCDEST-FORM".

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.Fiscal_Year IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.Station_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCHDR"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCHDR.Posted = no
 AND GLDOCHDR.Balanced = yes
 AND GLDOCHDR.Doc_Date >= LD_From
 AND GLDOCHDR.Doc_Date <= LD_To"
     _FldNameList[1]   > ims.GLDOCHDR.Doc_Date
"GLDOCHDR.Doc_Date" "Docum. Date" ? "date" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(STRING (GLDOCHDR.Station_No,""99"") + ""/"" +  STRING (GLDOCHDR.Doc_No,""9999999""))" "Folio" "x(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GLDOCHDR.Nbr_Details
"GLDOCHDR.Nbr_Details" "#Tr" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.GLDOCHDR.User_No
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE OFFJ-BRW
/* Query rebuild information for BROWSE OFFJ-BRW
     _TblList          = "ims.OFACJOR,ims.CHART OF ims.OFACJOR"
     _Options          = "NO-LOCK"
     _Where[1]         = "OFACJOR.OA_Date >= LD_JrFrom
 AND OFACJOR.OA_Date <= LD_JrTo"
     _FldNameList[1]   > "_<CALC>"
"DAY (OFACJOR.OA_Date)" "Day" "99" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
""" ""  + SUBSTR(OFACJOR.GL_No,1,2)" "G/L" "X(3)" ? 15 1 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CHART.GL_Desc
"CHART.GL_Desc" "Ledger Description" "X(53)" "character" ? ? 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.OFACJOR.LC_TotalDB
"OFACJOR.LC_TotalDB" " TOTAL  DEBIT / XXXX" ">,>>>,>>>,>>>,>>9.99<" "decimal" 15 12 ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.OFACJOR.LC_TotalCR
"OFACJOR.LC_TotalCR" "TOTAL CREDIT/XXXX" ">,>>>,>>>,>>>,>>9.99<" "decimal" 15 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE OFFJ-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE YEAR-BRW
/* Query rebuild information for BROWSE YEAR-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-YEAR NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE YEAR-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Accounting Posting */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Close MAIN-WIN
ON CHOOSE OF Bn_Close IN FRAME MAIN-FRAME /* Close Current Month */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LI_PrvMonth = 12 THEN DO:
      MESSAGE "You Must Close Year"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   RUN lib\LastDay.p (TODAY, OUTPUT LI_Work).
   IF LC_FiscalYear = GC_Fiscal  THEN DO:
      IF LI_CurMonth = MONTH(TODAY) AND
         DAY(TODAY) < LI_Work   THEN DO:
         ASSIGN LL_Work = no.
         MESSAGE "You are not at the Real End of Current Month" SKIP(1)
                 "Closing the Month now will Disable Creating" SKIP
                 "Documents in the Current Month." SKIP(1)
                 "Sure you want to Close" LC_CurMonth + "?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.
         RUN SYSLOG IN DQ-LIB1 ("CLOSING MONTH: " + LC_CurMonth + 
                                " Earlier than Real End of Month CONFIRMED").
      END.
   END.
   ELSE DO:
      ASSIGN LL_Work = no.
      MESSAGE "Sure you want to Close" LC_CurMonth + "?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   /* Check End of Months Semaphores */
   RUN acc\SemaPred.p ("_EOM-SEMAPHORES", "", LD_To, OUTPUT LL_Work).
   IF NOT LL_Work THEN RETURN NO-APPLY.

   RUN CloseMonth.
   IF RETURN-VALUE = "ERROR" THEN DO:
      RUN ErrorMsg("Month " + LC_CurMonth + " was Not Closed!").
      RUN SYSLOG IN DQ-LIB1 ("ACC.MONTH: " + LC_CurMonth + " *** CLOSING FAILED ***").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ConfirmPrinting
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ConfirmPrinting MAIN-WIN
ON CHOOSE OF Bn_ConfirmPrinting IN FRAME MAIN-FRAME /* Confirm Having Printed the Official Journal */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   RUN ConfirmPrinting.
   YEAR-BRW:REFRESH().  
   APPLY "VALUE-CHANGED" TO YEAR-BRW.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CreateJournal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CreateJournal MAIN-WIN
ON CHOOSE OF Bn_CreateJournal IN FRAME MAIN-FRAME /* Create Official Journal */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want to Create Official Journal" SKIP
           "for the month of:" T-YEAR.T-Desc "-" LC_FiscalYear "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Confirm Creating Official Journal"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   
   IF MONTH(LD_JrFrom) = 12 THEN DO:
      RUN CheckExpIncBal.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
   
   RUN CreateJournal (LD_JrFrom).
   IF RETURN-VALUE = "ERROR" THEN DO:
      RUN ErrorMsg("OFFICIAL JOURNAL was NOT Created due to an Error!").
      RUN SYSLOG IN DQ-LIB1 ("*** OFFICIAL JOURNAL CREATION FAILED ***").
   END.
   ELSE DO:
      MESSAGE "Official Journal Successfully Created"
         VIEW-AS ALERT-BOX INFORMATION.
      RUN SYSLOG IN DQ-LIB1 ("OFFICIAL JOURNAL SUCCESSFULLY CREATED.").
   END.
   APPLY "VALUE-CHANGED" TO YEAR-BRW.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_DailyTrn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_DailyTrn MAIN-WIN
ON CHOOSE OF Bn_DailyTrn IN FRAME MAIN-FRAME /* Print Daily Transactions */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\gl\D-TrnJrn.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Document
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Document MAIN-WIN
ON CHOOSE OF Bn_Document IN FRAME MAIN-FRAME /* Open Document */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_GLSOA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_GLSOA MAIN-WIN
ON CHOOSE OF Bn_GLSOA IN FRAME MAIN-FRAME /* G/L Statement of Account(s) */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\gl\D-GLSoa.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PostBalanced
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PostBalanced MAIN-WIN
ON CHOOSE OF Bn_PostBalanced IN FRAME MAIN-FRAME /* Post Documents */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no
          LC_Work = (IF LC_FiscalYear = GC_Fiscal
                        THEN STRING(MINIMUM(LD_To,TODAY), "99/99/9999")
                        ELSE STRING(LD_To, "99/99/9999")).
   MESSAGE "Sure you want to Post Balanced Documents" SKIP(1)
           "Up to:" LC_Work "?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN PostBalanced.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PrintJournal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintJournal MAIN-WIN
ON CHOOSE OF Bn_PrintJournal IN FRAME MAIN-FRAME /* Print Official Journal */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN PrintJournal.
   APPLY "VALUE-CHANGED" TO YEAR-BRW.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reopen
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reopen MAIN-WIN
ON CHOOSE OF Bn_Reopen IN FRAME MAIN-FRAME /* Re-Open Previous */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want to RE-OPEN" LC_PrvMonth + "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN ReOpenMonth.
   IF RETURN-VALUE = "ERROR" THEN DO:
      RUN SYSLOG IN DQ-LIB1 ("ACC.MONTH: " + LC_PrvMonth + " *** RE-OPEN FAILED ***").
      RUN ErrorMsg("Month " + LC_PrvMonth + " Could Not be Re-Openned!").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TPSOA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TPSOA MAIN-WIN
ON CHOOSE OF Bn_TPSOA IN FRAME MAIN-FRAME /* 3rd-Party Statement of Account(s) */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\gl\D-TPSoa.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TPSum
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TPSum MAIN-WIN
ON CHOOSE OF Bn_TPSum IN FRAME MAIN-FRAME /* Print 3rd-Party Summary */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\reports\D-GLBal.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TrialBal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TrialBal MAIN-WIN
ON CHOOSE OF Bn_TrialBal IN FRAME MAIN-FRAME /* Print Trail Balance */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\gl\D-Trial.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid MAIN-WIN
ON CHOOSE OF Bn_Unpaid IN FRAME MAIN-FRAME /* Print O/S Premiums */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no.
   RUN acc\reports\D-Unpaid.w.
   ASSIGN MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO YEAR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FiscalYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FiscalYear MAIN-WIN
ON VALUE-CHANGED OF LC_FiscalYear IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetDates.
   DISPLAY LC_CurMonth LC_PrvMonth LD_From LD_To
      WITH FRAME MAIN-FRAME.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Balanced
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Balanced MAIN-WIN
ON VALUE-CHANGED OF LL_Balanced IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_Balanced AND
      CAN-FIND (FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                                 AND GLDOCHDR.Balanced = yes
                                 AND GLDOCHDR.Doc_Date >= LD_From 
                                 AND GLDOCHDR.Doc_Date <= LD_To) THEN DO:
      ASSIGN Bn_PostBalanced:SENSITIVE = (ENTRY(1,Bn_PostBalanced:PRIVATE-DATA) = "1").
   END.
   ELSE DO:
      ASSIGN Bn_PostBalanced:SENSITIVE = no.
   END.
   RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO YEAR-BRW.
   HIDE {&LIST-5}    IN FRAME MAIN-FRAME.
   DISABLE {&LIST-4} WITH FRAME MAIN-FRAME.
   {incl\TM-MNEnt.i}
   ASSIGN B_Add:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Delete:SENSITIVE = no
          B_Open:SENSITIVE = no
          B_Reports:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE GLDOCHDR THEN DO:
      ASSIGN LC_Focus = "M"
             Bn_Document:VISIBLE   = yes
             Bn_Document:SENSITIVE = yes
             LC_Details = GLDOCHDR.Doc_Desc.
      RUN lib\GetUser.p (GLDOCHDR.User_No, no, OUTPUT LC_User).
      FIND GLDOCSRC WHERE GLDOCSRC.Doc_Source = GLDOCHDR.Doc_Source NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCSRC 
         THEN ASSIGN LC_DocSrc = "*** Error - Source Not Found ***".
         ELSE ASSIGN LC_DocSrc = GLDOCSRC.Eng_Name.
      DISPLAY LC_Details
              LC_User
              LC_DocSrc
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN Bn_Document:VISIBLE = no
             LC_DocSrc:VISIBLE   = no 
             LC_Details:VISIBLE  = no 
             LC_User:VISIBLE     = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME YEAR-BRW
&Scoped-define SELF-NAME YEAR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL YEAR-BRW MAIN-WIN
ON ENTRY OF YEAR-BRW IN FRAME MAIN-FRAME
DO:
   HIDE {&LIST-6} IN FRAME MAIN-FRAME.
   VIEW {&LIST-5} IN FRAME MAIN-FRAME.
   LC_Focus = "Y".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL YEAR-BRW MAIN-WIN
ON VALUE-CHANGED OF YEAR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-YEAR THEN DO:
      IF LC_Focus = "Y" THEN
         ENABLE {&LIST-5} WITH FRAME MAIN-FRAME.
      ASSIGN LC_Work     = ENTRY(T-YEAR.T-Month, LC_Months) + "-" + LC_FiscalYear
             CHART.GL_Desc:LABEL IN BROWSE OFFJ-BRW = "G/L Movemented in " + LC_Work
             LI_SelMonth = T-YEAR.T-Month
             LD_JrFrom   = DATE(T-YEAR.T-Month, 1, INTEGER(LC_FiscalYear))
             LD_JrTo     = (IF T-YEAR.T-Month = 12
                               THEN DATE(T-YEAR.T-Month, 31, INTEGER(LC_FiscalYear))
                               ELSE DATE(T-YEAR.T-Month + 1, 1, INTEGER(LC_FiscalYear)) - 1)
             LL_Work = CAN-FIND(FIRST OFACJOR WHERE OFACJOR.OA_Date >= LD_JrFrom
                                                AND OFACJOR.OA_Date <= LD_JrTo)
             Bn_CreateJournal:SENSITIVE = ENTRY(1,Bn_CreateJournal:PRIVATE-DATA) = "1" AND
                                          (NOT LL_Work) AND T-YEAR.T-Closed
             Bn_PrintJournal:SENSITIVE  = ENTRY(1,Bn_PrintJournal:PRIVATE-DATA) = "1" AND
                                          LL_Work
             Bn_ConfirmPrinting:SENSITIVE  = ENTRY(1,Bn_ConfirmPrinting:PRIVATE-DATA) = "1" AND
                                             LL_Work AND T-YEAR.T-Closed AND
                                             (NOT T-YEAR.T-Printed).
             
      OPEN QUERY OFFJ-BRW
             FOR EACH OFACJOR WHERE OFACJOR.OA_Date >= LD_JrFrom
                                AND OFACJOR.OA_Date <= LD_JrTo NO-LOCK,
                 EACH CHART OF OFACJOR NO-LOCK.
      DISPLAY OFFJ-BRW
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LL_PrvClosed  = SYSENV.Prev_Year_Closed
       LC_PrvYear    = STRING(INTEGER(GC_Fiscal) - 1,"9999")
       LL_WORK       = LC_FiscalYear:REPLACE(LC_PrvYear,LC_PrvYear,"1111")
       LL_WORK       = LC_FiscalYear:REPLACE(GC_FISCAL,GC_FISCAL,"2222")
       LC_FiscalYear = GC_Fiscal
       LC_Months     = {incl\Months.i}.

RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
ASSIGN LC_LocalCY = ENTRY(2, LC_Work).

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\".
RUN Lib\Sysparam.p("_SYSTEM.INI","OFFJRNDETAILS",     OUTPUT LC_DetJournal).
IF LC_DetJournal = "yes" THEN DO:
    ASSIGN LL_DetJournal = TRUE
           ll_DetJournal:CHECKED = TRUE.
END.

RUN SetDates.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{acc\gl\Posting.msc}                /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckExpIncBal MAIN-WIN 
PROCEDURE CheckExpIncBal :
/*------------------------------------------------------------------------------
  Purpose: Check Expense/Income Balances.
------------------------------------------------------------------------------*/
DEF VAR LD_LCBal        AS DEC      NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = yes.
   FIND FIRST CHART WHERE CHART.GL_NO BEGINS "6"
                      AND CHART.GL_Detail NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN RETURN "ERROR".
   RUN acc\GLGrpBal.p (LC_FiscalYear, CHART.GL_NO, "01", OUTPUT LD_LCBal).
   IF LD_LCBal <> 0 THEN LL_Work = no.
   IF LL_Work THEN DO:
      FIND FIRST CHART WHERE CHART.GL_NO BEGINS "7" 
                         AND CHART.GL_Detail NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART THEN RETURN "ERROR".
      RUN acc\GLGrpBal.p (LC_FiscalYear, CHART.GL_NO, "01", OUTPUT LD_LCBal).
      IF LD_LCBal <> 0 THEN LL_Work = no.
   END.
   IF NOT LL_Work THEN DO:
      MESSAGE "Expense / Income Accounts Must be Closed before" SKIP
              "Creating Official Journal of December" LC_FiscalYear SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LC_FiscalYear <> GC_Fiscal THEN DO:
      ASSIGN LL_Work = no.
      MESSAGE "Creating the Official Journal of December" LC_FiscalYear "will" SKIP
              "Close the" LC_FiscalYear "Fiscal Year, which means that you'll" SKIP
              "not be able to Create Any A/c Document in that year." SKIP(1)
              "               WOULD YOU LIKE TO PROCEED?" SKIP(1)
              "WARNING - Make sure you have Created ALL the END YEAR" SKIP
              "                     A/c Documents before Proceeding." SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Confirm Closing Previous Year"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseMonth MAIN-WIN 
PROCEDURE CloseMonth :
/* -----------------------------------------------------------
  Purpose:
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                         AND GLDOCHDR.Balanced = no
                         AND GLDOCHDR.Doc_Date >= LD_From 
                         AND GLDOCHDR.Doc_Date <= LD_To NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN DO:
      RUN ErrorMsg("Period contains Unbalanced Documents - Month Cannot be Closed!").
      RETURN "ERROR".
   END.
   FIND FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                         AND GLDOCHDR.Balanced = yes
                         AND GLDOCHDR.Doc_Date >= LD_From 
                         AND GLDOCHDR.Doc_Date <= LD_To NO-LOCK NO-ERROR.   
   IF AVAILABLE GLDOCHDR THEN DO:
      ASSIGN LC_Work = LC_FilesLoc + 
                       "CL" + LC_FiscalYear + STRING(MONTH(LD_From),"99")
             LC_File = LC_Work + ".PRN"
             LL_ReportOnly = yes
             LI_Work = 0.
      DO WHILE SEARCH(LC_FILE) <> ?:
         ASSIGN LI_WORK = LI_WORK + 1
                LC_FILE = LC_Work + "." + STRING(LI_WORK, "999").
         IF LI_WORK = 999 THEN DO:
            RUN SYSLOG IN DQ-LIB1 ("Closing Month: " + LC_CurMonth + " ABORTED *** Cannot Create File ***").
            RETURN "ERROR".
         END.
      END.
      MESSAGE "Unposted Documents in " LC_CurMonth "Were Found, and" SKIP
              "they will be Posted during the Process. But you may" SKIP
              "Elect to Generate a Report Before Posting is Done." SKIP(1)
              "Answer [ yes ] to Generate Report ONLY, or" SKIP
              "Answer [ no ] to Post Documents and Close Month." SKIP(1)
              "             GENERATE REPORT ONLY?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_ReportOnly.
      ASSIGN LI_Started = TIME
             LC_Started = STRING(LI_Started,"HH:MM:SS")
             LC_Ended   = ""
             LC_ELAPSED = ""
             LI_NbrDone:LABEL = "Done"
             LC_Work    = (IF LL_ReportOnly THEN "(Report Only)" ELSE "").

      /* Count Records */
      {incl\DBCount.i &DB-TABLE     = "GLDOCHDR" 
                    &WHERE-CLAUSE = "WHERE GLDOCHDR.Posted = no AND GLDOCHDR.Balanced = yes AND GLDOCHDR.Doc_Date >= LD_From AND GLDOCHDR.Doc_Date <= LD_To" 
                    &COUNTER      = "LI_NbrRecords"}

      DISPLAY LI_NbrRecords
              LC_Started
              LC_Ended
              LC_Elapsed
         WITH FRAME MAIN-FRAME.
      
      RUN SYSLOG IN DQ-LIB1 ("MONTH CLOSING: " + LC_CurMonth + " - Started (File: " + LC_File + ")" + LC_Work).
      {incl\wait.i}
      RUN Post_Documents (LD_From, LD_To, yes).
      ASSIGN LC_WORK = RETURN-VALUE
             LL_Work = session:set-wait-state("").
      IF LC_WORK = "ERROR" OR
         LL_ReportOnly THEN RETURN "ERROR".
   END.

   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN 
         UNDO, RETURN "ERROR".
      IF LC_FiscalYear = GC_Fiscal THEN
         ASSIGN SYSENV.Current_Periods = SYSENV.Current_Periods + "X".
      ELSE DO:
         ASSIGN SYSENV.PrvYr_Periods    = SYSENV.PrvYr_Periods   + "X".
      END.
      FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
      RUN SYSLOG IN DQ-LIB1 ("MONTH: " + LC_CurMonth + " SUCCESSFULY CLOSED.").
   END.

   RUN SetDates.
   DISPLAY LC_CurMonth LC_PrvMonth LD_From LD_To
      WITH FRAME MAIN-FRAME.
   RUN Open_Query.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmPrinting MAIN-WIN 
PROCEDURE ConfirmPrinting :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE LC_FiscalYear:
        WHEN GC_Fiscal THEN DO:
             ASSIGN LI_NextToPrint = R-INDEX(SYSENV.Current_Periods, "P") + 1.
             IF NOT SYSENV.Prev_Year_Closed THEN
                LI_NextToPrint = 0.
             ASSIGN LC_Work = (IF LI_NextToPrint = 0 
                                  THEN ("December-" + STRING(INTEGER(GC_Fiscal) - 1,"9999"))
                                  ELSE (ENTRY(LI_NextToPrint,LC_Months) + "-" + GC_Fiscal)
                              ).
         END.
        OTHERWISE DO:
             ASSIGN LI_NextToPrint = R-INDEX(SYSENV.PrvYr_Periods, "P") + 1
                    LC_Work = ENTRY(LI_NextToPrint,LC_Months) + "-" + LC_FiscalYear.
         END.
   END CASE. 
   IF LI_SelMonth <> LI_NextToPrint THEN DO:
      MESSAGE "You Must Print the Month of" LC_Work SKIP(1)
              "Before Printing this Month's Journal!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Work = ENTRY(LI_NextToPrint,LC_Months) + "-" + LC_FiscalYear
          LL_Work = no.
   MESSAGE "Did you Manage to SUCCESSFULLY and PHYSICALLY" SKIP
           "PRINT the OFFICIAL JOURNAL of:" LC_Work  "on"  SKIP
           "the OFFICIAL PRE-STAMPED PRE-NUMBERED FORMS?" SKIP(1)
           "WARNING - This is an IRREVOCABLE ACTION, meaning" SKIP
           "that You CANNOT CHANGE YOUR MIND LATER." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Confirm Printing Official Journal"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".

   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "System Resources are Locked by another User" SKIP
              "Please Try sometimes later."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND T-YEAR WHERE T-YEAR.T-Month = LI_SelMonth EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-YEAR THEN DO:
      MESSAGE "Could Not Find Month:" LI_SelMonth SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   T-YEAR.T-Printed = yes.
   FIND T-YEAR WHERE T-YEAR.T-Month = LI_SelMonth NO-LOCK NO-ERROR.
   IF LC_FiscalYear = GC_Fiscal THEN DO:
      IF LI_NextToPrint = 1 THEN
         ASSIGN SYSENV.Current_Periods = "P" + SUBSTR(SYSENV.Current_Periods,2).
      ELSE
         ASSIGN SYSENV.Current_Periods = SUBSTR(SYSENV.Current_Periods,1, (LI_NextToPrint - 1)) +
                                         "P" + SUBSTR(SYSENV.Current_Periods,(LI_NextToPrint + 1)).
   END.
   ELSE DO:
      IF LI_NextToPrint = 1 THEN
         ASSIGN SYSENV.PrvYr_Periods = "P" + SUBSTR(SYSENV.PrvYr_Periods,2).
      ELSE
         ASSIGN SYSENV.PrvYr_Periods = SUBSTR(SYSENV.PrvYr_Periods,1, (LI_NextToPrint - 1)) +
                                         "P" + SUBSTR(SYSENV.PrvYr_Periods,(LI_NextToPrint + 1)).
      IF SYSENV.PrvYr_Periods = "PPPPPPPPPPPP" THEN
         ASSIGN SYSENV.Prev_Year_Closed = yes.
   END.

   RUN SYSLOG IN DQ-LIB1 ("PRINTING OFFICIAL JOURNAL: " + T-YEAR.T-Desc + 
                          "-" + LC_FiscalYear + " - CONFIRMED.").       
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateJournal MAIN-WIN 
PROCEDURE CreateJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PD_Date AS DATE   NO-UNDO.

DEF VAR i               AS INT                  NO-UNDO.
DEF VAR LC_Work         AS CHAR                 NO-UNDO.
DEF VAR LL_Error        AS LOG                  NO-UNDO.


DEF VAR LD_TotalDB      AS DEC      EXTENT 99   NO-UNDO.
DEF VAR LD_TotalCR      AS DEC      EXTENT 99   NO-UNDO.
DEF VAR LD_FromDate     AS DATE                 NO-UNDO.
DEF VAR LD_ToDate       AS DATE                 NO-UNDO.
DEF VAR LD_DBTotal      LIKE OFACJOR.LC_TotalDB NO-UNDO.
DEF VAR LD_CRTotal      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LD_Balance      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LD_MonthDB      LIKE OFACJOR.LC_TotalDB NO-UNDO.
DEF VAR LD_MonthCR      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LI_GLNo         AS INT                  NO-UNDO.
DEF VAR LC_GLNo         AS CHAR                 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF CAN-FIND (FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                                  AND GLDOCHDR.Balanced = yes
                                  AND GLDOCHDR.Doc_Date >= LD_JrFrom 
                                  AND GLDOCHDR.Doc_Date <= LD_JrTo) OR
       CAN-FIND (FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                                  AND GLDOCHDR.Balanced = no
                                  AND GLDOCHDR.Doc_Date >= LD_JrFrom 
                                  AND GLDOCHDR.Doc_Date <= LD_JrTo) THEN DO:
       MESSAGE "Unposted Documents in " LC_CurMonth "Were Found!" SKIP(1)
               "Official Journal Cannot be Created Unless ALL" SKIP
               "Documents in the Month are Balanced and Posted." SKIP(1)
          VIEW-AS ALERT-BOX WARNING.
       RETURN "ERROR".
    END.

    ASSIGN LD_FromDate = PD_Date
           LD_ToDate   = LD_JrTo
           LL_Error    = no.
    /*
    IF MONTH(PD_Date) = 12
       THEN LD_ToDate = DATE(12,01,YEAR(PD_Date)).
       ELSE LD_ToDate = DATE(MONTH(PD_Date) + 1, 01,YEAR(PD_Date)). */

    /* Display Starting... */
    ASSIGN LI_Started = TIME
           LC_Started = STRING(LI_Started,"HH:MM:SS")
           LC_Ended   = ""
           LC_ELAPSED = ""
           LI_NbrDone = 0
           LI_NbrRecords:VISIBLE = no
           LI_NbrDone:LABEL = "#Trn".

    DISPLAY LC_Started
            LC_Ended
            LC_Elapsed
            LI_NbrDone
       WITH FRAME MAIN-FRAME.
      
    RUN SYSLOG IN DQ-LIB1 ("CREATING OFF.JOURNAL: " + T-YEAR.T-Desc + 
                           "-" + LC_FiscalYear + " - Started.").

    {incl\wait.i}

    FOR EACH T-OFACJOR:
        DELETE T-OFACJOR.
    END.
    FOR EACH GLDOCHDR WHERE GLDOCHDR.Doc_Date >= LD_FromDate
                    AND GLDOCHDR.Doc_Date <= LD_ToDate NO-LOCK,
        EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                      AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                      AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK
        BREAK BY GLDOCHDR.Doc_Date:

        IF LL_DetJournal THEN DO: /* Detailed Journal */

            FIND T-OFACJOR WHERE T-OFACJOR.GL_No   = GLDOCDET.GL_No      
                             AND T-OFACJOR.OA_Date = GLDOCHDR.Doc_Date EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAIL T-OFACJOR THEN DO:
                CREATE T-OFACJOR.
                ASSIGN T-OFACJOR.GL_No   = GLDOCDET.GL_No
                       T-OFACJOR.OA_Date = GLDOCHDR.Doc_Date.
            END.
            IF GLDOCDET.LC_Amount < 0 THEN DO:
                ASSIGN T-OFACJOR.LC_TotalDB = T-OFACJOR.LC_TotalDB - GLDOCDET.LC_Amount
                       LD_DBTotal           = LD_DBTotal - GLDOCDET.LC_Amount
                       LD_MonthDB           = LD_MonthDB - GLDOCDET.LC_Amount.
            END.
            ELSE DO:
                ASSIGN T-OFACJOR.LC_TotalCR = T-OFACJOR.LC_TotalCR + GLDOCDET.LC_Amount
                       LD_CRTotal           = LD_CRTotal + GLDOCDET.LC_Amount 
                       LD_MonthCR           = LD_MonthCR + GLDOCDET.LC_Amount.
            END.
            ASSIGN LI_NbrDone = LI_NbrDone + 1.
            DISPLAY GLDOCHDR.Doc_Date
                    GLDOCHDR.Station_No 
                    GLDOCHDR.Doc_No
                    LI_NbrDone
                WITH FRAME MAIN-FRAME.
        END.

        ELSE DO: /* Normal Journal */

            IF FIRST-OF(GLDOCHDR.Doc_Date) THEN DO:
               ASSIGN LD_TotalDB = 0
                      LD_TotalCR = 0.
            END.
            ASSIGN LI_GLNo = INTEGER(SUBSTR(GLDOCDET.GL_No,1,2)).
            IF GLDOCDET.LC_Amount < 0 THEN
               ASSIGN LD_TotalDB[LI_GLNo] = LD_TotalDB[LI_GLNo] - GLDOCDET.LC_Amount.
            ELSE
               ASSIGN LD_TotalCR[LI_GLNo] = LD_TotalCR[LI_GLNo] + GLDOCDET.LC_Amount.
    
            ASSIGN LI_NbrDone = LI_NbrDone + 1.
            DISPLAY GLDOCHDR.Doc_Date
                    GLDOCHDR.Station_No 
                    GLDOCHDR.Doc_No
                    LI_NbrDone
               WITH FRAME MAIN-FRAME.
    
            IF LAST-OF(GLDOCHDR.Doc_Date) THEN DO:
               DO i = 1 TO 99:
                  IF LD_TotalDB[i] = 0 AND
                     LD_TotalCR[i] = 0 THEN NEXT.
                  ASSIGN LC_GLNo = STRING(i,"99") + "00000".
                  FIND FIRST CHART WHERE CHART.GL_NO BEGINS LC_GLNo NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE CHART THEN DO:
                     LL_Error = yes.
                     MESSAGE "Could not find G/L:" STRING(LC_GLNo, "99-999-99.x")
                        VIEW-AS ALERT-BOX ERROR.
                     NEXT.
                  END.
                  CREATE T-OFACJOR.
                  ASSIGN T-OFACJOR.GL_No      = CHART.GL_No
                         T-OFACJOR.OA_Date    = GLDOCHDR.Doc_Date
                         T-OFACJOR.LC_TotalDB = LD_TotalDB[i]
                         T-OFACJOR.LC_TotalCR = LD_TotalCR[i]
                         LD_DBTotal = LD_DBTotal + LD_TotalDB[i]
                         LD_CRTotal = LD_CRTotal + LD_TotalCR[i]
                         LD_MonthDB = LD_MonthDB + LD_TotalDB[i]
                         LD_MonthCR = LD_MonthCR + LD_TotalCR[i].
               END.
            END.
        END.
    
    END.
    /*MESSAGE "LD_DBTotal " LD_DBTotal  SKIP
            "LD_CRTotal " LD_CRTotal .
    RETURN "error".*/
    ASSIGN LL_Work = session:set-wait-state("")
           LI_ELAPSED = TIME - LI_Started
           LC_ENDED = STRING(TIME, "HH:MM:SS")
           LC_ELAPSED = STRING(LI_ELAPSED, "HH:MM:SS").
    DISPLAY LC_Ended
            LC_Elapsed
       WITH FRAME MAIN-FRAME.

    IF LD_MonthDB <> LD_MonthCR THEN DO:
       RUN SYSLOG IN DQ-LIB1 ("*** UNBALANCED OFFICIAL JOURNAL: DB= " +
                              TRIM(STRING(LD_MonthDB,">>>>>>>>>>>>>>9.99<")) + " CR= " +
                              TRIM(STRING(LD_MonthCR,">>>>>>>>>>>>>>9.99<")) + " ***").
       ASSIGN LD_Balance = LD_MonthCR - LD_MonthDB.
       MESSAGE "*** UNBALANCED OFFICIAL JOURNAL ***" SKIP(1)
               "Total DB:" TRIM(STRING(LD_MonthDB,">>>,>>>,>>>,>>>,>>9.99<")) SKIP
               "Total CR:" TRIM(STRING(LD_MonthCR,">>>,>>>,>>>,>>>,>>9.99<")) SKIP(1)
               "Difference:" TRIM(STRING(LD_Balance,">>>,>>>,>>>,>>>,>>9.99< DR")) SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    IF LL_Error THEN DO:
       MESSAGE "At least 1 Error occured during this Process" SKIP
               "     Official Journal will not be Created!"
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
    
    FOR EACH T-OFACJOR NO-LOCK:
        FIND OFACJOR WHERE OFACJOR.OA_Date = T-OFACJOR.OA_Date
                       AND OFACJOR.GL_No   = T-OFACJOR.GL_No
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE OFACJOR THEN DO:
           IF LOCKED OFACJOR THEN DO:
              MESSAGE "Someone Else is Closing the Same Month!" SKIP(1)
                      "Press OK to Retry"
                 VIEW-AS ALERT-BOX INFORMATION.
              RETRY.
           END.
           CREATE OFACJOR.
        END.
        BUFFER-COPY T-OFACJOR
                 TO OFACJOR.
    END.
END.
RETURN "".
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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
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
  DISPLAY LC_FiscalYear LC_CurMonth LD_From LL_Balanced LC_PrvMonth LD_To 
          LC_Details LC_User LC_DocSrc LL_DetJournal 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         LC_FiscalYear Bn_Close LL_Balanced Bn_Reopen MAIN-BRW LC_Details 
         Bn_Document YEAR-BRW OFFJ-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  IF AVAILABLE GLDOCHDR THEN 
    DISPLAY GLDOCHDR.Fiscal_Year GLDOCHDR.Station_No GLDOCHDR.Doc_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
   {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW 
          FOR EACH {&MAIN-TABLE}
              {&MAIN-WHERE} NO-LOCK.
   GET FIRST MAIN-BRW.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}) NO-ERROR.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   ASSIGN Bn_Close:SENSITIVE  = (LI_CurMonth < 13)
          Bn_ReOpen:SENSITIVE = (LI_PrvMonth <> 0).
   IF LC_FiscalYear = GC_Fiscal AND
      LI_CurMonth > MONTH(TODAY) THEN DO:
      ASSIGN Bn_Close:SENSITIVE  = no.
   END.
   IF LC_FiscalYear = LC_PrvYear AND
      LI_CurMonth = LI_PrvMonth THEN 
      ASSIGN Bn_Close:SENSITIVE  = no.

   OPEN QUERY YEAR-BRW
          FOR EACH T-YEAR.
   DISPLAY YEAR-BRW 
      WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PostBalanced MAIN-WIN 
PROCEDURE PostBalanced :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_UpTo     AS DATE     NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND FIRST GLDOCHDR WHERE GLDOCHDR.Posted   = no
                         AND GLDOCHDR.Balanced = yes
                         AND GLDOCHDR.Doc_Date >= LD_From 
                         AND GLDOCHDR.Doc_Date <= LD_To NO-LOCK NO-ERROR.   
   IF AVAILABLE GLDOCHDR THEN DO:
      ASSIGN LD_UpTo = MINIMUM(LD_To,TODAY)
             LC_Work = LC_FilesLoc + 
                       "DP" + STRING(YEAR(TODAY),"9999") + 
                              STRING(MONTH(TODAY),"99")  +
                              STRING(DAY(TODAY),"99")
             LC_File = LC_Work + ".PRN"
             LL_ReportOnly = yes
             LI_Work = 0.
      MESSAGE "Generate Report ONLY Before REAL Posting is Done." SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_ReportOnly.
      ASSIGN LI_Started = TIME
             LC_Started = STRING(LI_Started,"HH:MM:SS")
             LC_Ended   = ""
             LC_ELAPSED = ""
             LI_NbrDone:LABEL = "Done"
             LC_Work    = (IF LL_ReportOnly THEN "(Report Only)" ELSE "").

      /* Count Records */
      {incl\DBCount.i &DB-TABLE     = "GLDOCHDR" 
                    &WHERE-CLAUSE = "WHERE GLDOCHDR.Posted = no AND GLDOCHDR.Balanced = yes AND GLDOCHDR.Doc_Date >= LD_From AND GLDOCHDR.Doc_Date <= LD_UpTo" 
                    &COUNTER      = "LI_NbrRecords"}

      DISPLAY LI_NbrRecords
              LC_Started
              LC_Ended
              LC_Elapsed
         WITH FRAME MAIN-FRAME.
      
      RUN SYSLOG IN DQ-LIB1 ("POSTING A/C DOCUMENTS UP TO: " + STRING(LD_UpTo, "99/99/9999") + " - Started (File: " + LC_File + ")" + LC_Work).
      {incl\wait.i}

      RUN Post_Documents (LD_From, LD_UpTo, no).
      
      ASSIGN LC_WORK = RETURN-VALUE
             LL_Work = session:set-wait-state("").
      IF LC_WORK = "ERROR" THEN DO:
         RUN SYSLOG IN DQ-LIB1 ("POSTING A/C DOCUMENTS UP TO: " + STRING(LD_UpTo, "99/99/9999") + 
                                " " + LC_Work + " - DONE w/ERROR(s).").
      END.
      ELSE DO:
         RUN SYSLOG IN DQ-LIB1 ("POSTING A/C DOCUMENTS UP TO: " + STRING(LD_UpTo, "99/99/9999") + 
                                " " + LC_Work + " - SUCCESSFULY DONE.").
      END.
   END.
   
   RUN Open_Query.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Post_Documents MAIN-WIN 
PROCEDURE Post_Documents :
/* -----------------------------------------------------------
     Purpose:  POST Balanced Documents
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
DEF INPUT PARAMETER   PD_From       AS DATE    NO-UNDO.
DEF INPUT PARAMETER   PD_To         AS DATE    NO-UNDO.
DEF INPUT PARAMETER   PL_CloseMonth AS LOG     NO-UNDO.

DEF VAR LC_WORK    AS CHAR NO-UNDO.
DEF VAR LI_Done    AS INT  NO-UNDO.
DEF VAR LI_Month   AS INT  NO-UNDO.
DEF VAR LD_Date    AS DATE NO-UNDO.
DEF VAR LC_Today   AS DATE NO-UNDO.
DEF VAR LL_Error   AS LOG  NO-UNDO.
DEF VAR LI_Error   AS INT  NO-UNDO.
DEF VAR LC_Error   AS CHAR NO-UNDO.
DEF VAR LC_DocNo   AS CHAR NO-UNDO.
DEF VAR LC_Header  AS CHAR NO-UNDO.

IF PL_CloseMonth
   THEN ASSIGN LC_Header = "CLOSING " + CAPS(LC_CurMonth).
   ELSE ASSIGN LC_Header = "POSTING UNTIL: " + STRING(PD_To, "99/99/9999").
ASSIGN LC_Header = LC_Header + 
                   (IF LL_ReportOnly THEN " (REPORT ONLY)" ELSE " (REAL RUN)").
FORM HEADER
     GC_CoName         FORMAT "X(50)"
     "Page:" AT 65 PAGE-NUMBER(REPORT-1) FORMAT ">>,>>9" SKIP
     "Date:" AT 65 TODAY FORMAT "99/99/9999" SKIP
     LC_Header         AT 20 FORMAT "X(50)" SKIP(1)
     "POSTING ACCOUNTING DOCUMENTS" AT 20 
     "Time:" AT 65 STRING(TIME,"HH:MM:SS") FORMAT "X(10)" SKIP(1)
     WITH FRAME REPORT1-HEADER PAGE-TOP NO-BOX NO-LABELS
                WIDTH 120 STREAM-IO.
FORM HEADER
     FILL("_",80) FORMAT "X(80)" SKIP
     "Ref:" AT 1
        LC_File FORMAT "X(40)"
     "By:" TO 60 
        GC_UserID FORMAT "X(18)" 
     WITH FRAME REPORT1-FOOTER PAGE-BOTTOM NO-BOX NO-LABELS
                WIDTH 120 STREAM-IO.
ASSIGN LI_Done  = 0
       LI_Error = 0.

OUTPUT STREAM REPORT-1 TO VALUE(LC_FILE) NO-ECHO PAGED PAGE-SIZE 66.
VIEW   STREAM REPORT-1 FRAME REPORT1-HEADER.

MAIN-LOOP:
FOR EACH GLDOCHDR WHERE GLDOCHDR.Posted   = no
                    AND GLDOCHDR.Balanced = yes
                    AND GLDOCHDR.Doc_Date >= PD_From 
                    AND GLDOCHDR.Doc_Date <= PD_To:
   ASSIGN LL_Error = yes.
   MAKE-POSTING:
   DO TRANSACTION 
      ON ERROR  UNDO MAKE-POSTING, LEAVE MAIN-LOOP
      ON ENDKEY UNDO MAKE-POSTING, LEAVE MAIN-LOOP
      ON STOP   UNDO MAKE-POSTING, LEAVE MAIN-LOOP
      ON QUIT   UNDO MAKE-POSTING, LEAVE MAIN-LOOP:

      ASSIGN LI_Month = MONTH(GLDOCHDR.Doc_Date)
             LI_Done = LI_Done + 1
             LI_NbrDone = LI_Done
             LC_Error = ""
             LC_DocNo = STRING(GLDOCHDR.Station_No, "99") + "/" + 
                        STRING(GLDOCHDR.Doc_No,"9999999").

      DISPLAY LI_NbrDone
              GLDOCHDR.Doc_Date
              GLDOCHDR.Station_No
              GLDOCHDR.Doc_No
         WITH FRAME MAIN-FRAME.

      IF NOT LL_ReportOnly THEN DO:
         ASSIGN GLDOC-REC = RECID(GLDOCHDR).
         RUN acc\gl\Doc-Post.p (GLDOC-REC).
         IF RETURN-VALUE = "ERROR" THEN DO:
            IF LINE-COUNTER(REPORT-1) >= (PAGE-SIZE(REPORT-1) - 8) THEN DO:
               VIEW STREAM REPORT-1 FRAME REPORT1-FOOTER.  
               PAGE STREAM REPORT-1.
            END.
            ASSIGN LI_Error = LI_Error + 1
                   LC_Error = "NOT POSTED".
            DISPLAY STREAM REPORT-1
                    LI_Done AT 5 FORMAT ">>>,>>9" LABEL "#Docum."
                    GLDOCHDR.Doc_Date      LABEL "Doc.Date"
                    LC_DocNo               LABEL "Document #" FORMAT "X(11)"
                    GLDOCHDR.Nbr_Details   LABEL "#Tr" 
                    GLDOCHDR.LC_Debit      LABEL "Total Local C/Y"
                    LC_Error               LABEL "Notes"  FORMAT "X(50)"
               WITH FRAME REPORT1-LINE DOWN
                          WIDTH 120 NO-BOX STREAM-IO.
            UNDO MAKE-POSTING, NEXT MAIN-LOOP.
         END.
         ASSIGN GLDOCHDR.Posted = yes.
         IF YEAR(GLDOCHDR.Doc_Date) = INTEGER(GC_Fiscal) - 1 THEN DO: /* Prev. Year */
            RUN acc\gl\UpAccBBF.p (GLDOC-REC).
            IF RETURN-VALUE = "ERROR" THEN DO:
               IF LINE-COUNTER(REPORT-1) >= (PAGE-SIZE(REPORT-1) - 8) THEN DO:
                  VIEW STREAM REPORT-1 FRAME REPORT1-FOOTER.  
                  PAGE STREAM REPORT-1.
               END.
               ASSIGN LI_Error = LI_Error + 1
                      LC_Error = "ADJ. CURRENT YEAR BAL. FAILED.".
               DISPLAY STREAM REPORT-1
                       LI_Done AT 5 FORMAT ">>>,>>9" LABEL "#Docum."
                       GLDOCHDR.Doc_Date      LABEL "Doc.Date"
                       LC_DocNo               LABEL "Document #" FORMAT "X(11)"
                       GLDOCHDR.Nbr_Details   LABEL "#Tr" 
                       GLDOCHDR.LC_Debit      LABEL "Total Local C/Y"
                       LC_Error               LABEL "Notes"  FORMAT "X(50)"
                  WITH FRAME REPORT1-LINE DOWN
                             WIDTH 120 NO-BOX STREAM-IO.
               UNDO MAKE-POSTING, NEXT MAIN-LOOP.
            END.
         END.
      END.
      ELSE DO:
         ASSIGN GLDOC-REC = RECID(GLDOCHDR).
         RUN acc\gl\Doc-Chck.p (GLDOC-REC).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LI_Error = LI_Error + 1
                   LC_Error = "NOT POSTED - " + RETURN-VALUE.
            IF LINE-COUNTER(REPORT-1) >= (PAGE-SIZE(REPORT-1) - 8) THEN DO:
               VIEW STREAM REPORT-1 FRAME REPORT1-FOOTER.  
               PAGE STREAM REPORT-1.
            END.
            DISPLAY STREAM REPORT-1
                    LI_Done AT 5 FORMAT ">>>,>>9" LABEL "#Docum."
                    GLDOCHDR.Doc_Date      LABEL "Doc.Date"
                    LC_DocNo               LABEL "Document #" FORMAT "X(11)"
                    GLDOCHDR.Nbr_Details   LABEL "#Tr" 
                    GLDOCHDR.LC_Debit      LABEL "Total Local C/Y"
                    LC_Error               LABEL "Notes"  FORMAT "X(50)"
               WITH FRAME REPORT1-LINE DOWN
                          WIDTH 120 NO-BOX STREAM-IO.
            UNDO MAKE-POSTING, NEXT MAIN-LOOP.
         END.
      END.

      /* LOG Document No as Posted */
      IF LINE-COUNTER(REPORT-1) >= (PAGE-SIZE(REPORT-1) - 8) THEN DO:
         VIEW STREAM REPORT-1 FRAME REPORT1-FOOTER.  
         PAGE STREAM REPORT-1.
      END.
      DISPLAY STREAM REPORT-1
              LI_Done AT 5 FORMAT ">>>,>>9" LABEL "#Docum."
              GLDOCHDR.Doc_Date      LABEL "Doc.Date"
              LC_DocNo               LABEL "Document #" FORMAT "X(11)"
              GLDOCHDR.Nbr_Details   LABEL "#Tr" 
              GLDOCHDR.LC_Debit      LABEL "Total Local C/Y"
              LC_Error               LABEL "Notes"  FORMAT "X(50)"
         WITH FRAME REPORT1-LINE DOWN
                    WIDTH 120 NO-BOX STREAM-IO.

   END. /* MAKE-POSTING: DO TRANSACTION... */
   ASSIGN LL_Error = no.
END. /* MAIN-LOOP: FOR EACH GLDOCHDR... */

IF LI_Error > 0 THEN DO:
   ASSIGN LL_Error = yes.
   DISPLAY STREAM REPORT-1
           "" SKIP(1)
           "*** " AT 5 
           TRIM(STRING(LI_Error,">>>,>>9"))
           "ERROR(s) OCCURED DURING PROCESS ***" SKIP
           "*** MONTH WILL NOT BE CLOSED ***" AT 5  WHEN PL_CloseMonth
         WITH FRAME REPORT1-ERROR DOWN
                    WIDTH 120 NO-BOX NO-LABELS STREAM-IO.
END.
ELSE DO:
   LC_Work = (IF PL_CloseMonth
                 THEN "*** POSTING DOCUMENTS SUCCESSFUL WHILE CLOSING MONTH ***"
                 ELSE "*** POSTING DOCUMENTS SUCCESSFUL ***").
   DISPLAY STREAM REPORT-1
           "" SKIP(1)
           LC_Work AT 5  FORMAT "X(60)"
         WITH FRAME REPORT1-OK DOWN
                    WIDTH 120 NO-BOX NO-LABELS STREAM-IO.
END.
VIEW STREAM REPORT-1 FRAME REPORT1-FOOTER.
OUTPUT STREAM REPORT-1 CLOSE.

ASSIGN LI_ELAPSED = TIME - LI_Started
       LC_ENDED = STRING(TIME, "HH:MM:SS")
       LC_ELAPSED = STRING(LI_ELAPSED, "HH:MM:SS").
DISPLAY LC_Ended
        LC_Elapsed
   WITH FRAME MAIN-FRAME.

ASSIGN LL_Work = no.
MESSAGE "Would you like to View Generated Report?" SKIP(1)
   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
 UPDATE LL_Work.
IF LL_Work THEN DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN util\ViewFile.w (LC_File).
   ASSIGN MAIN-WIN:VISIBLE = yes.
   IF LL_ReportOnly THEN
      OS-DELETE VALUE(LC_File).
END.
RETURN (IF LL_Error THEN "ERROR" ELSE "").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintJournal MAIN-WIN 
PROCEDURE PrintJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_DBTotal      LIKE OFACJOR.LC_TotalDB NO-UNDO.
DEF VAR LD_CRTotal      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LD_Balance      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LD_DailyDB      LIKE OFACJOR.LC_TotalDB NO-UNDO.
DEF VAR LD_DailyCR      LIKE OFACJOR.LC_TotalCR NO-UNDO.
DEF VAR LC_Work         AS CHAR                 NO-UNDO.
DEF VAR LC_Balance      AS CHAR                 NO-UNDO.
DEF VAR LL_Errors       AS LOG                  NO-UNDO.

FORM HEADER
       CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "OFFICIAL JOURNAL FOR " +   ENTRY(MONTH(LD_JrFrom), {incl\Months.i}) + "/" + 
                        STRING(YEAR(LD_JrFrom),"9999") AT 75 FORMAT "X(40)" skip (1)
          "Date " at 1
          "Account" at 12
          "Description" at 24
          "Total Debit / LL" at 87
          "Total Credit / LL" at 105 
          "Balance / LL" at  132
          skip (4)        
                        

/*   "" SKIP(4) */
     WITH FRAME OFFJRN-HEADER PAGE-TOP NO-BOX NO-LABELS
                WIDTH 200 STREAM-IO.

ASSIGN LC_Work    = LC_FilesLoc + 
                    "OJ" + LC_FiscalYear + STRING(MONTH(LD_JrFrom),"99")
       LC_File    = LC_Work + ".PRN"
       LD_DBTotal = 0
       LD_CRTotal = 0.

OUTPUT STREAM REPORT-1 TO VALUE(LC_FILE) NO-ECHO PAGED PAGE-SIZE 66.
VIEW   STREAM REPORT-1 FRAME OFFJRN-HEADER.

DO WITH FRAME MAIN-FRAME:
    FOR EACH OFACJOR WHERE OFACJOR.OA_Date >= LD_JrFrom
                       AND OFACJOR.OA_Date <= LD_JrTo NO-LOCK,
        EACH CHART OF OFACJOR NO-LOCK
        BREAK BY OFACJOR.OA_Date:

        IF FIRST-OF(OFACJOR.OA_Date) THEN DO:
           ASSIGN LD_DailyDB = 0
                  LD_DailyCR = 0.
        END.

        ASSIGN  LD_DailyDB = LD_DailyDB + OFACJOR.LC_TotalDB
                LD_DailyCR = LD_DailyCR + OFACJOR.LC_TotalCR
                LD_Balance = OFACJOR.LC_TotalCR - OFACJOR.LC_TotalDB.

        IF LINE-COUNTER(REPORT-1) >= (PAGE-SIZE(REPORT-1) - 4) THEN DO:
           PAGE STREAM REPORT-1.
        END.

        DISPLAY STREAM REPORT-1
                OFACJOR.OA_Date
                OFACJOR.GL_No
                CHART.GL_Desc
                OFACJOR.LC_TotalDB  WHEN OFACJOR.LC_TotalDB > 0
                OFACJOR.LC_TotalCR  WHEN OFACJOR.LC_TotalCR > 0
                LD_Balance          FORMAT ">>>,>>>,>>>,>>9.99< DR"
           WITH FRAME FRAME-DETAIL DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 200.

        IF LAST-OF(OFACJOR.OA_Date) THEN DO:
           ASSIGN LD_Balance = LD_DailyCR - LD_DailyDB
                  LC_Work    = STRING(OFACJOR.OA_Date, "99/99/9999") + " Totals"
                  LD_DBTotal = LD_DBTotal + LD_DailyDB
                  LD_CRTotal = LD_CRTotal + LD_DailyCR
                  LC_Balance = "".
           IF LD_Balance <> 0 THEN DO:
              ASSIGN LC_Balance = "*** ERROR ***"
                     LL_Errors  = yes.
           END.
           DISPLAY STREAM REPORT-1
                   "" SKIP
                   LC_Work     TO 68        FORMAT "X(17)"
                   LD_DailyDB  AT 85
                   LD_DailyCR 
                   LC_Balance  FORMAT "X(15)" SKIP(1)
           WITH FRAME FRAME-DAILY DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 200.
        END.
    END.
    ASSIGN LD_Balance = LD_CRTotal - LD_DBTotal
           LC_Work    = ENTRY(MONTH(LD_JrFrom), {incl\Months.i}) + "/" + 
                        STRING(YEAR(LD_JrFrom),"9999") + " Totals"
           LC_Balance = "".
    IF LD_Balance <> 0 THEN DO:
       ASSIGN LC_Balance = "*** ERROR ***"
              LL_Errors  = yes.
    END.
           
    DISPLAY STREAM REPORT-1
            "" SKIP
            LC_Work     TO 68               FORMAT "X(21)"
            LD_DBTotal  AT 85
            LD_CRTotal
            LC_Balance  FORMAT "X(15)"
       WITH FRAME FRAME-MONTH DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 200.
    OUTPUT STREAM REPORT-1 CLOSE.
    RUN SYSLOG IN DQ-LIB1 ("OFFICIAL JOURNAL of: " + 
                           ENTRY(MONTH(LD_JrFrom), {incl\Months.i}) + "/" + 
                           STRING(YEAR(LD_JrFrom),"9999") + " Printed" +
                           (IF LL_Errors THEN " w/Errors." ELSE ".")).    
    ASSIGN LL_Work = no
           LC_Work = (IF LL_Errors 
                         THEN "ATTENTION! Journal is NOT BALANCED!" 
                         ELSE "    Official Journal is BALANCED").
    MESSAGE LC_Work SKIP(1)
            "Would you like to View Journal Report?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
    IF LL_Work THEN DO:
       ASSIGN MAIN-WIN:VISIBLE = no.
       RUN util\ViewFile.w (LC_File).
       ASSIGN MAIN-WIN:VISIBLE = yes.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReOpenMonth MAIN-WIN 
PROCEDURE ReOpenMonth :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_OJFrom       AS DATE     NO-UNDO.
DEF VAR LD_OJTo         AS DATE     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LC_FiscalYear = GC_Fiscal THEN
      ASSIGN LC_Work   = SUBSTR(SYSENV.Current_Periods, LI_PrvMonth,1).
   ELSE
      LC_Work = SUBSTR(SYSENV.PrvYr_Periods, LI_PrvMonth,1).
   IF LC_Work = "P" THEN DO:
      RUN ErrorMsg("Official Journal of: " + LC_PrvMonth + " was Printed. Month Cannot be Re-Openned!").
      RETURN "ERROR".
   END.
   IF LI_PrvMonth = 12 THEN 
      ASSIGN LD_OJFrom = DATE(12,01,INTEGER(LC_FiscalYear))
             LD_OJTo   = DATE(12,31,INTEGER(LC_FiscalYear)).
   ELSE
      ASSIGN LD_OJFrom = DATE(LI_PrvMonth,01,INTEGER(LC_FiscalYear))
             LD_OJTo   = DATE((LI_PrvMonth + 1),01,INTEGER(LC_FiscalYear)) - 1.
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN 
         UNDO, RETURN "ERROR".
      IF LC_FiscalYear = GC_Fiscal THEN DO:
         ASSIGN SYSENV.Current_Periods = (IF LI_CurMonth = 1
                                             THEN ""
                                             ELSE SUBSTR(SYSENV.Current_Periods,1,(LI_PrvMonth - 1))).
      END.
      ELSE DO:
         ASSIGN SYSENV.PrvYr_Periods    = (IF LI_CurMonth = 1
                                             THEN ""
                                             ELSE SUBSTR(SYSENV.PrvYr_Periods,1, (LI_PrvMonth - 1))).
      END.
      FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   END.
   {incl\Wait.i}
   ASSIGN LI_Work = 0.
   FOR EACH OFACJOR WHERE OFACJOR.OA_Date >= LD_OJFrom
                      AND OFACJOR.OA_Date <= LD_OJTo:
       DELETE OFACJOR.
       ASSIGN LI_Work = LI_Work + 1.
   END.
   IF LI_Work > 0 THEN DO:
      MESSAGE "Official Journal Records" SKIP
              "From:" LD_OJFrom "To:" LD_OJTo SKIP(1)
              "       were DELETED."
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN LL_Work = session:set-wait-state("").
   RUN SYSLOG IN DQ-LIB1 ("ACC.MONTH: " + LC_PrvMonth + " *** RE-OPENNED ***").   

   RUN SetDates.
   DISPLAY LC_CurMonth LC_PrvMonth LD_From LD_To
      WITH FRAME MAIN-FRAME.
   RUN Open_Query.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetDates MAIN-WIN 
PROCEDURE SetDates :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_MonthsLst   AS CHAR      NO-UNDO.
DEF VAR i              AS INT       NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LC_FiscalYear = GC_Fiscal THEN
      ASSIGN LI_PrvMonth  = LENGTH(TRIM(SYSENV.Current_Periods))
             LC_MonthsLst = STRING(SYSENV.Current_Periods, "X(12)").
   ELSE
      ASSIGN LI_PrvMonth  = LENGTH(TRIM(SYSENV.PrvYr_Periods))
             LC_MonthsLst = STRING(SYSENV.PrvYr_Periods, "X(12)").
   
   IF LI_PrvMonth = 0 THEN
      ASSIGN LC_PrvMonth = ""
             LI_CurMonth = 1.
   ELSE
      ASSIGN LC_PrvMonth = ENTRY(LI_PrvMonth, LC_Months) + "-" + LC_FiscalYear
             LI_CurMonth = (IF LI_PrvMonth = 12 THEN 12 ELSE LI_PrvMonth + 1).

   ASSIGN LC_CurMonth = ENTRY(LI_CurMonth, LC_Months) + "-" + LC_FiscalYear
          LD_First    = DATE(LI_CurMonth, 1, INTEGER(LC_FiscalYear))
          LD_Last     = (IF LI_CurMonth = 12
                            THEN DATE(LI_CurMonth, 31, INTEGER(LC_FiscalYear))
                            ELSE DATE(LI_CurMonth + 1, 1, INTEGER(LC_FiscalYear)) - 1)
          LD_From     = LD_First
          LD_To       = LD_Last.

   FOR EACH T-YEAR:
       DELETE T-YEAR.
   END.
   DO i = 1 TO 12:
      CREATE T-YEAR.
      ASSIGN T-YEAR.T-Month   = i
             T-YEAR.T-Desc    = ENTRY(i, LC_Months)
             LC_Work          = SUBSTR(LC_MonthsLst,i,1)
             T-YEAR.T-Printed = (LC_Work = "P")
             T-YEAR.T-Closed  = (LC_Work <> " ").
   END.
   ASSIGN T-YEAR.T-Desc:LABEL      IN BROWSE YEAR-BRW = "Year: " + LC_FiscalYear
          OFACJOR.LC_TotalDB:LABEL IN BROWSE OFFJ-BRW = " TOTAL   DEBIT /" + LC_LocalCY
          OFACJOR.LC_TotalCR:LABEL IN BROWSE OFFJ-BRW = "TOTAL CREDIT/" + LC_LocalCY
          CHART.GL_Desc:LABEL IN BROWSE OFFJ-BRW = "G/L Movemented in January-" + LC_FiscalYear.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

