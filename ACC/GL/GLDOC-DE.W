&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  acc\gl\gldochDE.w
      PURPOSE:  G/L Document Data Entry
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           GLDOCHDR
&SCOPED-DEFINE PRE-RUN          InitializeWindow
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
&SCOPED-DEFINE MAX-CHAR-SIZE    200
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE RETURN-LIST      GLDOCDET.Third_Party

&SCOPED-DEFINE MAIN-TABLE       GLDOCDET
&SCOPED-DEFINE MAIN-LOG         GLDOCHDR.Fiscal_Year + "/" + string(GLDOCHDR.Station_No,"99") + "-" + string(GLDOCHDR.Doc_No,"9999999")
&SCOPED-DEFINE MAIN-DISPLAY     LC_Source1 GLDOCHDR.Station_No ~
 GLDOCHDR.Doc_No GLDOCHDR.Doc_Date GLDOCHDR.Doc_Source ~
 GLDOCHDR.LC_Credit GLDOCHDR.LC_Debit GLDOCHDR.Link_Type ~
 GLDOCHDR.Link_Refer GLDOCHDR.Nbr_Details GLDOCHDR.User_No ~
 GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Reversed GLDOCHDR.Doc_Source


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER GLDOCHDR FOR GLDOCHDR.
 DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = "2000"
                       AND NOT GLDOCHDR.Posted /*
                       AND GLDOCHDR.Nbr_Details > 0 
                       AND GLDOCHDR.Doc_Source = "99" */ NO-ERROR.
 IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR MAIN-REC     AS RECID NO-UNDO.
DEF VAR LC_Fiscal    AS CHAR  NO-UNDO.
DEF VAR LL_DETAILS   AS LOG   NO-UNDO. /* used to check whether to update Hdr */
DEF VAR LL_First     AS LOG   NO-UNDO.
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
DEF VAR LL_BackDated   AS LOG  NO-UNDO.
DEF VAR LI_RetainYrs   AS INT  NO-UNDO.
DEF VAR LD_OldEnding   AS DATE NO-UNDO.
DEF VAR LD_MinDate     AS DATE NO-UNDO.
DEF VAR LD_MaxDate     AS DATE NO-UNDO.
DEF VAR LC_Action      AS CHAR     NO-UNDO.
DEF VAR PX_Action      AS CHAR     NO-UNDO.
DEF VAR LC_CurCodes    AS CHAR     EXTENT 99      NO-UNDO.
DEF VAR HDR-RECID      AS RECID    NO-UNDO.
DEF VAR XL_Third_Party LIKE GLDOCDET.Third_Party  NO-UNDO.
DEF VAR XI_PIN         LIKE GLDOCDET.PIN          NO-UNDO.
DEF VAR XI_PIN_Seq     LIKE GLDOCDET.PIN_Seq      NO-UNDO.
DEF VAR XC_GL_NO       LIKE GLDOCDET.GL_No        NO-UNDO.
DEF VAR XC_Libelle     LIKE GLDOCDET.Doc_Libelle  NO-UNDO.
DEF VAR XC_OrgCur      LIKE GLDOCDET.Org_Cur      NO-UNDO.
DEF VAR XD_OC_Amount   LIKE GLDOCDET.OC_Amount    NO-UNDO.
DEF VAR XC_Cur_Code    LIKE GLDOCDET.Cur_Code     NO-UNDO.
DEF VAR XD_FC_Amount   LIKE GLDOCDET.FC_Amount    NO-UNDO.
DEF VAR XD_LC_Amount   LIKE GLDOCDET.LC_Amount    NO-UNDO.
DEF VAR XD_CC_Amount   LIKE GLDOCDET.CC_Amount    NO-UNDO.
DEF VAR XC_Formula_ID  LIKE GLDOCDET.Formula_ID   NO-UNDO.
DEF VAR LH_WidgetHandle  AS WIDGET-HANDLE         NO-UNDO.
DEF VAR LL_CanEditDate   AS LOG                   NO-UNDO.
DEF VAR LD_OrgDocDate    AS DATE                  NO-UNDO.
DEF VAR LL_LastDocument  AS LOG                   NO-UNDO.
DEF VAR LD_CYDeviation   AS DEC                   NO-UNDO.
DEF VAR LI_RoundTO       AS INT EXTENT 99         NO-UNDO.
DEF VAR LL_NOT_ON_FIELD  AS LOG                   NO-UNDO INIT FALSE.
DEF VAR LC_RegGlNo       AS CHAR                  NO-UNDO.
DEF VAR LI_BackDatedStno AS INT                   NO-UNDO.
DEF VAR LL_LNLCFLow      AS LOG                   NO-UNDO.
{incl\GetCur.i}

DEF BUFFER B-GLDOCHDR FOR GLDOCHDR.
DEF BUFFER B-GLDOCDET FOR GLDOCDET.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GLDOCDET.Doc_Seq ~
(IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "") ~
GLDOCDET.GL_No ~
(LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + Trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) ~
(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) ~
(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") ~
(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) ~
GLDOCDET.Doc_Libelle 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year ~
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No ~
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year ~
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No ~
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCDET


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GLDOCHDR.Balanced GLDOCHDR.Posted ~
GLDOCHDR.Reversed GLDOCHDR.Link_Type GLDOCHDR.Doc_Desc GLDOCHDR.Link_Refer 
&Scoped-define ENABLED-TABLES GLDOCHDR
&Scoped-define FIRST-ENABLED-TABLE GLDOCHDR
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_Reports B_HELP ~
B_Done LL_Protected LL_CurrentYear LL_PrevYear LL_PrvClosed MAIN-BRW ~
B_MoveUp B_MoveDown 
&Scoped-Define DISPLAYED-FIELDS GLDOCHDR.Station_No GLDOCHDR.Doc_No ~
GLDOCHDR.Doc_Date GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Reversed ~
GLDOCHDR.Doc_Source GLDOCHDR.Link_Type GLDOCHDR.User_No GLDOCHDR.Doc_Desc ~
GLDOCHDR.Link_Refer GLDOCDET.Third_Party GLDOCDET.PIN GLDOCDET.PIN_Seq ~
GLDOCDET.GL_No GLDOCDET.Doc_Seq GLDOCHDR.Nbr_Details GLDOCDET.Doc_Libelle ~
GLDOCDET.Org_Cur GLDOCDET.OC_Amount GLDOCDET.Formula_ID GLDOCDET.Anl_Status 
&Scoped-define DISPLAYED-TABLES GLDOCHDR GLDOCDET
&Scoped-define FIRST-DISPLAYED-TABLE GLDOCHDR
&Scoped-define SECOND-DISPLAYED-TABLE GLDOCDET
&Scoped-Define DISPLAYED-OBJECTS LL_Protected LC_Source LL_CurrentYear ~
LL_PrevYear LL_PrvClosed LD_LCDB LD_LCCR LC_ACName LC_GLName LC_OCAmtHdr ~
LC_OCRateHdr LL_Debit LC_OCDesc LC_FCDesc LC_DiffHdr LD_Diff 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 GLDOCHDR.Link_Type GLDOCHDR.Doc_Desc ~
GLDOCHDR.Link_Refer 
&Scoped-define List-3 GLDOCDET.Third_Party GLDOCDET.Doc_Libelle LL_Debit ~
GLDOCDET.Org_Cur GLDOCDET.OC_Amount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_AddDetail    LABEL "&Add Detail"   
       MENU-ITEM m_EditDetail   LABEL "&Edit Detail"  
       MENU-ITEM m_DeleteDetail LABEL "Delete Detail" 
       RULE
       MENU-ITEM m_MoveUp       LABEL "Move &Up"      
       MENU-ITEM m_MoveDown     LABEL "Move &Down"    
       RULE
       MENU-ITEM m_PostDocument LABEL "&Post Document"
       MENU-ITEM m_ReverseDocument LABEL "&Reverse Document"
       MENU-ITEM m_CreateDuplicate LABEL "Create &Duplicate"
       MENU-ITEM m_MakeVoid     LABEL "Make &Void"    
       RULE
       MENU-ITEM m_PrintDocument LABEL "&Print Document"
       MENU-ITEM m_ExitProgram  LABEL "E&xit Program" .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Duplicate 
     LABEL "D&uplicate Document":L 
     SIZE 22.2 BY 1.19
     FONT 4.

DEFINE BUTTON Bn_MakeVoid 
     LABEL "Make &Void":L 
     SIZE 15.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Post_it 
     LABEL "&Post Document":L 
     SIZE 19.4 BY 1.14 TOOLTIP "Post Document"
     FONT 4.

DEFINE BUTTON Bn_Reverse 
     LABEL "&Reverse Document":L 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Save 
     LABEL "&Save":L 
     SIZE 12.6 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 12.6 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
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

DEFINE BUTTON B_MoveDown 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Move Down":L 
     SIZE 4.4 BY .95 TOOLTIP "Move down".

DEFINE BUTTON B_MoveUp 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Move Up":L 
     SIZE 4.4 BY .95 TOOLTIP "Move Up".

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_ACName AS CHARACTER FORMAT "X(90)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_DiffHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_FCDesc AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 9.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GLName AS CHARACTER FORMAT "X(60)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_LCDesc AS CHARACTER FORMAT "X(4)":U 
     LABEL "in" 
     VIEW-AS FILL-IN 
     SIZE 9.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCAmtHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 9.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCRateHdr AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_Diff AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "DB" 
     VIEW-AS FILL-IN 
     SIZE 22.4 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 8.

DEFINE VARIABLE LD_FCCredit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_FCDebit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LD_LCCR AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.05 TOOLTIP "Total Credits in Local C/y"
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_LCCredit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_LCDB AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Debit" 
     VIEW-AS FILL-IN 
     SIZE 20.8 BY 1.05 TOOLTIP "Total Debits in Local C/y"
     BGCOLOR 15 FGCOLOR 12 FONT 8.

DEFINE VARIABLE LD_LCDebit AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LD_OCRate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1.05
     BGCOLOR 8 FGCOLOR 4 FONT 8.

DEFINE VARIABLE LD_OPRate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     LABEL "Opr" 
     VIEW-AS FILL-IN 
     SIZE 15.6 BY 1.05 TOOLTIP "Operation Rate"
     BGCOLOR 7 FGCOLOR 11 FONT 8.

DEFINE VARIABLE LD_Rate AS DECIMAL FORMAT ">>>,>>9.99<<" INITIAL 0 
     LABEL "CBR" 
     VIEW-AS FILL-IN 
     SIZE 15.6 BY 1.05 TOOLTIP "Central Bank Rate"
     BGCOLOR 7 FGCOLOR 14 FONT 8.

DEFINE VARIABLE LL_Debit AS LOGICAL INITIAL yes 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "&D e b i t", yes,
"&C r e d i t", no
     SIZE 47.4 BY 1 TOOLTIP "Movement Sign"
     FGCOLOR 1 FONT 23.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.2 BY 5.38.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37 BY 1.62.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.8 BY 1.57.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.6 BY 1.57.

DEFINE RECTANGLE RECT-26
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.8 BY 2.57.

DEFINE VARIABLE LL_CurrentYear AS LOGICAL INITIAL no 
     LABEL "Current year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY .86
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrevYear AS LOGICAL INITIAL no 
     LABEL "Previous year":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .86 TOOLTIP "Active = working in Previous fiscal year"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Protected AS LOGICAL INITIAL no 
     LABEL "Protected":L 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .95
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrvClosed AS LOGICAL INITIAL no 
     LABEL "Previous Closed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .86 TOOLTIP "Active = Previous fiscal year is Closed"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      GLDOCDET SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_Seq COLUMN-LABEL "No" FORMAT ">9":U
      (IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,">>>>>>>9") + "-" + String(GLDOCDET.PIN_Seq, "99") ELSE "") COLUMN-LABEL "3rd-Party a/c" FORMAT "x(11)":U
      GLDOCDET.GL_No COLUMN-LABEL "G/Ledger #" FORMAT "99-999-99.9":U
      (LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + " " + Trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) COLUMN-LABEL "Operation Amt." FORMAT "X(23)":U
            COLUMN-FGCOLOR 3
      (LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)]) COLUMN-LABEL "A./Cy" FORMAT "X(6)":U
      (IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit in A/Cy" FORMAT "X(19)":U
            COLUMN-FGCOLOR 4
      (IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Credit in A/Cy" FORMAT "X(19)":U
            COLUMN-FGCOLOR 9
      (IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Debit / LBP" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4
      (IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE "") COLUMN-LABEL "Credit / LBP" FORMAT "X(20)":U
            COLUMN-FGCOLOR 9
      (IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount)) COLUMN-LABEL "Amount /USD" FORMAT ">>>,>>>,>>>,>>9.99<":U
      GLDOCDET.Doc_Libelle COLUMN-LABEL "Libelle" FORMAT "X(50)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 148.2 BY 7.76
         FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.14 COL 113.8 HELP
          "Add New A/c Movement"
     B_Edit AT ROW 1.14 COL 119.4 HELP
          "Modify A/c Movement"
     B_Delete AT ROW 1.14 COL 125 HELP
          "Delete A/c Movement"
     B_Reports AT ROW 1.14 COL 132 HELP
          "Print Document"
     B_HELP AT ROW 1.14 COL 137.6 HELP
          "Help"
     B_Done AT ROW 1.14 COL 143.2 HELP
          "Exit"
     GLDOCHDR.Station_No AT ROW 1.24 COL 13.2 COLON-ALIGNED
          LABEL "Document#"
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1.05
          BGCOLOR 1 FGCOLOR 14 FONT 8
     GLDOCHDR.Doc_No AT ROW 1.24 COL 21.2 COLON-ALIGNED NO-LABEL FORMAT "9999999"
          VIEW-AS FILL-IN 
          SIZE 12.2 BY 1.05
          BGCOLOR 1 FGCOLOR 14 FONT 8
     GLDOCHDR.Doc_Date AT ROW 1.24 COL 41.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Dated"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     GLDOCHDR.Balanced AT ROW 1.24 COL 58.6
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .95
          FGCOLOR 4 FONT 23
     GLDOCHDR.Posted AT ROW 1.24 COL 78.2
          VIEW-AS TOGGLE-BOX
          SIZE 14 BY .95
          FGCOLOR 4 FONT 23
     GLDOCHDR.Reversed AT ROW 1.24 COL 94.6
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .95
          FGCOLOR 4 FONT 23
     LL_Protected AT ROW 2.14 COL 94.6
     GLDOCHDR.Doc_Source AT ROW 2.48 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Source"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Source AT ROW 2.48 COL 21.2 COLON-ALIGNED NO-LABEL
     LL_CurrentYear AT ROW 2.81 COL 130
     GLDOCHDR.Link_Type AT ROW 3.19 COL 92.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Lin&k" FORMAT "X(4)"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GLDOCHDR.User_No AT ROW 3.19 COL 116.8 COLON-ALIGNED
          LABEL "User"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.6 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     GLDOCHDR.Doc_Desc AT ROW 3.71 COL 1.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 84 BY 3.05 TOOLTIP "Document Description"
          BGCOLOR 15 FGCOLOR 1 
     LL_PrevYear AT ROW 3.71 COL 130
     GLDOCHDR.Link_Refer AT ROW 4.43 COL 92.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Re&fer" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 34.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LL_PrvClosed AT ROW 4.62 COL 130
     LD_LCDB AT ROW 5.67 COL 102.4 COLON-ALIGNED HELP
          "Total Debit in local c/y"
     LD_LCCR AT ROW 5.67 COL 123.4 COLON-ALIGNED HELP
          "Total Credit in local c/y" NO-LABEL
     MAIN-BRW AT ROW 6.91 COL 1.6 HELP
          "Select Accounting Movement"
     GLDOCDET.Third_Party AT ROW 14.81 COL 11 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&3rd Party", yes,
"&Ledger", no
          SIZE 13.2 BY 2.19 TOOLTIP "Account type"
          FGCOLOR 1 FONT 4
     GLDOCDET.PIN AT ROW 14.86 COL 31.4 COLON-ALIGNED
          LABEL "&PIN A/c" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.8 BY 22.71
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     GLDOCDET.PIN_Seq AT ROW 14.86 COL 45 COLON-ALIGNED NO-LABEL FORMAT ">>"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_ACName AT ROW 14.86 COL 51.8 COLON-ALIGNED NO-LABEL
     B_MoveUp AT ROW 15 COL 1.6 HELP
          "Move Up"
     B_MoveDown AT ROW 15.91 COL 1.6 HELP
          "Move Down"
     GLDOCDET.GL_No AT ROW 15.95 COL 31.4 COLON-ALIGNED
          LABEL "&G/L No" FORMAT "X(11)"
          VIEW-AS FILL-IN 
          SIZE 19.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_GLName AT ROW 15.95 COL 51.8 COLON-ALIGNED NO-LABEL
     GLDOCDET.Doc_Seq AT ROW 17.05 COL 3.2
          LABEL "No" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GLDOCHDR.Nbr_Details AT ROW 17.05 COL 14 COLON-ALIGNED
          LABEL "of"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GLDOCDET.Doc_Libelle AT ROW 17.05 COL 31.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Li&belle" FORMAT "X(500)"
          VIEW-AS FILL-IN 
          SIZE 116.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_OCAmtHdr AT ROW 18.52 COL 28.4 COLON-ALIGNED NO-LABEL
     LC_OCRateHdr AT ROW 18.52 COL 52 COLON-ALIGNED NO-LABEL
     LL_Debit AT ROW 18.52 COL 79.6 HELP
          "Select DEBIT or CREDIT" NO-LABEL
     GLDOCDET.Org_Cur AT ROW 19.76 COL 13.6 NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_OCDesc AT ROW 19.76 COL 17.6 COLON-ALIGNED NO-LABEL
     GLDOCDET.OC_Amount AT ROW 19.76 COL 28.4 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LD_OCRate AT ROW 19.76 COL 52 COLON-ALIGNED NO-LABEL
     LC_FCDesc AT ROW 19.76 COL 67.2 COLON-ALIGNED NO-LABEL
     LD_FCDebit AT ROW 19.76 COL 77.6 COLON-ALIGNED HELP
          "Enter Debit amount in Foreign c/y" NO-LABEL
     LD_FCCredit AT ROW 19.76 COL 101.2 COLON-ALIGNED HELP
          "Enter Credit amount in Foreign c/y" NO-LABEL
     LD_Rate AT ROW 19.76 COL 131.4 COLON-ALIGNED
     GLDOCDET.Formula_ID AT ROW 20.86 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 32.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_LCDesc AT ROW 20.86 COL 67.2 COLON-ALIGNED
     LD_LCDebit AT ROW 20.86 COL 77.6 COLON-ALIGNED HELP
          "Credit in Local C/Y" NO-LABEL
     LD_LCCredit AT ROW 20.86 COL 101.2 COLON-ALIGNED HELP
          "Credit in Local C/Y" NO-LABEL
     LD_OPRate AT ROW 20.86 COL 131.4 COLON-ALIGNED
     GLDOCDET.Anl_Status AT ROW 20.95 COL 48 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "0":U,
"To distribute", "1":U,
"Distributed", "2":U
          SIZE 16.2 BY 2.48
          FGCOLOR 4 FONT 4
     Bn_Duplicate AT ROW 22.24 COL 111 HELP
          "Create a Duplicate Document"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.8 BY 22.71
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     Bn_Save AT ROW 22.29 COL 68.2 HELP
          "Save Record"
     Bn_Post_it AT ROW 22.29 COL 68.2 HELP
          "Post Document once it is Balanced"
     Bn_Reverse AT ROW 22.29 COL 88 HELP
          "Post Document once it is Balanced"
     B_Cancel AT ROW 22.29 COL 88 HELP
          "Cancel Changes"
     Bn_MakeVoid AT ROW 22.29 COL 133.4 HELP
          "Make Document as Void"
     LC_DiffHdr AT ROW 22.33 COL 2.4 NO-LABEL
     LD_Diff AT ROW 22.33 COL 22 COLON-ALIGNED
     RECT-22 AT ROW 1.05 COL 113
     RECT-23 AT ROW 22.1 COL 67
     RECT-18 AT ROW 18.29 COL 1.6
     RECT-24 AT ROW 22.1 COL 1.6
     RECT-26 AT ROW 19.57 COL 127
     "C/Y Rates" VIEW-AS TEXT
          SIZE 13.8 BY .95 AT ROW 18.52 COL 133.4
          FGCOLOR 0 
     "A/c C/Y" VIEW-AS TEXT
          SIZE 8.2 BY 1.05 AT ROW 18.52 COL 69.2
     "Operation C/Y" VIEW-AS TEXT
          SIZE 15.2 BY 1.05 AT ROW 18.52 COL 13.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149.8 BY 22.71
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
         COLUMN             = 24.2
         ROW                = 6.1
         HEIGHT             = 22.71
         WIDTH              = 149.8
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
   FRAME-NAME                                                           */
/* BROWSE-TAB MAIN-BRW LD_LCCR MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:HIDDEN           = TRUE
       FRAME MAIN-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RADIO-SET GLDOCDET.Anl_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Duplicate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Duplicate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_MakeVoid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_MakeVoid:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Post_it IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Post_it:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Reverse IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Reverse:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GLDOCHDR-FORM".

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR EDITOR GLDOCHDR.Doc_Desc IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       GLDOCHDR.Doc_Desc:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Libelle IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       GLDOCDET.Doc_Libelle:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_Seq IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L EXP-LABEL EXP-FORMAT                               */
/* SETTINGS FOR FILL-IN GLDOCHDR.Doc_Source IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       GLDOCHDR.Doc_Source:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.Formula_ID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       GLDOCDET.Formula_ID:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.GL_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       GLDOCDET.GL_No:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_ACName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DiffHdr IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_FCDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LCDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LC_OCAmtHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCRateHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Source IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Diff IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FCCredit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_FCDebit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_LCCR IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_LCCredit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_LCDB IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_LCDebit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_OCRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_OPRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Rate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Refer IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN GLDOCHDR.Link_Type IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET LL_Debit IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE.

/* SETTINGS FOR FILL-IN GLDOCHDR.Nbr_Details IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN GLDOCDET.OC_Amount IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN GLDOCDET.Org_Cur IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3 EXP-LABEL                                        */
ASSIGN 
       GLDOCDET.Org_Cur:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
ASSIGN 
       GLDOCDET.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN GLDOCDET.PIN_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       GLDOCDET.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-26 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCHDR.Station_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RADIO-SET GLDOCDET.Third_Party IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN GLDOCHDR.User_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
 AND GLDOCDET.Station_No = GLDOCHDR.Station_No
 AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No"
     _FldNameList[1]   > ims.GLDOCDET.Doc_Seq
"GLDOCDET.Doc_Seq" "No" ">9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF GLDOCDET.PIN > 0 THEN string(GLDOCDET.PIN,"">>>>>>>9"") + ""-"" + String(GLDOCDET.PIN_Seq, ""99"") ELSE """")" "3rd-Party a/c" "x(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GLDOCDET.GL_No
"GLDOCDET.GL_No" "G/Ledger #" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] + "" "" + Trim(string(GLDOCDET.OC_Amount,"">>>,>>>,>>>,>>9.99<"")))" "Operation Amt." "X(23)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(LC_CurCodes[INTEGER(GLDOCDET.Cur_Code)])" "A./Cy" "X(6)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF GLDOCDET.FC_Amount < 0 THEN (trim(string( - GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit in A/Cy" "X(19)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(IF GLDOCDET.FC_Amount > 0 THEN (trim(string(  GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Credit in A/Cy" "X(19)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount < 0 THEN (trim(string( - GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Debit / LBP" "X(20)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount > 0 THEN (trim(string(  GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE """")" "Credit / LBP" "X(20)" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"(IF (GLDOCDET.CC_Amount < 0) THEN (- GLDOCDET.CC_Amount) ELSE (GLDOCDET.CC_Amount))" "Amount /USD" ">>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.GLDOCDET.Doc_Libelle
"GLDOCDET.Doc_Libelle" "Libelle" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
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
   RUN DuplicateDocument.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_MakeVoid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MakeVoid MAIN-WIN
ON CHOOSE OF Bn_MakeVoid IN FRAME MAIN-FRAME /* Make Void */
DO:
   RUN MakeVoid.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Post_it
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Post_it MAIN-WIN
ON CHOOSE OF Bn_Post_it IN FRAME MAIN-FRAME /* Post Document */
DO:
   RUN PostDocument.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reverse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reverse MAIN-WIN
ON CHOOSE OF Bn_Reverse IN FRAME MAIN-FRAME /* Reverse Document */
DO:
   RUN ReverseDocument.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-WIN
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   DEF VAR LD_CCAMT LIKE GLDOCDET.CC_AMOUNT NO-UNDO.
   DEF VAR LD_WrkRate AS DEC NO-UNDO.

   IF GLDOCDET.OC_Amount = 0  OR
      GLDOCDET.GL_NO     = "" OR 
      GLDOCDET.Org_Cur   = "" OR
      (GLDOCDET.Third_Party AND 
       (GLDOCDET.PIN = 0 OR GLDOCDET.PIN_Seq = 0)) OR
      GLDOCDET.Doc_Libelle = "" THEN
      {incl\MsgRNA.i "GL0015"}

   IF LD_LCDebit:VISIBLE  THEN ASSIGN LD_LCDebit.
   IF LD_LCCredit:VISIBLE THEN ASSIGN LD_LCCredit.
   IF LD_FCDebit:VISIBLE  THEN ASSIGN LD_FCDebit.
   IF LD_FCCredit:VISIBLE THEN ASSIGN LD_FCCredit.

   ASSIGN {&LIST-3}
          GLDOCDET.FC_Amount = IF LD_FCDebit > 0 THEN - LD_FCDebit
                                                 ELSE   LD_FCCredit
          GLDOCDET.LC_Amount = IF LD_LCDebit > 0 THEN - LD_LCDebit
                                                 ELSE   LD_LCCredit.

   IF LL_Debit THEN
      ASSIGN LD_OpRate   = Round(LD_LCDebit / LD_FCDebit, 4)
             LD_WrkRate  = Round(LD_FCDebit * LD_Rate / GLDOCDET.OC_Amount, 4).
   ELSE
      assign LD_OpRate   = Round(LD_LCCredit / LD_FCCredit, 4)
             LD_WrkRate  = Round(LD_FCCredit * LD_Rate / GLDOCDET.OC_Amount, 4).

   IF LC_FCCode <> LC_LCCode THEN DO:
      IF LD_Rate <> LD_OpRate AND (LL_UserRates) THEN DO:
         Assign LD_WORK = ABSOLUTE(LD_Rate - LD_OpRate)
                LD_Tolerance = ROUND(LD_Rate * LD_CYDeviation / 100,4).
         IF LD_WORK > LD_TOLERANCE THEN DO:
            MESSAGE "ATTENTION! C/Y Rates are different!" SKIP(1)
                    "Difference: " + string(LD_WORK, ">>,>>9.9999") SKIP
                    " Tolerance: " + string(LD_TOLERANCE, ">>,>>9.9999") SKIP(1)
                    "    This is Just a WARNING!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
         END.
      END.
   END.
   /* APPLY "VALUE-CHANGED" TO LL_Debit. */
   
   DO WITH FRAME MAIN-FRAME:
      IF LD_LCDebit:VISIBLE  THEN ASSIGN LD_LCDebit.
      IF LD_LCCredit:VISIBLE THEN ASSIGN LD_LCCredit.
      IF LD_FCDebit:VISIBLE  THEN ASSIGN LD_FCDebit.
      IF LD_FCCredit:VISIBLE THEN ASSIGN LD_FCCredit.

      ASSIGN {&LIST-3}
             GLDOCDET.Formula_ID
             Bn_Save:VISIBLE      = no
             B_Cancel:VISIBLE     = no
             B_Done:SENSITIVE     = yes
             MAIN-BRW:SENSITIVE   = yes
             B_MoveDown:VISIBLE   = (PX_Action <> "View")
             B_MoveUp:VISIBLE     = (PX_Action <> "View")
             GLDOCHDR.Doc_Source:SENSITIVE = yes
             GLDOCHDR.Link_Refer:SENSITIVE = yes
             GLDOCHDR.Link_Type:SENSITIVE  = yes
             GLDOCHDR.Doc_Desc:SENSITIVE   = yes.

      /*
      IF GLDOCDET.LC_Amount > 0
         THEN Assign LD_LCCR = LD_LCCR - GLDOCDET.LC_Amount.
         ELSE Assign LD_LCDB = LD_LCDB + GLDOCDET.LC_Amount.
      */
      
      ASSIGN GLDOCDET.PIN       = IF GLDOCDET.Third_Party THEN GLDOCDET.PIN
                                                          ELSE 0
             GLDOCDET.PIN_Seq   = IF GLDOCDET.Third_Party THEN GLDOCDET.PIN_Seq
                                                          ELSE 0
             GLDOCDET.FC_Amount = IF LD_FCDebit > 0 THEN - LD_FCDebit
                                                    ELSE   LD_FCCredit
             GLDOCDET.LC_Amount = IF LD_LCDebit > 0 THEN - LD_LCDebit
                                                    ELSE   LD_LCCredit
             LD_CCAMT           = IF LD_LCDebit > 0 THEN - LD_LCDebit
                                                    ELSE   LD_LCCredit
             LI_work            = INTEGER(CY_CC_CODE)
             GLDOCDET.CC_Amount = 
                 (IF CY_CC_CODE = GLDOCDET.Cur_Code
                     THEN GLDOCDET.FC_Amount
                     ELSE ROUND(LD_CCAMT / LD_CCRate, LI_ROUNDTO[LI_WORK]))
             GLDOCHDR.User_No   = GI_UserNo.
   
      IF GLDOCDET.LC_Amount > 0
            THEN ASSIGN LD_LCCR = LD_LCCR + GLDOCDET.LC_Amount.
            ELSE ASSIGN LD_LCDB = LD_LCDB - GLDOCDET.LC_Amount.
      ASSIGN GLDOCHDR.LC_Credit = LD_LCCR
             GLDOCHDR.LC_Debit  = LD_LCDB.
      DISABLE {&LIST-3}
              GLDOCDET.GL_No GLDOCDET.Org_Cur GLDOCDET.PIN GLDOCDET.PIN_Seq
              GLDOCDET.Formula_ID
              LD_FCDebit     LD_FCCredit      LD_LCDebit   LD_LCCredit.
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.      
      ASSIGN LL_WORK = MAIN-BRW:REFRESH().
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF GldocHdr.Link_refer = "" OR NUM-ENTRIES (GldocHdr.Link_Refer,"|") < 2 THEN DO:
      RUN GetLNLShares .
      IF RETURN-VALUE <> "" THEN
         RETURN NO-APPLY .
   END.
   ASSIGN LC_Action = "Add".
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      RUN AddDetail.
      RUN OpenQuery.
      RUN UpdateHeader.
   END.
   RUN UpdateButtons.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN RestoreDetail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   DEF VAR LI_DocSeq   AS INT NO-UNDO.
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want to Delete Selected Detail?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm Action"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:   
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GLDOCDET THEN DO:
         MESSAGE "G/L Detail Locked by Another User" SKIP
                 "Please, Try Later."
            VIEW-AS ALERT-BOX INFORMATION.
         FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_WORK   = GLDOCDET.Doc_Seq
             LI_DocSeq = LI_Work.
      IF GLDOCDET.LC_Amount > 0 THEN
         ASSIGN GLDOCHDR.LC_Credit = GLDOCHDR.LC_Credit - GLDOCDET.LC_Amount.
      ELSE
         ASSIGN GLDOCHDR.LC_Debit  = GLDOCHDR.LC_Debit  + GLDOCDET.LC_Amount.
         
      DELETE GLDOCDET.
      IF LI_WORK < GLDOCHDR.Nbr_Details THEN DO:
         ASSIGN LI_WORK = 0.
         FOR EACH MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
                                AND MAIN-BUFFER.Station_No  = GLDOCHDR.Station_No
                                AND MAIN-BUFFER.Doc_No      = GLDOCHDR.Doc_No
                              EXCLUSIVE-LOCK:
             ASSIGN LI_WORK             = LI_WORK + 1
                    MAIN-BUFFER.Doc_Seq = LI_WORK.
         END.
      END.
      ASSIGN GLDOCHDR.Nbr_Details = GLDOCHDR.Nbr_Details - 1
             LI_Work = (IF LI_DocSeq >= GLDOCHDR.Nbr_Details 
                           THEN GLDOCHDR.Nbr_Details
                           ELSE LI_DocSeq).
      FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                      AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                      AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                      AND GLDOCDET.Doc_Seq     = LI_Work NO-LOCK NO-ERROR.
      IF AVAILABLE GLDOCDET THEN
         MAIN-REC = RECID(GLDOCDET).
      ELSE
         MAIN-REC = ?.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
 DO WITH FRAME MAIN-FRAME:
    IF GldocHdr.Link_refer = "" THEN DO:
       RUN GetLNLShares .
       IF RETURN-VALUE <> "" THEN
          RETURN NO-APPLY .
    END.

   FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GLDOCDET THEN DO:
      MESSAGE "G/L Detail Locked by Another User" SKIP
              "Please, Try Later."
         VIEW-AS ALERT-BOX INFORMATION.
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
      RETURN NO-APPLY.
   END.

   ASSIGN LC_Action            = "Edit"
          Bn_Post_it:VISIBLE   = no
          Bn_Reverse:VISIBLE   = no
          Bn_Duplicate:VISIBLE = no
          Bn_MakeVoid:VISIBLE  = no
          B_MoveDown:VISIBLE   = no
          B_MoveUp:VISIBLE     = no
          B_Add:SENSITIVE      = no
          B_Delete:SENSITIVE   = no
          B_Edit:SENSITIVE     = no
          B_Reports:SENSITIVE  = no
          B_Done:SENSITIVE     = no
          Bn_Save:VISIBLE      = yes 
          B_Cancel:VISIBLE     = yes 
          Bn_Save:SENSITIVE    = no
          B_Cancel:SENSITIVE   = yes 
          MAIN-BRW:SENSITIVE   = no
          GLDOCHDR.Doc_Source:SENSITIVE = no
          GLDOCHDR.Link_Refer:SENSITIVE = no
          GLDOCHDR.Link_Type:SENSITIVE  = no
          GLDOCHDR.Doc_Desc:SENSITIVE   = no
          XL_Third_Party = GLDOCDET.Third_Party
          XI_PIN         = GLDOCDET.PIN 
          XI_PIN_Seq     = GLDOCDET.PIN_Seq 
          XC_GL_NO       = GLDOCDET.GL_No 
          XC_Libelle     = GLDOCDET.Doc_Libelle 
          XC_OrgCur      = GLDOCDET.Org_Cur 
          XD_OC_Amount   = GLDOCDET.OC_Amount 
          XC_Cur_Code    = GLDOCDET.Cur_Code 
          XD_FC_Amount   = GLDOCDET.FC_Amount 
          XD_LC_Amount   = GLDOCDET.LC_Amount 
          XD_CC_Amount   = GLDOCDET.CC_Amount 
          XC_Formula_ID  = GLDOCDET.Formula_ID
          GLDOCDET.GL_No:FORMAT = "X(11)".

   /* Update Display Document Balance */
   IF GLDOCDET.LC_Amount > 0
      THEN Assign LD_LCCR = LD_LCCR - GLDOCDET.LC_Amount.
      ELSE Assign LD_LCDB = LD_LCDB + GLDOCDET.LC_Amount.
   ASSIGN LD_Diff = LD_LCCR - LD_LCDB.
   IF LD_Diff = 0.00 THEN
      ASSIGN LC_DiffHdr         = "Balanced"
             LC_DiffHdr:FGCOLOR = 9
             LD_Diff:VISIBLE    = no.
   ELSE
      ASSIGN LD_Diff:FGCOLOR    = (IF LD_Diff < 0 THEN 9 ELSE 12)
             LD_Diff:LABEL      = (IF LD_Diff < 0 THEN "DR" ELSE "CR")
             LD_Diff            = (IF LD_Diff < 0 THEN - LD_Diff ELSE LD_Diff)
             LC_DiffHdr         = "Unbalanced"
             LC_DiffHdr:FGCOLOR = 12
             LD_Diff:VISIBLE    = yes.   
   DISPLAY LD_LCDB
           LD_LCCR
           LD_Diff            WHEN LD_Diff <> 0
           LC_DiffHdr.

   /* Enable Data Items */
   ENABLE {&LIST-3}.
   ASSIGN LL_Debit:SENSITIVE = no.
   ASSIGN LL_NOT_ON_FIELD = yes.
   APPLY "VALUE-CHANGED" TO GLDOCDET.Third_Party.
   ASSIGN LL_NOT_ON_FIELD = no.
   IF GLDOCDET.GL_No = "" THEN
      APPLY "ENTRY" TO GLDOCDET.Third_Party.
   ELSE
      APPLY "ENTRY" TO GLDOCDET.Doc_Libelle.
 END.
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


&Scoped-define SELF-NAME B_MoveDown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_MoveDown MAIN-WIN
ON CHOOSE OF B_MoveDown IN FRAME MAIN-FRAME /* Move Down */
DO:
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GLDOCDET THEN DO:
         MESSAGE "Current Detail is Locked for Now!"
            VIEW-AS ALERT-BOX WARNING.
         FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
         UNDO, LEAVE.
      END.
      ASSIGN LI_Work          = GLDOCDET.Doc_Seq
             GLDOCDET.Doc_Seq = 999.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
                         AND MAIN-BUFFER.Station_No  = GLDOCHDR.Station_No
                         AND MAIN-BUFFER.Doc_No      = GLDOCHDR.Doc_No
                         AND MAIN-BUFFER.Doc_Seq     = (LI_Work + 1)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Next Detail is Locked for Now!"
            VIEW-AS ALERT-BOX WARNING.
         FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
         UNDO, LEAVE.
      END.
      ASSIGN MAIN-BUFFER.Doc_Seq = LI_Work
             GLDOCDET.Doc_Seq    = LI_Work + 1.
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
                         AND MAIN-BUFFER.Station_No  = GLDOCHDR.Station_No
                         AND MAIN-BUFFER.Doc_No      = GLDOCHDR.Doc_No
                         AND MAIN-BUFFER.Doc_Seq     = LI_Work
                          NO-LOCK NO-ERROR.
      RUN OpenQuery.
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_MoveUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_MoveUp MAIN-WIN
ON CHOOSE OF B_MoveUp IN FRAME MAIN-FRAME /* Move Up */
DO:
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GLDOCDET THEN DO:
         MESSAGE "Current Detail is Locked for Now!"
            VIEW-AS ALERT-BOX WARNING.
         FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
         UNDO, LEAVE.
      END.
      ASSIGN LI_Work          = GLDOCDET.Doc_Seq
             GLDOCDET.Doc_Seq = 999.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
                         AND MAIN-BUFFER.Station_No  = GLDOCHDR.Station_No
                         AND MAIN-BUFFER.Doc_No      = GLDOCHDR.Doc_No
                         AND MAIN-BUFFER.Doc_Seq     = (LI_Work - 1)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Previous Detail is Locked for Now!"
            VIEW-AS ALERT-BOX WARNING.
         FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
         UNDO, LEAVE.
      END.
      ASSIGN MAIN-BUFFER.Doc_Seq = LI_Work
             GLDOCDET.Doc_Seq    = LI_Work - 1.
      FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
                         AND MAIN-BUFFER.Station_No  = GLDOCHDR.Station_No
                         AND MAIN-BUFFER.Doc_No      = GLDOCHDR.Doc_No
                         AND MAIN-BUFFER.Doc_Seq     = LI_Work
                          NO-LOCK NO-ERROR.
      RUN OpenQuery.
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Print */
DO:
  IF GC_CoDir = "NISR" THEN 
     RUN GENERATE.
  ELSE DO:
     RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
     ASSIGN MAIN-WIN:VISIBLE = no.   
     RUN util\ViewFilD.w (LC_WORK).
     ASSIGN MAIN-WIN:VISIBLE = yes
            CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  END.          
  APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Doc_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Doc_Date MAIN-WIN
ON LEAVE OF GLDOCHDR.Doc_Date IN FRAME MAIN-FRAME /* Dated */
DO:
   ASSIGN {&SELF-NAME}.
   IF LD_OrgDocDate = {&SELF-NAME} THEN RETURN.
   IF {&SELF-NAME} < LD_MinDate OR
      {&SELF-NAME} > LD_MaxDate THEN DO:
      MESSAGE "Acceptable Date Range:" SKIP(1)
              "From: " + STRING(LD_MinDate,"99/99/9999") SKIP
              "    To: " + STRING(LD_MaxDate,"99/99/9999")
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN {&SELF-NAME} = LD_OrgDocDate.
      DISPLAY {&SELF-NAME}
         WITH FRAME {&FRAME-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_WORK  = (IF LL_CurrentYear THEN SYSENV.Current_Periods
                                        ELSE SYSENV.PrvYr_Periods)
          LI_Work  = MONTH({&SELF-NAME}).
   IF SUBSTR(LC_Work,LI_Work,1) = "X" THEN DO:
      MESSAGE "The Month of " + ENTRY(LI_Work, {incl\Months.i}) + "/" + LC_Fiscal SKIP(1)
              "is Already CLOSED - So, you may not Create Document" SKIP
              "in this Month's Period"
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN {&SELF-NAME} = LD_OrgDocDate.
      DISPLAY {&SELF-NAME}
         WITH FRAME {&FRAME-NAME}.
      RETURN NO-APPLY.
   END.
   
   RUN ChangeDetailsDate.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN {&SELF-NAME} = LD_OrgDocDate.
      DISPLAY {&SELF-NAME}
         WITH FRAME {&FRAME-NAME}.
      RETURN NO-APPLY.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Doc_Desc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Doc_Desc MAIN-WIN
ON LEAVE OF GLDOCHDR.Doc_Desc IN FRAME MAIN-FRAME /* Description */
DO:
   IF P_Action = "View" THEN RETURN.
   IF LENGTH({&SELF-NAME}:SCREEN-VALUE) > {&MAX-CHAR-SIZE} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-CHAR-SIZE},">>,>>9")) +
                  " Characters. Please Split your" SKIP
              "Entry to more than one Record"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME}:NUM-LINES > {&MAX-NBR-LINES} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-NBR-LINES},">>,>>9")) +
                  " Lines. Please Split your" SKIP
              "Entry to more than one Record"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}
          GLDOCHDR.User_No = GI_UserNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.Doc_Libelle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Doc_Libelle MAIN-WIN
ON HELP OF GLDOCDET.Doc_Libelle IN FRAME MAIN-FRAME /* Libelle */
DO:
  {incl\FldHelp.i "help\DocDesc.w(False, GLDOCDET.Fiscal_Year, GLDOCDET.Station_No,GLDOCDET.Doc_No, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Doc_Libelle MAIN-WIN
ON LEAVE OF GLDOCDET.Doc_Libelle IN FRAME MAIN-FRAME /* Libelle */
DO:
   ASSIGN {&SELF-NAME}
         LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
  {incl\IFHelpGo.i}  
  IF GLDOCDET.Doc_Libelle = "" AND
     (LH_WidgetHandle:NAME = "B_Cancel" OR
      LH_WidgetHandle:NAME = "PIN"      OR
      LH_WidgetHandle:NAME = "PIN_Seq"  OR
      LH_WidgetHandle:NAME = "GL_No"    OR
      LH_WidgetHandle:NAME = "Third_Party") THEN RETURN.
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Doc_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Doc_Source MAIN-WIN
ON HELP OF GLDOCHDR.Doc_Source IN FRAME MAIN-FRAME /* Source */
DO:
   {incl\FldHelp.i "help\GLDocSrc.w(False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Doc_Source MAIN-WIN
ON LEAVE OF GLDOCHDR.Doc_Source IN FRAME MAIN-FRAME /* Source */
DO:
   FIND GLDOCSRC WHERE GLDOCSRC.Doc_Source = GLDOCHDR.Doc_Source:SCREEN-VALUE
                    NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCSRC THEN DO:
      APPLY "HELP" TO SELF.
   END.
   ASSIGN LC_Source  = (IF GC_LANGUAGE = "0" 
                           THEN GLDOCSRC.Eng_Name
                           ELSE (IF GC_LANGUAGE = "1" 
                                    THEN GLDOCSRC.Frn_Name
                                    ELSE GLDOCSRC.Arb_Name) ).
   DISPLAY LC_Source
      WITH FRAME MAIN-FRAME.
   IF GLDOCSRC.Protected THEN DO:
      MESSAGE "You cannot Manually Create Such a Document!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN GLDOCHDR.Doc_Source
          LL_UserRates = GLDOCSRC.Change_Rates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.Formula_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Formula_ID MAIN-WIN
ON HELP OF GLDOCDET.Formula_ID IN FRAME MAIN-FRAME /* Formula */
DO:
  {incl\FldHelp.i "help\Formula.w(False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Formula_ID MAIN-WIN
ON LEAVE OF GLDOCDET.Formula_ID IN FRAME MAIN-FRAME /* Formula */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\IFHelpGo.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.GL_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.GL_No MAIN-WIN
ON HELP OF GLDOCDET.GL_No IN FRAME MAIN-FRAME /* G/L No */
DO:
  IF substr(GLDOCDET.GL_NO:SCREEN-VALUE,1,1) >= "A" AND
     substr(GLDOCDET.GL_NO:SCREEN-VALUE,1,1) <= "Z" THEN DO:
     {incl\FldHelp.i "help\Chart-dc.w(False, GLDOCDET.GL_NO:SCREEN-VALUE, INPUT-OUTPUT LC_RETURN)"}
  END.
  ELSE DO:
     {incl\FldHelp2.i "help\Chart-d.w(False, INPUT-OUTPUT LC_RETURN)"}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.GL_No MAIN-WIN
ON LEAVE OF GLDOCDET.GL_No IN FRAME MAIN-FRAME /* G/L No */
DO:
  DEF VAR LC_GLNO AS CHAR NO-UNDO.
  Assign LC_GLNO = GLDOCDET.GL_NO:SCREEN-VALUE
         LC_GLNO = REPLACE(LC_GLNO, "-", "")
         LC_GLNO = REPLACE(LC_GLNO, ".", "")
         GLDOCDET.GL_NO = LC_GLNO
         LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
  {incl\IFHelpGo.i}  
  IF LH_WidgetHandle:NAME = "B_Cancel" OR
     LH_WidgetHandle:NAME = "Third_Party" THEN RETURN.

  IF CAPS(SUBSTR(LC_GLNO,1,1)) >= "A" AND
     CAPS(SUBSTR(LC_GLNO,1,1)) <= "Z" THEN DO:
     FIND CHART WHERE CHART.GL_CODE BEGINS LC_GLNO NO-LOCK NO-ERROR.
     IF AVAILABLE CHART AND 
        NOT AMBIGUOUS CHART THEN DO:
        Assign GLDOCDET.GL_NO = CHART.GL_NO.
     END.
     ELSE DO:
        APPLY "HELP" TO self.
        RETURN NO-APPLY.
     END.
  END.
  RUN GL_NO_LEAVE.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  RUN CheckRegAcc.
  IF RETURN-VALUE = "Back-Dated" THEN DO:
      RETURN NO-APPLY.
      
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FCCredit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FCCredit MAIN-WIN
ON ENTRY OF LD_FCCredit IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Save:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FCCredit MAIN-WIN
ON LEAVE OF LD_FCCredit IN FRAME MAIN-FRAME
DO:
  DEF VAR LD_NewRate AS DEC NO-UNDO.
  ASSIGN LD_FCCredit.
  ASSIGN LI_work     = INTEGER(CY_LC_CODE).
  IF LD_FCCredit    <= 0 THEN RETURN NO-APPLY.
  ASSIGN LD_NewRate  = Round(LD_FCCredit * LD_Rate / GLDOCDET.OC_Amount, 4)
         LD_LCCredit = IF GLDOCDET.Org_Cur = CY_LC_Code 
                         THEN GLDOCDET.OC_Amount
                         ELSE Round(LD_FCCredit * LD_Rate, LI_ROUNDTO[LI_WORK])
         LD_OpRate  = Round(LD_LCCredit / LD_FCCredit, 4).
  IF GLDOCDET.Org_Cur <> CY_LC_Code 
     THEN DISPLAY LD_NewRate @ LD_OCRate
             WITH FRAME MAIN-FRAME.
  IF LC_FCCode <> CY_LC_Code THEN
     DISPLAY LD_LCCredit
             LD_OpRate
        WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FCDebit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FCDebit MAIN-WIN
ON ENTRY OF LD_FCDebit IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Save:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FCDebit MAIN-WIN
ON LEAVE OF LD_FCDebit IN FRAME MAIN-FRAME
DO:
  DEF VAR LD_NewRate AS DEC NO-UNDO.
  ASSIGN LD_FCDebit.
  IF LD_FCDebit <= 0 THEN RETURN NO-APPLY.
  ASSIGN LD_NewRate = Round(LD_FCDebit * LD_Rate / GLDOCDET.OC_Amount, 4)
         LI_work    = INTEGER(CY_LC_CODE)
         LD_LCDebit = IF GLDOCDET.Org_Cur = CY_LC_Code 
                         THEN GLDOCDET.OC_Amount
                         ELSE Round(LD_FCDebit * LD_Rate, LI_ROUNDTO[LI_WORK])
         LD_OpRate  = Round(LD_LCDebit / LD_FCDebit, 4).
  IF GLDOCDET.Org_Cur <> CY_LC_Code
     THEN DISPLAY LD_NewRate @ LD_OCRate
             WITH FRAME MAIN-FRAME.
  IF LC_FCCode <> CY_LC_Code THEN
     DISPLAY LD_LCDebit
             LD_OpRate
        WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_LCCredit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LCCredit MAIN-WIN
ON ENTRY OF LD_LCCredit IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Save:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LCCredit MAIN-WIN
ON LEAVE OF LD_LCCredit IN FRAME MAIN-FRAME
DO:
  DEF VAR LD_NewRate AS DEC NO-UNDO.
  ASSIGN LD_LCCredit.
  IF LD_LCCredit <= 0 THEN RETURN NO-APPLY.
  ASSIGN LD_NewRate = Round(LD_LCCredit / GLDOCDET.OC_Amount, 4)
         LD_OpRate  = Round(LD_LCCredit / LD_FCCredit, 4).
  DISPLAY LD_NewRate @ LD_OCRate
          LD_OpRate  
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_LCDebit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LCDebit MAIN-WIN
ON ENTRY OF LD_LCDebit IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Save:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_LCDebit MAIN-WIN
ON LEAVE OF LD_LCDebit IN FRAME MAIN-FRAME
DO:
  DEF VAR LD_NewRate AS DEC NO-UNDO.
  ASSIGN LD_LCDebit.
  IF LD_LCDebit <= 0 THEN RETURN NO-APPLY.
  ASSIGN LD_NewRate = Round(LD_LCDebit / GLDOCDET.OC_Amount, 4)
         LD_OpRate  = Round(LD_LCDebit / LD_FCDebit, 4).
  DISPLAY LD_NewRate @ LD_OCRate
          LD_OpRate  
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Link_Refer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Link_Refer MAIN-WIN
ON ENTRY OF GLDOCHDR.Link_Refer IN FRAME MAIN-FRAME /* Refer */
DO:
    APPLY "Help" TO SELF .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Link_Refer MAIN-WIN
ON HELP OF GLDOCHDR.Link_Refer IN FRAME MAIN-FRAME /* Refer */
DO:
  RUN GetLNLShares .
  IF RETURN-VALUE <> "" THEN
     RETURN NO-APPLY .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Link_Refer MAIN-WIN
ON LEAVE OF GLDOCHDR.Link_Refer IN FRAME MAIN-FRAME /* Refer */
DO:
   ASSIGN {&SELF-NAME}
          GLDOCHDR.User_No = GI_UserNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCHDR.Link_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCHDR.Link_Type MAIN-WIN
ON LEAVE OF GLDOCHDR.Link_Type IN FRAME MAIN-FRAME /* Link */
DO:
   ASSIGN {&SELF-NAME}
          GLDOCHDR.User_No = GI_UserNo.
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


&Scoped-define SELF-NAME LL_Debit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Debit MAIN-WIN
ON RETURN OF LL_Debit IN FRAME MAIN-FRAME
DO:
   ASSIGN LL_Debit.
   RUN Set_Debit_Credit.
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Debit MAIN-WIN
ON VALUE-CHANGED OF LL_Debit IN FRAME MAIN-FRAME
DO:
   ASSIGN LL_Debit.
   RUN Set_Debit_Credit.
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
ON VALUE-CHANGED OF LL_PrvClosed IN FRAME MAIN-FRAME /* Previous Closed */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO: 
   ASSIGN LC_Action = "View".
   RUN UpdateButtons.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE GLDOCDET THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN MAIN-REC = RECID(GLDOCDET)
             B_Reports:SENSITIVE  = yes
             B_MoveDown:SENSITIVE = (GLDOCDET.Doc_Seq < GLDOCHDR.Nbr_Details)
             B_MoveUp:SENSITIVE   = (GLDOCDET.Doc_Seq > 1)
             B_MoveDown:VISIBLE   = B_Edit:SENSITIVE
             B_MoveUp:VISIBLE     = B_Edit:SENSITIVE.
      RUN SetFrame.
   END.
   ELSE DO:
      HIDE   GLDOCDET.Doc_Seq     GLDOCHDR.Nbr_Details GLDOCDET.Third_Party  
             GLDOCDET.GL_No       LC_GlName
             GLDOCDET.PIN         GLDOCDET.PIN_Seq     LC_AcName
             GLDOCDET.Doc_Libelle 
             GLDOCDET.Formula_ID  GLDOCDET.Anl_Status 
             GLDOCDET.Org_Cur     GLDOCDET.OC_Amount
             LC_DiffHdr           LD_Diff
             LC_FCDesc            LC_LCDesc            LC_OCAmtHdr
             LC_OCDesc            LC_OCRateHdr         
             LD_FCCredit LD_FCDebit LD_LCCredit LD_LCDebit 
             LD_OCRate LD_OPRate LD_Rate LL_Debit.

      ASSIGN B_Edit:SENSITIVE     = no
             B_Delete:SENSITIVE   = no
             B_Reports:SENSITIVE  = no
             Bn_Post_it:SENSITIVE = no
             Bn_Reverse:SENSITIVE = no
             B_MoveDown:VISIBLE   = no 
             B_MoveUp:VISIBLE     = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AddDetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AddDetail MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AddDetail /* Add Detail */
DO:
   IF B_Add:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_CreateDuplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_CreateDuplicate MAIN-WIN
ON CHOOSE OF MENU-ITEM m_CreateDuplicate /* Create Duplicate */
DO:
   IF Bn_Duplicate:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO Bn_Duplicate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteDetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteDetail MAIN-WIN
ON CHOOSE OF MENU-ITEM m_DeleteDetail /* Delete Detail */
DO:
   IF B_Delete:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditDetail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditDetail MAIN-WIN
ON CHOOSE OF MENU-ITEM m_EditDetail /* Edit Detail */
DO:
   IF B_Edit:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ExitProgram
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ExitProgram MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ExitProgram /* Exit Program */
DO:
   IF B_Done:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_MakeVoid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_MakeVoid MAIN-WIN
ON CHOOSE OF MENU-ITEM m_MakeVoid /* Make Void */
DO:
   IF Bn_MakeVoid:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO Bn_MakeVoid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_MoveDown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_MoveDown MAIN-WIN
ON CHOOSE OF MENU-ITEM m_MoveDown /* Move Down */
DO:
   IF B_MoveDown:VISIBLE IN FRAME MAIN-FRAME AND
      B_MoveDown:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_MoveDown.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_MoveUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_MoveUp MAIN-WIN
ON CHOOSE OF MENU-ITEM m_MoveUp /* Move Up */
DO:
   IF B_MoveUp:VISIBLE IN FRAME MAIN-FRAME AND
      B_MoveUp:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_MoveUp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PostDocument
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PostDocument MAIN-WIN
ON CHOOSE OF MENU-ITEM m_PostDocument /* Post Document */
DO:
   IF Bn_Post_it:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO Bn_Post_it.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintDocument
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintDocument MAIN-WIN
ON CHOOSE OF MENU-ITEM m_PrintDocument /* Print Document */
DO:
   IF B_Reports:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO B_Reports.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ReverseDocument
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ReverseDocument MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ReverseDocument /* Reverse Document */
DO:
   IF Bn_Reverse:SENSITIVE IN FRAME MAIN-FRAME THEN 
      APPLY "CHOOSE" TO Bn_Reverse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.OC_Amount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.OC_Amount MAIN-WIN
ON ENTRY OF GLDOCDET.OC_Amount IN FRAME MAIN-FRAME /* OC Amount */
DO:
   ASSIGN GLDOCDET.Org_Cur.
   IF LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)] = "" THEN DO:
      APPLY "ENTRY" TO GLDOCDET.Org_Cur.
      RETURN NO-APPLY.
   END.
   RUN ORG_CUR_LEAVE.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "ENTRY" TO GLDOCDET.Org_Cur.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.OC_Amount MAIN-WIN
ON LEAVE OF GLDOCDET.OC_Amount IN FRAME MAIN-FRAME /* OC Amount */
DO:
   Assign GLDOCDET.OC_Amount
         LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
  {incl\IFHelpGo.i}  
  IF GLDOCDET.OC_Amount <= 0 AND
     (LH_WidgetHandle:NAME = "B_Cancel" OR
      LH_WidgetHandle:NAME = "PIN"      OR
      LH_WidgetHandle:NAME = "PIN_Seq"  OR
      LH_WidgetHandle:NAME = "GL_No"    OR
      LH_WidgetHandle:NAME = "Org_Cur"  OR
      LH_WidgetHandle:NAME = "Third_Party") THEN RETURN.
   assign LI_Work = INTEGER(gldocdet.org_cur)                                     
          GLDOCDET.OC_Amount = ROUND(GLDOCDET.OC_Amount, LI_ROUNDTO[LI_WORK]).
   display gldocdet.OC_Amount with frame main-frame.      
   IF GLDOCDET.OC_Amount <= 0 THEN
      {incl\MsgRNA.i "GL0401"}
   RUN Set_Debit_Credit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.Org_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Org_Cur MAIN-WIN
ON HELP OF GLDOCDET.Org_Cur IN FRAME MAIN-FRAME
DO:
  {incl\FldHelp.i "help\Cur_Code.w(False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Org_Cur MAIN-WIN
ON LEAVE OF GLDOCDET.Org_Cur IN FRAME MAIN-FRAME
DO:
   ASSIGN GLDOCDET.Org_Cur 
          LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
   {incl\IFHelpGo.i}  
   IF LH_WidgetHandle:NAME = "B_Cancel"    OR
      LH_WidgetHandle:NAME = "PIN"         OR
      LH_WidgetHandle:NAME = "PIN_Seq"     OR
      LH_WidgetHandle:NAME = "GL_NO"       OR
      LH_WidgetHandle:NAME = "Doc_Libelle" OR
      LH_WidgetHandle:NAME = "Third_Party" THEN RETURN.
   RUN ORG_CUR_LEAVE.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LL_Debit:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.PIN MAIN-WIN
ON HELP OF GLDOCDET.PIN IN FRAME MAIN-FRAME /* PIN A/c */
DO:
  LC_WORK = "".
  {incl\FldHelp.i "help\Persons.w(False, LC_WORK, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.PIN MAIN-WIN
ON LEAVE OF GLDOCDET.PIN IN FRAME MAIN-FRAME /* PIN A/c */
DO:
  Assign GLDOCDET.PIN
         LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
  {incl\IFHelpGo.i}  
  IF GLDOCDET.PIN = 0 AND
     (LH_WidgetHandle:NAME = "B_Cancel" OR
      LH_WidgetHandle:NAME = "Third_Party") THEN RETURN.

  FIND PERSONS WHERE PERSONS.PIN = GLDOCDET.PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN 
     {incl\MsgRNA.i "AC0101"}
  Assign LC_AcName = {incl\FullName.i} + " - ".
  DISPLAY LC_AcNAME
     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GLDOCDET.PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.PIN_Seq MAIN-WIN
ON HELP OF GLDOCDET.PIN_Seq IN FRAME MAIN-FRAME /* A/c No */
DO:
  {incl\FldHelp.i "help\PIN_Seq.w(GLDOCDET.PIN, False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.PIN_Seq MAIN-WIN
ON LEAVE OF GLDOCDET.PIN_Seq IN FRAME MAIN-FRAME /* A/c No */
DO:
  ASSIGN GLDOCDET.PIN
         GLDOCDET.PIN_Seq
         LH_WidgetHandle = LAST-EVENT:WIDGET-ENTER.
  {incl\IFHelpGo.i}  
  IF GLDOCDET.PIN_Seq = 0 AND
     (LH_WidgetHandle:NAME = "B_Cancel" OR
      LH_WidgetHandle:NAME = "PIN"      OR
      LH_WidgetHandle:NAME = "Third_Party") THEN RETURN.
     
  IF NOT AVAILABLE PERSONS OR GLDOCDET.PIN = 0 THEN DO:
     APPLY "ENTRY" TO GLDOCDET.PIN.
     RETURN NO-APPLY.
  END.

  RUN PIN_SEQ_LEAVE.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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


&Scoped-define SELF-NAME GLDOCDET.Third_Party
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GLDOCDET.Third_Party MAIN-WIN
ON VALUE-CHANGED OF GLDOCDET.Third_Party IN FRAME MAIN-FRAME /* 3rd Party */
DO:
  ASSIGN GLDOCDET.Third_Party.
  IF GLDOCDET.Third_Party THEN DO WITH FRAME MAIN-FRAME:
     VIEW   GLDOCDET.PIN  GLDOCDET.PIN_Seq LC_AcName.
     ASSIGN GLDOCDET.PIN:SENSITIVE     = yes
            GLDOCDET.PIN_Seq:SENSITIVE = yes
            GLDOCDET.GL_NO:SENSITIVE   = no.
     DISPLAY GLDOCDET.PIN GLDOCDET.PIN_SEQ.
     HIDE GLDOCDET.Formula_ID.
  END. 
  ELSE DO WITH FRAME MAIN-FRAME:
     IF NOT LL_NOT_ON_FIELD THEN 
        ASSIGN GLDOCDET.PIN             = 0
               GLDOCDET.PIN_Seq         = 0
               GLDOCDET.GL_NO:SENSITIVE = yes
               GLDOCDET.GL_NO           = ""
               LC_GLName = ""
               GLDOCDET.GL_NO:SCREEN-VALUE = ""
               LC_GLName:SCREEN-VALUE   = ""
               LC_AcName                = ""
               LC_AcName:SCREEN-VALUE   = "".
     ASSIGN GLDOCDET.GL_NO:SENSITIVE = yes. 
     HIDE   GLDOCDET.PIN GLDOCDET.PIN_Seq LC_AcName.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
/* Read SYSENV and set CY_?C_Code & CY_?C_Short variables */
ASSIGN LC_Fiscal      = STRING(YEAR(GLDOCHDR.Doc_Date),"9999")
       LD_OrgDocDate  = GLDOCHDR.Doc_Date
       LC_LocalCur    = SYSENV.Base_Cur
       LL_PrvClosed   = SYSENV.Prev_Year_Closed
       LI_RetainYrs   = SYSENV.Retain_Years
       MAIN-WIN:TITLE = "Accounting Document"
       MAIN-BRW:NUM-LOCKED-COLUMNS = 7
       MAIN-REC       = ?
       LC_CurCodes    = ""
       LC_Work        = "".
RUN lib\GetParam.p ("_SYSTEM.INI", "GV-CYRATE-DIF", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN 
    ASSIGN LD_CYDeviation = 0.
 ELSE
    ASSIGN LD_CYDeviation = DECIMAL(LC_Work).

FOR EACH CURRENCY NO-LOCK:
    ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
           LI_RoundTo[LI_Work]   = CURRENCY.Nbr_Dec
           LC_CurCodes [LI_WORK] = CURRENCY.Cur_Short.
END.

RUN lib\CanDoIt.p ("GLDOCHDR", "BACK-DATED", OUTPUT LL_BackDated).
RUN lib\CanDoIt.p ("GLDOCHDR", "EDIT_DATE", OUTPUT LL_CanEditDate).
ASSIGN LL_CanEditDate = (GL_Develop OR LL_CanEditDate).

FIND Codes WHERE Codes.Tbl_Name = "_GL-Transitory"
             AND codes.CODE = "Reg-Acc-Prod" NO-LOCK NO-ERROR.
IF AVAIL Codes THEN DO:
    ASSIGN LC_RegGlNo = Codes.Eng_Short.
END.
ELSE DO:
    ASSIGN LC_RegGlNo = "".
END.

RUN lib\SysParam.p ("_SYSTEM.INI", "_BACK-DATED-STNO", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN 
    LI_BackDatedStno = 0.
 ELSE
    ASSIGN LI_BackDatedStno = INTEGER(LC_Work).
RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
ELSE LL_LNLCFLow = (LC_Work = "yes").


IF GldocHdr.Doc_source = "94" AND LL_LNLCFLow THEN DO:
   ASSIGN GldocHdr.Link_Refer:TOOLTIP = "Press F1 to enter the Per% Share of Life/Non Life..." 
          GldocHdr.Link_Refer:LABEL = "L/NL%"
          GldocHdr.Link_Refer:READ-ONLY = TRUE .
END.
ELSE 
   ASSIGN GldocHdr.Link_Refer:TOOLTIP = "" 
          GldocHdr.Link_Refer:LABEL = "Refer".

{incl\TM-MainX.i}

{incl\TM-IPLbX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddDetail MAIN-WIN 
PROCEDURE AddDetail :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CREATE GLDOCDET.
   ASSIGN GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
          GLDOCDET.Doc_Seq     = GLDOCHDR.Nbr_Details + 1
          GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = ""
          GLDOCDET.Org_Cur     = "01"
          GLDOCDET.OC_Amount   = 0.00
          GLDOCDET.CC_Amount   = 0.00
          GLDOCDET.Cur_Code    = "01"
          GLDOCDET.Doc_Libelle = ""
          GLDOCDET.FC_Amount   = 0.00
          GLDOCDET.LC_Amount   = 0.00
          GLDOCDET.Formula_ID  = ""
          GLDOCDET.Anl_Status  = "0"
          MAIN-REC             = RECID(GLDOCDET)
          GLDOCHDR.Nbr_Details = GLDOCHDR.Nbr_Details + 1.
   DISPLAY GLDOCHDR.Nbr_Details.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeDetailsDate MAIN-WIN 
PROCEDURE ChangeDetailsDate :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
FIND FIRST B-GLDOCDET WHERE B-GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                        AND B-GLDOCDET.Station_No  = GLDOCHDR.Station_No
                        AND B-GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                         NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-GLDOCDET THEN RETURN "".
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FOR EACH B-GLDOCDET WHERE B-GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                         AND B-GLDOCDET.Station_No  = GLDOCHDR.Station_No
                         AND B-GLDOCDET.Doc_No      = GLDOCHDR.Doc_No:
       ASSIGN B-GLDOCDET.Doc_Date = GLDOCHDR.Doc_Date.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRegAcc MAIN-WIN 
PROCEDURE CheckRegAcc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF GLDOCDET.GL_NO = LC_RegGlNo THEN DO:
    IF GLDOCHDR.Station_No = LI_BackDatedStno THEN DO:
        MESSAGE "            A T T E N T I O N: " GC_UserID   SKIP(1)
                "Using G/L No: " string(GLDOCDET.GL_NO, "99-999-99.9") " is  F O R B I D D E N" SKIP(1)
                "          with Back-Dated Documents, " SKIP (1)
                "since it's used by the system for Monthly Production" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Back-Dated".
    END.
    ELSE DO:
        MESSAGE "            A T T E N T I O N: " GC_UserID   SKIP(1)
                "Using this Ledger No: " string(GLDOCDET.GL_NO, "99-999-99.9") " is very DANGEROUS," SKIP(1)
                "since it's used by the system for Monthly Production" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DuplicateDocument MAIN-WIN 
PROCEDURE DuplicateDocument :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR NEW-RECID   AS RECID NO-UNDO.
DEF VAR LC_NewDocNo AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   {incl\Question.i "QS0102" LL_Work}
   IF NOT LL_Work THEN RETURN "".
   
   ASSIGN LC_WORK = "Duplicating Doc# " + {&MAIN-LOG} + ", Please wait...".
   /* RELEASE Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID NO-LOCK NO-ERROR.
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN acc\gl\Doc-Dupl.p (HDR-RECID, OUTPUT NEW-RECID).
   LC_Work = RETURN-VALUE.
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).

   IF LC_Work = "ERROR" THEN RETURN "ERROR".
   ASSIGN LC_WORK = {&MAIN-LOG}.
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = NEW-RECID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "Could not find Created Duplicate of Document: " + LC_Work SKIP
              "Please Inform System Administrator" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_NewDocNo = {&MAIN-LOG}.
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   ASSIGN LC_WORK = {&MAIN-LOG}.
   MESSAGE "New Document# " + LC_NewDocNo + " was Created as Duplicate" SKIP
           " of Document# " + LC_Work SKIP
      VIEW-AS ALERT-BOX INFORMATION.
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
  DISPLAY LL_Protected LC_Source LL_CurrentYear LL_PrevYear LL_PrvClosed LD_LCDB 
          LD_LCCR LC_ACName LC_GLName LC_OCAmtHdr LC_OCRateHdr LL_Debit 
          LC_OCDesc LC_FCDesc LC_DiffHdr LD_Diff 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GLDOCDET THEN 
    DISPLAY GLDOCDET.Third_Party GLDOCDET.PIN GLDOCDET.PIN_Seq GLDOCDET.GL_No 
          GLDOCDET.Doc_Seq GLDOCDET.Doc_Libelle GLDOCDET.Org_Cur 
          GLDOCDET.OC_Amount GLDOCDET.Formula_ID GLDOCDET.Anl_Status 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GLDOCHDR THEN 
    DISPLAY GLDOCHDR.Station_No GLDOCHDR.Doc_No GLDOCHDR.Doc_Date 
          GLDOCHDR.Balanced GLDOCHDR.Posted GLDOCHDR.Reversed 
          GLDOCHDR.Doc_Source GLDOCHDR.Link_Type GLDOCHDR.User_No 
          GLDOCHDR.Doc_Desc GLDOCHDR.Link_Refer GLDOCHDR.Nbr_Details 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Edit B_Delete B_Reports B_HELP B_Done GLDOCHDR.Balanced 
         GLDOCHDR.Posted GLDOCHDR.Reversed LL_Protected LL_CurrentYear 
         GLDOCHDR.Link_Type GLDOCHDR.Doc_Desc LL_PrevYear GLDOCHDR.Link_Refer 
         LL_PrvClosed MAIN-BRW B_MoveUp B_MoveDown 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  FRAME MAIN-FRAME:SENSITIVE = NO.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate MAIN-WIN 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE REP_NAME     "documents"
&SCOPED-DEFINE REP_DESC     "Document details"
&SCOPED-DEFINE REP_TABLE    GLDOCDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:   
   
    ASSIGN
        LC_RepLib          = GETPROGRAM({&REP_LIB}, GL_DEVELOP)
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
       
    ASSIGN
        LC_FilterType = "O"     
        LC_Filter = 'GLDOCHDR.Fiscal_Year = "' + GLDOCHDR.Fiscal_Year + '"' +
                    ' AND GLDOCHDR.Station_No = ' + STRING(GLDOCHDR.Station_No,">>9") +
                    ' AND GLDOCHDR.Doc_No = ' +  STRING(GLDOCHDR.Doc_No,">>>>>>>>9").
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
       
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
    
    END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCurDesc MAIN-WIN 
PROCEDURE GetCurDesc :
/* -----------------------------------------------------------
     Purpose:  Get Currencies Descriptions & Rates
-------------------------------------------------------------*/
DEF VAR LC_CURList AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
  ASSIGN LC_FCDesc = LC_CurCodes[INTEGER(LC_FCCode)].
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, LC_FCCode, OUTPUT LD_Rate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

  ASSIGN LC_OCDesc = LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)].
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, GLDOCDET.Org_Cur, OUTPUT LD_OCRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  
  RUN lib\GetCYRat.p(GLDOCDET.Doc_Date, CY_CC_Code,       OUTPUT LD_CCRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

  ASSIGN LC_LCDesc = CY_LC_Short.

  IF LC_Action <> "View" THEN DO:
     IF LC_FCCode = CY_LC_Code THEN DO:
        ASSIGN LD_LCCredit = 0
               LD_LCDebit  = 0.
        HIDE LD_LCCredit LD_LCDebit LC_LCDesc LD_OPRate LD_Rate.
     END.
     ELSE DO:
        VIEW LC_LCDesc LD_OPRate LD_Rate.
     END.     
  END. 
  ELSE DO:
     /*
     IF LC_FCCode = CY_LC_Code THEN
        HIDE LD_LCCredit LD_LCDebit LC_LCDesc 
             LD_OPRate LD_Rate.
     ELSE 
        VIEW LD_LCCredit LD_LCDebit LC_LCDesc 
             LD_OPRate LD_Rate.
     */
  END. 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDocSource MAIN-WIN 
PROCEDURE GetDocSource :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND GLDOCSRC WHERE GLDOCSRC.Doc_Source =  GLDOCHDR.Doc_Source 
                    NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCSRC THEN DO:
      ASSIGN LC_Source = (IF GC_LANGUAGE = "0" 
                             THEN GLDOCSRC.Eng_Name
                             ELSE (IF GC_LANGUAGE = "1" 
                                      THEN GLDOCSRC.Frn_Name
                                      ELSE GLDOCSRC.Arb_Name) ).
   END.
   ELSE DO:
      LC_Source =  "G/L Document Type " + GLDOCHDR.Doc_Source + " Not Found!".
      RETURN "ERROR".
   END.
   IF GLDOCSRC.Protected THEN PX_Action = "View".
   ASSIGN LL_UserRates = GLDOCSRC.Change_Rates
          LL_Reverse   = GLDOCSRC.Reversable
          LL_Duplicate = GLDOCSRC.Duplicate
          LL_AutoPost  = GLDOCSRC.Auto_Post
          LL_Protected = GLDOCSRC.Protected.

   RUN UpdateButtons.
   DISPLAY GLDOCHDR.Doc_Source
           LC_Source.
RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetLNLShares MAIN-WIN 
PROCEDURE GetLNLShares :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF GldocHdr.Doc_source = "94" AND LL_LNLCFLow THEN DO:
      ASSIGN LC_Work = GldocHdr.Link_Refer 
             LL_Work = FALSE 
             GldocHdr.Link_Refer:READ-ONLY = TRUE .
       
      RUN util\InpFill.w ("Manual JV","Life/Non Life Per% ...",
                         ( "For this document type you are required to enter Life/Non Life Share Percentages ... "  ),
                           INPUT-OUTPUT LC_Work, 
                           INPUT-OUTPUT LL_Work).
      IF (LL_Work OR  TRIM (LC_Work) = "" OR TRIM (LC_Work) = ?) AND NUM-ENTRIES (GldocHdr.Link_Refer,"|") < 2  THEN DO:
         MESSAGE "You must enter Life/Non Life Share Percentages !!! "
            VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR" .
      END.
      ASSIGN /*GldocHdr.Link_Refer = REPLACE (REPLACE (LC_Work,"L" ,"Life%" ),"N","Non Life%")*/
             GldocHdr.Link_Refer = IF LC_Work = "" THEN GldocHdr.Link_Refer ELSE LC_Work 
             GldocHdr.Link_Refer:SCREEN-VALUE = GldocHdr.Link_Refer.
      IF NUM-ENTRIES (GldocHdr.Link_Refer,"|") >= 2 THEN DO:
         IF (ENTRY (1,ENTRY (1,GldocHdr.Link_Refer,"|"),"-")) <> "L" OR (ENTRY (1,ENTRY (2,GldocHdr.Link_Refer,"|"),"-")) <> "N" THEN do:  /*should be eq to L-%|N-%*/
             MESSAGE "You must enter Life/Non Life Share Percentages !!! "
             VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR" .
         END.
      END.
   END.
   ELSE DO:
      ASSIGN GldocHdr.Link_Refer:READ-ONLY = FALSE 
             GldocHdr.Link_Refer:TOOLTIP = "" 
             GldocHdr.Link_Refer:LABEL = "Refer".
   END.
END.
RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GL_NO_LEAVE MAIN-WIN 
PROCEDURE GL_NO_LEAVE :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  Assign GLDOCDET.GL_NO:SCREEN-VALUE = string(GLDOCDET.GL_NO, "99-999-99.9").
  FIND CHART WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN 
     {incl\MsgErr.i "AC0104"}

  IF NOT CHART.GL_Detail THEN
     {incl\MsgErr.i "AC0105"}

  Assign LC_GLName         = CHART.GL_Desc
         GLDOCDET.CUR_CODE = CHART.Cur_Code
         GLDOCDET.Org_Cur  = (IF LC_Action = "Add" THEN CHART.Cur_Code
                                                   ELSE GLDOCDET.Org_Cur)
         LC_FCCode         = CHART.Cur_Code
         LC_LCCode         = CY_LC_Code
         GLDOCDET.Formula_ID:SENSITIVE = CHART.GL_Analysis.

  RUN GetCurDesc.
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  
  Assign LC_OCAmtHdr  = "Amt/" + LC_OCDesc
         LC_OCRateHdr = LC_OCDesc + "/" + CY_LC_Short.
  DISPLAY LC_GLNAME
          LC_OCAmtHdr
          LC_OCRateHdr
          GLDOCDET.Org_Cur
          LC_FCDesc
          LC_OCDesc
          LD_OCRate. /* WHEN GLDOCDET.Org_Cur <> CY_LC_Code. */
  /*
  IF GLDOCDET.Org_Cur <> CY_LC_Code
     THEN VIEW LD_OCRate.
     ELSE HIDE LD_OCRate. */

  IF LC_FCCode <> LC_LCCode THEN
     DISPLAY LC_LCDesc
             LD_Rate.
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN PX_Action      = P_Action
          LL_CurrentYear = (GLDOCHDR.Fiscal_Year = GC_Fiscal)
          LL_PrevYear    = (GLDOCHDR.Fiscal_Year = STRING(INTEGER(GC_Fiscal) - 1, "9999"))
          HDR-RECID      = RECID(GLDOCHDR)
          LD_LCDB        = GLDOCHDR.LC_Debit
          LD_LCCR        = GLDOCHDR.LC_Credit
          LD_LCDB:LABEL  = "Totals / " + LC_CurCodes[1]
          LL_WORK        = GLDOCHDR.Doc_Desc:MOVE-AFTER(GLDOCHDR.Doc_Date:Handle)
          LL_WORK        = GLDOCHDR.Link_Type:MOVE-AFTER(GLDOCHDR.Doc_Desc:Handle)
          LL_WORK        = GLDOCHDR.Link_Refer:MOVE-AFTER(GLDOCHDR.Link_Type:Handle)
          LL_WORK        = MAIN-BRW:MOVE-AFTER(GLDOCHDR.Link_Refer:Handle)
          LL_WORK        = LL_Debit:MOVE-AFTER(GLDOCDET.OC_Amount:Handle)
          LL_WORK        = LL_CurrentYear:MOVE-AFTER(Bn_MakeVoid:Handle).
   RUN GetDocSource.
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "G/L Document Type " + GLDOCHDR.Doc_Source + " Not Found!" SKIP
              "Check with System Admin."
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   DISPLAY LL_CurrentYear
           LL_PrevYear
           LL_PrvClosed
           LL_Protected.
   FIND LAST B-GLDOCHDR WHERE B-GLDOCHDR.Fiscal_Year = GLDOCHDR.Fiscal_Year
                          AND B-GLDOCHDR.Station_No  = GLDOCHDR.Station_No
                           NO-LOCK NO-ERROR.
   IF AVAILABLE B-GLDOCHDR THEN
      ASSIGN LL_LastDocument = (B-GLDOCHDR.Doc_No = GLDOCHDR.Doc_No).
   ELSE
      ASSIGN LL_LastDocument = yes.

   IF PX_Action = "Add" OR
      LL_LastDocument THEN DO:
      IF LL_PrevYear THEN
         ASSIGN LD_MinDate = DATE(12,31, INTEGER(GLDOCHDR.Fiscal_Year))
                LD_MaxDate = LD_MinDate.
      ELSE DO:
         ASSIGN LD_MaxDate = TODAY.
         FIND LAST B-GLDOCHDR WHERE B-GLDOCHDR.Fiscal_Year = GLDOCHDR.Fiscal_Year
                                AND B-GLDOCHDR.Station_No  = GLDOCHDR.Station_No
                                 NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-GLDOCHDR THEN
            ASSIGN LD_MinDate = DATE(1,1, YEAR(TODAY)).
         ELSE
            ASSIGN LD_MinDate = B-GLDOCHDR.Doc_Date.
      END.
      ASSIGN GLDOCHDR.Doc_Date:BGCOLOR = 14.
   END.
   ELSE DO:
      ASSIGN LD_MinDate = LD_OrgDocDate
             LD_MaxDate = LD_OrgDocDate.
      ASSIGN GLDOCHDR.Doc_Date:BGCOLOR = 14.
   END.

   IF PX_Action = "View" OR
      GLDOCHDR.Posted    THEN DO:
      DISPLAY {&LIST-2}.
      DISABLE {&LIST-2}.
      ASSIGN GLDOCHDR.Doc_Desc:READ-ONLY = yes
             GLDOCHDR.Doc_Desc:SENSITIVE = yes.
   END.
   ELSE DO:
      /* Allow Date Entry if Adding or Editing Last Document and User Can Edit Date */
      ASSIGN GLDOCHDR.Doc_Date:SENSITIVE   = LL_CanEditDate AND
                                             (P_Action = "Add" OR 
                                              (P_Action = "Edit" AND LL_LastDocument))
             GLDOCHDR.Doc_Desc:READ-ONLY   = no.
      DISPLAY {&LIST-2}.
      ENABLE {&LIST-2}.
   END.
   /*
   MESSAGE "From:" LD_MinDate SKIP
           "To:" LD_MaxDate SKIP
           "Org:" LD_OrgDocDate SKIP
           "Action:" P_Action SKIP
           "Can Edit:" LL_CanEditDate SKIP
           "Last Document:" LL_LastDocument.
   */
   RUN OpenQuery.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockHeader MAIN-WIN 
PROCEDURE LockHeader :
/* -----------------------------------------------------------
  Purpose:     Lock G/L Document Header.
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC EXCLUSIVE NO-WAIT NO-ERROR.
  IF NOT AVAILABLE GLDOCHDR THEN DO:
     MESSAGE "G/L Document is Locked by Another User" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
     FIND GLDOCHDR WHERE RECID(GLDOCHDR) = MAIN-REC NO-LOCK NO-ERROR.
     RETURN "ERROR".
  END.
  Assign LD_LCDB = GLDOCHDR.LC_Debit
         LD_LCCR = GLDOCHDR.LC_Credit.
  RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MakeVoid MAIN-WIN 
PROCEDURE MakeVoid :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   {incl\Question.i "QS0101" LL_Work}
   IF NOT LL_Work THEN RETURN "".
   
   Assign LC_WORK = "Deleting Doc# " + {&MAIN-LOG} + ", Please wait...".
   /* RELEASE Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID NO-LOCK NO-ERROR.
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN acc\gl\Doc-Void.p (HDR-RECID).
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN SysLog IN DQ-LIB1 ("Doc# " + {&MAIN-LOG} + " - Made Void.").

   /* RE-LOCK Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   ASSIGN LD_LCDB = GLDOCHDR.LC_Debit
          LD_LCCR = GLDOCHDR.LC_Credit.

   RUN GetDocSource.
   DISPLAY LD_LCDB
           LD_LCCR
           GLDOCHDR.Doc_Desc
           GLDOCHDR.Balanced 
           GLDOCHDR.Posted 
           GLDOCHDR.Reversed
           LL_Protected.
   RUN OpenQuery.
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose: Open Query 
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW 
          FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                              AND GLDOCDET.Station_No = GLDOCHDR.Station_No
                              AND GLDOCDET.Doc_No = GLDOCHDR.Doc_No NO-LOCK.
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW.
      IF AVAILABLE GLDOCDET THEN 
         ASSIGN MAIN-REC = RECID(GLDOCDET)
                GLDOCHDR.Doc_Source:SENSITIVE = no
                GLDOCHDR.Doc_Source:BGCOLOR   = 14.
      ELSE DO:
         ASSIGN B_Reports:SENSITIVE = no.
         IF P_Action <> "View" THEN
            ASSIGN GLDOCHDR.Doc_Source:SENSITIVE = yes
                   GLDOCHDR.Doc_Source:BGCOLOR   = 15.
         ELSE
            ASSIGN GLDOCHDR.Doc_Source:SENSITIVE = no
                   GLDOCHDR.Doc_Source:BGCOLOR   = 14.
      END.
   END.
   ELSE DO:
      ASSIGN GLDOCHDR.Doc_Source:SENSITIVE = no
             GLDOCHDR.Doc_Source:BGCOLOR   = 14.
   END.

   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ORG_CUR_LEAVE MAIN-WIN 
PROCEDURE ORG_CUR_LEAVE :
/* -----------------------------------------------------------
     Purpose:  
  Parameters:  <none>
       Notes:  
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF GLDOCDET.Org_Cur = CY_LC_Code THEN DO:
      ASSIGN LC_OCDesc    = CY_LC_Short
             LD_OCRate    = 1. 
   END.
   ELSE DO:
     IF INTEGER(GLDOCDET.Org_Cur) = 0 THEN DO:
        MESSAGE "Invalid Currency Code!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
     END.
     ASSIGN LC_OCDesc = LC_CurCodes[INTEGER(GLDOCDET.Org_Cur)].
     RUN lib\FndCYRat.p(GLDOCDET.Doc_Date, GLDOCDET.Org_Cur, OUTPUT LD_OCRate).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
   ASSIGN LC_OCAmtHdr  = "Amt/" + LC_OCDesc
          LC_OCRateHdr = LC_OCDesc + "/" + CY_LC_Short.
   DISPLAY LC_OCDesc
           LC_OCAmtHdr
           LC_OCRateHdr
           LD_OCRate.
   IF GLDOCDET.OC_Amount > 0 THEN RUN Set_Debit_Credit.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PIN_SEQ_LEAVE MAIN-WIN 
PROCEDURE PIN_SEQ_LEAVE :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  FIND ACCOUNTS WHERE ACCOUNTS.PIN     = GLDOCDET.PIN
                  AND ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN
     {incl\MsgErr.i "AC0102"}

  IF ACCOUNTS.Acc_Status = yes THEN        /* Stopped Account? */
        {incl\MsgErr.i "AC0103"}

  ASSIGN LC_AcName = {incl\FullName.i} + " - " + ACCOUNTS.Acc_Name
         GLDOCDET.GL_NO    = ACCOUNTS.GL_No
         GLDOCDET.CUR_CODE = ACCOUNTS.Cur_Code
         LC_FCCode         = ACCOUNTS.Cur_Code
         GLDOCDET.Org_Cur  = (IF LC_Action = "Add" THEN ACCOUNTS.Cur_Code
                                                   ELSE GLDOCDET.Org_Cur)
         LC_LCCode         = CY_LC_Code.
  FIND CHART WHERE CHART.GL_No = GLDOCDET.GL_NO NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN DO:
     MESSAGE "G/L No. " + STRING(GLDOCDET.GL_NO, "99-999-99.9") +
                 " was Not Found!" SKIP
             "Check with System Admin."
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  ASSIGN LC_GLName = CHART.GL_Desc.
  RUN GetCurDesc.
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  
  ASSIGN  LC_OCAmtHdr  = "Amt/" + LC_OCDesc
          LC_OCRateHdr = LC_OCDesc + "/" + CY_LC_Short
          GLDOCDET.GL_NO:SCREEN-VALUE = string(GLDOCDET.GL_NO, "99-999-99.9").
  DISPLAY GLDOCDET.Org_Cur
          LC_AcNAME
          LC_GLName
          LC_OCAmtHdr
          LC_OCRateHdr
          LC_OCDesc
          LC_FCDesc
          LC_LCDesc  WHEN LC_FCCode <> CY_LC_Code
          LD_Rate
          LD_OCRate.  /* WHEN GLDOCDET.Org_Cur <> CY_LC_Code. */
  /*
  IF GLDOCDET.Org_Cur <> CY_LC_Code
     THEN VIEW LD_OCRate.
     ELSE HIDE LD_OCRate. */
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PostDocument MAIN-WIN 
PROCEDURE PostDocument :
/* -----------------------------------------------------------
     Purpose:  POST G/L Document
-------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   {incl\Question.i "QS0104" LL_Work}
   IF NOT LL_Work THEN RETURN "".
   
   ASSIGN LC_WORK = "Posting Doc# " + {&MAIN-LOG} + ", Please wait...".
   /* RELEASE Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID NO-LOCK NO-ERROR.
   DOC-POSTING:
   DO TRANSACTION
      ON ERROR  UNDO DOC-POSTING, RETURN "ERROR"
      ON ENDKEY UNDO DOC-POSTING, RETURN "ERROR"
      ON STOP   UNDO DOC-POSTING, RETURN "ERROR"
      ON QUIT   UNDO DOC-POSTING, RETURN "ERROR":
      {incl\wait.i}
      RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                         {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
      RUN acc\gl\Doc-Post.p (HDR-RECID).
      ASSIGN LC_WORK = RETURN-VALUE.
      RUN lib\Message.p (MAIN-WIN, "", 
                         {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
      IF LC_WORK = "ERROR" THEN DO:
         FIND CURRENT GLDOCHDR EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         RUN ErrorMsg ("Document Locked by Another User!").
         UNDO DOC-POSTING, RETURN "ERROR".
      END.
      /* ************************************************************
         If Posting a Document in Previous Year Then we need to
            UPDATE All Involved Accounts BBF in Current Year.
         ************************************************************ */
      IF LL_PrevYear THEN DO:
         {incl\wait.i}
         RUN lib\Message.p (MAIN-WIN, "Updating Current Year Balances Brought Forward", 
                            {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
         RUN acc\gl\UpAccBBF.p (HDR-RECID).
         ASSIGN LC_WORK = RETURN-VALUE.
         RUN lib\Message.p (MAIN-WIN, "", 
                            {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).         
         IF LC_WORK = "ERROR" THEN DO:
            RUN ErrorMsg ("Document Not Posted!").
            UNDO DOC-POSTING, RETURN "ERROR".
         END.
      END.
      RUN SysLog IN DQ-LIB1 ("Doc# " + {&MAIN-LOG} + " - Posted.").
      /* RE-LOCK Document Header */
      FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      DISPLAY GLDOCHDR.Posted.
      ASSIGN GLDOCHDR.Doc_Date:SENSITIVE   = no
             GLDOCHDR.Doc_Source:SENSITIVE = no
             GLDOCHDR.Link_Refer:SENSITIVE = no
             GLDOCHDR.Link_Type:SENSITIVE  = no
             GLDOCHDR.Doc_Desc:READ-ONLY   = yes
             GLDOCHDR.Doc_Desc:SENSITIVE   = yes.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RestoreDetail MAIN-WIN 
PROCEDURE RestoreDetail :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN GLDOCDET.Third_Party = XL_Third_Party 
          GLDOCDET.PIN         = XI_PIN         
          GLDOCDET.PIN_Seq     = XI_PIN_Seq     
          GLDOCDET.GL_No       = XC_GL_NO       
          GLDOCDET.Doc_Libelle = XC_Libelle     
          GLDOCDET.Org_Cur     = XC_OrgCur      
          GLDOCDET.OC_Amount   = XD_OC_Amount   
          GLDOCDET.Cur_Code    = XC_Cur_Code    
          GLDOCDET.FC_Amount   = XD_FC_Amount   
          GLDOCDET.LC_Amount   = XD_LC_Amount   
          GLDOCDET.CC_Amount   = XD_CC_Amount   
          GLDOCDET.Formula_ID  = XC_Formula_ID
          Bn_Save:VISIBLE      = no
          B_Cancel:VISIBLE     = no
          B_Done:SENSITIVE     = yes
          MAIN-BRW:SENSITIVE   = yes
          B_MoveDown:VISIBLE   = (PX_Action <> "View")
          B_MoveUp:VISIBLE     = (PX_Action <> "View")
          GLDOCHDR.Doc_Source:SENSITIVE = yes
          GLDOCHDR.Link_Refer:SENSITIVE = yes
          GLDOCHDR.Link_Type:SENSITIVE  = yes
          GLDOCHDR.Doc_Desc:SENSITIVE   = yes.
   DISABLE {&LIST-3}
           GLDOCDET.GL_No GLDOCDET.Org_Cur GLDOCDET.PIN GLDOCDET.PIN_Seq
           GLDOCDET.Formula_ID
           LD_FCDebit     LD_FCCredit      LD_LCDebit   LD_LCCredit.
   FIND GLDOCDET WHERE RECID(GLDOCDET) = MAIN-REC NO-LOCK NO-ERROR.      
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReverseDocument MAIN-WIN 
PROCEDURE ReverseDocument :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR NEW-DOCNO AS CHAR  NO-UNDO.
DEF VAR LC_MSG    AS CHAR  NO-UNDO.
DEF VAR REV-RECID AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:   
   LL_WORK = no.
   {incl\Question.i "QS0103" LL_Work}
   IF NOT LL_Work THEN RETURN "".
   ASSIGN LC_MSG    = "Doc# " + string(GLDOCHDR.Station_No,"99") + "/" + 
                              string(GLDOCHDR.Doc_No,"9999999")
          LC_WORK   = "Reversing " + LC_MSG + ", Please wait...".
   /* RELEASE Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID NO-LOCK NO-ERROR.
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, LC_WORK, 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   RUN acc\gl\Doc-Revr.p (HDR-RECID, OUTPUT NEW-DOCNO, OUTPUT REV-RECID).
   ASSIGN LC_WORK = RETURN-VALUE.
   RUN lib\Message.p (MAIN-WIN, "", 
                      {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF LC_WORK = "ERROR" THEN
      {incl\MsgErr.i "GL0011"}
   RUN SysLog IN DQ-LIB1 (LC_MSG + " Reversed by Doc# " + NEW-DOCNO).
   /* RE-LOCK Document Header */
   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = HDR-RECID 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   RUN GetDocSource.
   DISPLAY GLDOCHDR.Doc_Source
           GLDOCHDR.Reversed
           LL_Protected.

   MESSAGE LC_MSG + " was Reversed by" SKIP
           "Document# " + NEW-DOCNO SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
   Purpose: Set Frame objects depending on LC_Action
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_LCDB = GLDOCHDR.LC_Debit
          LD_LCCR = GLDOCHDR.LC_Credit.

   DISPLAY GLDOCDET.Doc_Seq 
           GLDOCDET.Third_Party
           GLDOCDET.GL_NO  FORMAT "99-999-99.9"
           GLDOCDET.Doc_Libelle.

   IF GLDOCDET.FC_Amount < 0 THEN
      ASSIGN LD_FCDebit  = - GLDOCDET.FC_Amount
             LD_FCCredit = 0
             LL_Debit    = yes.
   ELSE 
      ASSIGN LD_FCDebit  = 0
             LD_FCCredit = GLDOCDET.FC_Amount
             LL_Debit    = no.
   IF GLDOCDET.LC_Amount < 0 THEN
      ASSIGN LD_LCDebit  = - GLDOCDET.LC_Amount
             LD_LCCredit = 0.
   ELSE 
      ASSIGN LD_LCDebit  = 0
             LD_LCCredit = GLDOCDET.LC_Amount.

   ASSIGN LC_FCCode = GLDOCDET.Cur_Code
          LC_LCCode = CY_LC_Code
          LD_OpRate = Round(GLDOCDET.LC_Amount / GLDOCDET.FC_Amount, 4)
          LD_OpRate = IF LD_OpRate < 0 THEN - LD_OpRate ELSE LD_OpRate.

   RUN GetCurDesc.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "CY-NOT-FOUND".
   END.
                
   ASSIGN LD_OCRate = Round(GLDOCDET.LC_Amount / GLDOCDET.OC_Amount, 4)
          LD_OCRate = (IF LD_OCRate < 0 THEN - LD_OCRate ELSE LD_OCRate).

   IF GLDOCDET.Third_Party THEN DO:
      RUN lib\GetAcNam.p (GLDOCDET.PIN, GLDOCDET.PIN_Seq, no, OUTPUT LC_AcName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         RUN lib\GetPName.p (GLDOCDET.PIN, no, OUTPUT LC_AcName).
         IF RETURN-VALUE = "ERROR" THEN
            ASSIGN LC_AcName = "*** ERROR - PIN " + trim(string(GLDOCDET.PIN,">>>>>>>9")) +
                                " Not Found! ***".
         ELSE
            ASSIGN LC_AcName = "*** ERROR - " + LC_AcName + " A/c# " + trim(string(GLDOCDET.PIN_Seq,"99")) +
                                " Not Found! ***".
      END.
      DISPLAY GLDOCDET.PIN GLDOCDET.PIN_Seq LC_ACName.
   END.
   ELSE DO:
      HIDE GLDOCDET.PIN GLDOCDET.PIN_Seq LC_ACName.
   END.
   
   FIND CHART WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN
      LC_GLName = "*** ERROR - G/L No. " + string(GLDOCDET.GL_NO, "99-999-99.9") +
                       " Not Found! ***".
   ELSE DO:
      ASSIGN LC_GLName = CHART.GL_Desc.
      IF CHART.GL_Analysis THEN
         DISPLAY GLDOCDET.Formula_ID GLDOCDET.Anl_Status.
      ELSE 
         HIDE GLDOCDET.Formula_ID  GLDOCDET.Anl_Status.
   END.
   DO:
      ASSIGN LC_OCAmtHdr  = "Amt/" + LC_OCDesc
             LC_OCRateHdr = LC_OCDesc + "/" + CY_LC_Short.
      DISPLAY LC_GLName
              LL_Debit
              LC_FCDesc 
              GLDOCDET.Org_Cur
              LC_OCDesc
              LD_FCCredit WHEN LD_FCCredit > 0
              LD_FCDebit  WHEN LD_FCDebit  > 0
              LD_OCRate   /* WHEN (GLDOCDET.Org_Cur <> CY_LC_Code) AND
                                  (GLDOCDET.Org_Cur <> LC_FCCode). */
              LC_OCRateHdr
              LC_OCAmtHdr
              GLDOCDET.OC_Amount.

      /*        
      IF GLDOCDET.Org_Cur <> CY_LC_Code
         THEN VIEW LD_OCRate.
         ELSE HIDE LD_OCRate. */

      IF LC_FCCode <> CY_LC_Code THEN         
         DISPLAY LC_LCDesc
                 LD_Rate
                 LD_LCCredit WHEN LD_LCCredit > 0
                 LD_LCDebit  WHEN LD_LCDebit  > 0
                 LD_OPRate.
      ELSE DO:
         HIDE LC_LCDesc LD_Rate LD_LCCredit LD_LCDebit LD_OPRate.
      END.
   END.
   ASSIGN LD_Diff            = LD_LCCR - LD_LCDB.
   IF LD_Diff = 0.00 THEN
      ASSIGN LC_DiffHdr         = "Balanced"
             LC_DiffHdr:FGCOLOR = 9
             LD_Diff:VISIBLE    = no.
   ELSE
      ASSIGN LD_Diff:FGCOLOR    = (IF LD_Diff < 0 THEN 9 ELSE 12)
             LD_Diff:LABEL      = (IF LD_Diff < 0 THEN "DR" ELSE "CR")
             LD_Diff            = (IF LD_Diff < 0 THEN - LD_Diff ELSE LD_Diff)
             LC_DiffHdr         = "Unbalanced"
             LC_DiffHdr:FGCOLOR = 12
             LD_Diff:VISIBLE    = yes.
  
   IF PX_Action <> "View" THEN DO:
      ASSIGN GLDOCHDR.Balanced = (LD_Diff = 0.00).
      RUN UpdateButtons.
   END.
             
   DISPLAY LD_LCDB
           LD_LCCR
           LD_Diff            WHEN LD_Diff <> 0
           LC_DiffHdr
           GLDOCHDR.Balanced
           GLDOCHDR.Nbr_Details.

   ASSIGN LD_FCDebit:VISIBLE  = (LD_FCDebit  > 0)
          LD_FCCredit:VISIBLE = (LD_FCCredit > 0)
          LD_LCDebit:VISIBLE  = (LD_LCDebit  > 0) AND (LC_FCCode <> CY_LC_Code)
          LD_LCCredit:VISIBLE = (LD_LCCredit > 0) AND (LC_FCCode <> CY_LC_Code)
          LD_Rate:VISIBLE     = (LC_FCCode <> CY_LC_Code)
          LD_OpRate:VISIBLE   = (LC_FCCode <> CY_LC_Code).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Debit_Credit MAIN-WIN 
PROCEDURE Set_Debit_Credit :
/*-------------------------------------------------------------
     Purpose:  Compute Debit/Credit in FC , LC and in CC
  Parameters:  <none>
       Notes:  
-------------------------------------------------------------*/
DEF VAR LD_WrkRate AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:  
  ASSIGN Bn_Save:SENSITIVE = NOT LL_UserRates OR (GLDOCDET.Org_Cur = "01").
  IF LL_Debit THEN DO:
     ASSIGN  LI_WORK     = INTEGER(LC_LCCODE)
             LD_LCDebit  = ROUND(GLDOCDET.OC_Amount * LD_OCRate, LI_ROUNDTO[LI_WORK])
             LI_WORK     = INTEGER(LC_FCCODE)
             LD_FCDebit  = Round(LD_LCDebit / LD_Rate, LI_ROUNDTO[LI_WORK])
             LD_OpRate   = Round(LD_LCDebit / LD_FCDebit, 4)
             LD_WrkRate  = Round(LD_FCDebit * LD_Rate / GLDOCDET.OC_Amount, 4)
             LD_LCCredit = 0
             LD_FCCredit = 0
             LD_FCCredit:SENSITIVE = no
             LD_LCCredit:SENSITIVE = no
             LD_LCCredit:VISIBLE = no
             LD_FCCredit:VISIBLE = no.
    
     IF LL_UserRates THEN DO:
        ASSIGN LD_FCDebit:SENSITIVE  = (LC_FCCode <> GLDOCDET.Org_Cur)
               LD_LCDebit:SENSITIVE  = (LC_FCCode <> CY_LC_Code) AND
                                       (GLDOCDET.Org_Cur <> CY_LC_Code).
     END.
     ELSE DO:
        ASSIGN LD_FCDebit:SENSITIVE  = no
               LD_LCDebit:SENSITIVE  = no.
     END.
     DISPLAY LD_FCDebit
             LD_LCDebit  WHEN LC_FCCode <> LC_LCCode
             LD_OpRate   WHEN LC_FCCode <> LC_LCCode.
  END.
  ELSE DO:
     ASSIGN  LD_LCDebit  = 0
             LD_FCDebit  = 0
             LI_WORK     = INTEGER(LC_LCCODE)
             LD_LCCredit = Round(GLDOCDET.OC_Amount * LD_OCRate, LI_ROUNDTO[LI_WORK])
             LI_WORK     = INTEGER(LC_FCCODE)
             LD_FCCredit = Round(LD_LCCredit / LD_Rate, LI_ROUNDTO[LI_WORK])
             LD_OpRate   = Round(LD_LCCredit / LD_FCCredit, 4)
             LD_WrkRate  = Round(LD_FCCredit * LD_Rate / GLDOCDET.OC_Amount, 4)
             LD_FCDebit:SENSITIVE = no
             LD_LCDebit:SENSITIVE = no
             LD_LCDebit:VISIBLE = no
             LD_FCDebit:VISIBLE = no.
     
     IF LL_UserRates THEN DO:
        ASSIGN LD_FCCredit:SENSITIVE = (LC_FCCode <> GLDOCDET.Org_Cur)
               LD_LCCredit:SENSITIVE = (LC_FCCode <> CY_LC_Code) AND
                                       (GLDOCDET.Org_Cur <> CY_LC_Code).
     END.
     ELSE DO:
        ASSIGN LD_FCCredit:SENSITIVE = no
               LD_LCCredit:SENSITIVE = no.
     END.
     DISPLAY LD_FCCredit
             LD_LCCredit  WHEN LC_FCCode <> LC_LCCode
             LD_OpRate    WHEN LC_FCCode <> LC_LCCode.
  END.
  IF GLDOCDET.Org_Cur <> CY_LC_Code 
     THEN DISPLAY LD_WrkRate @ LD_OCRate.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateButtons MAIN-WIN 
PROCEDURE UpdateButtons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
--------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work                = (PX_Action <> "View")
          Bn_Post_it:SENSITIVE   = LL_Work                 AND 
                                   GLDOCHDR.Balanced       AND 
                                   NOT GLDOCHDR.Posted     AND
                                   (ENTRY(1,Bn_Post_it:PRIVATE-DATA) = "1")
          Bn_Reverse:SENSITIVE   = LL_Reverse              AND /* Reversable */
                                   GLDOCHDR.Posted         AND
                                   (NOT GLDOCHDR.Reversed) AND
                                   LL_CurrentYear AND
                                   (ENTRY(1,Bn_Reverse:PRIVATE-DATA) = "1")
          Bn_Duplicate:SENSITIVE = LL_Duplicate            AND /* Duplicatable */
                                   LL_CurrentYear AND
                                   (ENTRY(1,Bn_Duplicate:PRIVATE-DATA) = "1")
          Bn_MakeVoid:SENSITIVE  = LL_Work AND NOT GLDOCHDR.Posted      AND
                                   (LL_CurrentYear OR 
                                    (LL_PrevYear AND NOT LL_PrvClosed)) AND
                                   (ENTRY(1,Bn_MakeVoid:PRIVATE-DATA) = "1")
          B_Add:SENSITIVE        = LL_Work AND NOT GLDOCHDR.Posted AND
                                   (ENTRY(1,B_Add:PRIVATE-DATA) = "1")
          B_Delete:SENSITIVE     = LL_Work AND NOT GLDOCHDR.Posted AND
                                   (ENTRY(1,B_Delete:PRIVATE-DATA) = "1")
          B_Edit:SENSITIVE       = LL_Work AND NOT GLDOCHDR.Posted AND
                                   (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
          Bn_Post_it:VISIBLE     = yes
          Bn_Reverse:VISIBLE     = yes
          Bn_Duplicate:VISIBLE   = yes
          Bn_MakeVoid:VISIBLE    = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateHeader MAIN-WIN 
PROCEDURE UpdateHeader :
/* -----------------------------------------------------------
  Purpose:     Update G/L Document Header after Updating 
               Details Records.
-------------------------------------------------------------*/
DEF VAR LD_GLDEBIT   AS DEC     NO-UNDO.
DEF VAR LD_GLCREDIT  AS DEC     NO-UNDO.
DEF VAR LD_HBDEBIT   AS DEC     NO-UNDO.        /* Hors-Bilan */
DEF VAR LD_HBCREDIT  AS DEC     NO-UNDO.        /* Hors-Bilan */

DO:
  ASSIGN GLDOCHDR.LC_Debit    = 0
         GLDOCHDR.LC_Credit   = 0 
         GLDOCHDR.Balanced    = no
         GLDOCHDR.Nbr_Details = 0
         LD_GLDEBIT           = 0
         LD_GLCREDIT          = 0
         LD_HBDEBIT           = 0
         LD_HBCREDIT          = 0.
         
  FOR EACH GLDOCDET OF GLDOCHDR:
      ASSIGN GLDOCHDR.Nbr_Details = GLDOCHDR.Nbr_Details + 1
             GLDOCHDR.LC_Debit    = GLDOCHDR.LC_Debit + 
                                    (IF GLDOCDET.LC_Amount < 0
                                        THEN - GLDOCDET.LC_Amount ELSE 0)
             GLDOCHDR.LC_Credit   = GLDOCHDR.LC_Credit +
                                    (IF GLDOCDET.LC_Amount > 0
                                       THEN GLDOCDET.LC_Amount ELSE 0).
      IF SUBSTR(GLDOCDET.GL_No,1,1) < "8" THEN DO:
         IF GLDOCDET.LC_Amount < 0
            THEN ASSIGN LD_GLDEBIT  = LD_GLDEBIT  - GLDOCDET.LC_Amount.
            ELSE ASSIGN LD_GLCREDIT = LD_GLCREDIT + GLDOCDET.LC_Amount.
      END.
      ELSE DO:
         IF GLDOCDET.LC_Amount < 0
            THEN ASSIGN LD_HBDEBIT  = LD_HBDEBIT  - GLDOCDET.LC_Amount.
            ELSE ASSIGN LD_HBCREDIT = LD_HBCREDIT + GLDOCDET.LC_Amount.
      END.
  END.
  IF GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit AND
     LD_GLDEBIT        = LD_GLCREDIT        AND
     LD_HBDEBIT        = LD_HBCREDIT        AND
             GLDOCHDR.LC_Debit > 0 THEN 
     GLDOCHDR.Balanced = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

