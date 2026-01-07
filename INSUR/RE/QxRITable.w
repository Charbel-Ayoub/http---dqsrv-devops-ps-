&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-QXTABLE FOR QXTABLE.
DEFINE TEMP-TABLE T-GTTYRATE NO-UNDO LIKE GTTYRATE
       FIELD C-Desc  AS CHAR LABEL "Description" FORMAT "X(90)"
       FIELD C-Order AS CHAR LABEL "Order" FORMAT "X(8)"
       FIELD C-Type  AS CHAR LABEL "Type" FORMAT "X(8)"
       FIELD ForceRiskBased AS LOG FORMAT "yes/no".
DEFINE TEMP-TABLE T-RATES NO-UNDO LIKE GTTYRATE
       FIELD C-Desc  AS CHAR LABEL "Description" FORMAT "X(90)"
       FIELD C-Order AS CHAR LABEL "Order" FORMAT "X(8)"
       FIELD C-Type  AS CHAR LABEL "Type" FORMAT "X(8)"
       FIELD ForceRiskBased AS LOG FORMAT "yes/no".


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\QxRITable.w
      PURPOSE:  Age Related Tables
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
        NOTES:  This Program is Based on the insur\re\QxTable.w 
                and must be updated for any change done in wither programs.
                Both Programs use the same include file: insur\re\QxTable.msc
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DIR
&SCOPED-DEFINE MODULE           QXTABLE

&SCOPED-DEFINE MAIN-TABLE       QXTABLE
&SCOPED-DEFINE MAIN-KEY         QXTABLE.QXTable
&SCOPED-DEFINE MAIN-LOG         "Table: " + QXTABLE.QXCode + "/" + QXTABLE.QXTable
&SCOPED-DEFINE MAIN-WHERE       WHERE QXTABLE.QXCode = LC_QxTable AND QXTABLE.QxTable = LC_RIPath
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_QxDesc
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          QXTABLE.QXTblDesc
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP ~
                                "Proceed with DELETE"
/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST    QXTblDesc QXTable
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST      QXTABLE.QXTable
&SCOPED-DEFINE RETURN-LIST    QXTABLE.QXGender, QXTABLE.QXType
&SCOPED-DEFINE qxtblname      "_kyn-001"
{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER RIPATH FOR RIPATH.
 DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
&ELSE
 
DEF VAR PC_Action AS CHAR INIT "Edit" NO-UNDO.
FIND RIPATH WHERE RIPATH.Class_Code = "KYN"
               AND RIPATH.Path_Seq = 4 NO-LOCK NO-ERROR.
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF VAR LC_QxList    AS CHAR  NO-UNDO.
DEF VAR LC_QxCodes   AS CHAR  NO-UNDO.
DEF VAR LC_QxCode    AS CHAR  NO-UNDO.
DEF VAR LC_QxTable   AS CHAR  NO-UNDO.
DEF VAR LC_OldType   AS CHAR  NO-UNDO.
DEF VAR LC_OldGender AS CHAR  NO-UNDO.
DEF VAR LI_OldPeriod AS INT   NO-UNDO.
DEF VAR LI_OldMinAge AS INT   NO-UNDO.
DEF VAR LC_OldQxScope AS CHAR NO-UNDO.
DEF VAR LL_RITable   AS LOG   NO-UNDO.
DEF VAR LC_RIPath    AS CHAR  NO-UNDO.
DEF VAR LI_TtyYear   AS INT   NO-UNDO.

DEF VAR LC_Type      AS CHAR  NO-UNDO.
DEF VAR LL_CanEdit   AS LOG NO-UNDO.
DEF VAR LL_EditingRates AS LOG NO-UNDO.
DEF VAR cQxCode  AS CHAR NO-UNDO.
DEF VAR cTPD  AS CHAR NO-UNDO.
DEF VAR iTTYear AS INT NO-UNDO.
DEF VAR cMortalityBusiness AS CHAR NO-UNDO.

ASSIGN LC_QXList = ""
       LC_QXCodes = ""
       LL_CanEdit = (PC_Action <> "View").
FOR EACH CODES WHERE CODES.Tbl_Name  = "_QX-TABLES" NO-LOCK:
    ASSIGN LC_QxCodes = LC_QxCodes + "," + CODES.Code
           LC_QxList  = LC_QxList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_QxCodes = SUBSTR(LC_QxCodes,2)
       LC_QxList  = SUBSTR(LC_QxList,2)
       LC_QxTable = ENTRY(1, LC_QxCodes).



DEF STREAM D-STREAM.

DEF TEMP-TABLE T-QXRATES NO-UNDO   LIKE QXRATES.
DEF TEMP-TABLE T-QXTABLE NO-UNDO   LIKE QXTABLE.

DEF BUFFER BT-GTTYRATE FOR T-GTTYRATE.
DEFINE STREAM T-STREAM.
DEFINE STREAM R-STREAM.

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
&Scoped-define INTERNAL-TABLES QXTABLE T-GTTYRATE

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW QXTABLE.QXTable QXTABLE.QXTblDesc ~
ENTRY (Integer(QXTABLE.QXType),"Yearly,Level Term") ~
IF (QXTABLE.QXType =  "1" ) THEN ("") ELSE (String(QXTABLE.QXMinAge,">9")) ~
IF (QXTABLE.QXType =  "1" ) THEN ("120") ELSE (String(QXTABLE.QXPeriod,">9")) ~
ENTRY (Integer(QXTABLE.QXGender),"Same,Seperate") ~
IF (QXTABLE.QXGender = "2") THEN ("") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,"+>9 years")))   ELSE ("")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN (" x " + String(QXTABLE.QXFemaleLoading,">9.999"))  ELSE (""))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH QXTABLE ~
      WHERE QXTABLE.QXCode = LC_QxTable ~
 AND QXTABLE.QXTable = LC_RIPath NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH QXTABLE ~
      WHERE QXTABLE.QXCode = LC_QxTable ~
 AND QXTABLE.QXTable = LC_RIPath NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW QXTABLE
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW QXTABLE


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW ((IF NUM-ENTRIES(T-GTTYRATE.C-Order, ".") > 1 THEN (FILL(" ", NUM-ENTRIES(T-GTTYRATE.C-Order,"."))) ELSE "") + T-GTTYRATE.C-Desc ) T-GTTYRATE.RiskBased (IF T-GTTYRATE.AgeRelated THEN "Loading" ELSE "Rate/mil") T-GTTYRATE.MaxSumIns T-GTTYRATE.FemaleLoading T-GTTYRATE.GB_Rates[1] T-GTTYRATE.GB_Rates[2] T-GTTYRATE.GB_Rates[3] T-GTTYRATE.GB_Rates[4] T-GTTYRATE.MaxTermAge T-GTTYRATE.ComTermBased T-GTTYRATE.RIComPct T-GTTYRATE.RIMaxCom T-GTTYRATE.RIRenComPct   
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW T-GTTYRATE.RiskBased ~
T-GTTYRATE.MaxSumIns ~
T-GTTYRATE.FemaleLoading ~
T-GTTYRATE.GB_Rates[1] ~
T-GTTYRATE.GB_Rates[2] ~
T-GTTYRATE.GB_Rates[3] ~
T-GTTYRATE.GB_Rates[4] ~
T-GTTYRATE.MaxTermAge ~
T-GTTYRATE.ComTermBased ~
T-GTTYRATE.RIComPct ~
T-GTTYRATE.RIMaxCom ~
T-GTTYRATE.RIRenComPct   
&Scoped-define ENABLED-TABLES-IN-QUERY-RATES-BRW T-GTTYRATE
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-RATES-BRW T-GTTYRATE
&Scoped-define SELF-NAME RATES-BRW
&Scoped-define QUERY-STRING-RATES-BRW FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear                              AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK              BY T-GTTYRATE.C-Order
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear                              AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK              BY T-GTTYRATE.C-Order.
&Scoped-define TABLES-IN-QUERY-RATES-BRW T-GTTYRATE
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW T-GTTYRATE


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS QXTABLE.QXTPD QXTABLE.QX_Business 
&Scoped-define ENABLED-TABLES QXTABLE
&Scoped-define FIRST-ENABLED-TABLE QXTABLE
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done Btn_dumpRates Btn_LoadRIRates Btn_ViewRates ~
Btn_EditRates CB_QxTables Bn_FreeCover MAIN-BRW CB_Settings Btn_SaveRates ~
Btn_LoadRates RATES-BRW 
&Scoped-Define DISPLAYED-FIELDS QXTABLE.QXTPD QXTABLE.QX_Business ~
QXTABLE.QXTblDesc 
&Scoped-define DISPLAYED-TABLES QXTABLE
&Scoped-define FIRST-DISPLAYED-TABLE QXTABLE
&Scoped-Define DISPLAYED-OBJECTS CB_QxTables CB_Settings cCurrency cBenefit 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL QXTABLE.QXTblDesc 
&Scoped-define List-2 QXTABLE.QX_Business QXTABLE.QXScope ~
QXTABLE.QXGroupLoading QXTABLE.QXTblDesc QXTABLE.QXType QXTABLE.QXMinAge ~
QXTABLE.QXPeriod QXTABLE.QXGender QXTABLE.QXFemaleAge ~
QXTABLE.QXFemaleLoading QXTABLE.QXNotes 
&Scoped-define List-6 B_Open B_Add B_Edit B_Delete B_ORDER B_Reports ~
Btn_ViewRates Btn_EditRates CB_QxTables MAIN-BRW CB_Settings 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FreeCover 
     LABEL "Free Cover..." 
     SIZE 20.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_dumpRates 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Save RI Tables & Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Save Treaty Rates to a Text File".

DEFINE BUTTON Btn_EditRates 
     IMAGE-UP FILE "icons\edit-u":U
     LABEL "Edit Rates" 
     SIZE 7 BY 1.62 TOOLTIP "Edit Rates"
     FONT 4.

DEFINE BUTTON Btn_GroupRates 
     IMAGE-UP FILE "icons\users3":U
     IMAGE-DOWN FILE "icons\users3d":U
     IMAGE-INSENSITIVE FILE "icons\users3i":U
     LABEL "Group Benefits" 
     SIZE 7.2 BY 1.62 TOOLTIP "Group Benefits"
     FONT 4.

DEFINE BUTTON Btn_LoadRates 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Treaty Rates from a Text File".

DEFINE BUTTON Btn_LoadRIRates 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load RI Tables & Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Treaty Rates from a Text File".

DEFINE BUTTON Btn_SaveRates 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Save Treaty Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Save Treaty Rates to a Text File".

DEFINE BUTTON Btn_ViewRates 
     IMAGE-UP FILE "icons\open-u":U
     LABEL "View Rates" 
     SIZE 7.2 BY 1.62 TOOLTIP "View Rates"
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\cancl1_u":U
     IMAGE-DOWN FILE "icons\cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons\cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_SaveRates 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save Rates":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_QxTables AS CHARACTER FORMAT "X(40)":U 
     LABEL "Table Family" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 35.2 BY 1 TOOLTIP "Select Age Related Table Family"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE CB_Settings AS CHARACTER FORMAT "X(256)":U INITIAL "Individual Rates" 
     LABEL "Select" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "Individual Rates","Group Rates" 
     DROP-DOWN-LIST
     SIZE 24.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cBenefit AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cover" 
      VIEW-AS TEXT 
     SIZE 124.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cCurrency AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 22 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cPathName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 85.6 BY .62
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPathCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "of R/I Path" 
      VIEW-AS TEXT 
     SIZE 15.8 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2 BY 1
     FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 5.76.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 7.48.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.6 BY 1.71
     BGCOLOR 8 .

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

DEFINE VARIABLE LC_QxDesc AS CHARACTER FORMAT " X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 33.2 BY 1.05
     FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 1.81.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 1.71.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 13.52.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 7.19.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 6.76.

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
DEFINE QUERY MAIN-BRW FOR 
      QXTABLE SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      T-GTTYRATE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      QXTABLE.QXTable COLUMN-LABEL "Qx Table" FORMAT "X(17)":U
            WIDTH 17.4 COLUMN-FGCOLOR 4
      QXTABLE.QXTblDesc COLUMN-LABEL "Table Description" FORMAT "X(33)":U
            WIDTH 33.4 COLUMN-FONT 4
      ENTRY (Integer(QXTABLE.QXType),"Yearly,Level Term") COLUMN-LABEL "Table!T y p e" FORMAT "X(11)":U
            COLUMN-FONT 4
      IF (QXTABLE.QXType =  "1" ) THEN ("") ELSE (String(QXTABLE.QXMinAge,">9")) COLUMN-LABEL "Min.!Age" FORMAT "X(3)":U
      IF (QXTABLE.QXType =  "1" ) THEN ("120") ELSE (String(QXTABLE.QXPeriod,">9")) COLUMN-LABEL "Max.!Age" FORMAT "X(3)":U
      ENTRY (Integer(QXTABLE.QXGender),"Same,Seperate") COLUMN-LABEL "Table!/Gender" FORMAT "X(10)":U
            COLUMN-FONT 4
      IF (QXTABLE.QXGender = "2") THEN ("") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,"+>9 years"))) 
 ELSE ("")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN (" x " + String(QXTABLE.QXFemaleLoading,">9.999"))  ELSE (""))) COLUMN-LABEL "Female Rate =!Male Rate Adjusted as" FORMAT "X(26)":U
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 116.6 BY 7.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW MAIN-WIN _FREEFORM
  QUERY RATES-BRW NO-LOCK DISPLAY
      ((IF NUM-ENTRIES(T-GTTYRATE.C-Order, ".") > 1 
           THEN (FILL(" ", NUM-ENTRIES(T-GTTYRATE.C-Order,".")))
           ELSE "") + 
       T-GTTYRATE.C-Desc ) COLUMN-LABEL " Cover Code and Description" FORMAT "X(69)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      T-GTTYRATE.RiskBased COLUMN-LABEL "Risk!Based?" COLUMN-FGCOLOR 12 COLUMN-FONT 8
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      (IF T-GTTYRATE.AgeRelated THEN "Loading" ELSE "Rate/mil") COLUMN-LABEL " T y p e" FORMAT "X(9)"
            COLUMN-FONT 4
      T-GTTYRATE.MaxSumIns COLUMN-LABEL " Maximum!Sum  Insured" COLUMN-FGCOLOR 9 COLUMN-FONT 8
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      T-GTTYRATE.FemaleLoading COLUMN-LABEL " Fem x" COLUMN-FGCOLOR 4 COLUMN-FONT 8
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      T-GTTYRATE.GB_Rates[1] COLUMN-LABEL "  Class   1" COLUMN-FONT 8
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-GTTYRATE.GB_Rates[2] COLUMN-LABEL "  Class   2" COLUMN-FONT 8
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-GTTYRATE.GB_Rates[3] COLUMN-LABEL "  Class   3" FORMAT " >>9.999"
            COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-GTTYRATE.GB_Rates[4] COLUMN-LABEL "  Class   4" COLUMN-FONT 8
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-GTTYRATE.MaxTermAge COLUMN-LABEL "Term!Age" FORMAT ">>9"
            COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-GTTYRATE.ComTermBased COLUMN-LABEL "Com%!/Term?" COLUMN-FGCOLOR 12 COLUMN-FONT 8
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-GTTYRATE.RIComPct COLUMN-LABEL "1st Year!R/I Com%" FORMAT ">>9.99%"
            COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-GTTYRATE.RIMaxCom COLUMN-LABEL "w/Maximum!Com %" FORMAT ">>9.99%"
            COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      T-GTTYRATE.RIRenComPct COLUMN-LABEL "Renewal!Com %" FORMAT ">>9.99%"
            COLUMN-FONT 8 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
  ENABLE
      T-GTTYRATE.RiskBased
      T-GTTYRATE.MaxSumIns
      T-GTTYRATE.FemaleLoading
      T-GTTYRATE.GB_Rates[1]
      T-GTTYRATE.GB_Rates[2]
      T-GTTYRATE.GB_Rates[3]
      T-GTTYRATE.GB_Rates[4]
      T-GTTYRATE.MaxTermAge 
      T-GTTYRATE.ComTermBased 
      T-GTTYRATE.RIComPct 
      T-GTTYRATE.RIMaxCom 
      T-GTTYRATE.RIRenComPct
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 151.6 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Benefits Rates".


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
         AT COL 28.01 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     QXTABLE.QX_Business AT ROW 13.38 COL 5 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Individual Only", "I":U,
"Group Only", "G":U,
"Individual and Group", "B":U
          SIZE 24.8 BY 2.57
          FGCOLOR 1 FONT 4
     QXTABLE.QXTPD AT ROW 6.76 COL 55.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Any Occupation", "A":U,
"Own Occupation", "O":U,
"Own or Similar Occupation", "S":U
          SIZE 29.4 BY 3.81 TOOLTIP "TPD Option"
          FGCOLOR 1 FONT 4
     QXTABLE.QXScope AT ROW 13.57 COL 42.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Have One Table for Both", "",
"Have Seperate Tables", "G":U
          SIZE 28 BY 2.1
          FGCOLOR 1 FONT 4
     QXTABLE.QXGroupLoading AT ROW 15.57 COL 69 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXTable AT ROW 3.14 COL 8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 26.8 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     QXTABLE.QXTblDesc AT ROW 4.43 COL 8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name" FORMAT "X(100)"
          VIEW-AS FILL-IN 
          SIZE 109 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     QXTABLE.QXType AT ROW 6.52 COL 5.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "1":U,
"Level Term", "2":U
          SIZE 14.8 BY 2.1 TOOLTIP "Table Type"
          FGCOLOR 4 FONT 4
     QXTABLE.QXMinAge AT ROW 8.81 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXPeriod AT ROW 10 COL 22.6 COLON-ALIGNED HELP
          "Maximum Term" DEBLANK  AUTO-RETURN 
          LABEL "Maximum Term" FORMAT ">9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXGender AT ROW 17 COL 5.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same for Both", "1":U,
"Seperate Tables", "2":U
          SIZE 20 BY 2.14 TOOLTIP "Same Table or Seperate Tables per Gender?"
          FGCOLOR 4 FONT 4
     QXTABLE.QXFemaleAge AT ROW 17 COL 69 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Female Age Deviation" FORMAT "->9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXFemaleLoading AT ROW 18.24 COL 69 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXNotes AT ROW 20 COL 4.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 79 BY 3.67
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 24.33 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 24.33 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 24.33 COL 55
     BN_Prev_Main AT ROW 24.33 COL 60.6
     BN_Next_Main AT ROW 24.33 COL 66.2
     BN_Last_Main AT ROW 24.33 COL 71.8
     B_HELP_MAIN AT ROW 24.33 COL 78.4 HELP
          "Help"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 160 BY 26.62
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     LC_QxDesc AT ROW 1.52 COL 3.8 NO-LABEL
     RECT-1 AT ROW 24.05 COL 2.4
     RECT-17 AT ROW 1.19 COL 2.6
     RECT-18 AT ROW 6.1 COL 2.6
     RECT-19 AT ROW 16.71 COL 2.6
     RECT-21 AT ROW 6.1 COL 2.6
     " Notes" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 19.29 COL 4.4
          FONT 4
     " Table Type" VIEW-AS TEXT
          SIZE 12.2 BY .71 AT ROW 5.71 COL 4
          FONT 4
     " Gender Option" VIEW-AS TEXT
          SIZE 15.4 BY .62 AT ROW 16.38 COL 4.2
          FONT 4
     " Scope" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 12.48 COL 5
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 160 BY 26.62
         FONT 8.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.29 COL 3.4 HELP
          "View Selected Record"
     B_Add AT ROW 1.29 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.29 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.29 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.29 COL 95.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.29 COL 101 HELP
          "Generate Reports"
     B_HELP AT ROW 1.29 COL 106.6 HELP
          "Help"
     Btn_Done AT ROW 1.29 COL 112.8 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.43 COL 25 COLON-ALIGNED NO-LABEL
     Btn_dumpRates AT ROW 2.81 COL 78 HELP
          "Save Treaty Rates to a Text File"
     Btn_LoadRIRates AT ROW 2.81 COL 86 HELP
          "Load Treaty Rates from a Text File"
     Btn_GroupRates AT ROW 2.81 COL 95.4 HELP
          "Group Benefits Rates"
     Btn_ViewRates AT ROW 2.81 COL 104.6 HELP
          "View Rates"
     Btn_EditRates AT ROW 2.81 COL 112.2 HELP
          "Edit Rates"
     CB_QxTables AT ROW 3.1 COL 2.6 HELP
          "Select Age Related Table Type"
     Bn_FreeCover AT ROW 4 COL 120.2 HELP
          "Define Treaty Free Cover"
     MAIN-BRW AT ROW 5.24 COL 2.6 HELP
          "Select Rates Table"
     QXTABLE.QXTPD AT ROW 5.48 COL 121 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Any Occupation", "A":U,
"Own Occupation", "O":U,
"Own or Similar Occupation", "S":U
          SIZE 30 BY 3.14 TOOLTIP "TPD Benefit Option"
          FGCOLOR 9 FONT 4
     QXTABLE.QX_Business AT ROW 8.86 COL 121 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Individual Only", "I":U,
"Group Only", "G":U,
"Individual and Group", "B":U
          SIZE 24.6 BY 2.48 TOOLTIP "Table Scope"
          FGCOLOR 4 FONT 4
     CB_Settings AT ROW 11.43 COL 127 COLON-ALIGNED HELP
          "Select Treaty Type"
     Btn_SaveRates AT ROW 12.71 COL 129 HELP
          "Save Treaty Rates to a Text File"
     Btn_LoadRates AT ROW 12.71 COL 137 HELP
          "Load Treaty Rates from a Text File"
     B_Cancel AT ROW 13 COL 120.6 HELP
          "Save Treaty Rates"
     B_SaveRates AT ROW 13 COL 147.8 HELP
          "Save Treaty Rates"
     RATES-BRW AT ROW 14.52 COL 2.6 HELP
          "Cover Rates"
     LC_RIPathCode AT ROW 4.52 COL 15.4 COLON-ALIGNED
     cPathName AT ROW 4.52 COL 33.6 NO-LABEL
     QXTABLE.QXTblDesc AT ROW 13.05 COL 15.4 COLON-ALIGNED FORMAT " X(120)"
           VIEW-AS TEXT 
          SIZE 95.8 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cCurrency AT ROW 13.76 COL 87.2 COLON-ALIGNED NO-LABEL
     cBenefit AT ROW 25.14 COL 15.4 COLON-ALIGNED
     RECT-23 AT ROW 5.24 COL 119.8
     TOOLBAR-RECT AT ROW 1.05 COL 2.6
     RECT-22 AT ROW 8.71 COL 119.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 160 BY 26.62
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-QXTABLE B "?" ? ims QXTABLE
      TABLE: T-GTTYRATE T "?" NO-UNDO ims GTTYRATE
      ADDITIONAL-FIELDS:
          FIELD C-Desc  AS CHAR LABEL "Description" FORMAT "X(90)"
          FIELD C-Order AS CHAR LABEL "Order" FORMAT "X(8)"
          FIELD C-Type  AS CHAR LABEL "Type" FORMAT "X(8)"
          FIELD ForceRiskBased AS LOG FORMAT "yes/no"
      END-FIELDS.
      TABLE: T-RATES T "?" NO-UNDO ims GTTYRATE
      ADDITIONAL-FIELDS:
          FIELD C-Desc  AS CHAR LABEL "Description" FORMAT "X(90)"
          FIELD C-Order AS CHAR LABEL "Order" FORMAT "X(8)"
          FIELD C-Type  AS CHAR LABEL "Type" FORMAT "X(8)"
          FIELD ForceRiskBased AS LOG FORMAT "yes/no"
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "R/I Path Age Related Rates Tables"
         COLUMN             = 1.2
         ROW                = 1.81
         HEIGHT             = 26.62
         WIDTH              = 160
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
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
/* BROWSE-TAB MAIN-BRW Bn_FreeCover MAIN-FRAME */
/* BROWSE-TAB RATES-BRW B_SaveRates MAIN-FRAME */
/* SETTINGS FOR BUTTON Btn_EditRates IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_GroupRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_GroupRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Btn_ViewRates IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "QXTABLE-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_ORDER IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Reports IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_SaveRates IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_SaveRates:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cBenefit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_QxTables IN FRAME MAIN-FRAME
   ALIGN-L 6                                                            */
/* SETTINGS FOR COMBO-BOX CB_Settings IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN cCurrency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cPathName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cPathName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_RIPathCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_RIPathCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       RATES-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 2.

/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "QXTABLE-FORM".

/* SETTINGS FOR FILL-IN LC_QxDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleLoading IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET QXTABLE.QXGender IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXGroupLoading IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXMinAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR QXTABLE.QXNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       QXTABLE.QXNotes:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN QXTABLE.QXPeriod IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR RADIO-SET QXTABLE.QXScope IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET QXTABLE.QXTPD IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       QXTABLE.QXTPD:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET QXTABLE.QXType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET QXTABLE.QX_Business IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "ORDER-HELP".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.QXTABLE"
     _Options          = "NO-LOCK"
     _Where[1]         = "QXTABLE.QXCode = LC_QxTable
 AND QXTABLE.QXTable = LC_RIPath"
     _FldNameList[1]   > ims.QXTABLE.QXTable
"QXTABLE.QXTable" "Qx Table" "X(17)" "character" ? 4 ? ? ? ? no ? no no "17.4" yes no no "U" "" ""
     _FldNameList[2]   > ims.QXTABLE.QXTblDesc
"QXTABLE.QXTblDesc" "Table Description" "X(33)" "character" ? ? 4 ? ? ? no ? no no "33.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"ENTRY (Integer(QXTABLE.QXType),""Yearly,Level Term"")" "Table!T y p e" "X(11)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"IF (QXTABLE.QXType =  ""1"" ) THEN ("""") ELSE (String(QXTABLE.QXMinAge,"">9""))" "Min.!Age" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"IF (QXTABLE.QXType =  ""1"" ) THEN (""120"") ELSE (String(QXTABLE.QXPeriod,"">9""))" "Max.!Age" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"ENTRY (Integer(QXTABLE.QXGender),""Same,Seperate"")" "Table!/Gender" "X(10)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF (QXTABLE.QXGender = ""2"") THEN ("""") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,""+>9 years""))) 
 ELSE ("""")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN ("" x "" + String(QXTABLE.QXFemaleLoading,"">9.999""))  ELSE ("""")))" "Female Rate =!Male Rate Adjusted as" "X(26)" ? ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear
                             AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK
             BY T-GTTYRATE.C-Order.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Where[1]         = "GTTYRATE.GT_Year = 0
 AND GTTYRATE.GB_Minor = LC_RIPath"
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* R/I Path Age Related Rates Tables */
DO:
   APPLY "CHOOSE" TO Btn_Done IN FRAME MAIN-FRAME.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON END-ERROR OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
   APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
   APPLY "CHOOSE" TO B_HELP_MAIN.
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
&Scoped-define SELF-NAME Bn_FreeCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FreeCover MAIN-WIN
ON CHOOSE OF Bn_FreeCover IN FRAME MAIN-FRAME /* Free Cover... */
DO:
    RUN FreeCover.
    ASSIGN FRAME MAIN-FRAME:Sensitive = yes
           FRAME MAIN-FRAME:Visible = yes.
    APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.  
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


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_EditingRates THEN DO:
      LL_Work = no.
      MESSAGE "You did Not Save Treaty Rates!" SKIP(1)
              "Leaving Now you'll LOOSE your Changes" SKIP(1)
              "   Sure you would like to Leave?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Leaving without Saving Rates!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   RUN CheckTTYCoherence.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LC_Action = "".
   APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_dumpRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_dumpRates MAIN-WIN
ON CHOOSE OF Btn_dumpRates IN FRAME MAIN-FRAME /* Save RI Tables  Rates... */
DO:
   RUN DumpRiTbl.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_EditRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_EditRates MAIN-WIN
ON CHOOSE OF Btn_EditRates IN FRAME MAIN-FRAME /* Edit Rates */
DO:
   IF NOT LL_RITable AND
      SUBSTR(QXTABLE.QxTable,1,1) = "_" THEN DO:
      MESSAGE "You Cannot Edit this Table Rates from Here!" SKIP(1)
              "Table belongs to R/I Path:" SUBSTR(QXTABLE.QxTable,2) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   RUN CheckRIPath.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF QXTABLE.QXType = "1"
      THEN RUN insur\re\QX1Temp.w ("Edit", BUFFER QXTABLE).
      ELSE RUN insur\re\QX2Temp.w ("Edit", BUFFER QXTABLE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_GroupRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_GroupRates MAIN-WIN
ON CHOOSE OF Btn_GroupRates IN FRAME MAIN-FRAME /* Group Benefits */
DO:
   RUN GroupTreaty.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadRates MAIN-WIN
ON CHOOSE OF Btn_LoadRates IN FRAME MAIN-FRAME /* Load Rates... */
DO:
   RUN LoadTreatyRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadRIRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadRIRates MAIN-WIN
ON CHOOSE OF Btn_LoadRIRates IN FRAME MAIN-FRAME /* Load RI Tables  Rates... */
DO:
   RUN LoadRiTbl.
   RUN OPEN_query.
   apply "value-changed" TO browse main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SaveRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SaveRates MAIN-WIN
ON CHOOSE OF Btn_SaveRates IN FRAME MAIN-FRAME /* Save Treaty Rates... */
DO:
   RUN SaveTreatyRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ViewRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ViewRates MAIN-WIN
ON CHOOSE OF Btn_ViewRates IN FRAME MAIN-FRAME /* View Rates */
DO:
   IF QXTABLE.QXType = "1"
      THEN RUN insur\re\QX1Temp.w ("View", BUFFER QXTABLE).
      ELSE RUN insur\re\QX2Temp.w ("View", BUFFER QXTABLE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LL_RITable THEN DO:
      RUN AddRIPathTable.
   END.
   ELSE DO:
      {incl\TM-ADD.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN RestoreSavedRates.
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
   IF NOT LL_RITable AND
      SUBSTR(QXTABLE.QxTable,1,1) = "_" THEN DO:
      MESSAGE "You Cannot Edit this Table from Here!" SKIP(1)
              "Table belongs to R/I Path:" SUBSTR(QXTABLE.QxTable,2) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   
   RUN CheckRIPath.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF LC_Focus = "M" THEN DO:
      {incl\TM-Edit.i}
   END.
   ELSE DO:
      RUN SaveTempRates.
      ASSIGN LL_Work = (iTTYear > 0)
             
LC_Action = "NO-CLOSE"
             T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = T-GTTYRATE.AgeRelated
             T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = LL_Work
             T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = no
             T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = LL_Work
             T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = LL_Work
             LL_EditingRates = yes.
      DISABLE {&LIST-6} Btn_SaveRates Btn_LoadRates WITH FRAME MAIN-FRAME.
      DISPLAY B_SaveRates B_Cancel WITH FRAME MAIN-FRAME.
      ENABLE B_SaveRates B_Cancel WITH FRAME MAIN-FRAME.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      QXTABLE.QXTPD:VISIBLE = (INDEX("24",QXTABLE.QXCode) > 0).
   END.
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


&Scoped-define SELF-NAME B_SaveRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SaveRates MAIN-WIN
ON CHOOSE OF B_SaveRates IN FRAME MAIN-FRAME /* Save Rates */
DO:
   RUN SaveTTYRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_QxTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QxTables MAIN-WIN
ON VALUE-CHANGED OF CB_QxTables IN FRAME MAIN-FRAME /* Table Family */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_QxTAbles, LC_QxList)
          LC_WORK = ENTRY(LI_WORK, LC_QxCodes)
          cQxCode = LC_WORK
          LC_QxDesc = ENTRY(LI_Work, LC_QxList).
   
   IF LC_WORK <> LC_QxTable THEN DO:
      ASSIGN LC_QxTable = LC_Work.
      CLOSE QUERY MAIN-BRW.
      RUN Open_Query.
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      END.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Settings
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Settings MAIN-WIN
ON VALUE-CHANGED OF CB_Settings IN FRAME MAIN-FRAME /* Select */
DO:
   ASSIGN CB_Settings
          LC_Work = CB_Settings:SCREEN-VALUE.
   IF LC_Work = "Individual Rates" THEN DO:
      ASSIGN iTTYear = 0.
   END.
   ELSE DO:
      ASSIGN iTTYear = RIPATH.Und_Year.
   END.
   RUN OpenRatesQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:

   IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_QxTables:INNER-LINES = 6.
   {incl\TM-MNEnt.i}
   IF NOT LL_CanEdit THEN DO:
      DISABLE B_Add B_Delete B_Edit WITH FRAME MAIN-FRAME.
   END.
   LC_Action = "NO-CLOSE".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  
 IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   
IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   
IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      RUN OpenRatesQuery.
      RUN Update_Buttons.
      DISABLE Btn_SaveRates Btn_LoadRates WITH FRAME MAIN-FRAME.
      ASSIGN LC_OldType   = QXTABLE.QXType 
             LC_OldGender = QXTABLE.QXGender
             LI_OldPeriod = QXTABLE.QXPeriod
             LI_OldMinAge = QXTABLE.QXMinAge
             LC_OldQxScope = QXTABLE.QXScope
             Btn_EditRates:SENSITIVE = LL_CanEdit AND (ENTRY(1,Btn_EditRates:PRIVATE-DATA) = "1")
             Bn_FreeCover:SENSITIVE  = QXTABLE.QXCode = "1" AND QXTABLE.QX_Business <> "I" AND 
                                       LL_CanEdit AND (ENTRY(1,Bn_FreeCover:PRIVATE-DATA) = "1")
             Btn_ViewRates:SENSITIVE = (ENTRY(1,Btn_ViewRates:PRIVATE-DATA) = "1")
             Btn_GroupRates:SENSITIVE = (ENTRY(1,Btn_GroupRates:PRIVATE-DATA) = "1") AND
                                        QXTABLE.QX_Business <> "I".
      IF INDEX("24", QXTABLE.QxCode) > 0 THEN DO:
         DISPLAY QXTABLE.QxTPD WITH FRAME MAIN-FRAME.
         ENABLE  QXTABLE.QxTPD WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE QXTABLE.QxTPD IN FRAME MAIN-FRAME.
      END.
      DISPLAY QXTABLE.QX_Business WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN Btn_EditRates:SENSITIVE = no
             Btn_ViewRates:SENSITIVE = no
             Btn_GroupRates:SENSITIVE = no
             Bn_FreeCover:SENSITIVE = no
             QXTABLE.QXTblDesc:SCREEN-VALUE = ""
             LC_OldType   = ""
             LC_OldGender = ""
             LI_OldPeriod = 0
             LI_OldMinAge = 0
             LC_OldQxScope = "".
      CLOSE QUERY RATES-BRW.
      HIDE QXTABLE.QxTPD QXTABLE.QX_Business IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME QXTABLE.QXGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXGender MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXGender IN FRAME MAIN-UPDATE-FRAME /* Gender */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXFemaleAge:SENSITIVE     = yes
             QXTABLE.QXFemaleLoading:SENSITIVE = yes.
      DISPLAY QXTABLE.QXFemaleAge
              QXTABLE.QXFemaleLoading.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXFemaleAge               = 0
             QXTABLE.QXFemaleLoading           = 1
             QXTABLE.QXFemaleAge:SENSITIVE     = no
             QXTABLE.QXFemaleLoading:SENSITIVE = no.
      DISPLAY QXTABLE.QXFemaleAge
              QXTABLE.QXFemaleLoading.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXMinAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXMinAge MAIN-WIN
ON LEAVE OF QXTABLE.QXMinAge IN FRAME MAIN-UPDATE-FRAME /* Minimum Age */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 1 THEN DO:
      MESSAGE "Invalid Minimum Age!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXPeriod MAIN-WIN
ON LEAVE OF QXTABLE.QXPeriod IN FRAME MAIN-UPDATE-FRAME /* Maximum Term */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 80 THEN DO:
      MESSAGE "Maximum Term Allowed is 80 Years"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} < QXTABLE.QxMinAge THEN DO:
      MESSAGE "Invalid Maximum Term!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXScope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXScope MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXScope IN FRAME MAIN-UPDATE-FRAME /* Scope */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXGroupLoading:SENSITIVE = (QXTABLE.QX_Business = "B").
      DISPLAY QXTABLE.QXGroupLoading.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXGroupLoading = 1
             QXTABLE.QXGroupLoading:SENSITIVE = no.
      DISPLAY QXTABLE.QXGroupLoading.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTable MAIN-WIN
ON ENTRY OF QXTABLE.QXTable IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   IF QXTABLE.QXCode <> "2" THEN DO:
      HIDE QXTABLE.QXTPD IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      DISPLAY QXTABLE.QXTPD WITH FRAME MAIN-UPDATE-FRAME.
      ENABLE  QXTABLE.QXTPD WITH FRAME MAIN-UPDATE-FRAME.
   END.
   APPLY "VALUE-CHANGED" TO QXTABLE.QXType.
   APPLY "VALUE-CHANGED" TO QXTABLE.QXGender.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTable MAIN-WIN
ON LEAVE OF QXTABLE.QXTable IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.QXCode = LC_QxTable AND ~
    MAIN-BUFFER.QXTable = {&SELF-NAME}:SCREEN-VALUE
   IF SUBSTR({&SELF-NAME}:SCREEN-VALUE,1,1) = "_" THEN DO:
      MESSAGE "Invalid Table Name!" SKIP(1)
              "Cannot start with Underscore; these" SKIP
              "are Reserved for R/I Treaty Tables!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-MUniq.i}
   ASSIGN {&SELF-NAME}.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTblDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTblDesc MAIN-WIN
ON ENTRY OF QXTABLE.QXTblDesc IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   IF LC_Action = "Edit" THEN DO:
      IF LL_RITable THEN DO:
         ASSIGN QXTABLE.QXType = "1"
                QXTABLE.QXType:SCREEN-VALUE = "1"
             /* LL_Work = QXTABLE.QXType:DISABLE("Level Term") */
                .
      END.
      ELSE DO:
         LL_Work = QXTABLE.QXType:ENABLE("Level Term").
      END.
      APPLY "VALUE-CHANGED" TO QXTABLE.QXType.
      APPLY "VALUE-CHANGED" TO QXTABLE.QX_Business.
      APPLY "VALUE-CHANGED" TO QXTABLE.QXGender.
   END.
   IF QXTABLE.QXCode <> "2" THEN DO:
      HIDE QXTABLE.QXTPD IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      DISPLAY QXTABLE.QXTPD WITH FRAME MAIN-UPDATE-FRAME.
      DISABLE QXTABLE.QXTPD WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTblDesc MAIN-WIN
ON LEAVE OF QXTABLE.QXTblDesc IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTPD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTPD MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXTPD IN FRAME MAIN-UPDATE-FRAME /* TPD Options */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME QXTABLE.QXTPD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTPD MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXTPD IN FRAME MAIN-FRAME /* TPD Options */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME QXTABLE.QXType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXType MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXPeriod = 1
             QXTABLE.QXPeriod:SENSITIVE = no
             QXTABLE.QXMinAge = 1
             QXTABLE.QXMinAge:SENSITIVE = no.
      DISPLAY QXTABLE.QXPeriod
              QXTABLE.QxMinAge.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXPeriod = (IF LC_Action = "Add" THEN 80 ELSE QXTABLE.QXPeriod)
             QXTABLE.QXPeriod:SENSITIVE = yes
             QXTABLE.QXMinAge = (IF LC_Action = "Add" THEN 20 ELSE QXTABLE.QXMinAge)
             QXTABLE.QXMinAge:SENSITIVE = yes.
      DISPLAY QXTABLE.QXPeriod
              QXTABLE.QxMinAge.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QX_Business
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QX_Business MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QX_Business IN FRAME MAIN-UPDATE-FRAME /* Business */
DO:
   ASSIGN QXTABLE.QX_Business.
   IF LC_QxTable <> "1" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.QXCode = "1"
                         AND MAIN-BUFFER.QxTable = LC_RIPath NO-LOCK NO-ERROR.
      IF QXTABLE.QX_Business <> MAIN-BUFFER.QX_Business THEN DO:
         MESSAGE LC_QxDesc "Table MUST have the Same Scope" SKIP
                 "As the Treaty Mortality Table!" SKIP(1)
                 "I Shall Set it as Such." SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         QXTABLE.QX_Business = MAIN-BUFFER.QX_Business.
         DISPLAY QXTABLE.QX_Business WITH FRAME MAIN-UPDATE-FRAME.
      END.
   END.
   IF QXTABLE.QX_Business <> "B" THEN DO:
      ASSIGN QXTABLE.QXScope:SCREEN-VALUE = ""
             QXTABLE.QXScope:SENSITIVE = no
             QXTABLE.QXGroupLoading:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN QXTABLE.QXScope:SCREEN-VALUE = QXTABLE.QXScope
             QXTABLE.QXScope:SENSITIVE = yes.
   END.
   APPLY "VALUE-CHANGED" TO QXTABLE.QXScope.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME QXTABLE.QX_Business
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QX_Business MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QX_Business IN FRAME MAIN-FRAME /* Business */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON END-ERROR OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_EditingRates THEN DO:
      APPLY "CHOOSE" TO B_Cancel IN FRAME MAIN-FRAME.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON ENTRY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Action = "NO-CLOSE"
          LC_Focus = "R".

   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-WIN
ON VALUE-CHANGED OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-GTTYRATE THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN B_Add:SENSITIVE = no
             B_Delete:SENSITIVE = no
             B_Edit:SENSITIVE = LL_CanEdit AND (QXTABLE.QXCode = "1")
             Btn_LoadRates:SENSITIVE = LL_CanEdit AND (QXTABLE.QXCode = "1") AND NOT LL_EditingRates 
             Btn_SaveRates:SENSITIVE = LL_CanEdit AND (QXTABLE.QXCode = "1") AND NOT LL_EditingRates
             cBenefit = T-GTTYRATE.C-Desc.
      IF LL_EditingRates THEN DO:
         T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = T-GTTYRATE.ForceRiskBased.
      END.
      ELSE DO:
         T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = yes.
      END.
      DISPLAY cBenefit WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE cBenefit IN FRAME MAIN-FRAME.
      DISABLE Btn_SaveRates Btn_LoadRates WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_QxTables:LIST-ITEMS IN FRAME MAIN-FRAME = LC_QxList
       CB_QxTables = ENTRY(1, LC_QxList)
       LC_QxTable  = ENTRY(1, LC_QxCodes)
       LC_QxDesc   = ENTRY(1, LC_QxList)
       LI_TtyYear  = RIPATH.Und_Year
       LL_RITable  = yes
       LC_RIPath   = ""  
       LC_RIPathCode = "".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\QxRITable.msc}             /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddRIPathTable MAIN-WIN 
PROCEDURE AddRIPathTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_QxTable <> "1" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.QXCode = "1"
                         AND MAIN-BUFFER.QxTable = LC_RIPath NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "prior to Creating a" CB_QxTables:SCREEN-VALUE "for R/I Path:" LC_RIPathCode SKIP
                 "The Mortality Table for Same Treaty MUST BE Created First!" SKIP(1)
                 "Please Create it and Retry." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      cMortalityBusiness = MAIN-BUFFER.Qx_Business.
   END.
   LL_Work = no.
   MESSAGE "This will Create a" CB_QxTables:SCREEN-VALUE "for R/I Path:" LC_RIPathCode SKIP
           "then you'll be able to Edit its Values." SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Creating R/I Path Rates Table..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   IF CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.QXCode = LC_QxTable
                                   AND MAIN-BUFFER.QxTable BEGINS LC_RIPath NO-LOCK) THEN DO:
      MESSAGE CB_QxTables:SCREEN-VALUE "for R/I Path:" LC_RIPathCode SKIP
              "Named:" LC_RIPath "Already Exists!" SKIP(1)
               "R/I Path can have only One Such Table." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
 
   IF INDEX("24", cQxCode) > 0 THEN DO:
      FOR EACH CODES WHERE CODES.Tbl_Name = "_TPD-OPTIONS" NO-LOCK:
          /* MESSAGE CODES.Code "-" CODES.Eng_Full. */
          CREATE QXTABLE.
          ASSIGN QXTABLE.QXCode = LC_QxTable
                 QXTABLE.QXTable = LC_RIPath + "-" + CODES.Code
                 QXTABLE.QXTblDesc = CB_QxTables:SCREEN-VALUE + " (" + CODES.Eng_Full + 
                                     ") for R/I Path: " + SUBSTR(LC_RIPath,2)
                 QXTABLE.QXType = "1"
                 QXTABLE.QxGender = "1"
                 QXTABLE.QxScope  = ""
                 QXTABLE.QxPeriod = 1
                 QXTABLE.QxMinAge = 1
                 QXTABLE.QXTPD = CODES.Code
                 QXTABLE.QxNotes = "".
          RUN MAIN-AFTER-EDIT.
      END.   
   END.
   ELSE DO:
      CREATE QXTABLE.
      ASSIGN QXTABLE.QXCode = LC_QxTable
             QXTABLE.QXTable = LC_RIPath + cTPD
             QXTABLE.QXTblDesc = CB_QxTables:SCREEN-VALUE + " for R/I Path: " + SUBSTR(LC_RIPath,2)
             QXTABLE.QXType = "1"
             QXTABLE.QxGender = "1"
             QXTABLE.QxScope  = ""
             QXTABLE.QxPeriod = 1
             QXTABLE.QxMinAge = 1
             QXTABLE.QxNotes = "".
      RUN MAIN-AFTER-EDIT.
   END.
   MESSAGE CB_QxTables:SCREEN-VALUE "for R/I Path:" SUBSTR(LC_RIPath,2) SKIP
           "was Created. Please Use the [ Edit ] Button to Update this Table." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRIPath MAIN-WIN 
PROCEDURE CheckRIPath :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF RIPATH.Path_Status > "1" THEN DO:
      LL_Work = no.
      MESSAGE "Attention!" GC_UserID SKIP(1)
              "The R/I Path is Active and in Use, Changing Any" SKIP
              "Information will Not Change any Already Written" SKIP
              "Business.  In Addition, Action will be Logged and" SKIP
              "Reported." SKIP(1)
              "           Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
      LC_Work = "_" + RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999").
      RUN DBSysLog IN DQ-LIB1 ("R/I", "QxTables", 55, 
          "Age Related Rates of: " + LC_Work + " - " + RIPATH.RIPathName + " Was Edited.").
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckTTYCoherence MAIN-WIN 
PROCEDURE CheckTTYCoherence :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.QXCode = "1"
                      AND MAIN-BUFFER.QxTable = LC_RIPath NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              "No Treaty Table(s) were Created!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   LL_Work = no.
   FOR EACH B-QXTABLE WHERE B-QXTABLE.QXCode > "1"
                        AND B-QXTABLE.QXTable BEGINS LC_RIPath NO-LOCK:
       IF B-QXTABLE.Qx_Business <> MAIN-BUFFER.Qx_Business THEN DO:
          LL_Work = yes.
          MESSAGE "One or More Table has a Scope that is"
                  "Different from the Treaty Mortality Table!" SKIP(1)
                  "Please Re-Edit these Tables Before Leaving!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          LEAVE.
       END.
   END.
   IF LL_Work THEN RETURN "ERROR".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRiTbl MAIN-WIN 
PROCEDURE DumpRiTbl :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   DEF VAR LC_Tfilename AS CHAR NO-UNDO.
   DEF VAR LC_Rfilename AS CHAR NO-UNDO.
   DEF BUFFER bqxtable FOR qxtable.
   
   ASSIGN LC_TFilename = CAPS("TTY-RITable" + "-" + QXTABLE.QxTable + ".TXT").
   ASSIGN LC_RFilename = CAPS("TTY-RIRates" + "-" + QXTABLE.QxTable + ".TXT").
   
   SYSTEM-DIALOG GET-FILE LC_TFilename
             ASK-OVERWRITE SAVE-AS
           TITLE "Choose File where to Dump RI Table ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   SYSTEM-DIALOG GET-FILE LC_RFilename
             ASK-OVERWRITE SAVE-AS
           TITLE "Choose File where to Dump RI Rates ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   OUTPUT STREAM T-STREAM TO VALUE(LC_TFilename) NO-ECHO.
   OUTPUT STREAM R-STREAM TO VALUE(LC_RFilename) NO-ECHO.
      
   FOR EACH QXTABLE WHERE QXTABLE.QXTable   BEGINS LC_RIPATH NO-LOCK,
       EACH QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QXCode AND
                          QXRATES.QX_Table  = QXTABLE.QXTable
        NO-LOCK BREAK BY QXRATES.QX_Code 
                      BY QXRATES.QX_Table  :

        IF  FIRST-OF (QXRATES.QX_Table) THEN DO:
            EXPORT STREAM T-STREAM QXTABLE.
        END.
        EXPORT STREAM R-STREAM QXRATES.

   END.
   OUTPUT STREAM T-STREAM CLOSE.
   OUTPUT STREAM R-STREAM CLOSE.

   MESSAGE "RI Tables were Dumped to File: " LC_TFilename SKIP
           "RI Rates  were Dumped to File: " LC_RFilename
         VIEW-AS ALERT-BOX INFORMATION.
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
  DISPLAY CB_QxTables CB_Settings cCurrency cBenefit 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QXTPD QXTABLE.QX_Business QXTABLE.QXTblDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Btn_dumpRates Btn_LoadRIRates Btn_ViewRates Btn_EditRates CB_QxTables 
         Bn_FreeCover MAIN-BRW QXTABLE.QXTPD QXTABLE.QX_Business CB_Settings 
         Btn_SaveRates Btn_LoadRates RATES-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_QxDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QX_Business QXTABLE.QXScope QXTABLE.QXGroupLoading 
          QXTABLE.QXTable QXTABLE.QXTblDesc QXTABLE.QXType QXTABLE.QXMinAge 
          QXTABLE.QXPeriod QXTABLE.QXGender QXTABLE.QXFemaleAge 
          QXTABLE.QXFemaleLoading QXTABLE.QXNotes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE QXTABLE.QX_Business QXTABLE.QXScope QXTABLE.QXGroupLoading 
         QXTABLE.QXTable QXTABLE.QXTblDesc QXTABLE.QXType QXTABLE.QXMinAge 
         QXTABLE.QXPeriod QXTABLE.QXGender QXTABLE.QXFemaleAge 
         QXTABLE.QXFemaleLoading QXTABLE.QXNotes B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         RECT-1 RECT-17 RECT-18 RECT-19 RECT-21 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FreeCover MAIN-WIN 
PROCEDURE FreeCover :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:  
   ASSIGN FRAME MAIN-UPDATE-FRAME:Visible = no
          FRAME ORDER-FRAME:Visible = no
          FRAME MAIN-FRAME:Sensitive = no
          FRAME MAIN-FRAME:Visible = no
          GH_MENU-ITEM = ?
          GI_RUNNING   = GI_RUNNING + 1.
   RUN insur\re\freecovr.w (LI_TtyYear, MAIN-WIN).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GroupTreaty MAIN-WIN 
PROCEDURE GroupTreaty :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN insur\re\GrpTTY.w.
   ASSIGN MAIN-WIN:VISIBLE = yes.
   CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadRiTbl MAIN-WIN 
PROCEDURE LoadRiTbl :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DEFINE VAR LC_file AS CHAR NO-UNDO.  
 DEF VAR LC_nwqxtbl AS CHAR NO-UNDO.
 
 FOR EACH t-qxtable:
     DELETE t-qxtable.
 END.
 FOR EACH t-qxrates:
     DELETE t-qxrates.
 END.

  MESSAGE "Attention: RI Tables Must be imported Before RI Rates."  VIEW-AS ALERT-BOX INFORMATION BUTTONS OK.
 /********Creating QXTABLE ********************/
   /*ASSIGN LC_File = CAPS("TTY-RITable" + "-" + QXTABLE.QxTable + ".TXT").*/
   SYSTEM-DIALOG GET-FILE LC_File
           TITLE "Choose RI TABLE File to load ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
      MUST-EXIST
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   INPUT FROM VALUE(LC_File).
   REPEAT:
      ASSIGN LC_nwqxtbl = LC_ripath.
      CREATE t-qxtable.
      IMPORT t-qxtable NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         INPUT CLOSE.
         MESSAGE "The Following Error Occured during the Load Process!" SKIP(1)
                 ERROR-STATUS:GET-MESSAGE(1) SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF num-entries(t-qxtable.qxtable,"-") >= 3 THEN ASSIGN lc_nwqxtbl = REPLACE(t-qxtable.qxtable,ENTRY(2,t-qxtable.qxtable,"-"),ENTRY(2,LC_ripath,"-")).
      ASSIGN t-QXTABLE.QxTable = LC_nwqxtbl  NO-ERROR.   
      RELEASE t-qxtable.
   END.
   INPUT CLOSE.
   
   FOR EACH t-qxtable:
       IF t-qxtable.qxtable = "" THEN NEXT.
       FIND qxtable WHERE qxtable.qxtable =  t-qxtable.qxtable AND 
                          qxtable.qxcode = t-qxtable.qxcode EXCLUSIVE NO-WAIT NO-ERROR.
       IF AVAILABLE qxtable THEN DO:
          MESSAGE "Table " t-qxtable.qxtable " with code " + qxtable.qxcode +  " already Exist !" SKIP 
                  "Do you Want to replace it?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE ll_work AS LOGICAL.
          IF ll_work THEN DELETE qxtable.
          ELSE NEXT.
       END.
       CREATE qxtable.
       BUFFER-COPY t-qxtable TO qxtable.
   END.

/***********Creating QXRATES***********/
 /*ASSIGN LC_File = CAPS("TTY-RIRates" + "-" + QXTABLE.QxTable + ".TXT").*/
   SYSTEM-DIALOG GET-FILE LC_File
           TITLE "Choose RI RATES File to load ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
      MUST-EXIST
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   INPUT FROM VALUE(LC_File).
   REPEAT:
      ASSIGN LC_nwqxtbl = LC_ripath.
      CREATE t-qxrates.
      IMPORT t-qxrates NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         INPUT CLOSE.
         MESSAGE "The Following Error Occured during the Load Process!" SKIP(1)
                 ERROR-STATUS:GET-MESSAGE(1) SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF num-entries(t-qxrates.qx_table,"-") >= 3 THEN ASSIGN lc_nwqxtbl = REPLACE(t-qxrates.qx_table,ENTRY(2,t-qxrates.qx_table,"-"),ENTRY(2,LC_ripath,"-")) .
      ASSIGN t-QXRATES.Qx_Table = LC_nwqxtbl  NO-ERROR.   
      RELEASE t-qxrates.
   END.
   INPUT CLOSE.
   FOR EACH t-qxrates:
       IF t-qxrates.qx_table = "" THEN NEXT.
       FIND qxrates WHERE qxrates.qx_table = t-qxrates.qx_table AND 
                          qxrates.qx_code  = t-qxrates.qx_code  AND
                          qxrates.qx_gender = t-qxrates.qx_gender AND 
                          qxrates.qx_age    = t-qxrates.qx_age  
                        EXCLUSIVE NO-WAIT NO-ERROR.
       IF AVAILABLE qxrates THEN DO:
          MESSAGE "Rates Table " t-qxrates.qx_table " code " + t-qxrates.qx_code +
                  " Gender " + t-qxrates.qx_gender + " Age " + string(t-qxrates.qx_age) + 
                  " already Exist !" SKIP 
                  "Do you Want to replace it?" VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE ll_ans AS LOGICAL.
          IF ll_ans THEN DELETE qxrates.
          ELSE NEXT.
       END.
       CREATE qxrates.
       BUFFER-COPY t-qxrates TO qxrates.
   END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTreatyRates MAIN-WIN 
PROCEDURE LoadTreatyRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File AS CHAR NO-UNDO.
DEF VAR cTab  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN SaveTempRates.
   FOR EACH T-GTTYRATE:
       DELETE T-GTTYRATE.
   END.
   ASSIGN LC_File = CAPS("TTY-RATES-" + QXTABLE.QxTable + ".TXT")
          cTab = chr(9).
   SYSTEM-DIALOG GET-FILE LC_File
           TITLE "Choose Treaty Rates File to load ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
      MUST-EXIST
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   INPUT FROM VALUE(LC_File).
   REPEAT WITH FRAME MAIN-FRAME:
      CREATE T-GTTYRATE.
      IMPORT T-GTTYRATE NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         INPUT CLOSE.
         MESSAGE "The Following Error Occured during the Load Process!" SKIP(1)
                 ERROR-STATUS:GET-MESSAGE(1) SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RUN RestoreSavedRates.
         RETURN "ERROR".
      END.
      T-GTTYRATE.GT_Year = iTTYear.
   END.
   INPUT CLOSE.
   FOR EACH T-GTTYRATE:
       IF T-GTTYRATE.GB_Minor = "" THEN DO:
          DELETE T-GTTYRATE.
       END.
   END.
   FOR EACH T-GTTYRATE:
       /*MESSAGE T-GTTYRATE.GT_Year SKIP
               T-GTTYRATE.GB_Minor.*/
       FIND BT-GTTYRATE WHERE RECID(BT-GTTYRATE) = RECID(T-GTTYRATE) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE BT-GTTYRATE THEN DO:
          ASSIGN BT-GTTYRATE.GT_Year = iTTYear
                 BT-GTTYRATE.GB_Minor = LC_RIPath.
       END.
   END.
   

   IF iTTYear = 0 THEN DO:
      OPEN QUERY RATES-BRW 
             FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear
                                   AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK
                   BY T-GTTYRATE.C-Order.
   END.
   ELSE DO:
      OPEN QUERY RATES-BRW 
             FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear NO-LOCK
                   BY T-GTTYRATE.C-Order.
   END.

   IF AVAILABLE  T-GTTYRATE THEN DO:
       ASSIGN T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = T-GTTYRATE.AgeRelated
              T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = no
              T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = no
              LL_EditingRates = yes.
   END.
   DISABLE {&LIST-6} Btn_SaveRates Btn_LoadRates WITH FRAME MAIN-FRAME.
   DISPLAY B_SaveRates B_Cancel WITH FRAME MAIN-FRAME.
   ENABLE B_SaveRates B_Cancel WITH FRAME MAIN-FRAME.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenRatesQuery MAIN-WIN 
PROCEDURE OpenRatesQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF QXTABLE.QX_Business = "I" THEN DO:
      ASSIGN iTTYear = 0
             CB_Settings:SCREEN-VALUE = "Individual Rates"
             CB_Settings:SENSITIVE = no.

   END.
   ELSE DO:
      IF QXTABLE.QX_Business = "G" THEN DO:
         ASSIGN iTTYear = RIPATH.Und_Year
                CB_Settings:SCREEN-VALUE = "Group Rates"
                CB_Settings:SENSITIVE = no.
      END.
      ELSE DO:
         ASSIGN CB_Settings:SENSITIVE = yes.
      END.
   END.
   IF NOT CAN-FIND(FIRST T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear
                                      AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK) THEN DO:
      IF iTTYear = 0 THEN DO:
         RUN SetTTYRates.
      END.
      ELSE DO:
         RUN SetGroupTTYRates.
      END.
   END.
   IF iTTYear = 0 THEN DO:
      OPEN QUERY RATES-BRW 
             FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear
                                   AND T-GTTYRATE.GB_Minor = LC_RIPath NO-LOCK
                   BY T-GTTYRATE.C-Order.
   END.
   ELSE DO:
      OPEN QUERY RATES-BRW 
             FOR EACH T-GTTYRATE WHERE T-GTTYRATE.GT_Year = iTTYear NO-LOCK
                   BY T-GTTYRATE.C-Order.
   END.
   APPLY "VALUE-CHANGED" TO RATES-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF INDEX("24", cQxCode) > 0 THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH QXTABLE WHERE QXTABLE.QXCode = LC_QxTable
                                AND QXTABLE.QXTable BEGINS LC_RIPath NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH QXTABLE WHERE QXTABLE.QXCode = LC_QxTable
                                AND QXTABLE.QXTable = LC_RIPath NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RestoreSavedRates MAIN-WIN 
PROCEDURE RestoreSavedRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you Want to UNDO you Last Changes?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Restoring Rates..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   FOR EACH T-GTTYRATE:
       DELETE T-GTTYRATE.
   END.
   FOR EACH T-RATES NO-LOCK:
       CREATE T-GTTYRATE.
       BUFFER-COPY T-RATES
                TO T-GTTYRATE.
   END.
   ASSIGN T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          LL_EditingRates = no.
   HIDE B_SaveRates B_Cancel IN FRAME MAIN-FRAME.
   ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTempRates MAIN-WIN 
PROCEDURE SaveTempRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_RecID AS RECID NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LR_RecID = RECID(T-GTTYRATE).
   FOR EACH T-RATES:
       DELETE T-RATES.
   END.
   FOR EACH T-GTTYRATE NO-LOCK:
       CREATE T-RATES.
       BUFFER-COPY T-GTTYRATE
                TO T-RATES.
   END.
   REPOSITION RATES-BRW TO RECID LR_RecID NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTreatyRates MAIN-WIN 
PROCEDURE SaveTreatyRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File      AS CHAR   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_File = CAPS("TTY-RATES" + "-" + QXTABLE.QxTable + ".TXT").
   SYSTEM-DIALOG GET-FILE LC_File
             ASK-OVERWRITE SAVE-AS
           TITLE "Choose File where to Dump Treaty Rates ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   OUTPUT STREAM D-STREAM TO VALUE(LC_File) NO-ECHO.
   FOR EACH T-GTTYRATE:
      EXPORT STREAM D-STREAM
             T-GTTYRATE.  
   END.
   OUTPUT STREAM D-STREAM CLOSE.
   MESSAGE "Treaty Rates were Dumped to File:" LC_File
         VIEW-AS ALERT-BOX INFORMATION.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTTYRates MAIN-WIN 
PROCEDURE SaveTTYRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN ValidateRates.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   SAVE-RATES:
   DO TRANSACTION
      ON ERROR  UNDO SAVE-RATES, RETURN "ERROR"
      ON ENDKEY UNDO SAVE-RATES, RETURN "ERROR"
      ON QUIT   UNDO SAVE-RATES, RETURN "ERROR"
      ON STOP   UNDO SAVE-RATES, RETURN "ERROR":
      FOR EACH T-GTTYRATE NO-LOCK:
          FIND GTTYRATE WHERE GTTYRATE.GT_Year  = T-GTTYRATE.GT_Year
                          AND GTTYRATE.GB_Minor = T-GTTYRATE.GB_Minor
                          AND GTTYRATE.GB_OptID = T-GTTYRATE.GB_OptID NO-ERROR.
          IF NOT AVAILABLE GTTYRATE THEN DO:
             CREATE GTTYRATE.
          END.
          BUFFER-COPY T-GTTYRATE
                   TO   GTTYRATE.
      END.
   END.
   ASSIGN T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          LL_EditingRates = no.
   HIDE B_SaveRates B_Cancel IN FRAME MAIN-FRAME.
   ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetGroupTTYRates MAIN-WIN 
PROCEDURE SetGroupTTYRates :
/*------------------------------------------------------------------------------
  Purpose: Set Individual Treaties GTTYRATE Records
------------------------------------------------------------------------------*/
DEF VAR cCover AS CHAR NO-UNDO.
DEF VAR i      AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-GTTYRATE:
       DELETE T-GTTYRATE.
   END.
   FOR EACH GBOPTION WHERE GBOPTION.GB_Minor < "2" NO-LOCK,
       EACH GBENEFIT WHERE GBENEFIT.GB_Minor = GBOPTION.GB_Minor NO-LOCK:
       FIND GTTYRATE WHERE GTTYRATE.GT_Year  = RIPATH.Und_Year
                       AND GTTYRATE.GB_Minor = GBOPTION.GB_Minor
                       AND GTTYRATE.GB_OptID = GBOPTION.GB_OptID NO-LOCK NO-ERROR.
       IF NOT AVAILABLE GTTYRATE THEN DO:
          CREATE T-GTTYRATE.
          ASSIGN T-GTTYRATE.GT_Year      = RIPATH.Und_Year
                 T-GTTYRATE.GB_Minor     = GBOPTION.GB_Minor
                 T-GTTYRATE.GB_OptID     = GBOPTION.GB_OptID 
                 T-GTTYRATE.RI_Bord_Rate = 1
                 T-GTTYRATE.GB_Rates     = 0.
       END.
       ELSE DO:
          CREATE T-GTTYRATE.
          BUFFER-COPY   GTTYRATE
                   TO T-GTTYRATE.
       END.
       cCover = ENTRY(1, GBOPTION.CoverList).
       FIND CODES WHERE CODES.Tbl_Name = "_GROUP-COVERS"
                    AND CODES.Code = cCover NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CODES THEN DO:
          MESSAGE "Could Not Find Group Cover [" cCover + "]" SKIP(1)
                  "Group Module Needs Setting!" SKIP(1)
                  "   Please Call Data Quest" SKIP
                  "Sorry for this Inconvenience" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       ASSIGN T-GTTYRATE.RiskBased = yes
              T-GTTYRATE.RiskType = ENTRY(1,CODES.Repl_With)
              T-GTTYRATE.DeathCover = (ENTRY(2,CODES.Repl_With) = "DTH")
              T-GTTYRATE.AgeRelated = (CODES.Frn_Short = "Q")                 
              T-GTTYRATE.ForceRiskBased = yes
              T-GTTYRATE.C-Type = (IF CODES.Frn_Short = "Q" THEN "Loading" ELSE "Rate/1000")
              T-GTTYRATE.C-Order = GBOPTION.GB_Minor + "." + GBOPTION.GB_OptID
              T-GTTYRATE.C-Desc = T-GTTYRATE.C-Order + " - " + GBENEFIT.GB_EngDesc +
                                  " " + GBOPTION.GB_OptEng + " (" + CODES.Code + ")".
   END.

   ASSIGN T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTTYRates MAIN-WIN 
PROCEDURE SetTTYRates :
/*------------------------------------------------------------------------------
  Purpose: Set Individual Treaties GTTYRATE Records
------------------------------------------------------------------------------*/
DEF VAR cOptList  AS CHAR NO-UNDO.
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.
DEF VAR i      AS INT  NO-UNDO.
DEF VAR nEntries AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-GTTYRATE:
       DELETE T-GTTYRATE.
   END.
   ASSIGN cList = "".
   FOR EACH CODES WHERE CODES.Tbl_Name = "_LIFE-COVERS" NO-LOCK:
       FIND GTTYRATE WHERE GTTYRATE.GT_Year  = 0
                       AND GTTYRATE.GB_Minor = LC_RIPath
                       AND GTTYRATE.GB_OptID = CODES.Code NO-LOCK NO-ERROR.
       IF NOT AVAILABLE GTTYRATE THEN DO:
          CREATE T-GTTYRATE.
          ASSIGN T-GTTYRATE.GT_Year  = 0
                 T-GTTYRATE.GB_Minor = LC_RIPath
                 T-GTTYRATE.GB_OptID = CODES.Code
                 T-GTTYRATE.C-Order  = CODES.Eng_Short
                 T-GTTYRATE.RiskBased = (CODES.Arb_Short = "Y")
                 T-GTTYRATE.RiskType = ENTRY(1,CODES.Repl_With)
                 T-GTTYRATE.DeathCover = (ENTRY(2,CODES.Repl_With) = "DTH")
                 T-GTTYRATE.ForceRiskBased = T-GTTYRATE.RiskBased
                 T-GTTYRATE.AgeRelated = (CODES.Frn_Short = "Q")
                 T-GTTYRATE.C-Type = (IF CODES.Frn_Short = "Q" THEN "Loading" ELSE "Rate/1000").
       END.
       ELSE DO:
          CREATE T-GTTYRATE.
          BUFFER-COPY   GTTYRATE
                   TO T-GTTYRATE
               ASSIGN T-GTTYRATE.C-Order = CODES.Eng_Short
                      T-GTTYRATE.C-Type = (IF CODES.Frn_Short = "Q" THEN "Loading" ELSE "Rate/1000")
                      T-GTTYRATE.RiskType = ENTRY(1,CODES.Repl_With)
                      T-GTTYRATE.DeathCover = (ENTRY(2,CODES.Repl_With) = "DTH")
                      T-GTTYRATE.ForceRiskBased = GTTYRATE.RiskBased
                      T-GTTYRATE.AgeRelated = (CODES.Frn_Short = "Q").
       END.
       T-GTTYRATE.C-Desc = T-GTTYRATE.C-Order + " - " + CODES.Eng_Full + " (" + T-GTTYRATE.GB_OptID + ")".
   END.
   ASSIGN T-GTTYRATE.RiskBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxSumIns:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.FemaleLoading:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[1]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[2]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[3]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.GB_Rates[4]:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.MaxTermAge:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.ComTermBased:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIComPct:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIMaxCom:READ-ONLY IN BROWSE RATES-BRW = yes
          T-GTTYRATE.RIRenComPct:READ-ONLY IN BROWSE RATES-BRW = yes.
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
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateRates MAIN-WIN 
PROCEDURE ValidateRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF BUFFER BT-GTTYRATE FOR T-GTTYRATE.
DEF VAR LL_Error AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Error = no.
   FOR EACH BT-GTTYRATE:
       IF BT-GTTYRATE.ComTermBased THEN DO:
          IF (BT-GTTYRATE.RIMaxCom = 0 OR
              BT-GTTYRATE.RIComPct >= BT-GTTYRATE.RIMaxCom) THEN DO:
              MESSAGE "Cover:" BT-GTTYRATE.GB_OptID "First Year Commission is Term Based" SKIP
                      "with Discrepancy between R/I 1st Year Com% and the Max. R/I Com%" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              LL_Error = yes.
              LEAVE. 
          END.
       END.
       ELSE DO:
           IF BT-GTTYRATE.RIMaxCom > 0 THEN DO:
              MESSAGE "Cover:" BT-GTTYRATE.GB_OptID "First Year Commission is NOT Term Based" SKIP
                      "with a Define Maximum R/I Commission% - Why?" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              LL_Error = yes.
              LEAVE. 
           END.
       END.
       IF BT-GTTYRATE.RIMaxCom > 100 OR
          BT-GTTYRATE.RIRenComPct > 100 THEN DO:
          MESSAGE "Cover:" BT-GTTYRATE.GB_OptID "has Invalid R/I Com. Rates!" SKIP
             VIEW-AS ALERT-BOX ERROR.
          LL_Error = yes.
          LEAVE. 
       END.
       IF (BT-GTTYRATE.MaxSumIns > 0 AND
           BT-GTTYRATE.MaxTermAge = 0) OR
           (BT-GTTYRATE.MaxSumIns = 0 AND
           BT-GTTYRATE.MaxTermAge > 0) THEN DO:
          MESSAGE "Cover:" BT-GTTYRATE.GB_OptID "has Incomplete Data!" SKIP
                  "Check: Maximum Sum Insured and/or Maximum Term Age." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          LL_Error = yes.
          LEAVE. 
       END.
       ELSE DO:
          IF BT-GTTYRATE.MaxSumIns > 0 AND
             BT-GTTYRATE.FemaleLoading = 0 THEN DO:
             MESSAGE "Cover:" T-GTTYRATE.GB_OptID "has Incomplete Data!" SKIP
                     "Check Female Loading!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LL_Error = yes.
             LEAVE. 
          END.
       END.
   END.
   IF LL_Error THEN DO:
      REPOSITION RATES-BRW TO RECID RECID(BT-GTTYRATE) NO-ERROR.
      APPLY "ENTRY" TO RATES-BRW.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

