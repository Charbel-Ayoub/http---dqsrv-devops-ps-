&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\gl\gldochdr.w
      PURPOSE:  G/L Documents
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE LOCAL-CY         "LBP"
&SCOPED-DEFINE BACK-DATED-STNO  LI_BackDatedStno
&SCOPED-DEFINE MODULE           GLDOCHDR

&SCOPED-DEFINE MAIN-TABLE       GLDOCHDR
&SCOPED-DEFINE MAIN-KEY         GLDOCHDR.Fiscal_Year
&SCOPED-DEFINE MAIN-KEY1        GLDOCHDR.Station_No
&SCOPED-DEFINE MAIN-KEY2        GLDOCHDR.Doc_No
&SCOPED-DEFINE MAIN-LOG         GLDOCHDR.Fiscal_Year + "/" + string(GLDOCHDR.Station_No,"9999") + "-" + string(GLDOCHDR.Doc_No,"9999999")
&SCOPED-DEFINE MAIN-WHERE       WHERE GLDOCHDR.Doc_Date >= LD_Start AND GLDOCHDR.Doc_Date <= LD_Ending ~
    AND GLDOCHDR.Station_No >= LI_StNo
/*  AND GLDOCHDR.Station_No > LI_STFrom AND GLDOCHDR.Station_No < LI_STTo */
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/*&SCOPED-DEFINE MKL            */
&SCOPED-DEFINE BUTTONS-2        CHILD-BRW-2 
&SCOPED-DEFINE MKOFF            LL_CHOICE = False
&SCOPED-DEFINE M-NXT-P          GLDOCHDR.Doc_Desc
&SCOPED-DEFINE M-DEL-MSG        "Document: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"

&SCOPED-DEFINE CALENDAR-LIST    LD_Start, LD_Ending

&SCOPED-DEFINE NO_ADD_CODE      yes
&SCOPED-DEFINE NO_EDIT_CODE     yes
&SCOPED-DEFINE NO_VIEW_CODE     yes
&SCOPED-DEFINE NO_DELETE_CODE   yes

&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */
ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "G/L No,1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR DETAIL-REC  AS RECID NO-UNDO.
DEF VAR LL_DETAILS   AS LOG   NO-UNDO. /* used to check whether to update Hdr */
DEF VAR LL_First     AS LOG   NO-UNDO.
DEF VAR LC_Months    AS CHAR  NO-UNDO.
DEF VAR LC_LocalCur  AS CHAR  NO-UNDO.
DEF VAR LC_OPCODE    AS CHAR  INIT "99" NO-UNDO.
DEF VAR LC_FCCode    AS CHAR  NO-UNDO.
DEF VAR LC_LCCode    AS CHAR  NO-UNDO.
DEF VAR LI_STFrom    AS INT   INIT  0 NO-UNDO.
DEF VAR LI_STTo      AS INT   INIT 99 NO-UNDO.
DEF VAR LD_CCRate    AS DEC   NO-UNDO.
DEF VAR LD_TOLERANCE AS DEC  INIT 1000 NO-UNDO.
DEF VAR LL_Duplicate AS LOG NO-UNDO.
DEF VAR LL_AutoPost  AS LOG NO-UNDO.
DEF VAR LL_UserRates AS LOG NO-UNDO.
DEF VAR LL_Reverse   AS LOG NO-UNDO.
DEF VAR LI_FLD_HELP  AS INT NO-UNDO.
DEF VAR LL_BackDated AS LOG  NO-UNDO.
DEF VAR LD_BackDate  AS DATE NO-UNDO.
DEF VAR LI_RetainYrs AS INT  NO-UNDO.
DEF VAR LD_OldEnding AS DATE NO-UNDO.
DEF VAR LD_MinDate   AS DATE NO-UNDO.

DEF VAR LC_DocNo     AS CHAR NO-UNDO.
DEF VAR LC_CurCodes  AS CHAR     EXTENT 99      NO-UNDO.
DEF VAR LI_RoundTO   AS INT      EXTENT 99      NO-UNDO.
DEF VAR LI_FirstMonth AS INT NO-UNDO.
DEF VAR LC_ReportName AS CHAR NO-UNDO.
DEF VAR LL_PrvYrDoc   AS LOG  NO-UNDO.
DEF VAR LI_BackDatedStno As INT NO-UNDO.



/* Read SYSENV and set CY_?C_Code & CY_?C_Short variables */

{incl\GetCur.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET GLDOCHDR

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW GLDOCDET.Doc_Seq ~
((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "")) ~
GLDOCDET.GL_No ~
(LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) ~
(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) ~
(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) ~
(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
((IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) ~
(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) ~
GLDOCDET.Doc_Libelle 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year ~
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No ~
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year ~
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No ~
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW GLDOCDET


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(substr(string(GLDOCHDR.Doc_Date,"99/99/9999"),1,5)) ~
(STRING ( GLDOCHDR.Station_No,">>99") + "/" + string(GLDOCHDR.Doc_No, "9999999")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GLDOCHDR ~
      WHERE GLDOCHDR.Doc_Date >= LD_Start ~
 AND GLDOCHDR.Doc_Date <= LD_Ending ~
 AND GLDOCHDR.Station_No >= LI_StNo NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCHDR ~
      WHERE GLDOCHDR.Doc_Date >= LD_Start ~
 AND GLDOCHDR.Doc_Date <= LD_Ending ~
 AND GLDOCHDR.Station_No >= LI_StNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCHDR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCHDR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GLDOCHDR.Balanced GLDOCHDR.Posted ~
GLDOCHDR.Doc_Desc GLDOCHDR.Reversed 
&Scoped-define ENABLED-TABLES GLDOCHDR
&Scoped-define FIRST-ENABLED-TABLE GLDOCHDR
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete Bn_Duplicate ~
B_ORDER B_Reports B_HELP Btn_Done Bn_Month Bn_Today Bn_Query Bn_PDay ~
Bn_NDay CB_Months LC_Fiscal LD_Start LD_Ending LI_Stno Li_Station Li_DocNo ~
MAIN-BRW Bn_Void LL_CurrentYear LL_PrevYear LL_PrvClosed LL_Protected ~
Bn_LastDoc CHILD-BRW 
&Scoped-Define DISPLAYED-FIELDS GLDOCHDR.Balanced GLDOCHDR.Posted ~
GLDOCHDR.Doc_Desc GLDOCHDR.Reversed GLDOCHDR.Doc_Source GLDOCHDR.Link_Type ~
GLDOCHDR.Link_Refer GLDOCHDR.Nbr_Details GLDOCHDR.LC_Debit ~
GLDOCHDR.LC_Credit 
&Scoped-define DISPLAYED-TABLES GLDOCHDR
&Scoped-define FIRST-DISPLAYED-TABLE GLDOCHDR
&Scoped-Define DISPLAYED-OBJECTS CB_Months LC_Fiscal LD_Start LD_Ending ~
LI_Stno Li_Station Li_DocNo LL_CurrentYear LL_PrevYear LL_PrvClosed ~
LL_Protected LC_Source LC_UserName LC_AcName LC_GLName LC_Libelle ~
LD_USDRate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Doc_Desc ~
GLDOCHDR.Reversed GLDOCHDR.Doc_Source LC_Source GLDOCHDR.Link_Type ~
GLDOCHDR.Link_Refer GLDOCHDR.Nbr_Details GLDOCHDR.LC_Debit ~
GLDOCHDR.LC_Credit 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Duplicate 
     IMAGE-UP FILE "icons/copy_u":U
     IMAGE-DOWN FILE "icons/copy_d":U
     IMAGE-INSENSITIVE FILE "icons/copy_h":U
     LABEL "Duplicate Document":L 
     SIZE 5.6 BY 1.38
     FONT 8.

DEFINE BUTTON Bn_EditDesc 
     LABEL "Edit Description/Libelle":L 
     SIZE 25.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_LastDoc 
     IMAGE-UP FILE "icons\nextsmlu":U
     LABEL "My Last Document" 
     SIZE 6 BY 1 TOOLTIP "My Last Document..."
     FONT 4.

DEFINE BUTTON Bn_Month 
     LABEL "&Month":L 
     SIZE 30.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_NDay 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next Day":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_PDay 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous Day":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_PrintRep 
     LABEL "A/c Reports" 
     SIZE 25.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Query 
     LABEL "&Get Documents":L 
     SIZE 19.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reccuring 
     LABEL "R&ecurring Document":L 
     SIZE 25 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reverse 
     LABEL "&Reverse Document":L 
     SIZE 24.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Today 
     LABEL "&Today":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Void 
     LABEL "Make &Void":L 
     SIZE 21 BY 1.14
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

DEFINE BUTTON B_AddPrv 
     LABEL "Back-Dated Document" 
     SIZE 27.6 BY 1.14 TOOLTIP "Create a Back-Dated Document"
     FONT 4.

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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 12
     DROP-DOWN-LIST
     SIZE 24 BY 1 TOOLTIP "Select Month"
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_AcName AS CHARACTER FORMAT "X(256)":U 
     LABEL "3rd Party A/c" 
     VIEW-AS FILL-IN 
     SIZE 100 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "9999":U 
     LABEL "&Yr" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_GLName AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/L Account" 
     VIEW-AS FILL-IN 
     SIZE 100 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Libelle AS CHARACTER FORMAT "X(256)":U 
     LABEL "Libelle" 
     VIEW-AS FILL-IN 
     SIZE 100 BY 1.05
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Created by" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 32 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Ending AS DATE FORMAT "99/99/9999":U 
     LABEL "T&o" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_Start AS DATE FORMAT "99/99/9999":U 
     LABEL "&From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_USDRate AS DECIMAL FORMAT "->>>,>>9.99<<":U INITIAL 0 
     LABEL "USD/LBP" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Li_DocNo AS INTEGER FORMAT ">>>>>>>":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.8 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_Station AS INTEGER FORMAT "ZZZZ":U INITIAL 0 
     LABEL "Find  &Document#" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Stno AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "&Station" 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.2 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.6 BY 4.05.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.4 BY 4.05.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 118.8 BY 2.52.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 147.8 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_CurrentYear AS LOGICAL INITIAL no 
     LABEL "Current year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrevYear AS LOGICAL INITIAL no 
     LABEL "Previous year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Protected AS LOGICAL INITIAL no 
     LABEL "Protected":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.6 BY .71
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrvClosed AS LOGICAL INITIAL no 
     LABEL "Prev. Closed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .81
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
     SIZE 62.8 BY 1.95.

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
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      GLDOCDET SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GLDOCHDR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_Seq COLUMN-LABEL "No" FORMAT ">9":U
      ((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "")) COLUMN-LABEL "3rd-Party a/c" FORMAT "x(11)":U
      GLDOCDET.GL_No COLUMN-LABEL "G/Ledger #" FORMAT "99-999-99.9":U
      (LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) COLUMN-LABEL "Operation Amt." FORMAT "X(23)":U
            COLUMN-FGCOLOR 3
      (IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit in LC" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4
      ((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) COLUMN-LABEL "Credit in LC" FORMAT "X(20)":U
            COLUMN-FGCOLOR 9
      (LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) COLUMN-LABEL "A./Cy" FORMAT "X(6)":U
      (IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit in A/Cy" FORMAT "X(19)":U
            COLUMN-FGCOLOR 4
      ((IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "")) COLUMN-LABEL "Credit in A/Cy" FORMAT "X(19)":U
            COLUMN-FGCOLOR 9
      (IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) COLUMN-LABEL "Amount /USD" FORMAT ">>>,>>>,>>>,>>9.99<":U
      GLDOCDET.Doc_Libelle COLUMN-LABEL "Libelle" FORMAT "X(50)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 147.8 BY 7.76
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (substr(string(GLDOCHDR.Doc_Date,"99/99/9999"),1,5)) COLUMN-LABEL " Date" FORMAT " X(6)":U
            COLUMN-FGCOLOR 4
      (STRING ( GLDOCHDR.Station_No,">>99") + "/" + string(GLDOCHDR.Doc_No, "9999999")) COLUMN-LABEL " Document#" FORMAT "x(15)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 27.8 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     GLDOCHDR.User_No AT ROW 1.38 COL 29.2 COLON-ALIGNED
          LABEL "User"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     B_OK_MAIN AT ROW 3.43 COL 5 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 3.43 COL 20.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 3.43 COL 36.4
     BN_Prev_Main AT ROW 3.43 COL 42
     BN_Next_Main AT ROW 3.43 COL 47.6
     BN_Last_Main AT ROW 3.43 COL 53.2
     B_HELP_MAIN AT ROW 3.43 COL 59.6 HELP
          "Help"
     RECT-1 AT ROW 3.14 COL 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 8 ROW 4.5
         SIZE 68.6 BY 6.14
         FONT 8
         TITLE "Void":L.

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
         AT COL 32.4 ROW 4.81
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 14.4 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 20 HELP
          "Delete Selected Record"
     Bn_Duplicate AT ROW 1.38 COL 26 HELP
          "Create Duplicate of Selected Document"
     B_ORDER AT ROW 1.38 COL 125.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 131.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 137 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 142.6 HELP
          "Exit this Process"
     Bn_Month AT ROW 1.48 COL 31.8 HELP
          "Get Displayed Month's Documents"
     Bn_Today AT ROW 1.48 COL 62.6 HELP
          "Get today's movements"
     Bn_Reccuring AT ROW 1.48 COL 75 HELP
          "Reverse Document"
     Bn_Query AT ROW 1.48 COL 100.4 HELP
          "Display Documents within Start & Ending Dates"
     ORDER-FILL AT ROW 1.57 COL 120.6 COLON-ALIGNED NO-LABEL
     Bn_PDay AT ROW 3.24 COL 61.8 HELP
          "Get Previous Day's Movements"
     Bn_NDay AT ROW 3.24 COL 68.2 HELP
          "Get Next Day's Movements"
     CB_Months AT ROW 3.29 COL 2.2 HELP
          "Select Month to Set From & To Dates" NO-LABEL
     LC_Fiscal AT ROW 3.29 COL 28.8 COLON-ALIGNED HELP
          "Enter Fiscal Year" DEBLANK  AUTO-RETURN 
     LD_Start AT ROW 3.29 COL 45 COLON-ALIGNED HELP
          "Enter Starting Date of your Query" AUTO-RETURN 
     LD_Ending AT ROW 3.29 COL 77.4 COLON-ALIGNED HELP
          "Enter Ending Date of your Query" AUTO-RETURN 
     LI_Stno AT ROW 3.29 COL 101 COLON-ALIGNED HELP
          "Enter Station no to limit Movements to or 0 for All Stations" DEBLANK  AUTO-RETURN 
     Li_Station AT ROW 3.29 COL 128.8 COLON-ALIGNED HELP
          "Enter Station no" AUTO-RETURN 
     Li_DocNo AT ROW 3.29 COL 135.8 COLON-ALIGNED HELP
          "Enter Folio no." NO-LABEL AUTO-RETURN 
     MAIN-BRW AT ROW 4.62 COL 2.2 HELP
          "Accounting Documents"
     Bn_Void AT ROW 4.67 COL 47 HELP
          "Flag Selected Document  as Void"
     Bn_Reverse AT ROW 4.67 COL 68.6 HELP
          "Reverse Document"
     Bn_EditDesc AT ROW 4.67 COL 94 HELP
          "Edit Document/Transaction Libelle"
     LL_CurrentYear AT ROW 4.76 COL 131.8 HELP
          "Active if in Current Fiscal Year"
     GLDOCHDR.Balanced AT ROW 4.95 COL 32 HELP
          "Balanced Document? (Cannot be Changed from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 13.6 BY .71
          FGCOLOR 4 FONT 4
     GLDOCHDR.Posted AT ROW 5.86 COL 32 HELP
          "Posted Document? (Cannot be Changed from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 11 BY .71
          FGCOLOR 4 FONT 4
     GLDOCHDR.Doc_Desc AT ROW 6.1 COL 47 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 84 BY 2.71 TOOLTIP "Document Description"
          BGCOLOR 15 FGCOLOR 9 FONT 4
     LL_PrevYear AT ROW 6.19 COL 131.8 HELP
          "Active if in Previous Fiscal Year"
     GLDOCHDR.Reversed AT ROW 6.81 COL 32 HELP
          "Reversed Document? (Cannot be Changed from here)"
          VIEW-AS TOGGLE-BOX
          SIZE 13.6 BY .71
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150 BY 22.81
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LL_PrvClosed AT ROW 7.71 COL 131.8 HELP
          "Active if Previous Fiscal Year is Closed"
     LL_Protected AT ROW 7.81 COL 32
     GLDOCHDR.Doc_Source AT ROW 9.1 COL 38.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1.05 TOOLTIP "Source of Document"
          BGCOLOR 7 FGCOLOR 14 
     LC_Source AT ROW 9.1 COL 48.8 COLON-ALIGNED NO-LABEL
     LC_UserName AT ROW 9.1 COL 114.6 COLON-ALIGNED
     Bn_PrintRep AT ROW 10.14 COL 122.8 HELP
          "A/C Reports"
     GLDOCHDR.Link_Type AT ROW 10.19 COL 38.6 COLON-ALIGNED
          LABEL "Link"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     GLDOCHDR.Link_Refer AT ROW 10.19 COL 57.6 COLON-ALIGNED
          LABEL "Refer"
          VIEW-AS FILL-IN NATIVE 
          SIZE 43.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     GLDOCHDR.Nbr_Details AT ROW 10.19 COL 114.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 8
     Bn_LastDoc AT ROW 11.48 COL 30.8 HELP
          "Show Last Station's Document"
     GLDOCHDR.LC_Debit AT ROW 11.52 COL 56 COLON-ALIGNED
          LABEL "Totals in /WWWW"
          VIEW-AS FILL-IN 
          SIZE 20.6 BY 1.05 TOOLTIP "Total Debit in Local c/y"
          BGCOLOR 15 FGCOLOR 12 FONT 8
     GLDOCHDR.LC_Credit AT ROW 11.52 COL 77 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20.6 BY 1.05 TOOLTIP "Total Credit in Local c/y"
          BGCOLOR 15 FGCOLOR 1 FONT 8
     CHILD-BRW AT ROW 12.62 COL 2.2 HELP
          "A/c Document Details"
     LC_AcName AT ROW 20.43 COL 19.2 COLON-ALIGNED
     B_AddPrv AT ROW 20.43 COL 122.4 HELP
          "Create Back-Dated Document"
     LC_GLName AT ROW 21.52 COL 19.2 COLON-ALIGNED
     LC_Libelle AT ROW 22.62 COL 19.2 COLON-ALIGNED
     LD_USDRate AT ROW 22.62 COL 131.2 COLON-ALIGNED
     RECT-22 AT ROW 4.67 COL 131.2
     RECT-23 AT ROW 8.91 COL 30.8
     TOOLBAR-RECT AT ROW 1.14 COL 2.2
     RECT-21 AT ROW 4.67 COL 30.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 150 BY 22.81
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
         TITLE              = "General Ledger Documents"
         COLUMN             = 16
         ROW                = 2.43
         HEIGHT             = 22.81
         WIDTH              = 150
         MAX-HEIGHT         = 22.81
         MAX-WIDTH          = 150
         VIRTUAL-HEIGHT     = 22.81
         VIRTUAL-WIDTH      = 150
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
/* BROWSE-TAB MAIN-BRW Li_DocNo MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW LC_Credit MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX GLDOCHDR.Balanced IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR BUTTON Bn_EditDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrintRep IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_PrintRep:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reccuring IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reccuring:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reverse IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_AddPrv IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GLDOCHDR-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR EDITOR GLDOCHDR.Doc_Desc IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       GLDOCHDR.Doc_Desc:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       GLDOCHDR.Doc_Desc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Source IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_AcName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.LC_Credit IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GLDOCHDR.LC_Debit IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LC_GLName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Source IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LD_Ending:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

ASSIGN 
       LD_Start:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LD_USDRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Refer IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Type IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN GLDOCHDR.Nbr_Details IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX GLDOCHDR.Posted IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX GLDOCHDR.Reversed IN FRAME MAIN-FRAME
   1 EXP-HELP                                                           */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GLDOCHDR-FORM".

/* SETTINGS FOR FILL-IN GLDOCHDR.User_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.GLDOCDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No"
     _FldNameList[1]   > ims.GLDOCDET.Doc_Seq
"GLDOCDET.Doc_Seq" "No" ">9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"((IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,"">>>>>>>9"") + ""-"" + String(GLDOCDET.PIN_Seq, ""99"") ELSE """"))" "3rd-Party a/c" "x(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GLDOCDET.GL_No
"GLDOCDET.GL_No" "G/Ledger #" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + "" "" + trim(string(GLDOCDET.OC_Amount,"">>>,>>>,>>>,>>9.99<"")))" "Operation Amt." "X(23)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit in LC" "X(20)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"((IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """"))" "Credit in LC" "X(20)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)])" "A./Cy" "X(6)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit in A/Cy" "X(19)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"((IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """"))" "Credit in A/Cy" "X(19)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount))" "Amount /USD" ">>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.GLDOCDET.Doc_Libelle
"GLDOCDET.Doc_Libelle" "Libelle" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCHDR"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCHDR.Doc_Date >= LD_Start
 AND GLDOCHDR.Doc_Date <= LD_Ending
 AND GLDOCHDR.Station_No >= LI_StNo"
     _FldNameList[1]   > "_<CALC>"
"(substr(string(GLDOCHDR.Doc_Date,""99/99/9999""),1,5))" " Date" " X(6)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(STRING ( GLDOCHDR.Station_No,"">>99"") + ""/"" + string(GLDOCHDR.Doc_No, ""9999999""))" " Document#" "x(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Balanced
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Balanced MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Balanced IN FRAME MAIN-FRAME /* Balanced */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Duplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Duplicate MAIN-WIN
ON CHOOSE OF Bn_Duplicate IN FRAME MAIN-FRAME /* Duplicate Document */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   RUN IP_Duplicate.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_EditDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_EditDesc MAIN-WIN
ON CHOOSE OF Bn_EditDesc IN FRAME MAIN-FRAME /* Edit Description/Libelle */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   RUN EditDescription.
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
&Scoped-define SELF-NAME Bn_LastDoc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LastDoc MAIN-WIN
ON CHOOSE OF Bn_LastDoc IN FRAME MAIN-FRAME /* My Last Document */
DO:
   RUN ShowLast.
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
&Scoped-define SELF-NAME Bn_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Month MAIN-WIN
ON CHOOSE OF Bn_Month IN FRAME MAIN-FRAME /* Month */
DO:
  APPLY "VALUE-CHANGED" TO CB_Months.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NDay MAIN-WIN
ON CHOOSE OF Bn_NDay IN FRAME MAIN-FRAME /* Next Day */
DO:
   ASSIGN LD_Start  = LD_Start + 1.
   IF LD_Start > TODAY OR 
      YEAR(LD_Start) <> INTEGER(LC_Fiscal) THEN DO:
      ASSIGN LD_Start  = LD_Start - 1.
      RETURN NO-APPLY.
   END.
   IF LD_Start > LD_Ending THEN LD_Ending = LD_Start.
   DISPLAY LD_Start
           LD_Ending
      WITH FRAME MAIN-FRAME.  
   RUN Get_Documents.
   IF RETURN-VALUE = "DATE-ERROR" THEN
      APPLY "ENTRY" TO LD_Ending.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PDay MAIN-WIN
ON CHOOSE OF Bn_PDay IN FRAME MAIN-FRAME /* Previous Day */
DO:
  ASSIGN LD_Start  = LD_Start - 1.
  IF YEAR(LD_Start) <> INTEGER(LC_Fiscal) THEN DO:
     IF YEAR(LD_Start) = (INTEGER(LC_Fiscal) - 1) THEN DO:
        ASSIGN LC_Fiscal = STRING(YEAR(LD_Start),"9999")
               CB_Months = ENTRY(12, CB_Months:LIST-ITEMS).
        DISPLAY LC_Fiscal CB_Months WITH FRAME MAIN-FRAME.
        APPLY "LEAVE" TO LC_Fiscal.
        APPLY "VALUE-CHANGED" TO CB_Months.
        ASSIGN LD_Start = LD_Ending.
        DISPLAY LD_Ending WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        ASSIGN LD_Start  = LD_Start + 1.
        RETURN NO-APPLY.
     END.
  END.
  DISPLAY LD_Start WITH FRAME MAIN-FRAME.  
  RUN Get_Documents.
  IF RETURN-VALUE = "DATE-ERROR" THEN
     APPLY "ENTRY" TO LD_Ending.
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
&Scoped-define SELF-NAME Bn_PrintRep
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintRep MAIN-WIN
ON CHOOSE OF Bn_PrintRep IN FRAME MAIN-FRAME /* A/c Reports */
DO:
   RUN GenReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Query
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Query MAIN-WIN
ON CHOOSE OF Bn_Query IN FRAME MAIN-FRAME /* Get Documents */
DO:
   RUN Get_Documents.
   IF RETURN-VALUE = "DATE-ERROR" THEN
      APPLY "ENTRY" TO LD_Ending.
   ELSE 
      IF AVAILABLE {&MAIN-TABLE} THEN
         APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reccuring
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reccuring MAIN-WIN
ON CHOOSE OF Bn_Reccuring IN FRAME MAIN-FRAME /* Recurring Document */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   /* RUN IP_Recurring. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reverse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reverse MAIN-WIN
ON CHOOSE OF Bn_Reverse IN FRAME MAIN-FRAME /* Reverse Document */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   RUN IP_Reverse.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today MAIN-WIN
ON CHOOSE OF Bn_Today IN FRAME MAIN-FRAME /* Today */
DO:
  Assign LD_Start  = TODAY
         LD_Ending = TODAY
         LC_Fiscal = GC_Fiscal
         LL_CurrentYear = yes
         LL_PrevYear    = no
         CB_Months = ENTRY(MONTH(LD_Start), LC_Months)
         Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.
  DISPLAY LC_Fiscal
          CB_Months
          LD_Start
          LD_Ending
     WITH FRAME MAIN-FRAME.  

  RUN Get_Documents.
  IF RETURN-VALUE = "DATE-ERROR" 
     THEN APPLY "ENTRY" TO LD_Ending.
     ELSE IF AVAILABLE {&MAIN-TABLE}
             THEN APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Void
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Void MAIN-WIN
ON CHOOSE OF Bn_Void IN FRAME MAIN-FRAME /* Make Void */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   RUN IP_Void.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .

   RUN AddNewDocument.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_AddPrv
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddPrv MAIN-WIN
ON CHOOSE OF B_AddPrv IN FRAME MAIN-FRAME /* Back-Dated Document */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   RUN AddBackDated.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
   {incl\TM-KclM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   /*
   ASSIGN LC_Action = "Add"
          LL_WORK   = no.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN LC_Action = "Edit".
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN .
   EDIT-DOCUMENT:
   DO TRANSACTION
      ON ERROR UNDO EDIT-DOCUMENT, LEAVE EDIT-DOCUMENT
      ON QUIT  UNDO EDIT-DOCUMENT, LEAVE EDIT-DOCUMENT
      ON STOP  UNDO EDIT-DOCUMENT, LEAVE EDIT-DOCUMENT:
      RUN LockHeader.
      RUN acc\gl\GLDoc-DE.w (BUFFER GLDOCHDR, LC_Action, MAIN-WIN).
      IF RETURN-VALUE = "ERROR" THEN 
         UNDO EDIT-DOCUMENT, LEAVE EDIT-DOCUMENT.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN LC_Action = "View"
          MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), yes).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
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


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME
DO:
  DEF VAR li_Month  as int  no-undo.
  DEF VAR lc_Month  as char no-undo.

  Assign CB_Months
         LC_Month  = CB_Months
         LI_Month  = self:LOOKUP(LC_Month)
         LD_Start  = DATE(LI_Month, 1,INTEGER(LC_Fiscal))
         LD_Ending = IF (LI_Month = 12)
                        THEN DATE(12,31,INTEGER(LC_Fiscal))
                        ELSE DATE((LI_Month + 1),1,INTEGER(LC_Fiscal)) - 1.
  DISPLAY LD_Start
          LD_Ending
     WITH FRAME MAIN-FRAME.  
  ASSIGN Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal
         Bn_Month:TOOLTIP = "Month: " + CB_Months + "/" + LC_Fiscal.
  RUN Get_Documents.
  IF RETURN-VALUE = "DATE-ERROR" 
      THEN APPLY "ENTRY" TO LD_Ending.
      ELSE APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   HIDE Bn_PrintRep IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   DEF VAR LL_BankAc AS LOG   NO-UNDO.
   ASSIGN LC_Focus = "C"
          LL_BankAc = no.
   IF AVAILABLE GLDOCDET THEN DO WITH FRAME MAIN-FRAME:
      IF GLDOCDET.Third_Party THEN DO:
         RUN lib\GetAcNam.p (GLDOCDET.PIN, GLDOCDET.PIN_Seq, no, OUTPUT LC_AcName).
         DISPLAY LC_AcName.
         FIND PERSONS WHERE PERSONS.PIN = GLDOCDET.PIN NO-LOCK NO-ERROR.
         LL_BankAc = AVAILABLE PERSONS AND PERSONS.Gender = "B".
      END.
      ELSE DO:
         HIDE LC_AcName.
      END.
      RUN lib\GetChart.p (GLDOCDET.GL_NO, no, OUTPUT LC_GLName).
      ASSIGN LD_USDRate = ROUND(GLDOCDET.LC_Amount / GLDOCDET.CC_Amount, 4)
             LC_Libelle = GLDOCDET.Doc_Libelle.
      DISPLAY LC_GLName
              LD_USDRate LC_Libelle.
      Bn_EditDesc:SENSITIVE = ((ENTRY(1,Bn_EditDesc:PRIVATE-DATA) = "1") 
                               OR GL_Develop) AND
                               NOT GLDOCHDR.Reversed AND
                               (LL_Reverse OR
                                (NOT LL_Reverse AND GLDOCDET.Third_Party AND LL_BankAc)) AND
                               (NOT LL_Protected OR
                                (LL_Protected AND GLDOCDET.Third_Party AND LL_BankAc)).
   END.
   ELSE DO:
      HIDE LC_AcName LC_Libelle LC_GLName LD_USDRate.
      ASSIGN Bn_EditDesc:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Fiscal MAIN-WIN
ON LEAVE OF LC_Fiscal IN FRAME MAIN-FRAME /* Yr */
DO:
  DEF VAR li_Month  as int  no-undo.
  DEF VAR lc_Month  as char no-undo.
  ASSIGN LI_WORK = INTEGER(LC_Fiscal:SCREEN-VALUE).
  IF LI_Work < 100 THEN DO:
     IF LI_WORK < 90 
        THEN LI_WORK = 2000 + LI_Work.
        ELSE LI_WORK = 1900 + LI_Work.
     ASSIGN LC_Fiscal:SCREEN-VALUE = STRING(LI_WORK,"9999").
  END.
  
  IF LI_Work > YEAR(TODAY) OR
     LI_WORK < (YEAR(TODAY) - LI_RetainYrs) THEN DO:
     RUN ErrorMsg("Invalid Fiscal Year").
     RETURN NO-APPLY.
  END.

  ASSIGN LC_Fiscal
         LL_CurrentYear = (LC_Fiscal = GC_Fiscal)
         LL_PrevYear    = (LC_Fiscal = STRING(INTEGER(GC_Fiscal) - 1, "9999"))
         LC_Month  = CB_Months:SCREEN-VALUE.
         LI_Month  = CB_Months:LOOKUP(lc_Month).
         LD_Start  = DATE(li_Month, 1,INTEGER(LC_Fiscal)).
         LD_Ending = IF (li_Month = 12)
                        THEN DATE(12,31,INTEGER(LC_Fiscal))
                        ELSE DATE((li_Month + 1),1,INTEGER(LC_Fiscal)) - 1.
  DISPLAY LD_Start
          LD_Ending
          LL_CurrentYear
          LL_PrevYear
     WITH FRAME MAIN-FRAME.  
  ASSIGN Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.
  RUN Get_Documents.
  IF RETURN-VALUE = "DATE-ERROR" THEN
     APPLY "ENTRY" TO LD_Ending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Ending
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Ending MAIN-WIN
ON LEAVE OF LD_Ending IN FRAME MAIN-FRAME /* To */
DO:
  ASSIGN LD_Start
         LD_Ending.
  IF LD_Ending < LD_Start THEN RETURN NO-APPLY.
  IF LD_OldEnding <> ? THEN
     ASSIGN LD_OldEnding = LD_Ending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Start MAIN-WIN
ON LEAVE OF LD_Start IN FRAME MAIN-FRAME /* From */
DO:
  ASSIGN LD_Start.
  IF YEAR(LD_Start) <> INTEGER(LC_Fiscal) THEN DO:
     BELL.
     RETURN NO-APPLY.
  END.
  IF LD_Ending < LD_Start THEN DO:
     Assign LD_Ending = LD_Start.
     DISPLAY LD_Ending 
        WITH FRAME MAIN-FRAME.
  END.
  IF MONTH(LD_Start) <> LOOKUP(CB_Months,LC_Months) THEN DO:
     ASSIGN CB_Months = ENTRY(MONTH(LD_Start), LC_Months)
            Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.
     DISPLAY CB_Months
        WITH FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_DocNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_DocNo MAIN-WIN
ON ENTRY OF Li_DocNo IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Today:SENSITIVE = no
          Bn_Month:SENSITIVE = no
          Bn_NDay:SENSITIVE  = no 
          Bn_PDay:SENSITIVE  = no
          Bn_Query:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_DocNo MAIN-WIN
ON LEAVE OF Li_DocNo IN FRAME MAIN-FRAME
DO:
   ASSIGN Li_Station
          Li_DocNo.
   RUN Find_Document.
   ASSIGN Bn_Today:SENSITIVE = yes
          Bn_Month:SENSITIVE = yes
          Bn_NDay:SENSITIVE  = yes
          Bn_PDay:SENSITIVE  = yes
          Bn_Query:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Station
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Station MAIN-WIN
ON LEAVE OF Li_Station IN FRAME MAIN-FRAME /* Find  Document# */
DO:
   Assign Li_Station.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Stno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Stno MAIN-WIN
ON LEAVE OF LI_Stno IN FRAME MAIN-FRAME /* Station */
DO:
   Assign LI_Stno.
   IF LI_Stno > 0 THEN DO:
      ASSIGN LD_OldEnding = LD_Ending
             LD_Ending = LD_Start.
   END.
   DISPLAY LD_Ending
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CurrentYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CurrentYear MAIN-WIN
ON VALUE-CHANGED OF LL_CurrentYear IN FRAME MAIN-FRAME /* Current year */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrevYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrevYear MAIN-WIN
ON VALUE-CHANGED OF LL_PrevYear IN FRAME MAIN-FRAME /* Previous year */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Protected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Protected MAIN-WIN
ON VALUE-CHANGED OF LL_Protected IN FRAME MAIN-FRAME /* Protected */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrvClosed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrvClosed MAIN-WIN
ON VALUE-CHANGED OF LL_PrvClosed IN FRAME MAIN-FRAME /* Prev. Closed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN MAIN-ENTRY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN 
      APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN 
      APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN MAIN-VALUE-CHANGED.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Posted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Posted MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Posted IN FRAME MAIN-FRAME /* Posted */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Reversed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Reversed MAIN-WIN
ON VALUE-CHANGED OF GLDOCHDR.Reversed IN FRAME MAIN-FRAME /* Reversed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

IF string(year(TODAY),"9999") = GC_FISCAL THEN
   ASSIGN LD_Start  = DATE(MONTH(TODAY),1,YEAR(TODAY))
          LD_Ending = TODAY.
ELSE 
   ASSIGN LD_Start  = DATE(12, 1,INTEGER(GC_Fiscal))
          LD_Ending = DATE(12,31,INTEGER(GC_Fiscal)).

ASSIGN LC_Fiscal      = GC_Fiscal
       LD_OldEnding   = ?
       LL_CurrentYear = yes
       LC_Months      = {incl\Months.i}
       CB_Months:LIST-ITEMS = LC_Months
       CB_Months      = ENTRY(MONTH(LD_Start),LC_Months)
       Bn_Month:LABEL IN FRAME MAIN-FRAME = "&Month: " + CB_Months + "/" + LC_Fiscal
       LC_CurCodes    = ""
       LC_Work        = ""
       CHILD-BRW:NUM-LOCKED-COLUMNS = 6
       LC_LocalCur    = SYSENV.Base_Cur
       LL_PrvClosed   = SYSENV.Prev_Year_Closed
       LI_RetainYrs   = SYSENV.Retain_Years.

FOR EACH CURRENCY NO-LOCK:
    ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
           LI_RoundTo[LI_Work]   = CURRENCY.Nbr_Dec
           LC_CurCodes [LI_WORK] = CURRENCY.Cur_Short.
END.

ASSIGN GLDOCHDR.LC_Debit:LABEL = "Totals / " + LC_CurCodes[1]
       LD_USDRate:LABEL = LC_CurCodes[INTEGER(CY_CC_Code)] + "/" + LC_CurCodes[1]
       LL_Work = MAIN-BRW:MOVE-AFTER-TAB(LI_DocNo:handle).

RUN lib\SysParam.p ("_SYSTEM.INI", "_BACK-DATED-STNO", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN 
    LI_BackDatedStno = 0.
 ELSE
    ASSIGN LI_BackDatedStno = INTEGER(LC_Work).

RUN lib\CanDoIt.p ("GLDOCHDR", "BACK-DATED DOCUMENT", OUTPUT LL_BackDated).
ASSIGN LL_BackDated = LL_BackDated AND (LI_BackDatedStno > 0)
       LL_PrvYrDoc = LL_BackDated.
RUN GetFirstOpenned.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{incl\void.msc}                     /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddBackDated MAIN-WIN 
PROCEDURE AddBackDated :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.
DEF VAR LC_Code  AS CHAR              NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Action = "Add".
   PRV-NEW-DOCUMENT:
   DO TRANSACTION
      ON ERROR  UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT
      ON ENDKEY UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT
      ON QUIT   UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT
      ON STOP   UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT:
      FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = LC_Fiscal
                              AND MAIN-BUFFER.Station_No  = {&BACK-DATED-STNO} 
                               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LD_MinDate = MAIN-BUFFER.Doc_Date
                LI_DocNo   = MAIN-BUFFER.Doc_No + 1.
      END.
      ELSE DO:
         IF LOCKED MAIN-BUFFER THEN DO:
            MESSAGE "Another User is Creating a BACK-DATED Document!" SKIP(1)
                    "          Please try Sometimes Later."
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
         END.
         ASSIGN LI_DocNo = 1
                LD_MinDate = DATE( 1,31,INTEGER(LC_Fiscal)).
      END.
      IF LD_MinDate > LD_BackDate THEN DO:
         MESSAGE "ATTENTION!    FAILURE TO CREATE A BACK-DATED DOCUMENT." SKIP(1)
                 "- Back-Dated Document Date:" STRING(LD_BackDate, "99/99/9999") SKIP
                 "- Last Back-Dated Document Date:" STRING(LD_MinDate, "99/99/9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
      END.
      LL_Work = no.
      MESSAGE "              A  T  T  E  N  T  I  O  N !" SKIP(1)
              "You're Creating a New Document BACK-DATED:" STRING(LD_BackDate,"99/99/9999") SKIP(1)
              "              Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
      RUN GetSource.
      LC_Code = RETURN-VALUE.
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "No Document was Created!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
      END.
      CREATE GLDOCHDR.
      ASSIGN
          GLDOCHDR.Fiscal_Year  = LC_Fiscal
          GLDOCHDR.Station_No   = {&BACK-DATED-STNO}
          GLDOCHDR.Doc_No       = LI_DocNo
          GLDOCHDR.Doc_Date     = LD_BackDate
          GLDOCHDR.LC_Credit    = 0.00
          GLDOCHDR.LC_Debit     = 0.00
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          GLDOCHDR.Doc_Source   = LC_Code
          MAIN-REC              = RECID(GLDOCHDR).
      /*
      IF (LL_PrevYear AND NOT LL_PrvClosed) THEN DO:
         ASSIGN GLDOCHDR.Doc_Date = LD_MinDate.
      END. */

      RUN acc\gl\GLDoc-DE.w (BUFFER GLDOCHDR, LC_Action, MAIN-WIN).
      IF RETURN-VALUE = "ERROR" THEN DO:
         UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
      END.
      FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Could not find Newly Created Document!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
            UNDO PRV-NEW-DOCUMENT, LEAVE PRV-NEW-DOCUMENT.
      END.
      IF GLDOCHDR.Nbr_Details = 0 THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE GLDOCHDR THEN DO:
            DELETE GLDOCHDR.
         END.
         MESSAGE "No Document was Created!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         LD_Start = TODAY.
      END.
      ELSE DO:
         LD_Start = GLDOCHDR.Doc_Date.
         LC_Work  = GLDOCHDR.Fiscal_Year + "/" + TRIM(STRING(GLDOCHDR.Station_No,"9999")) + "/" +
                    TRIM(STRING(GLDOCHDR.Doc_No)) + " Date: " + STRING(GLDOCHDR.Doc_Date,"99/99/9999").
         RUN DBSysLog IN DQ-LIB1 ("A/c", "BackDated", 45, 
                                  "Created Back-Dated Document# " + LC_Work).
      END.
      ASSIGN LI_STNO   = 0
             LD_Ending = LD_Start
             CB_Months = ENTRY(MONTH(LD_Start), LC_Months)
             Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.

      DISPLAY LI_STNO
              CB_Months
              LD_Start
              LD_Ending
         WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
      RUN Open_Query.
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewDocument MAIN-WIN 
PROCEDURE AddNewDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.
DEF VAR LC_Code  AS CHAR              NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN GetSource.
   LC_Code = RETURN-VALUE.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   ASSIGN LC_Action = "Add".
   NEW-DOCUMENT:
   DO TRANSACTION
      ON ERROR  UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT
      ON ENDKEY UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT
      ON QUIT   UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT
      ON STOP   UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT:
      FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = LC_Fiscal
                              AND MAIN-BUFFER.Station_No  = INTEGER(GC_Station) 
                               NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         ASSIGN LD_MinDate = MAIN-BUFFER.Doc_Date
                LI_DocNo   = MAIN-BUFFER.Doc_No + 1.
      END.
      ELSE DO:
         ASSIGN LI_DocNo = 1.
      END.
      DO:
         IF LL_PrevYear THEN DO:
            IF NOT LL_PrvYrDoc THEN DO:
               LC_Work = "I'm Sorry " + GC_UserID + ",".
               MESSAGE LC_Work "but you are not Authorized to" SKIP(1)
                       "Create Documents in a Previous Fiscal Year." SKIP(1)
                  VIEW-AS ALERT-BOX INFORMATION.
               UNDO NEW-DOCUMENT, RETURN "ERROR".
            END.            
            ASSIGN LD_MinDate = DATE(12,31,INTEGER(LC_Fiscal))
                   LL_Work = no.
            MESSAGE "ATTENTION" GC_UserID "!" SKIP(1)
                    "You are Creating a Document in the PREVIOUS" SKIP
                    "FISCAL YEAR" LC_Fiscal "Dated:" STRING(LD_MinDate,"99/99/9999") SKIP(1)
                    "Would you like to Proceed?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Creating a Previous Year Document..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN UNDO NEW-DOCUMENT, RETURN "ERROR".
         END.
         ELSE DO:
            ASSIGN LD_MinDate = DATE( 1,1,INTEGER(LC_Fiscal)).
         END.
      END.
      CREATE GLDOCHDR.
      ASSIGN
          GLDOCHDR.Fiscal_Year  = LC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_DocNo
          GLDOCHDR.Doc_Date     = (IF LL_PrevYear THEN LD_MinDate ELSE TODAY)
          GLDOCHDR.LC_Credit    = 0.00
          GLDOCHDR.LC_Debit     = 0.00
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          GLDOCHDR.Doc_Source   = LC_Code
          GLDOCHDR.AgencyNo     = INTEGER(GC_Agency)
          MAIN-REC              = RECID(GLDOCHDR).
      /*
      IF (LL_PrevYear AND NOT LL_PrvClosed) THEN DO:
         ASSIGN GLDOCHDR.Doc_Date = LD_MinDate.
      END. */

      RUN acc\gl\GLDoc-DE.w (BUFFER GLDOCHDR, LC_Action, MAIN-WIN).
      IF RETURN-VALUE = "ERROR" THEN DO:
         UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT.
      END.
      FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Could not find Newly Created Document!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
            UNDO NEW-DOCUMENT, LEAVE NEW-DOCUMENT.
      END.
      IF GLDOCHDR.Nbr_Details = 0 THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE GLDOCHDR THEN DO:
            DELETE GLDOCHDR.
         END.
         MESSAGE "No Document was Created!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         LD_Start = TODAY.
      END.
      ELSE DO:
         LD_Start = GLDOCHDR.Doc_Date.
      END.
      ASSIGN LI_STNO   = 0
             LD_Ending = LD_Start
             CB_Months = ENTRY(MONTH(LD_Start), LC_Months)
             Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.

      DISPLAY LI_STNO
              CB_Months
              LD_Start
              LD_Ending
         WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
      RUN Open_Query.
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditDescription MAIN-WIN 
PROCEDURE EditDescription :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_LogMsg   AS CHAR   NO-UNDO.

EDIT-BLOCK:
DO TRANSACTION 
   ON ERROR  UNDO EDIT-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO EDIT-BLOCK, RETURN "ERROR"
   ON STOP   UNDO EDIT-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO EDIT-BLOCK, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   CASE LC_Focus:
        WHEN "M" THEN DO:
           FIND CURRENT GLDOCHDR EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           LC_Work = GLDOCHDR.Doc_Desc.
           RUN util\InpEdit.w ("Editing Document Description...",
                               "Make Changes to Document Description and Press [ OK ].",
                               INPUT-OUTPUT LC_Work,
                               INPUT-OUTPUT LL_Work).
           IF LL_Work THEN UNDO EDIT-BLOCK, RETURN "ERROR".
           ASSIGN LC_LogMsg = "Document: " + GLDOCHDR.Fiscal_Year + "/" +
                            STRING(GLDOCHDR.Station_No,"9999") + "/" +
                            TRIM(STRING(GLDOCHDR.Doc_No, ">>>>>>>9")) +
                            " Description Changed From: " + CRLF +
                            GLDOCHDR.Doc_Desc + CRLF + "To:" + CRLF + LC_Work
                  GLDOCHDR.Doc_Desc = LC_Work.
           RUN DBSysLog IN DQ-LIB1 ("Acc", "Libelle", 21, LC_LogMsg).
           FIND CURRENT GLDOCHDR NO-LOCK NO-ERROR.
           APPLY "ENTRY" TO MAIN-BRW.
         END.
        WHEN "C" THEN DO:
           FIND CURRENT GLDOCDET EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           LC_Work = GLDOCDET.Doc_Libelle.
           RUN util\InpChar.w ("Libelle",
                               "Editing Account Libelle...",
                               "X(100)",
                               "Make Changes to Libelle and Press [ OK ].",
                               INPUT-OUTPUT LC_Work,
                               INPUT-OUTPUT LL_Work).
           IF LL_Work THEN UNDO EDIT-BLOCK, RETURN "ERROR".
           ASSIGN LC_LogMsg = "Document: " + GLDOCHDR.Fiscal_Year + "/" +
                            STRING(GLDOCHDR.Station_No,"9999") + "/" +
                            TRIM(STRING(GLDOCHDR.Doc_No, ">>>>>>>9")) + "-" +
                            STRING(GLDOCDET.Doc_Seq,"99") +
                            " Libelle Changed From: " + CRLF +
                            GLDOCDET.Doc_Libelle + CRLF + "To:" + CRLF + LC_Work
                  GLDOCDET.Doc_Libelle = LC_Work.
           RUN DBSysLog IN DQ-LIB1 ("Acc", "Libelle", 21, LC_LogMsg).
           FIND CURRENT GLDOCDET NO-LOCK NO-ERROR.
           APPLY "VALUE-CHANGED" TO CHILD-BRW.
           APPLY "ENTRY" TO CHILD-BRW.
         END.
   END CASE.
END.
RETURN "".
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
  DISPLAY CB_Months LC_Fiscal LD_Start LD_Ending LI_Stno Li_Station Li_DocNo 
          LL_CurrentYear LL_PrevYear LL_PrvClosed LL_Protected LC_Source 
          LC_UserName LC_AcName LC_GLName LC_Libelle LD_USDRate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GLDOCHDR THEN 
    DISPLAY GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Doc_Desc GLDOCHDR.Reversed 
          GLDOCHDR.Doc_Source GLDOCHDR.Link_Type GLDOCHDR.Link_Refer 
          GLDOCHDR.Nbr_Details GLDOCHDR.LC_Debit GLDOCHDR.LC_Credit 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete Bn_Duplicate B_ORDER B_Reports B_HELP 
         Btn_Done Bn_Month Bn_Today Bn_Query Bn_PDay Bn_NDay CB_Months 
         LC_Fiscal LD_Start LD_Ending LI_Stno Li_Station Li_DocNo MAIN-BRW 
         Bn_Void LL_CurrentYear GLDOCHDR.Balanced GLDOCHDR.Posted 
         GLDOCHDR.Doc_Desc LL_PrevYear GLDOCHDR.Reversed LL_PrvClosed 
         LL_Protected Bn_LastDoc CHILD-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE GLDOCHDR THEN 
    DISPLAY GLDOCHDR.User_No 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Find_Document MAIN-WIN 
PROCEDURE Find_Document :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR DOC_RECID    AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
  IF LI_Station = 0 OR LI_DocNo = 0 THEN RETURN "".

  FIND MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = LC_Fiscal
                     AND MAIN-BUFFER.Station_No  = LI_Station
                     AND MAIN-BUFFER.Doc_No      = LI_DocNo  
                      NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MAIN-BUFFER THEN DO:
     RUN AppMsg IN DQ-LIB1 ("AC0110", "E", OUTPUT LC_WORK).
     RETURN "ERROR".
  END.
  ASSIGN  DOC_RECID = RECID(MAIN-BUFFER)
          MAIN-REC  = DOC_RECID
          LI_STNO   = 0
          LD_Start  = MAIN-BUFFER.Doc_Date
          LD_Ending = LD_Start
          CB_Months = ENTRY(MONTH(LD_Start), LC_Months)
          Bn_Month:LABEL = "&Month: " + CB_Months + "/" + LC_Fiscal.

  DISPLAY LI_STNO
          CB_Months
          LD_Start
          LD_Ending
     WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.

  OPEN QUERY MAIN-BRW 
             FOR EACH {&MAIN-TABLE} 
                      {&MAIN-WHERE} NO-LOCK
                      {&MAIN-By-1}.
  REPOSITION MAIN-BRW TO RECID DOC_RECID.
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
  APPLY "ENTRY" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenReport MAIN-WIN 
PROCEDURE GenReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    /* Set the report parameters: */
    ASSIGN LC_AcDocNo = STRING((GLDOCHDR.Station_No * 10000000.0) + GLDOCHDR.Doc_No, "99999999999")
        LC_RepLib = "acc\reports\" + GC_CoDir + "Acc.prl"
        LC_ReportName = "CheckDetails"
        LC_RepName = LC_ReportName
        LC_Title = "Accounting Document/Report..."
        LC_OtherParameters = "SubTitle = "  /* String expression separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
        LI_Copies = 0  /* Set to 0 to enable the user to choose */
        LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
        LC_Filter = 'CFLOWDET.CFYear = ' + GLDOCHDR.Fiscal_Year + ' AND ' + 
                    'CFLOWDET.CFDocNo = ' + LC_AcDocNo.
    /* Call the report engine routine: */
    IF GL_Develop THEN DO:
       MESSAGE "Library:" LC_RepLib SKIP
               "Report:" LC_RepName SKIP
               "Filter:" LC_FILTER.
    END.
    RUN util\r-print.w (LC_RepLib, 
                        LC_RepName, 
                        LC_Title, 
                        LC_FilterType, 
                        LC_Filter, 
                        LC_OtherParameters, 
                        LI_Copies).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFirstOpenned MAIN-WIN 
PROCEDURE GetFirstOpenned :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i   AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_FirstMonth = 0
          LD_BackDate = TODAY.
   FM-LOOP:
   DO i = 1 TO 12:
      IF SUBSTR(SYSENV.Current_Periods, i, 1) = "" THEN DO:
         LI_FirstMonth = i.
         LEAVE FM-LOOP.
      END.
   END.
   IF LI_FirstMonth = 0 OR 
      LI_FirstMonth >= MONTH(TODAY) THEN DO:
      LL_BackDated = no.
   END.
   ELSE DO:
      LD_BackDate = DATE(LI_FirstMonth,1, YEAR(TODAY)).
      RUN lib\LastDay.p(LD_BackDate, OUTPUT i).
      LD_BackDate = DATE(LI_FirstMonth, i, YEAR(TODAY)).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSource MAIN-WIN 
PROCEDURE GetSource :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_RETURN AS CHAR          NO-UNDO.
DEF VAR LC_Code   AS CHAR          NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          LC_RETURN = "".
  RUN help\GLDocSrc.w(False, INPUT-OUTPUT LC_RETURN). 
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN = "" OR
     LC_RETURN = ?  THEN RETURN "ERROR".
  ASSIGN LC_Code = ENTRY(1,LC_Return).
  RETURN LC_Code.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_Documents MAIN-WIN 
PROCEDURE Get_Documents :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LD_Start <= LD_Ending THEN DO:
      IF LI_STNO > 0 THEN DO:
         ASSIGN LD_Ending = LD_Start.
         DISPLAY LD_Ending.
      END.
      RUN Open_Query.
      RETURN "".
   END.
   ELSE DO:
      MESSAGE "Invalid Dates" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "DATE-ERROR".
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IP_Duplicate MAIN-WIN 
PROCEDURE IP_Duplicate :
/* -----------------------------------------------------------
     Purpose:  DUPLICATE G/L Document
  Parameters:  <none>
       Notes:  
-------------------------------------------------------------*/
DEF VAR NEW-RECID    AS RECID NO-UNDO.
DEF VAR LL_InPrvYear AS LOG   NO-UNDO.
DEF VAR LC_Msg       AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LL_InPrvYear = no
          LD_Ending = TODAY.
   IF LL_PrvYrDoc AND 
      LL_PrvClosed = no THEN DO:
      ASSIGN LL_Work = no
             LC_Work = "3"
             LC_MSG  = string(Year(GLDOCHDR.Doc_Date),"9999") + "/" +
                       string(GLDOCHDR.Station_No,"9999") + "/" + 
                       string(GLDOCHDR.Doc_No,"9999999").
      RUN util\InpRadio.w("23", 
                    "Duplicating Document# " + LC_Msg + " ...",
                    "Duplicate Document in PREVIOUS FISCAL YEAR: " + STRING(YEAR(GLDOCHDR.Doc_Date),"9999") + "," +
                    "Duplicate Document in CURRENT FISCAL YEAR: " + STRING(YEAR(TODAY),"9999") + "," +
                    "DO NOT DUPLICATE the Document - I've Changed my Mind|1,2,3",
                    "Since the Previous Fiscal Year is Still Openned, then you have the Option to Duplicate the Selected Document, Either in the Previous or in the Current Year." + chr(10) + chr(10) +
                    "Well, What is it going to be?",
                    INPUT-OUTPUT LC_Work,
                    INPUT-OUTPUT LL_Work).
      IF LL_Work OR LC_Work = "3" THEN RETURN "ERROR".
      IF LC_Work = "1" THEN 
         ASSIGN LL_InPrvYear = yes
                LD_Ending = DATE(12,31,(INTEGER(GC_Fiscal) - 1 ))
                LD_Start  = LD_Ending
                LI_STNO   = INTEGER(GC_Station).
                
   END.
   ELSE DO:
      {incl\Question.i "QS0102" LL_Work}
      IF NOT LL_Work THEN RETURN "".
   END.

   ASSIGN LC_WORK = "Duplicating Doc# " + {&MAIN-LOG} + ", Please wait...".

   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF LL_InPrvYear THEN DO:
      RUN acc\gl\DPrvDupl.p (MAIN-REC, OUTPUT NEW-RECID).
   END.
   ELSE DO:
      RUN acc\gl\Doc-Dupl.p (MAIN-REC, OUTPUT NEW-RECID).
   END.
   LC_Work = RETURN-VALUE.
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).

   IF LC_Work = "ERROR" THEN RETURN "ERROR".
   IF TODAY < LD_Ending THEN
      ASSIGN LD_Start  = TODAY
             LD_Ending = TODAY
             LI_STNO   = (IF LI_STNO = 0 THEN LI_STNO 
                                         ELSE INTEGER(GC_Station)).
   RUN Open_Query.
   IF LL_InPrvYear THEN DO:
      ASSIGN LC_Fiscal = STRING(YEAR(LD_Start),"9999")
             CB_Months = ENTRY(12,CB_Months:LIST-ITEMS).
      DISPLAY LC_Fiscal
              CB_Months
              LD_Start LD_Ending WITH FRAME MAIN-FRAME.
      APPLY "CHOOSE" TO Bn_Query.
   END.
   REPOSITION MAIN-BRW TO RECID(NEW-RECID).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IP_Reverse MAIN-WIN 
PROCEDURE IP_Reverse :
/* -----------------------------------------------------------
     Purpose:  REVERSE G/L Document
  Parameters:  <none>
       Notes:  
-------------------------------------------------------------*/
DEF VAR NEW-DOCNO AS CHAR  NO-UNDO.
DEF VAR LC_MSG    AS CHAR  NO-UNDO.
DEF VAR REV-RECID AS RECID NO-UNDO.
DEF VAR LL_InPrvYear AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LL_InPrvYear = no
          LD_Ending = TODAY.
   IF LL_PrvYrDoc AND
      YEAR(GLDOCHDR.Doc_Date) = (YEAR(TODAY) - 1) AND
      LL_PrvClosed = no THEN DO:
      ASSIGN LL_Work = no
             LC_Work = "3"
             LC_MSG  = string(Year(GLDOCHDR.Doc_Date),"9999") + "/" +
                       string(GLDOCHDR.Station_No,"9999") + "/" + 
                       string(GLDOCHDR.Doc_No,"9999999").
      RUN util\InpRadio.w("23", 
                    "Reversing Document# " + LC_Msg + " ...",
                    "Reverse Document in PREVIOUS FISCAL YEAR: " + STRING(YEAR(GLDOCHDR.Doc_Date),"9999") + "," +
                    "Reverse Document in CURRENT FISCAL YEAR: " + STRING(YEAR(TODAY),"9999") + "," +
                    "DO NOT REVERSE the Document - I've Changed my Mind|1,2,3",
                    "Since Document# " + LC_Msg + " Belongs to the Previous Fiscal Year, you have the Option to REVERSE it Either in the Previous or in the Current Year." + chr(10) + 
                    "NOTE: Reversing the Document in Previous Year will Automatically Update the Current Year Balances Brought Forward." + chr(10) +
                    "                                                            Well, What is it going to be?",
                    INPUT-OUTPUT LC_Work,
                    INPUT-OUTPUT LL_Work).
      IF LL_Work OR LC_Work = "3" THEN RETURN "ERROR".
      IF LC_Work = "1" THEN 
         ASSIGN LL_InPrvYear = yes
                LD_Ending = DATE(12,31,YEAR(GLDOCHDR.Doc_Date)).
   END.
   ELSE DO:
      {incl\Question.i "QS0103" LL_Work}
      IF NOT LL_Work THEN RETURN "".
   END.

   ASSIGN LI_STNO   = IF LI_STNO = 0 THEN LI_STNO 
                         ELSE INTEGER(GC_Station)
          LC_MSG  = "Doc# " + string(Year(GLDOCHDR.Doc_Date),"9999") + "/" +
                              string(GLDOCHDR.Station_No,"9999") + "/" + 
                              string(GLDOCHDR.Doc_No,"9999999")
          LC_WORK = "Reversing " + LC_MSG + ", Please wait...".
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF LL_InPrvYear THEN DO:
      RUN acc\gl\DPrvRevr.p (MAIN-REC, OUTPUT NEW-DOCNO, OUTPUT REV-RECID).
   END.
   ELSE DO:
      RUN acc\gl\Doc-Revr.p (MAIN-REC, OUTPUT NEW-DOCNO, OUTPUT REV-RECID).
   END.
   LC_Work = RETURN-VALUE.
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF LC_WORK = "ERROR" THEN
      {incl\MsgErr.i "GL0011"}

   RUN SysLog IN DQ-LIB1 (LC_MSG + " Reversed by Doc# " + NEW-DOCNO).
   MESSAGE LC_MSG + " was Reversed by" SKIP
           "Doc# " + NEW-DOCNO
      VIEW-AS ALERT-BOX INFORMATION.
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID(REV-RECID).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IP_Void MAIN-WIN 
PROCEDURE IP_Void :
/* -----------------------------------------------------------
     Purpose:  Empty G/L Document and Make it VOID
  Parameters:  <none>
       Notes:  
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.   
   {incl\Question.i "QS0101" LL_Work}
   IF NOT LL_Work THEN RETURN "".
   
   Assign LC_WORK = "Deleting Doc# " + {&MAIN-LOG} + ", Please wait...".
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN acc\gl\Doc-Void.p (MAIN-REC).
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN SysLog IN DQ-LIB1 ("Doc# " + {&MAIN-LOG} + " - Made Void.").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockHeader MAIN-WIN 
PROCEDURE LockHeader :
/* -----------------------------------------------------------
  Purpose:     Lock G/L Document Header.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
  IF NOT AVAILABLE GLDOCHDR THEN
     {incl\MsgErr.i "AC0106"}
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MAIN-ENTRY MAIN-WIN 
PROCEDURE MAIN-ENTRY :
/* -----------------------------------------------------------
     Purpose:  
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN Update_Buttons.
   DISPLAY LL_CurrentYear
           LL_PrevYear
           LL_PrvClosed.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MAIN-VALUE-CHANGED MAIN-WIN 
PROCEDURE MAIN-VALUE-CHANGED :
/* -----------------------------------------------------------
     Purpose:  
-------------------------------------------------------------*/
DEF VAR LL_EditDesc    AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
  {incl\TM-MNVCh.i}
  IF AVAILABLE GLDOCHDR THEN DO:
     ASSIGN LC_DocNo = {&MAIN-LOG}
            GLDOCHDR.Balanced:SENSITIVE = yes
            GLDOCHDR.Posted:SENSITIVE   = yes
            GLDOCHDR.Reversed:SENSITIVE = yes
            LL_Protected:SENSITIVE      = yes.
     RUN lib\GetUser.p (GLDOCHDR.User_No, no, OUTPUT LC_UserName).
     LC_UserName = "(A" + STRING(GLDOCHDR.AgencyNo,"999") + ") " + LC_UserName.
     FIND GLDOCSRC OF GLDOCHDR NO-LOCK NO-ERROR.
     IF AVAILABLE GLDOCSRC 
        THEN ASSIGN LC_Source  = (IF GC_LANGUAGE = "0" 
                                     THEN GLDOCSRC.Eng_Name
                                     ELSE (IF GC_LANGUAGE = "1" 
                                              THEN GLDOCSRC.Frn_Name
                                              ELSE GLDOCSRC.Arb_Name) )
                    LL_Duplicate = GLDOCSRC.Duplicate
                    LL_AutoPost  = GLDOCSRC.Auto_Post
                    LL_UserRates = GLDOCSRC.Change_Rates
                    LL_Reverse   = GLDOCSRC.Reversable
                    LL_Protected = GLDOCSRC.Protected.
        ELSE ASSIGN LC_Source    = "** ERROR - Document Source Not Found **"
                    LL_Duplicate = no
                    LL_AutoPost  = no
                    LL_UserRates = no
                    LL_Reverse   = no
                    LL_Protected = yes.
     IF GL_Develop THEN ENABLE Bn_PrintRep WITH FRAME MAIN-FRAME.
     ELSE HIDE Bn_PrintRep IN FRAME MAIN-FRAME.
     IF GLDOCHDR.POSTED THEN DO:
        ASSIGN Bn_Void:SENSITIVE      = no
               Bn_Duplicate:SENSITIVE = LL_Duplicate AND
                                       (ENTRY(1,Bn_Duplicate:PRIVATE-DATA) = "1")
               Bn_Reverse:SENSITIVE   = LL_Reverse             AND
                                       (NOT GLDOCHDR.Reversed) AND
                                       (ENTRY(1,Bn_Reverse:PRIVATE-DATA) = "1")
               Bn_Reccuring:SENSITIVE = LL_Duplicate           AND
                                        NOT LL_Protected       AND
                                        NOT GLDOCHDR.Reversed  AND
                                       (ENTRY(1,Bn_Reccuring:PRIVATE-DATA) = "1")
                                       WHEN Bn_Reccuring:VISIBLE
               LL_EditDesc           = ((ENTRY(1,Bn_EditDesc:PRIVATE-DATA) = "1") 
                                        OR GL_Develop) AND
                                       NOT GLDOCHDR.Reversed AND 
                                       LL_Reverse            AND
                                       NOT LL_Protected
               B_Delete:SENSITIVE     = no
               B_Edit:SENSITIVE       = no.
     END.
     ELSE DO:
        ASSIGN Bn_Duplicate:SENSITIVE = LL_Duplicate AND
                                       (ENTRY(1,Bn_Duplicate:PRIVATE-DATA) = "1")
               Bn_Reverse:SENSITIVE   = no
               LL_EditDesc            = no
               Bn_Reccuring:SENSITIVE = no WHEN Bn_Reccuring:VISIBLE
               Bn_Void:SENSITIVE      = (LL_Protected = no) AND
                                        (LL_CurrentYear OR 
                                         (LL_PrevYear AND NOT LL_PrvClosed)) AND
                                        (ENTRY(1,Bn_Void:PRIVATE-DATA) = "1")
               B_Edit:SENSITIVE       = (LL_Protected = no) AND
                                        (LL_CurrentYear OR 
                                         (LL_PrevYear AND NOT LL_PrvClosed)) AND
                                        (ENTRY(1,B_Edit:PRIVATE-DATA) = "1").
     END.
     ASSIGN B_Add:SENSITIVE        = (LL_CurrentYear OR 
                                     (LL_PrevYear AND NOT LL_PrvClosed)) AND
                                     (ENTRY(1,B_Add:PRIVATE-DATA) = "1")
            B_AddPrv:SENSITIVE     = LL_BackDated   AND 
                                     LL_CurrentYear AND
                                     (ENTRY(1,B_Add:PRIVATE-DATA) = "1").
     DISPLAY LC_UserName
             LC_Source
             LL_Protected.

     OPEN QUERY CHILD-BRW
            FOR EACH GLDOCDET 
                        WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                          AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                          AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK.
     GET FIRST CHILD-BRW.
     IF AVAILABLE GLDOCDET THEN DO:
        REPOSITION CHILD-BRW TO RECID RECID(GLDOCDET).
        APPLY "VALUE-CHANGED" TO CHILD-BRW.
     END.
     ELSE DO:
        HIDE LC_AcName LC_GLName LC_Libelle LD_USDRate .
     END.
     ASSIGN Bn_EditDesc:SENSITIVE = LL_EditDesc
            LC_Focus = "M".
  END.
  ELSE DO:
     ASSIGN GLDOCHDR.Balanced:SENSITIVE = no
            GLDOCHDR.Posted:SENSITIVE   = no
            GLDOCHDR.Reversed:SENSITIVE = no
            LL_Protected:SENSITIVE      = no
            Bn_Duplicate:SENSITIVE            = no
            Bn_Reccuring:SENSITIVE            = no
            Bn_Reverse:SENSITIVE              = no
            Bn_Void:SENSITIVE                 = no
            B_Delete:SENSITIVE                = no
            B_Edit:SENSITIVE                  = no
            B_Open:SENSITIVE                  = no
            GLDOCHDR.Doc_Desc:SCREEN-VALUE    = ""
            GLDOCHDR.Doc_Source:SCREEN-VALUE  = ""
            LC_Source:SCREEN-VALUE            = ""
            GLDOCHDR.Link_Type:SCREEN-VALUE   = ""
            GLDOCHDR.Link_Refer:SCREEN-VALUE  = ""
            GLDOCHDR.Nbr_Details:SCREEN-VALUE = ""
            GLDOCHDR.LC_Debit:SCREEN-VALUE    = ""
            GLDOCHDR.LC_Credit:SCREEN-VALUE   = ""
            LC_UserName:SCREEN-VALUE          = ""
            Bn_EditDesc:SENSITIVE             = no.
     OPEN QUERY CHILD-BRW
            FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = ? NO-LOCK.
     HIDE LC_AcName LC_GLName LC_Libelle LD_USDRate.
  END.

  ASSIGN B_Add:SENSITIVE = (LL_CurrentYear OR 
                            (LL_PrevYear AND NOT LL_PrvClosed)) AND
                           (ENTRY(1,B_Add:PRIVATE-DATA) = "1").
END.
RETURN "".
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
   IF AVAILABLE GLDOCHDR THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(GLDOCHDR) NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowLast MAIN-WIN 
PROCEDURE ShowLast :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
   ASSIGN LI_Station = INTEGER(GC_Station)
           LI_DocNo   = GLDOCHDR.Doc_No.
   DISPLAY LI_Station LI_DocNo WITH FRAME MAIN-FRAME.
   RUN Find_Document.
   ASSIGN Bn_Today:SENSITIVE = yes
          Bn_Month:SENSITIVE = yes
          Bn_NDay:SENSITIVE  = yes
          Bn_PDay:SENSITIVE  = yes
          Bn_Query:SENSITIVE = yes.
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
--------------------------------------------------------------------------------*/
  {incl\TM-IPUBt.i}

  IF LC_FOCUS = "M" THEN DO:
     ASSIGN Bn_Today:SENSITIVE = yes
            Bn_Query:SENSITIVE = yes
            Bn_NDay:SENSITIVE  = yes
            Bn_PDay:SENSITIVE  = yes.
     IF MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0 THEN
        ASSIGN Bn_Void:SENSITIVE      = (ENTRY(1,Bn_Void:PRIVATE-DATA) = "1")
               Bn_Duplicate:SENSITIVE = (ENTRY(1,Bn_Duplicate:PRIVATE-DATA) = "1")
               Bn_Reccuring:SENSITIVE = (ENTRY(1,Bn_Reccuring:PRIVATE-DATA) = "1")
               Bn_Reverse:SENSITIVE   = (ENTRY(1,Bn_Reverse:PRIVATE-DATA) = "1")
               Bn_EditDesc:SENSITIVE  = (ENTRY(1,Bn_EditDesc:PRIVATE-DATA) = "1").
     ELSE
        ASSIGN Bn_Void:SENSITIVE      = no
               Bn_Duplicate:SENSITIVE = no
               Bn_Reccuring:SENSITIVE = no
               Bn_Reverse:SENSITIVE   = no
               Bn_EditDesc:SENSITIVE  = no.
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Header MAIN-WIN 
PROCEDURE Update_Header :
/* -----------------------------------------------------------
  Purpose:     Update G/L Document Header after Updating 
               Details Records.
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC EXCLUSIVE NO-WAIT.
  Assign GLDOCHDR.LC_Debit  = 0
         GLDOCHDR.LC_Credit = 0 
         GLDOCHDR.Balanced  = no
         GLDOCHDR.Nbr_Details = 0.
  FOR EACH GLDOCDET OF GLDOCHDR:
      Assign GLDOCHDR.Nbr_Details = GLDOCHDR.Nbr_Details + 1
             GLDOCHDR.LC_Debit    = GLDOCHDR.LC_Debit + 
                                    (IF GLDOCDET.LC_Amount < 0
                                        THEN - GLDOCDET.LC_Amount ELSE 0)
             GLDOCHDR.LC_Credit   = GLDOCHDR.LC_Credit +
                                    (IF GLDOCDET.LC_Amount > 0
                                       THEN GLDOCDET.LC_Amount ELSE 0).
  END.
  IF GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit AND
     GLDOCHDR.LC_Debit > 0 THEN GLDOCHDR.Balanced = yes.
  RELEASE GLDOCHDR.
  FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC NO-LOCK NO-ERROR.
  RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

