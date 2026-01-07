&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE B-WARNINGS LIKE WARNINGS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  Insur\letters\Wrn_extract.w
      PURPOSE:  
   PARAMETERS:  Input        
                Output       
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           Warnings
&SCOPED-DEFINE MAIN-TABLE       b-Warnings
&SCOPED-DEFINE MAIN-KEY         b-Warnings.extract_date
&SCOPED-DEFINE MAIN-LOG         string(b-Warnings.Extract_Date)
&SCOPED-DEFINE MAIN-WHERE       /* WHERE can-do(lc_Waction,warnings.wrn_action),~
                                EACH polcom WHERE polcom.rec_type  = "1"~
                                              AND polcom.product   = warnings.product~
                                              AND polcom.policy_no = warnings.policy_no */
&SCOPED-DEFINE MAIN-BY-1        BY B-WARNINGS.EXTRACT_DATE DESCENDING     
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     b-warnings.Policy_No
&SCOPED-DEFINE M-DESC           b-warnings.wrn_status
&SCOPED-DEFINE MKL              
&SCOPED-DEFINE M-DEL-MSG        "Extracted Warning for policy: " + string(b-warnings.serialno,">>>,>>>,>>9") + "-" + b-warnings.product + "-" + string(b-warnings.policy_no,">>>>>>>9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      YES  
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no 
&SCOPED-DEFINE M-NXT-P          b-warnings.Policy_No

&SCOPED-DEFINE SUB-MODULE       Warnings
&SCOPED-DEFINE CHILD-TABLE      Warnings
&SCOPED-DEFINE CHILD-RELKEY     Warnings.Extract_Date
&SCOPED-DEFINE CHILD-KEY        Warnings.Extract_Date
&SCOPED-DEFINE CHILD-WHERE-DEL  WHERE Warnings.Extract_Date  = b-Warnings.Extract_Date 
&SCOPED-DEFINE CHILD-LOG        STRING(Warnings.Extract_Date) 
 
&SCOPED-DEFINE CHILD-WHERE      WHERE Warnings.Extract_Date = b-Warnings.Extract_Date AND CAN-DO(lc_waction,warnings.wrn_Action)  AND CAN-DO(lc_status,warnings.wrn_status) USE-INDEX warnbyact NO-LOCK  ,~
                                EACH polcom   WHERE polcom.rec_type   = "1" AND polcom.product = warnings.product AND polcom.policy_no = warnings.policy_no NO-LOCK, ~
                                EACH unpaid   WHERE unpaid.refercode  = warnings.refercode AND unpaid.serialno = warnings.serialno NO-LOCK, ~
                                EACH subfyl   WHERE subfyl.sub_serno  = unpaid.serialno NO-LOCK, ~
                                EACH currency WHERE currency.cur_code = polcom.cur_code 
                     
&SCOPED-DEFINE CHILD-BY-1       BY Warnings.Product
&SCOPED-DEFINE CHILD-BY-2       BY Warnings.Policy_no
&SCOPED-DEFINE CHILD-ADD-ONE    FALSE
&SCOPED-DEFINE CKL              Warnings.Extract_Date
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Extracted Warnings for policy : " + STRING(warnings.serialno,">>>,>>>,>>9") + "-" + warnings.product + "-" + string(warnings.policy_no,">>>>>>>9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = NO  
&SCOPED-DEFINE C-NXT-P          Warnings.Policy_no

{thecompanyname.i}

&SCOPED-DEFINE REPORT_LTR-PRL       "INSUR\letters\" + "{&thecompanyname}" + "\LETTERS.PRL" /*"INSUR\LETTERS\Letters.prl"*/
&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"
&SCOPED-DEFINE LETTER-COMA-DLM      ","

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}
{incl\GetProg.i}

{INCL\DQ-LOOKUP.I}
/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN      = 0                      /*     */
       LC_ORDLST_MAIN   = ",1".


DEF VAR LC_MSG                  AS CHAR             NO-UNDO.
DEF VAR MAIN-WIN-h              AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG                 AS WIDGET-HANDLE    NO-UNDO.
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
                                
DEF VAR lc_Waction     AS CHAR  INIT "*"   NO-UNDO.
DEF VAR LC_STATUS      AS CHAR  INIT "*"   NO-UNDO.
DEF VAR ld_Extract     AS DATE             NO-UNDO.
DEF VAR LL_ANSWER      AS LOG              NO-UNDO.
DEF VAR LC_REP_NAME    AS CHAR             NO-UNDO.
DEF VAR LR_RECIDWRN    AS RECID            NO-UNDO.
DEF VAR LI_POLSERNO    AS INT              NO-UNDO.
DEF VAR PL_CANCEL      AS LOG              NO-UNDO.
DEF VAR LC_PRODC       AS CHAR             NO-UNDO.
DEF VAR LC_PRODT       AS CHAR             NO-UNDO.
DEF VAR LC_PROD        AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_WRNACTION   AS CHAR             NO-UNDO.
DEF VAR LC_code        AS CHAR             NO-UNDO.
DEF VAR lc_deduct_Desc AS CHAR             NO-UNDO.
DEF VAR LC_PAIDUP      AS CHAR             NO-UNDO.

DEFINE STREAM r-stream.

DEF BUFFER BF-WARNINGS  FOR WARNINGS.
DEF BUFFER Bpolcom      FOR POLCOM.
DEF TEMP-TABLE T-DOCDET LIKE DOCDET
    FIELD T-FILTER AS CHAR
    FIELD T-LANG   AS CHAR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES WARNINGS POLCOM UNPAID SUBFYL CURRENCY CODES ~
B-WARNINGS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW WARNINGS.Product ~
WARNINGS.Policy_No POLCOM.PolicyName SUBFYL.Endors_No CURRENCY.Cur_Short ~
SUBFYL.FC_Total CODES.Eng_Full WARNINGS.Ltr_Ref + "-" + WARNINGS.Ltr_Typ ~
WARNINGS.wrn_lapsdate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH WARNINGS ~
      WHERE Warnings.extract_date = b-Warnings.Extract_Date and ~
can-do(lc_waction,warnings.wrn_Action) and ~
can-do(lc_status,warnings.wrn_status) ~
 USE-INDEX warnbyact  NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Rec_Type = "1" AND  POLCOM.Product = WARNINGS.Product ~
AND POLCOM.Policy_No = WARNINGS.Policy_No NO-LOCK, ~
      EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode  ~
AND UNPAID.SerialNo = WARNINGS.SerialNo NO-LOCK, ~
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "WRN_ACTION" ~
  AND CODES.Code = WARNINGS.Wrn_Action NO-LOCK ~
    BY WARNINGS.Product ~
       BY WARNINGS.Policy_No
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH WARNINGS ~
      WHERE Warnings.extract_date = b-Warnings.Extract_Date and ~
can-do(lc_waction,warnings.wrn_Action) and ~
can-do(lc_status,warnings.wrn_status) ~
 USE-INDEX warnbyact  NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Rec_Type = "1" AND  POLCOM.Product = WARNINGS.Product ~
AND POLCOM.Policy_No = WARNINGS.Policy_No NO-LOCK, ~
      EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode  ~
AND UNPAID.SerialNo = WARNINGS.SerialNo NO-LOCK, ~
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "WRN_ACTION" ~
  AND CODES.Code = WARNINGS.Wrn_Action NO-LOCK ~
    BY WARNINGS.Product ~
       BY WARNINGS.Policy_No.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW WARNINGS POLCOM UNPAID SUBFYL ~
CURRENCY CODES
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW WARNINGS
&Scoped-define SECOND-TABLE-IN-QUERY-CHILD-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-CHILD-BRW UNPAID
&Scoped-define FOURTH-TABLE-IN-QUERY-CHILD-BRW SUBFYL
&Scoped-define FIFTH-TABLE-IN-QUERY-CHILD-BRW CURRENCY
&Scoped-define SIXTH-TABLE-IN-QUERY-CHILD-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW B-WARNINGS.Extract_Date ~
B-WARNINGS.Wrn_Status 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH B-WARNINGS NO-LOCK ~
    BY B-WARNINGS.Extract_Date DESCENDING
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH B-WARNINGS NO-LOCK ~
    BY B-WARNINGS.Extract_Date DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW B-WARNINGS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW B-WARNINGS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS WARNINGS.Extract_Date WARNINGS.Policy_No ~
WARNINGS.Product 
&Scoped-define ENABLED-TABLES WARNINGS
&Scoped-define FIRST-ENABLED-TABLE WARNINGS
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child 
&Scoped-Define DISPLAYED-FIELDS WARNINGS.Extract_Date WARNINGS.Policy_No ~
WARNINGS.Product 
&Scoped-define DISPLAYED-TABLES WARNINGS
&Scoped-define FIRST-DISPLAYED-TABLE WARNINGS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-4 RECT-161 Rd_Wrn_Status Bn_update 
&Scoped-define List-5 cb_Prod F_pol 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 1.86.

DEFINE BUTTON Bn_Export 
     LABEL "Export to Excel" 
     SIZE 23.6 BY 1 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Bn_extract 
     LABEL "&Extract" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Bn_generate 
     LABEL "&Confirm Extraction" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_modify 
     LABEL "&Modify Policy Status" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_PRT 
     LABEL "&Print Letters" 
     SIZE 23.6 BY 1 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Bn_Revive 
     LABEL "&Reinstate Policy" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_skipwrng 
     LABEL "Manual &Letter" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_Unpaid 
     LABEL "&Unpaid":L 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_update 
     LABEL "&Update Status" 
     SIZE 16 BY 1
     FONT 4.

DEFINE BUTTON Bn_warnglst 
     LABEL "Print &Warning List" 
     SIZE 23.6 BY 1 TOOLTIP "Search in Down Payments file"
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE cb_action AS CHARACTER FORMAT "X(256)":U 
     LABEL "Action" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 48.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cb_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 37.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cb_status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 21.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_pol AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Policy #" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 1.8 BY .19
     FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE VARIABLE RD_nonpay AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Automatic Premium Loan(full cover)", "A":U,
"Extended Death Term Cover", "B":U,
"Pure Extented Investment", "C":U
     SIZE 39.2 BY 3
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Rd_Wrn_Status AS CHARACTER INITIAL "W" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Generated", "D":U,
"Waiting", "W":U,
"Cancelled", "C":U
     SIZE 16.6 BY 3
     FGCOLOR 1 .

DEFINE RECTANGLE r-nonpay
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.4 BY 3.57.

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 3.57.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 121 BY 3.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 146.4 BY 1.86.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.6 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      WARNINGS, 
      POLCOM, 
      UNPAID, 
      SUBFYL, 
      CURRENCY, 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      B-WARNINGS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      WARNINGS.Product FORMAT "X(3)":U
      WARNINGS.Policy_No FORMAT ">>>>>>>9":U WIDTH 9
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(35)":U
      SUBFYL.Endors_No COLUMN-LABEL "Receipt" FORMAT ">>>>>>>9":U
            WIDTH 8.8
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(5)":U
      SUBFYL.FC_Total FORMAT "->>>,>>>,>>>,>>9.99<":U
      CODES.Eng_Full COLUMN-LABEL "Warning Action" FORMAT "X(27)":U
      WARNINGS.Ltr_Ref + "-" + WARNINGS.Ltr_Typ COLUMN-LABEL "Letter Type" FORMAT "x(27)":U
      WARNINGS.wrn_lapsdate FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 121.2 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .57.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      B-WARNINGS.Extract_Date COLUMN-LABEL "Extraction" FORMAT "99/99/9999":U
            WIDTH 13
      B-WARNINGS.Wrn_Status COLUMN-LABEL "Status" FORMAT "X(1)":U
            WIDTH 6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 24.4 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 29.4 ROW 1.43
         SIZE 64.4 BY 7.79
         FONT 9
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     WARNINGS.SerialNo AT ROW 1.48 COL 14.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     WARNINGS.Extract_Date AT ROW 1.71 COL 63.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     WARNINGS.ReferCode AT ROW 2.86 COL 14.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B-WARNINGS.Extract_Date AT ROW 3.81 COL 63.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     WARNINGS.Product AT ROW 4.76 COL 14.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
     WARNINGS.Policy_No AT ROW 4.76 COL 34 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 6.81 COL 19.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 6.81 COL 34.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 6.81 COL 54.8
     BN_Prev_Main AT ROW 6.81 COL 60.4
     BN_Next_Main AT ROW 6.81 COL 66
     BN_Last_Main AT ROW 6.81 COL 71.6
     B_HELP_MAIN AT ROW 6.81 COL 77.6 HELP
          "Help"
     RECT-8 AT ROW 6.52 COL 17.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 23.4 ROW 2.52
         SIZE 90.8 BY 9.05
         FONT 8
         TITLE "Warnings":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     WARNINGS.Extract_Date AT ROW 1.24 COL 23.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.1
     WARNINGS.Policy_No AT ROW 2.33 COL 21.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.1
     WARNINGS.Product AT ROW 3.43 COL 21.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.1
     B_OK_CHILD AT ROW 4.86 COL 4.2 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 4.86 COL 21.6 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 4.95 COL 42.8 HELP
          "first"
     BN_Prev_Child AT ROW 4.95 COL 48.4 HELP
          "previous"
     BN_Next_Child AT ROW 4.95 COL 54 HELP
          "next"
     BN_Last_Child AT ROW 4.95 COL 59.6 HELP
          "last"
     B_HELP_CHILD AT ROW 4.95 COL 66.6 HELP
          "Help"
     RECT-2 AT ROW 4.62 COL 2.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 9.6 ROW 1.29
         SIZE 76.4 BY 6.81
         FONT 8
         TITLE "Detail":L.

DEFINE FRAME MAIN-FRAME
     RD_nonpay AT ROW 19 COL 82.6 NO-LABEL
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 123.8 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 129.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 135 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 140.6 HELP
          "Exit this Process"
     cb_status AT ROW 3.71 COL 37.4 COLON-ALIGNED
     cb_action AT ROW 3.71 COL 77.6 COLON-ALIGNED
     Bn_extract AT ROW 3.71 COL 130 HELP
          "Extract Warnings"
     cb_Prod AT ROW 4.95 COL 37.4 COLON-ALIGNED
     MAIN-BRW AT ROW 6.38 COL 2 HELP
          "Extraction Date"
     F_pol AT ROW 4.91 COL 108.8 COLON-ALIGNED
     CHILD-BRW AT ROW 6.38 COL 27.6 HELP
          "Select Record"
     Bn_modify AT ROW 18.76 COL 21.2 HELP
          "Modify Policy"
     Bn_warnglst AT ROW 18.71 COL 124.8 HELP
          "Letter Printing"
     Rd_Wrn_Status AT ROW 18.95 COL 46.2 NO-LABEL
     Bn_update AT ROW 19.05 COL 62.4 HELP
          "Update Status"
     Bn_skipwrng AT ROW 20 COL 21.2 HELP
          "Modify Policy"
     Bn_generate AT ROW 22.14 COL 124.8 HELP
          "Confirm Extraction"
     Bn_Unpaid AT ROW 21.19 COL 21.2 HELP
          "Outstanding Premiums"
     Bn_PRT AT ROW 19.86 COL 124.8 HELP
          "Letter Printing"
     ORDER-FILL AT ROW 1.57 COL 116.4 NO-LABEL
     Bn_Export AT ROW 21 COL 124.8 HELP
          "Letter Printing"
     Bn_Revive AT ROW 22.43 COL 21.2 HELP
          "Revive Policy"
     RECT-161 AT ROW 18.67 COL 45
     RECT-9 AT ROW 3.24 COL 27.6
     TOOLBAR-RECT AT ROW 1.14 COL 1.8
     r-nonpay AT ROW 18.67 COL 81
    WITH 1 DOWN KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.8 BY 22.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-WARNINGS T "?" ? ims WARNINGS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Warning Extraction and Letters Generation"
         COLUMN             = 51.6
         ROW                = 4.43
         HEIGHT             = 22.81
         WIDTH              = 149.8
         MAX-HEIGHT         = 32.86
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.86
         VIRTUAL-WIDTH      = 204.8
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
/* REPARENT FRAME */
ASSIGN FRAME CHILD-UPDATE-FRAME:FRAME = FRAME MAIN-UPDATE-FRAME:HANDLE.

/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW cb_Prod MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW F_pol MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

/* SETTINGS FOR BUTTON Bn_generate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_modify IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Revive IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_skipwrng IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_update IN FRAME MAIN-FRAME
   4                                                                    */
ASSIGN 
       B_Add:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Delete:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Edit:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Warnings-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Open:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

ASSIGN 
       B_ORDER:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "0".

/* SETTINGS FOR COMBO-BOX cb_Prod IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       CHILD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3
       CHILD-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME         = 0.

/* SETTINGS FOR FILL-IN F_pol IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET RD_nonpay IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET Rd_Wrn_Status IN FRAME MAIN-FRAME
   4                                                                    */
/* SETTINGS FOR RECTANGLE RECT-161 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR FILL-IN WARNINGS.Policy_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN WARNINGS.Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN WARNINGS.ReferCode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN WARNINGS.SerialNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.WARNINGS,ims.POLCOM WHERE ims.WARNINGS ...,ims.UNPAID WHERE ims.WARNINGS ...,ims.SUBFYL WHERE ims.UNPAID ... ...,ims.CURRENCY WHERE ims.POLCOM ...,ims.CODES WHERE ims.WARNINGS ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,,,"
     _OrdList          = "ims.WARNINGS.Product|yes,ims.WARNINGS.Policy_No|yes"
     _Where[1]         = "Warnings.extract_date = b-Warnings.Extract_Date and
can-do(lc_waction,warnings.wrn_Action) and
can-do(lc_status,warnings.wrn_status)
 USE-INDEX warnbyact "
     _JoinCode[2]      = "ims.POLCOM.Rec_Type = ""1"" AND  ims.POLCOM.Product = WARNINGS.Product
AND ims.POLCOM.Policy_No = WARNINGS.Policy_No"
     _JoinCode[3]      = "UNPAID.ReferCode = WARNINGS.ReferCode 
AND UNPAID.SerialNo = WARNINGS.SerialNo"
     _JoinCode[4]      = "SUBFYL.Sub_SerNo  = UNPAID.SerialNo"
     _JoinCode[5]      = "ims.CURRENCY.Cur_Code =  POLCOM.Cur_Code"
     _JoinCode[6]      = "ims.CODES.Tbl_Name = ""WRN_ACTION""
  AND ims.CODES.Code = WARNINGS.Wrn_Action"
     _FldNameList[1]   = ims.WARNINGS.Product
     _FldNameList[2]   > ims.WARNINGS.Policy_No
"WARNINGS.Policy_No" ? ? "integer" ? ? ? ? ? ? no ? no no "9" yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(35)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "Receipt" ? "integer" ? ? ? ? ? ? no ? no no "8.8" yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(5)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   = ims.SUBFYL.FC_Total
     _FldNameList[7]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Warning Action" "X(27)" "character" ? ? ? ? ? ? no "Warning Action" no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"WARNINGS.Ltr_Ref + ""-"" + WARNINGS.Ltr_Typ" "Letter Type" "x(27)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   = ims.WARNINGS.wrn_lapsdate
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "B-WARNINGS"
     _Options          = "NO-LOCK"
     _OrdList          = "B-WARNINGS.Extract_Date|no"
     _FldNameList[1]   > Temp-Tables.B-WARNINGS.Extract_Date
"B-WARNINGS.Extract_Date" "Extraction" ? "date" ? ? ? ? ? ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B-WARNINGS.Wrn_Status
"B-WARNINGS.Wrn_Status" "Status" ? "character" ? ? ? ? ? ? no ? no no "6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Detail */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Warnings */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Export
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Export MAIN-WIN
ON CHOOSE OF Bn_Export IN FRAME MAIN-FRAME /* Export to Excel */
DO:
  RUN PRT_ToFile.
  MESSAGE "File was exported under c:\ims\letters.txt".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_extract MAIN-WIN
ON CHOOSE OF Bn_extract IN FRAME MAIN-FRAME /* Extract */
DO:
   DO WITH FRAME MAIN-FRAME:
      RUN SetWrnDate.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      RUN Check_wrn.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      RUN Insur\Letters\WrnExtract.p (INPUT Ld_Extract).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE " Extraction Failed!".
      END.
      RUN Prepare_Temp.
      CB_action:SCREEN-VALUE = "All".
      APPLY "value-changed" TO CB_action.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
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
&Scoped-define SELF-NAME Bn_generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_generate MAIN-WIN
ON CHOOSE OF Bn_generate IN FRAME MAIN-FRAME /* Confirm Extraction */
DO:
     MESSAGE "Are You Sure You Want To Confirm Extraction?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                UPDATE LL_ANSWER.
     IF NOT LL_ANSWER THEN RETURN NO-APPLY.
     RUN Generate.
     IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
     RUN Prepare_temp.
     RUN Open_Query.
     APPLY "Value-Changed" TO Main-Brw.
     APPLY "Value-Changed" TO CHILD-Brw.
     RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_modify
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_modify MAIN-WIN
ON CHOOSE OF Bn_modify IN FRAME MAIN-FRAME /* Modify Policy Status */
DO:
DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.
  ASSIGN MAIN-WIN:VISIBLE = NO.
  ASSIGN LC_Program = "INSUR\LETTERS\POL_WRN.W"
         LC_Program = GetProgram(LC_Program, GL_Develop)
         LI_POLSERNO = (IF AVAILABLE POLCOM THEN POLCOM.POL_SERNO ELSE 0).
  RUN VALUE(LC_Program) (LI_POLSERNO,"EDIT",MAIN-WIN,OUTPUT PL_CANCEL).
  ASSIGN MAIN-WIN:VISIBLE = YES.
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  /*RUN INSUR\LETTERS\POL_WRN.W(BUFFER POLCOM,"EDIT").*/
  IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Update Returned error".
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
  RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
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
&Scoped-define SELF-NAME Bn_PRT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRT MAIN-WIN
ON CHOOSE OF Bn_PRT IN FRAME MAIN-FRAME /* Print Letters */
DO:
/*
    FIND FIRST LETTERS WHERE Letters.Ltrtype = ENTRY(1,WARNINGS.Ltr_REF,"/")
                    and Letters.LtrRef   = substring(WARNINGS.Ltr_REF, length(ENTRY(1,WARNINGS.Ltr_REF,"/")) + 2) .
    MESSAGE Letters.Cor_Lang.*/

  RUN print_letters.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Revive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Revive MAIN-WIN
ON CHOOSE OF Bn_Revive IN FRAME MAIN-FRAME /* Reinstate Policy */
DO:
  IF NOT AVAIL WARNINGS OR NOT AVAIL POLCOM THEN RETURN "".
  MESSAGE "Policy is set to paid up!"
          "Are You Sure You Want To Reinstate it"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                UPDATE LL_ANSWER.
  IF NOT LL_ANSWER THEN RETURN NO-APPLY.
  FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAIL SMAALP THEN DO:
      IF LOCKED SMAALP THEN DO:
          MESSAGE "Someone is Locking the Policy!" SKIP
                  "Please try Again Later".
          RETURN NO-APPLY.
      END.
      ELSE DO:
          MESSAGE "Policy not available".
          RETURN NO-APPLY.
      END.
  END.
  ASSIGN SMAALP.Wrn_Detail = DQ-SETENTRY("Paid-Up",SMAALP.Wrn_Detail ,"", "=|").

  /*FIND CURRENT polcom EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAIL polcom THEN DO:
      IF LOCKED polcom THEN DO:
          MESSAGE "Someone is Locking the Policy!" SKIP
                  "Please try Again Later".
          RETURN NO-APPLY.
      END.
      ELSE DO:
          MESSAGE "Policy not available".
          RETURN NO-APPLY.
      END.
  END.
  ASSIGN Polcom.STATUS_Code = "I".
  FIND CURRENT polcom NO-LOCK NO-ERROR.*/
  RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_skipwrng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_skipwrng MAIN-WIN
ON CHOOSE OF Bn_skipwrng IN FRAME MAIN-FRAME /* Manual Letter */
DO:
  /*RETURN "".*/
  /* TO ACTIVATE THIS CODE THE OLD_WRN.W SHOULD BE MODIFIED TO GET THE LETTER DATE */
  DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.

 /* IF NOT AVAIL Polcom THEN RETURN NO-APPLY.
  FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT Product.ALProduct THEN RETURN NO-APPLY.  */
  ASSIGN MAIN-WIN:VISIBLE = NO
         LC_Program = "INSUR\LETTERS\OLD_WRN.W"
         LC_Program = GetProgram(LC_Program, GL_Develop)
         LI_POLSERNO = (IF AVAILABLE POLCOM THEN POLCOM.POL_SERNO ELSE 0).
  RUN VALUE(LC_Program) (LI_POLSERNO,"EDIT",MAIN-WIN,OUTPUT PL_CANCEL).
  ASSIGN MAIN-WIN:VISIBLE = YES.
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Creating Old Warnings Returned error".
      APPLY "ENTRY" TO MAIN-BRW.
      RETURN NO-APPLY.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
  RUN prepare_temp.
  RUN Open_Query.
  
  

    /*ASSIGN LR_RECIDWRN = RECID(WARNINGS).
    RUN CREAT_OLDWRNG.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    MESSAGE "Old Warnings Generated For Policy: " + POLCOM.PRODUCT + "/" + STRING(polcom.policy_no).
    RUN Open_Query.*/
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid MAIN-WIN
ON CHOOSE OF Bn_Unpaid IN FRAME MAIN-FRAME /* Unpaid */
DO:
   DEF VAR LC_Program      AS CHAR     NO-UNDO.
   IF AVAILABLE polcom THEN DO:
       ASSIGN LC_Program = GetProgram("insur\UnpPol.w", GL_Develop).   
       ASSIGN MAIN-WIN:VISIBLE = NO.
       RUN VALUE(LC_Program) (POLCOM.Product, POLCOM.Policy_No, MAIN-WIN).
       ASSIGN MAIN-WIN:VISIBLE = YES.
       ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
       APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_update
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_update MAIN-WIN
ON CHOOSE OF Bn_update IN FRAME MAIN-FRAME /* Update Status */
DO:
  RUN UPDATE_STATUS.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  APPLY "VALUE-CHANGED" TO CHILD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_warnglst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_warnglst MAIN-WIN
ON CHOOSE OF Bn_warnglst IN FRAME MAIN-FRAME /* Print Warning List */
DO:
  RUN PRT_Warnings.
  IF RETURN-VALUE <> "" THEN DO:
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
  RUN Open_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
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
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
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
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
  {incl\TM-Open.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
/*    ASSIGN LC_TYPE = "*"                     */
/*           {INCL\SETCOMBO.I lc_type cb_type} */
/*           cb_type:SCREEN-VALUE = cb_type.   */

   {incl\TM-Order.i}
/*    ASSIGN LC_ORDER = ORDER-RADIO. */
/*    RUN VC_RADIO.                  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_action
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_action MAIN-WIN
ON VALUE-CHANGED OF cb_action IN FRAME MAIN-FRAME /* Action */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_Waction CB_action}.
   RUN Open_query.
   APPLY "value-changed" TO main-brw.
   APPLY "value-changed" TO CHILD-brw.
   RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_Prod MAIN-WIN
ON VALUE-CHANGED OF cb_Prod IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_PROD CB_PROD}.
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cb_status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cb_status MAIN-WIN
ON VALUE-CHANGED OF cb_status IN FRAME MAIN-FRAME /* Status */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\GETCOMBO.I LC_status CB_status}.
   RUN Open_query.
   APPLY "value-changed" TO main-brw.
   APPLY "value-changed" TO CHILD-brw.
   RUN Update_Buttons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
/*   {incl\TM-MNEnt.i} */
    {incl\tm-fixavc.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  /* {incl\TM-MNVCh.i}*/
   IF AVAILABLE WARNINGS THEN DO:
       VIEW {&LIST-4} .
       ASSIGN Rd_Wrn_Status:SCREEN-VALUE = WARNINGS.Wrn_Status
              Rd_Wrn_Status.
   END.
   ELSE HIDE {&LIST-4} .
   RUN Update_Buttons.  
   RUN FILL_RD_Nonpay.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_pol
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_pol MAIN-WIN
ON LEAVE OF F_pol IN FRAME MAIN-FRAME /* Policy # */
DO:
    ASSIGN {&SELF-NAME}.
    IF LC_prod = "*" THEN DO:
        MESSAGE "Please specify a Product!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.
    RUN FIND_WRN.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   /*{incl\tm-fixavc.i}*/ /*????????????*/
   /*APPLY "value-changed" TO CHILD-brw.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-MNVCh.i}
  APPLY "VALUE-CHANGED" TO CHILD-BRW.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rd_Wrn_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rd_Wrn_Status MAIN-WIN
ON VALUE-CHANGED OF Rd_Wrn_Status IN FRAME MAIN-FRAME
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
 MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100. 
{incl\TM-MainB.i}

{incl\IPAppLib.i}                       /* Application Common Library   */
{incl\TM-IPLib.i}                       /* TBLMAINT  Template Library   */
{insur\Letters\Wrn_Extract.msc}         /* Warnings SPECIAL Code  */
{incl\Void.i}                           /* CHILD Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_wrn MAIN-WIN 
PROCEDURE Check_wrn :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  FIND FIRST WARNINGS WHERE WARNINGS.EXTRACT_DATE = LD_EXTRACT
                        AND WARNINGS.WRN_STATUS   = "D"    
                        USE-INDEX WarnByStat NO-LOCK NO-ERROR.
  IF AVAIL WARNINGS THEN DO:
     MESSAGE "Warnings for the required date are Already Processed".
     RETURN  "ERROR".
  END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Combo-Action MAIN-WIN 
PROCEDURE Combo-Action :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_list AS CHAR NO-UNDO.
DEF BUFFER CODES FOR CODES.
DO WITH FRAME MAIN-FRAME:
    /****** For Action Combo********************/
   ASSIGN LC_WORK = "*"
          LC_LIST = "All".
    FOR EACH codes WHERE codes.tbl_name = "Wrn_Action" NO-LOCK  BY INT(codes.CODE):
       ASSIGN LC_WORK = LC_WORK + "," + Codes.CODE
              LC_List = LC_List + "," + Codes.Eng_full.
    END.
    ASSIGN cb_action:PRIVATE-DATA = LC_LIST + "|" + LC_WORK.
    ASSIGN LC_Waction = "*".
    
    ASSIGN {INCL\INICOMBO.I CB_Action}
           {INCL\SETCOMBO.I LC_Waction CB_Action}.
           CB_Action:SCREEN-VALUE = cb_action.
   
    /****** For Status Combo********************/
    ASSIGN LC_WORK = "*"
           LC_list = "All".
    FOR EACH codes WHERE codes.tbl_name = "_Wrn_status" NO-LOCK:
      ASSIGN LC_WORK = LC_WORK + "," + Codes.CODE
             LC_List = LC_List + "," + Codes.Eng_full.
    END.
    ASSIGN cb_status:PRIVATE-DATA = LC_LIST + "|" + LC_WORK.
    ASSIGN LC_status = "*".
    
    ASSIGN {INCL\INICOMBO.I CB_status}
           {INCL\SETCOMBO.I LC_status CB_status}.
           CB_status:SCREEN-VALUE = cb_status.

    /****** For Product Combo********************/
    ASSIGN LC_PRODC = ""
           LC_PRODT = "".
    FOR EACH PRODUCT  /* WHERE Product.alproduct*/  NO-LOCK:
       IF NOT Product.AlProduct AND LOOKUP("WRNNG",Product.PRODUCTSCOPE) = 0 THEN NEXT.
        ASSIGN LC_PRODC = LC_PRODC  + "," + PRODUCT.PRODUCT 
               LC_PRODT = LC_PRODT  + "," + PRODUCT.Prod_Desc.
    END.
    IF LC_PROD  <> "" 
    THEN ASSIGN LC_PRODC = "*"   + "," + SUBSTR(LC_PRODC,2)
                LC_PRODT = "All" + "," + SUBSTR(LC_PRODT,2).
    ASSIGN cb_PROD:PRIVATE-DATA = LC_PRODT + "|" + LC_PRODC
           LC_PRODc = "*"
           {INCL\INICOMBO.I CB_PROD}
           {INCL\SETCOMBO.I lc_PRODc CB_PROD}
           CB_PROD:SCREEN-VALUE = CB_PROD.

    
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE confirm_prt MAIN-WIN 
PROCEDURE confirm_prt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REPNAME  AS CHAR     NO-UNDO.
DEF VAR LC_REF      AS CHAR     NO-UNDO.

LC_ref = SUBSTRING(PC_REPNAME, LENGTH(ENTRY(1,PC_REPNAME,"/")) + 2).
FIND LETTERS WHERE LETTERS.LtrType      = ENTRY(1,PC_REPNAME,"/")
               AND LETTERS.LtrRef       = LC_ref NO-LOCK NO-ERROR.
IF NOT AVAILABLE LETTERS THEN DO:
   MESSAGE "Could not Update Letter".
END.
IF LETTERS.STATUS_CODE = "W" THEN DO:
    RUN INSUR\LETTERS\FlagLetter.p(PC_REPNAME ,"P","").
    IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Update Letter".
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREAT_OLDWRNG MAIN-WIN 
PROCEDURE CREAT_OLDWRNG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-WARNINGS FOR WARNINGS.

DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR LI_SERIAL AS INT  NO-UNDO.
DEF VAR LI_ACTION AS INT  NO-UNDO.
DEF VAR LI_I      AS INT  NO-UNDO.

ASSIGN PC_Label  = "Last Sent Warning"
       PC_Title  = "Generate Old Warnings"
       PC_Format = "First Reminder,Second Reminder|1,2"
       PC_Assist = "Please Choose Last Warning Sent To This Policy"
       PC_Value  = "1".

Create-oldWrn:
DO TRANSACTION 
   ON ERROR  UNDO Create-oldWrn, RETURN "ERROR"
   ON ENDKEY UNDO Create-oldWrn, RETURN "ERROR"
   ON STOP   UNDO Create-oldWrn, RETURN "ERROR"
   ON QUIT   UNDO Create-oldWrn, RETURN "ERROR":
    RUN util\inpcombo.w(PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
    IF pl_cancel OR RETURN-VALUE <> "" THEN UNDO Create-oldWrn, RETURN "ERROR".
    ASSIGN LI_ACTION = INT(PC_VALUE).
    
    FIND LAST B-WARNINGS WHERE B-warnings.extract_date = 01/01/1900
                           AND B-warnings.wrn_status   = "D" NO-LOCK NO-ERROR.
    IF AVAILABLE B-WARNINGS THEN ASSIGN LI_SERIAL = B-warnings.serialno. 
                            ELSE ASSIGN LI_SERIAL = 0.
    DO LI_I = 1 TO LI_ACTION:
        CREATE B-WARNINGS.
        ASSIGN B-warnings.extract_date = 01/01/1900 + LI_I
               B-warnings.refercode    = "POL#"
               B-warnings.serialno     = LI_SERIAL
               B-warnings.product      = POLCOM.PRODUCT
               B-warnings.policy_no    = POLCOM.policy_no
               B-warnings.wrn_action   = (IF LI_I = 1 THEN "1" ELSE "2")
               B-warnings.wrn_status   = "D".
        RELEASE B-warnings.
    END.
    
    FIND CURRENT WARNINGS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE WARNINGS THEN DO:
           IF LOCKED WARNINGS THEN MESSAGE "Record Is Locked,Please Try Again Later".
           ELSE MESSAGE "Warning Record Is Not Available".
           UNDO Create-oldWrn, RETURN "ERROR".
       END.
    ASSIGN WARNINGS.Wrn_Status = "C".
    FIND CURRENT WARNINGS NO-LOCK NO-ERROR.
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
  DISPLAY RD_nonpay cb_status cb_action cb_Prod F_pol Rd_Wrn_Status 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_ORDER B_Reports B_HELP Btn_Done cb_status cb_action Bn_extract 
         cb_Prod MAIN-BRW F_pol CHILD-BRW Bn_warnglst Rd_Wrn_Status Bn_update 
         Bn_Unpaid Bn_PRT Bn_Export r-nonpay 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE WARNINGS THEN 
    DISPLAY WARNINGS.Extract_Date WARNINGS.Policy_No WARNINGS.Product 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE WARNINGS.Extract_Date WARNINGS.Policy_No WARNINGS.Product B_OK_CHILD 
         B_Cancel_CHILD BN_First_Child BN_Prev_Child BN_Next_Child 
         BN_Last_Child 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  IF AVAILABLE B-WARNINGS THEN 
    DISPLAY B-WARNINGS.Extract_Date 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE WARNINGS THEN 
    DISPLAY WARNINGS.SerialNo WARNINGS.Extract_Date WARNINGS.ReferCode 
          WARNINGS.Product WARNINGS.Policy_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE WARNINGS.Extract_Date B-WARNINGS.Extract_Date B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_RD_NonPay MAIN-WIN 
PROCEDURE FILL_RD_NonPay :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:  
  by:   rima semaan 
  date: 06     
------------------------------------------------------------------------------*/
DEF VAR LC_nonpay AS CHAR NO-UNDO.
DEF VAR LC_PRDSTR AS CHAR NO-UNDO.
DEF VAR LI_FltSeq AS INT  NO-UNDO.
DEF BUFFER b-product FOR product.
DO WITH FRAME Main-Frame:
    FIND B-Product WHERE B-Product.Product = B-Warnings.Product NO-LOCK NO-ERROR.
     FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
     IF AVAIL SMAALP THEN DO:
         ASSIGN LC_nonpay = DQ-LOOKUP("Non-Payment",SMAALP.Ret_reason,"","=|").
         IF LC_nonpay = "" THEN ASSIGN LC_NonPay = "A".

         ASSIGN RD_NonPay:SCREEN-VALUE = LC_NonPay
                RD_NonPay.
         
     END.
     ELSE  RETURN "No SMAALP available".

     IF B-PRODUCT.ALPRODUCT THEN DO:
           RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LI_FltSeq).
           IF RETURN-VALUE <> "" THEN ASSIGN LC_PRDSTR = POLCOM.Product
                                             LI_FltSeq = POLCOM.STR_NO.

           RUN INSUR\PROD\ALPGETSTR.P (LC_PRDSTR,LI_FltSeq,"DeducOption",POLCOM.Cur_Code,OUTPUT LC_Work).
           IF LC_Work = "A" THEN DO:
               ASSIGN RD_NonPay:VISIBLE   = YES
                      R-nonpay:VISIBLE    = YES.
           END.
           ELSE DO:
               ASSIGN RD_NonPay:VISIBLE   = NO
                      R-nonpay:VISIBLE    = NO
                      LC_nonpay           = "".
           END.
     END.


     ASSIGN LC_Code = LC_nonpay.
     CASE LC_code:
             WHEN "A" THEN ASSIGN Lc_Deduct_Desc = "Automatic Premium Loan(full cover)".
             WHEN "B" THEN ASSIGN Lc_Deduct_Desc = "Extended Death Term Cover".
             WHEN "C" THEN ASSIGN Lc_Deduct_Desc = "Pure Extented Investment".
             OTHERWISE  ASSIGN Lc_Deduct_Desc = "".
         END CASE.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FIND_WRN MAIN-WIN 
PROCEDURE FIND_WRN :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND FIRST warnings WHERE warnings.Product   = lc_prod
                      AND warnings.Policy_No = F_POL 
                      AND CAN-DO(lc_waction,warnings.wrn_Action) 
                      AND CAN-DO(LC_STATUS,WARNINGS.Wrn_Status)
                      AND WARNINGS.Extract_Date = b-WARNINGS.Extract_Date
             USE-INDEX warnpol NO-LOCK NO-ERROR.
IF AVAILABLE warnings THEN DO:
   ASSIGN LR_RECIDWRN = RECID(warnings).
   REPOSITION CHILD-BRW TO RECID LR_RECIDWRN NO-ERROR.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate MAIN-WIN 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ErrCYRates AS CHAR NO-UNDO.

   FOR EACH CURRENCY NO-LOCK:
        IF CURRENCY.Cur_Code <> "01" THEN DO:
           IF CURRENCY.Last_Update < TODAY THEN
              LC_ErrCYRates = LC_ErrCYRates + " " + CURRENCY.Cur_Short.
        END.
   END.
    
   IF LC_ErrCYRates <> "" THEN DO:
      MESSAGE "The following Currencies Rates are Not Up to date!" SKIP(1)
              LC_ErrCYRates SKIP(1)
              "Please Update Rates and Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN  RETURN "ERROR".
   END.

   RUN INSUR\LETTERS\Wrn_Confirm.p(B-WARNINGS.Extract_Date).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Confirm Extraction Returned Error" + RETURN-VALUE.
        RETURN "ERROR".
    END.
    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF LC_FOCUS = "M" THEN DO:
    {&OPEN-QUERY-MAIN-BRW}
END.

IF LC_WACTION = "*" THEN DO:
    IF LC_STATUS = "*" THEN DO:
        OPEN QUERY CHILD-BRW
            FOR EACH WARNINGS WHERE Warnings.extract_date = b-Warnings.Extract_Date
                                /***/
                                AND CAN-DO(TRIM(lc_prod), TRIM(warnings.product)) 
                                    
                                /***/
                              NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type  = "1" 
                          AND POLCOM.Product   = WARNINGS.Product
                          AND POLCOM.Policy_No = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo  = WARNINGS.SerialNo NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK,
            EACH codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                         AND CODES.CODE     = warnings.wrn_Action NO-LOCK
            .
               /* BY WARNINGS.Product.*/
    END.
    ELSE DO:
        OPEN QUERY CHILD-BRW
            FOR EACH WARNINGS WHERE Warnings.extract_date = b-Warnings.Extract_Date
                                AND WARNINGS.Wrn_Status   = LC_STATUS
                                /***/
                                AND CAN-DO(TRIM(lc_prod), TRIM(warnings.product))
                                /***/
                              NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type = "1" 
                          AND POLCOM.Product = WARNINGS.Product
                          AND POLCOM.Policy_No = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo = WARNINGS.SerialNo NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK,
            EACH codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                         AND CODES.CODE     = warnings.wrn_Action NO-LOCK
            .
    END.
END.
ELSE DO:
    IF LC_STATUS = "*" THEN DO:
        OPEN QUERY CHILD-BRW
            FOR EACH WARNINGS WHERE Warnings.extract_date = b-Warnings.Extract_Date
                                AND warnings.wrn_Action = lc_waction
                                /***/
                                AND CAN-DO(TRIM(lc_prod), TRIM(warnings.product))
                                /***/
                              USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type  = "1" 
                          AND POLCOM.Product   = WARNINGS.Product
                          AND POLCOM.Policy_No = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo  = WARNINGS.SerialNo NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK,
            EACH codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                         AND CODES.CODE     = warnings.wrn_Action NO-LOCK
           .
               /* BY WARNINGS.Product.*/
    END.
    ELSE DO:
        OPEN QUERY CHILD-BRW
            FOR EACH WARNINGS WHERE Warnings.extract_date = b-Warnings.Extract_Date
                                AND warnings.wrn_Action   = lc_waction
                                AND WARNINGS.Wrn_Status   = LC_STATUS
                                /***/
                                AND CAN-DO(TRIM(lc_prod), TRIM(warnings.product))
                                /***/
                              USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type = "1" 
                          AND POLCOM.Product = WARNINGS.Product
                          AND POLCOM.Policy_No = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo = WARNINGS.SerialNo NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK,
            EACH codes WHERE CODES.TBL_NAME = "WRN_ACTION"
                         AND CODES.CODE     = warnings.wrn_Action NO-LOCK
            .
    END.
END.
END PROCEDURE.

/*
&SCOPED-DEFINE MAIN-OTHER-INDEXES    Incl\Void.i
&SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i  

  {incl\TM-IPOQr.i}
&UNDEFINE MAIN-OTHER-INDEXES
&UNDEFINE CHILD-OTHER-INDEXES
END PROCEDURE.
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Prepare_temp MAIN-WIN 
PROCEDURE Prepare_temp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_DONE     AS LOG      NO-UNDO.

FOR EACH b-warnings:
    DELETE b-warnings.
END.

LL_DONE = CAN-FIND(FIRST WARNINGS WHERE Warnings.wrn_status = "D").
FOR EACH WARNINGS NO-LOCK 
     BREAK BY WARNINGS.EXTRACT_DATE:           
     IF YEAR(WARNINGS.EXTRACT_DATE) <= 1900 THEN NEXT.
     IF FIRST-OF(WARNINGS.EXTRACT_DATE) THEN DO:
        LL_DONE = CAN-FIND(FIRST BF-WARNINGS WHERE BF-WARNINGS.EXTRACT_DATE = WARNINGS.EXTRACT_DATE
                                               AND BF-warnings.wrn_status = "D").
        CREATE B-WARNINGS. 
        BUFFER-COPY Warnings TO B-Warnings
            ASSIGN B-warnings.wrn_status   = (IF LL_DONE THEN "D" ELSE "W").
     END.                                                         
 END.                                                          
RUN Open_query.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAll MAIN-WIN 
PROCEDURE PrintAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR LC_Title   AS CHAR NO-UNDO.
DEF VAR LC_Filter  AS CHAR NO-UNDO.
DEF VAR LC_RepName AS CHAR NO-UNDO.
def var lc_rplist               as char no-undo.
DEF VAR LI_i                    AS INT  NO-UNDO.
DEF VAR i AS INT NO-UNDO.


FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} :
   DELETE DOCDET.
END.

FOR EACH T-DOCDET NO-LOCK:
    CREATE DOCDET.
    BUFFER-COPY T-DOCDET TO DOCDET.
END.

FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} NO-LOCK
    BREAK BY DOCDET.DocType:
    IF FIRST-OF(DOCDET.DocType) THEN DO:
        lc_rplist = lc_rplist + "," + DOCDET.DocType.
    END.
END.
lc_rplist = SUBSTR(lc_rplist,2).

DO LI_i = 1 to NUM-ENTRIES(lc_rplist):
        LC_WORK = ENTRY(LI_I,lc_rplist).
   
        MESSAGE "Printing Letters of Type " ENTRY(2,LC_WORK,":") "..."
            VIEW-AS ALERT-BOX INFORMATION .
    
        ASSIGN LC_Program = {&REPORT_LTR-PRL}
               LC_Title   = "Printing Letters " + ENTRY(2,LC_WORK,":")
               LC_Filter  = "DOCDET.DocType = '" + LC_WORK + "'"
               LC_RepName =  ENTRY(2,LC_WORK,":") . 
        
        IF GL_NetWork THEN DO: 
           RUN util\R-Print.w (LC_Program,         /* Library Name */
                               LC_RepName,         /* Report Name */
                               LC_Title,
                               "O",                /* Override Filter */
                               LC_Filter,          /* Filter */
                               "",                 /* Parameters */
                               0).                 /* #Copies */
                               
        END.
END.
OUTPUT TO C:\IMS\DOCDET2.TXT.
FOR EACH T-DOCDET NO-LOCK:
    EXPORT T-DOCDET.
END.
OUTPUT CLOSE.
/*
FOR EACH DOCDET WHERE DOCDET.DocType BEGINS "ALP-L" + GC_STATION:
    RUN confirm_prt(DOCDET.Det_Section).
    IF RETURN-VALUE <> "" THEN NEXT.
    DELETE DOCDET.
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE print_letters MAIN-WIN 
PROCEDURE print_letters :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR I AS INT NO-UNDO.
ASSIGN PC_Label  = "4"
       PC_Title  = "Printing Letters..."
       PC_Format = "All,Selection|A,S"
       PC_Assist = "Select Printing Mode..."
       PC_Value  = "S".
   RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
   IF PL_CANCEL THEN RETURN "ERROR".
   CASE PC_VALUE:
       WHEN "A" THEN DO:
           ASSIGN LC_MSG = "Processing All Letters... Please Wait!"
           MAIN-WIN = CURRENT-WINDOW:HANDLE.
           RUN Lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

           FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} :
               DELETE DOCDET.
           END.
           FOR EACH T-DOCDET :
               DELETE T-DOCDET.
           END.

           FOR EACH BF-WARNINGS WHERE BF-WARNINGS.Extract_Date = B-WARNINGS.Extract_Date 
                                  AND BF-WARNINGS.Wrn_Status   <> "C"
                                  AND CAN-DO(LC_Waction,BF-warnings.wrn_Action)
                                NO-LOCK:
               /*IF warnings.wrn_Action = "9" THEN NEXT.*/
               ASSIGN LC_REP_NAME = BF-WARNINGS.Ltr_Ref.
               IF LC_REP_NAME <> "" THEN DO:
                  RUN PRT_All_Ltrs(LC_REP_NAME).
                  IF RETURN-VALUE <> "" THEN DO:
                     MESSAGE BF-WARNINGS.Product + "/" + STRING(BF-WARNINGS.Policy_No) + ": Printing Letter " + LC_REP_NAME +  " Did Not End Normaly".
                     NEXT.
                  END.
               END.
                  /*RUN confirm_prt(LC_REP_NAME).
                  IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.*/
           END.
           ASSIGN LC_MSG = ""
                  MAIN-WIN = CURRENT-WINDOW:HANDLE.
           RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).
           RUN PrintAll.
           MESSAGE "Printing Ended".
       END.
       WHEN "S" THEN DO:
            IF WARNINGS.Wrn_Status = "C" THEN DO:
                MESSAGE "Warning Is Cancelled, Cannot Confirm Extraction".
                RETURN "".
            END.
            IF WARNINGS.Ltr_Typ = "" AND WARNINGS.Ltr_Ref = "" THEN RETURN "".
            /*IF Warnings.Wrn_Action = "9" AND Product.ALProduct THEN 
                RETURN "".
            IF Warnings.Wrn_Action = "10" THEN 
                RETURN "".*/
            ASSIGN LC_REP_NAME = WARNINGS.Ltr_Ref.
            RUN PRT_LETTER(LC_REP_NAME).
            IF RETURN-VALUE <> "" THEN DO:
                MESSAGE "Letter " + LC_REP_NAME + " Did Not End Normaly".
                RETURN "Error".
            END.
            RUN Confirm_Prt(LC_REP_NAME).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       END.
   END CASE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Proc_warn MAIN-WIN 
PROCEDURE Proc_warn :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_stat             AS CHAR NO-UNDO.
DEF VAR LC_receipt          AS CHAR NO-UNDO.
DEF VAR LC_ltrtyp           AS CHAR NO-UNDO.
DEF VAR LC_status           AS CHAR NO-UNDO.
DEF VAR LI_I                AS INT  NO-UNDO.
DEF VAR LI_TotUnpaid        AS INT  NO-UNDO.
DEF VAR LD_TotUnpaidAmnt    AS DEC  NO-UNDO.
DEF VAR LC_Currency         AS CHAR NO-UNDO. /*Tal*/
DEF VAR LC_AgentName        AS CHAR NO-UNDO. /*Tal*/

DEF BUFFER B-Unpaid FOR Unpaid.


ASSIGN LC_MSG = "Processing All Letters... Please Wait!"
MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

FIND codes WHERE CODES.TBL_NAME = "WRN_ACTION"
             AND CODES.CODE     = warnings.wrn_Action NO-LOCK.
IF AVAILABLE CODES THEN ASSIGN LC_WRNACTION = warnings.wrn_Action + "-" + CODES.Eng_Full.
                   ELSE ASSIGN LC_WRNACTION = warnings.wrn_Action.
ASSIGN LC_stat     = (IF WARNINGS.Wrn_Status = "W" THEN "Waiting" 
                     ELSE (IF WARNINGS.Wrn_Status = "D" THEN "Generated" ELSE "Cancelled"))
       LC_receipt  = STRING(subfyl.endors_no) 
       LC_Currency = CURRENCY.Cur_Short
       lc_ltrtyp   = WARNINGS.Ltr_Ref + "-" + WARNINGS.Ltr_Typ.

RUN FILL_RD_NonPay. /*added by rima at 06-06-06*/

RUN lib\GetAgent.p(Polcom.Agt_Code, NO, OUTPUT LC_AgentName).   /*Tal*/

/* r.k 19 03 2007 */
ASSIGN LI_TotUnpaid     = 0
       LD_TotUnpaidAmnt = 0
       LC_status        = "U,W".

DO LI_I = 1 TO NUM-ENTRIES(LC_STATUS):
   FOR EACH B-UNPAID WHERE B-UNPAID.Prm_Status = ENTRY(LI_I,LC_STATUS)
                       AND B-UNPAID.Product    = UNPAID.Product   
                       AND B-UNPAID.Policy_No  = UNPAID.Policy_No NO-LOCK:

       ASSIGN LD_TotUnpaidAmnt = (IF B-UNPAID.Prm_Status = "U" THEN LD_TotUnpaidAmnt + (B-UNPAID.TotalFC - B-UNPAID.PAIDFC)
                                                               ELSE LD_TotUnpaidAmnt + B-UNPAID.UnclearedFC)
              LI_TotUnpaid     = LI_TotUnpaid + 1.
   END.
END.
/* */

EXPORT STREAM r-stream DELIMITER "," LC_STAT STRING(WARNINGS.Extract_Date,"99/99/9999") LC_WRNACTION 
                                     polcom.agt_code  LC_AgentName REPLACE(UNPAID.CollectorCode,"%","") WARNINGS.Product WARNINGS.Policy_No POLCOM.PolicyName POLCOM.PIN
                                     LC_receipt TRIM(STRING(SUBFYL.FC_Total,"->>>,>>>,>>>,>>9")) LC_Currency
                                     (IF unpaid.duedate <> ?        THEN string(UNPAID.DueDate,"99/99/9999")        ELSE "") 
                                     LC_ltrtyp
                                     (IF WARNINGS.wrn_lapsdate <> ? THEN string(WARNINGS.wrn_lapsdate,"99/99/9999") ELSE "")
                                     LC_code    /*added by rima at 06-06-06*/
                                     lc_deduct_Desc  /*added by rima at 06-06-06*/
                                     LI_TotUnpaid
                                     LD_TotUnpaidAmnt.
                                      
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_All_Ltrs MAIN-WIN 
PROCEDURE PRT_All_Ltrs :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/


DEF INPUT PARAMETER PC_REF      AS CHAR     NO-UNDO.

DEF VAR LC_LtrTyp  AS CHAR NO-UNDO.
DEF VAR LC_LtrRef  AS CHAR NO-UNDO. 
DEF VAR LC_REFCODE AS CHAR NO-UNDO.
DEF VAR LC_SERNO   AS CHAR NO-UNDO.
DEF VAR LC_Type    AS CHAR NO-UNDO.
DEF VAR LC_DELEM   AS CHAR NO-UNDO.


LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

/*RUN Insur\LETTERS\AllLtrs.p (PC_REF).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".*/

RUN Insur\LETTERS\Ltr-Rep.p (PC_REF).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_REF,"/"))
       LC_LtrRef = SUBSTRING(PC_REF, LENGTH(ENTRY(1,PC_REF,"/")) + 2).

FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                     AND Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
IF NOT AVAILABLE LETTERS THEN DO:
    MESSAGE PC_REF " NOT avail ".
    RETURN "LETTER NOT FOUND:" + PC_REF.

END.

ASSIGN /*LC_REFCODE = DQ-LOOKUP("PC_REFCODE",LETTERS.DETAILS,"",LC_DELEM)
       LC_SERNO   = DQ-LOOKUP("PC_SERNO"  ,LETTERS.DETAILS,"",LC_DELEM)*/
       LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 

FOR EACH DOCDET WHERE DOCDET.DocType     = LC_Type
                  /*AND DOCDET.Pol_SerNo   = LETTERS.POL_SERNO
                  AND DOCDET.Sub_SerNo   = INT(LC_SERNO)
                  AND DOCDET.Det_Section = PC_REF */ NO-LOCK:

    CREATE T-DOCDET.
    BUFFER-COPY DOCDET TO T-DOCDET.
    
END.

OUTPUT TO C:\IMS\DOCDET.TXT.
FOR EACH T-DOCDET:
    EXPORT T-DOCDET.
END.
OUTPUT CLOSE.

RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_LETTER MAIN-WIN 
PROCEDURE PRT_LETTER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REF      AS CHAR     NO-UNDO.

RUN Insur\LETTERS\OneLtr.p (PC_REF).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/*
FIND FIRST LETTERS WHERE Letters.Ltrtype = BF-WARNINGS.Ltr_Typ
                    and Letters.LtrRef   = BF-WARNINGS.Ltr_Ref NO-LOCK NO-ERROR.
IF LETTERS.STATUS_CODE = "W" THEN DO:
   LL_Work = no.
   MESSAGE "Sure your Printing Ended Normaly?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   RUN INSUR\LETTERS\FlagLetter.p(PC_REF,"P","").
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Update Letter".
   END.
END.
*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_ToFile MAIN-WIN 
PROCEDURE PRT_ToFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

OUTPUT STREAM R-stream TO c:\ims\letters.txt. 
EXPORT STREAM R-stream DELIMITER "," "Status" "Extraction date" "Action" "Agent" "Agent Name" "Collector" "Product" "Policy No" "Policy Holder" "PIN"
                                  "Receipt" 
                                  "Amount" "C/Y" "Receipt Date" " Letter Type" "Lapsed Date" "Non Payment Code"  "Non Payment Desc"
                                  "Total nb of unpaid premiums" "Total amount of unpaid premiums".

IF lc_waction = "*" THEN DO:
   IF lc_STATUS = "*" THEN DO:
        FOR EACH WARNINGS WHERE Warnings.extract_date = B-WARNINGS.Extract_Date 
                          USE-INDEX warnbyact NO-LOCK,
            EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                          AND POLCOM.Product      = WARNINGS.Product
                          AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
            EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                          AND UNPAID.SerialNo     = WARNINGS.SerialNo
                        NO-LOCK,
            EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
            BREAK BY WARNINGS.Product
                  BY WARNINGS.Policy_No:
            RUN Proc_Warn.
        END.
   END.
   ELSE DO:
       FOR EACH WARNINGS WHERE Warnings.extract_date = B-WARNINGS.Extract_Date 
                           AND warnings.wrn_status   = LC_status
                         USE-INDEX warnbyact NO-LOCK,
           EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                         AND POLCOM.Product      = WARNINGS.Product
                         AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
           EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                         AND UNPAID.SerialNo     = WARNINGS.SerialNo
                       NO-LOCK,
           EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
           BREAK BY WARNINGS.Product
                 BY WARNINGS.Policy_No:
           RUN Proc_Warn.
       END.
   END.
END.
ELSE DO:
  IF LC_status = "*" THEN DO:
      FOR EACH WARNINGS WHERE Warnings.extract_date = B-WARNINGS.Extract_Date 
                          AND warnings.wrn_Action   = lc_waction
                        USE-INDEX warnbyact NO-LOCK,
          EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                        AND POLCOM.Product      = WARNINGS.Product
                        AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
          EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                        AND UNPAID.SerialNo     = WARNINGS.SerialNo
                      NO-LOCK,
          EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
          EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
          BREAK BY WARNINGS.Product
                BY WARNINGS.Policy_No:
          RUN Proc_Warn.
      END.
  END.
  ELSE DO:
      FOR EACH WARNINGS WHERE Warnings.extract_date = B-WARNINGS.Extract_Date 
                           AND warnings.wrn_Action   = LC_waction
                           AND WARNINGS.Wrn_Status   = LC_STATUS
                        USE-INDEX warnbyact NO-LOCK,
          EACH POLCOM WHERE POLCOM.Rec_Type     = "1" 
                        AND POLCOM.Product      = WARNINGS.Product
                        AND POLCOM.Policy_No    = WARNINGS.Policy_No USE-INDEX POLCOM NO-LOCK,
          EACH UNPAID WHERE UNPAID.ReferCode    = WARNINGS.ReferCode 
                        AND UNPAID.SerialNo     = WARNINGS.SerialNo
                       NO-LOCK,
          EACH SUBFYL WHERE SUBFYL.Sub_SerNo    = UNPAID.SerialNo NO-LOCK,
          EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK
          BREAK BY WARNINGS.Product
                BY WARNINGS.Policy_No:
          RUN Proc_Warn.
      END.
   END.
END.
ASSIGN LC_MSG = ""
       MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

OUTPUT STREAM R-Stream CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_Warnings MAIN-WIN 
PROCEDURE PRT_Warnings :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.
  ASSIGN MAIN-WIN:VISIBLE = NO.
  ASSIGN LC_Program = "INSUR\LETTERS\PRT_WRN.W"
         LC_Program = GetProgram(LC_Program, GL_Develop)
         LI_POLSERNO = (IF AVAILABLE POLCOM THEN POLCOM.POL_SERNO ELSE 0).
  RUN VALUE(LC_Program) (LI_POLSERNO,B-WARNINGS.Extract_Date,LC_status,LC_Waction,MAIN-WIN,OUTPUT PL_CANCEL).
  ASSIGN MAIN-WIN:VISIBLE = YES.
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Printing Warning List Returned error".
      RETURN "Error".
  END.

/*

DEF VAR LC_filtertype      AS CHAR NO-UNDO.
DEF VAR LC_filter          AS CHAR NO-UNDO.
DEF VAR LC_otherparameters AS CHAR NO-UNDO.
DEF VAR LC_RepLib          AS CHAR NO-UNDO.
DEF VAR LC_RepName         AS CHAR NO-UNDO.
DEF VAR LC_Title           AS CHAR NO-UNDO.
DEF VAR li_copies          AS INT  NO-UNDO.
DEF VAR LC_MSG             AS CHAR NO-UNDO.


DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
ASSIGN PC_Label  = "4"
       PC_Title  = "List To Print..."
       PC_Format = "Generated,Waiting,Cancelled|D,W,C"
       PC_Assist = "Select Status In Order To Print Correspondant List..."
       PC_Value  = "D".

   RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
   IF PL_CANCEL THEN RETURN "ERROR".


FOR EACH docdet WHERE DOCDET.Det_Section = "WR-" + gc_station EXCLUSIVE-LOCK:
    DELETE docdet.
END.
    /*GET FIRST CHILD-BRW.
    DO WHILE AVAILABLE(WARNINGS):*/
   FOR EACH warnings WHERE WARNINGS.Extract_Date = b-WARNINGS.Extract_Date
                       AND WARNINGS.Wrn_Status   = PC_Value NO-LOCK,
       EACH polcom   WHERE POLCOM.Rec_Type       = "1"
                       AND POLCOM.Product        = WARNINGS.Product
                       AND POLCOM.Policy_No      = WARNINGS.Policy_No NO-LOCK,
      EACH UNPAID WHERE UNPAID.ReferCode         = WARNINGS.ReferCode 
                    AND UNPAID.SerialNo          = WARNINGS.SerialNo NO-LOCK,
      EACH SUBFYL   WHERE SUBFYL.Sub_SerNo       = UNPAID.SerialNo NO-LOCK,
      EACH CURRENCY WHERE CURRENCY.Cur_Code      =  POLCOM.Cur_Code NO-LOCK
      BREAK BY WARNINGS.Product
       BY WARNINGS.Policy_No:
       CREATE DOCDET.
       ASSIGN DOCDET.Det_Section = "WR-" + gc_station
              DOCDET.DocType     = WARNINGS.Wrn_Action
              DOCDET.Pol_SerNo   = WARNINGS.Policy_No
              DOCDET.Sub_SerNo   = SUBFYL.Endors_No
              DOCDET.Det_Fld1    = WARNINGS.Product
              DOCDET.Det_Fld2    = POLCOM.PolicyName
              DOCDET.Det_Fld3    = CURRENCY.Cur_Short
              DOCDET.Det_Fld4    = STRING(SUBFYL.FC_Total,"->>>,>>>,>>>,>>9.99<")
              DOCDET.Det_Fld5    = STRING(WARNINGS.wrn_lapsdate,"99/99/9999")
              DOCDET.Det_Fld6    = (IF WARNINGS.Wrn_Status = "W" THEN "Waiting" 
                                   ELSE (IF WARNINGS.Wrn_Status = "D" THEN "Generated" ELSE "Cancelled"))
              DOCDET.Det_Fld7    = string(B-WARNINGS.Extract_Date,"99/99/9999").
       RELEASE DOCDET.
/*        GET NEXT CHILD-BRW. */
    END.
FIND FIRST docdet WHERE DOCDET.Det_Section = "WR-" + gc_station NO-LOCK NO-ERROR.
IF NOT AVAILABLE DOCDET THEN DO:
    MESSAGE "Nothing To Print!".
    RETURN "".
END.
ASSIGN LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
       LC_RepLib = "INSUR\letters\" + "{&thecompanyname}" + "\LETTERS.PRL" /*"INSUR\LETTERS\LETTERS.PRL"*/
       LC_RepName = "WRN_LST" 
       LC_Title = "Warnings List"
       LI_Copies = 0       /* Set to 0 to enable the user to choose */
       LC_OtherParameters = ""
       LC_FILTER = 'DOCDET.DeT_section = "WR-' + GC_STATION + '"'.

run UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies).
  */

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWrnDate MAIN-WIN 
PROCEDURE SetWrnDate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   ASSIGN Ld_Extract = (IF AVAILABLE B-WARNINGS THEN B-WARNINGS.EXTRACT_DATE ELSE TODAY).
   RUN Util\InpDate.w ("Extraction Date", 
                       "Warning Extraction's Date...",
                       "99/99/9999",
                       "Enter the Warning Extraction Date for the unpaid policies.",
                       INPUT-OUTPUT Ld_Extract).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   IF Ld_Extract = ? THEN DO:
      MESSAGE "Warning Date Cannot be Unknown!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

  ASSIGN B_OPEN:SENSITIVE      = NO
         B_ADD:SENSITIVE       = NO
         B_EDIT:SENSITIVE      = NO
         B_DELETE:SENSITIVE    = NO
         Bn_extract:SENSITIVE  = ((ENTRY(1,Bn_extract:PRIVATE-DATA) = "1") AND LC_Waction = "*")
         Bn_generate:SENSITIVE = ((ENTRY(1,Bn_generate:PRIVATE-DATA) = "1") AND AVAILABLE WARNINGS AND LC_STATUS = "W")
         Bn_warnglst:SENSITIVE = ((ENTRY(1,Bn_warnglst:PRIVATE-DATA) = "1") AND AVAILABLE WARNINGS)
         Bn_Unpaid:SENSITIVE   = ((ENTRY(1,Bn_Unpaid:PRIVATE-DATA) = "1") AND AVAILABLE Warnings)
         Bn_modify:SENSITIVE   = (ENTRY(1,Bn_modify:PRIVATE-DATA) = "1" AND AVAILABLE Polcom AND INDEX("IL",POLCOM.STATUS_CODE) > 0)  /*(AVAILABLE B-WARNINGS /*AND B-warnings.wrn_status  = "W"*/ AND AVAILABLE WARNINGS)*/ 
/*         Bn_skipwrng:SENSITIVE = (ENTRY(1,Bn_skipwrng:PRIVATE-DATA) = "1") */
         Bn_update:SENSITIVE   = ((ENTRY(1,Bn_update:PRIVATE-DATA) = "1") AND 
                                  AVAILABLE B-WARNINGS AND AVAILABLE WARNINGS AND 
                                  NOT CAN-FIND(FIRST WARNINGS WHERE WARNINGS.Extract_Date = B-WARNINGS.Extract_Date
                                                               AND  warnings.wrn_status   = "D")).

         /*Bn_Revive:SENSITIVE   = ((ENTRY(1,Bn_Revive:PRIVATE-DATA) = "1") AND INDEX("P",POLCOM.STATUS_CODE) > 0).*/
         IF AVAIL Polcom THEN DO:
             FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR .
             IF AVAIL Product AND PRODUCT.ALPRODUCT THEN DO:
                 FIND SMAALP OF POLCOM NO-LOCK NO-ERROR.
                 IF AVAIL SMAALP THEN ASSIGN LC_PAIDUP = DQ-LOOKUP("Paid-Up",SMAALP.Wrn_Detail ,"N", "=|").
                 ASSIGN Bn_skipwrng:SENSITIVE = (ENTRY(1,Bn_skipwrng:PRIVATE-DATA) = "1")
                        Bn_Revive:SENSITIVE   = ((ENTRY(1,Bn_Revive:PRIVATE-DATA) = "1") AND AVAIL SMAALP AND LC_PAIDUP = "Y").
             END.
             ELSE DO:
                 ASSIGN Bn_skipwrng:SENSITIVE = NO
                        Bn_Revive:SENSITIVE   = NO.
             END.

         END.
               
         
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_STATUS MAIN-WIN 
PROCEDURE UPDATE_STATUS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
ASSIGN PC_Label  = "4"
       PC_Title  = "Select Status..."
       PC_Format = "Waiting,Cancel|W,C"
       PC_Assist = "Change Status..."
       PC_Value  = WARNINGS.Wrn_Status.

   RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
   IF PL_CANCEL THEN RETURN "ERROR".
   FIND CURRENT WARNINGS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE WARNINGS THEN DO:
       IF LOCKED WARNINGS THEN MESSAGE "Record Is Locked,Please Try Again Later".
       ELSE MESSAGE "Warning Record Is Not Available".
       RETURN "ERROR".
   END.
   ASSIGN WARNINGS.Wrn_Status = PC_Value.
   FIND CURRENT WARNINGS NO-LOCK NO-ERROR.

   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

