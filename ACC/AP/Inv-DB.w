&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: acc\ap\Inv-db.w
  Purpose: Show Invoice Data

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR PC_ReferCode    AS CHAR     NO-UNDO.
DEF VAR PI_SerialNo     AS INT      NO-UNDO.
ASSIGN PC_ReferCode = "BLD#"
       PI_SerialNo  = 2.
&ELSE
DEF INPUT PARAMETER PC_ReferCode    AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PI_SerialNo     AS INT      NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ITEMS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INVDET INVOICES

/* Definitions for BROWSE ITEMS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-ITEMS-BRW INVDET.InvLine ~
IF (INVOICES.InvType = "R") THEN ("CR") ELSE ("DB") INVDET.GL_No ~
INVDET.ItemDesc INVDET.ItemQty INVDET.UnitPrice INVDET.AmtFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ITEMS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ITEMS-BRW
&Scoped-define OPEN-QUERY-ITEMS-BRW OPEN QUERY ITEMS-BRW FOR EACH INVDET ~
      WHERE INVDET.ReferCode = INVOICES.ReferCode ~
 AND INVDET.SerialNo = INVOICES.SerialNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ITEMS-BRW INVDET
&Scoped-define FIRST-TABLE-IN-QUERY-ITEMS-BRW INVDET


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME INVOICES.InvType ~
INVOICES.ReferCode INVOICES.PIN INVOICES.Reference INVOICES.InvDate ~
INVOICES.NbrDays INVOICES.IsPending INVOICES.IsCancelled INVOICES.Cur_Code ~
INVOICES.PIN_Seq INVOICES.TotalFC INVOICES.InvDesc INVOICES.TotalLC ~
INVOICES.SerialNo INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME INVOICES.InvType ~
INVOICES.IsPending INVOICES.IsCancelled INVOICES.InvDesc 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME INVOICES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME INVOICES

&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-FRAME
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ITEMS-BRW}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH INVOICES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME INVOICES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME INVOICES


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS INVOICES.InvType INVOICES.IsPending ~
INVOICES.IsCancelled INVOICES.InvDesc 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES INVOICES
&Scoped-define FIRST-ENABLED-TABLE INVOICES
&Scoped-Define ENABLED-OBJECTS Btn_OK ITEMS-BRW 
&Scoped-Define DISPLAYED-FIELDS INVOICES.InvType INVOICES.ReferCode ~
INVOICES.PIN INVOICES.Reference INVOICES.InvDate INVOICES.NbrDays ~
INVOICES.IsPending INVOICES.IsCancelled INVOICES.Cur_Code INVOICES.PIN_Seq ~
INVOICES.TotalFC INVOICES.InvDesc INVOICES.TotalLC INVOICES.SerialNo ~
INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No 
&Scoped-Define DISPLAYED-OBJECTS LC_RefDesc LC_PINName LC_CYDesc LC_AcName ~
LC_Status LD_PayDate LC_Alert LC_CurDesc LD_PaidFC LD_UnclFC LD_OSFC ~
LC_GLedger 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 MAIN-FRAME INVOICES.IsCancelled LC_Status LD_PayDate ~
LC_Alert LC_CurDesc LD_PaidFC LD_UnclFC LD_OSFC 
&Scoped-define List-2 INVOICES.InvDate INVOICES.NbrDays INVOICES.Cur_Code ~
INVOICES.PIN_Seq INVOICES.InvDesc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_AcName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 103 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Alert AS CHARACTER FORMAT "X(256)":U INITIAL "Due in 999 day(s)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24.8 BY 1.05
     BGCOLOR 7 FGCOLOR 10 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.6 BY 1.05 TOOLTIP "Invoice Currency"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLedger AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/Ledger" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RefDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.6 BY 1.05 TOOLTIP "Invoice Currency"
     BGCOLOR 7 FGCOLOR 11 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Outstanding" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PaidFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Paid Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.6 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_PayDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Payable on" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 10  NO-UNDO.

DEFINE VARIABLE LD_UnclFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Uncleared" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 22.6 BY 1.05 TOOLTIP "Uncleared due Check Settlement(s)"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.6 BY 4.38.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 105.8 BY 1.43.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ITEMS-BRW FOR 
      INVDET SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      INVOICES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ITEMS-BRW MAIN-FRAME _STRUCTURED
  QUERY ITEMS-BRW NO-LOCK DISPLAY
      INVDET.InvLine COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      IF (INVOICES.InvType = "R") THEN ("CR") ELSE ("DB") COLUMN-LABEL "DB/CR" FORMAT " X(2)"
      INVDET.GL_No COLUMN-LABEL "G/Ledger no" FORMAT "XX-XXX-XX.X"
      INVDET.ItemDesc COLUMN-FONT 4
      INVDET.ItemQty
      INVDET.UnitPrice COLUMN-LABEL " Unit Price"
      INVDET.AmtFC COLUMN-LABEL "Total Amount in C/y"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 126.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     INVOICES.InvType AT ROW 1.14 COL 2.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Payable", "P":U,
"Receivable", "R":U
          SIZE 18.8 BY 2.14
          FGCOLOR 4 FONT 23
     INVOICES.ReferCode AT ROW 1.14 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Type"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_RefDesc AT ROW 1.14 COL 45.2 COLON-ALIGNED NO-LABEL
     Btn_OK AT ROW 1.29 COL 140.2 HELP
          "Close"
     INVOICES.PIN AT ROW 2.24 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_PINName AT ROW 2.24 COL 45.2 COLON-ALIGNED NO-LABEL
     INVOICES.Reference AT ROW 3.38 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.InvDate AT ROW 3.38 COL 68.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.NbrDays AT ROW 3.38 COL 95.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Payable in" FORMAT ">>9 days"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.IsPending AT ROW 3.62 COL 120.2
          LABEL "UnPosted"
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .81
          FGCOLOR 4 FONT 23
     INVOICES.IsCancelled AT ROW 4.48 COL 120.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .81 TOOLTIP "Posted then Cancelled?"
          FGCOLOR 4 FONT 23
     INVOICES.Cur_Code AT ROW 4.52 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_CYDesc AT ROW 4.52 COL 38.2 COLON-ALIGNED NO-LABEL
     INVOICES.PIN_Seq AT ROW 5.62 COL 31.6 COLON-ALIGNED HELP
          "Enter A/c Seq# if Payable in Account, otherwise Enter 0" DEBLANK  AUTO-RETURN 
          LABEL "Payable in Current A/c no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_AcName AT ROW 5.62 COL 38.2 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 6.95 COL 12
     LD_PayDate AT ROW 6.95 COL 68.4 COLON-ALIGNED
     LC_Alert AT ROW 6.95 COL 82.8 COLON-ALIGNED NO-LABEL
     LC_CurDesc AT ROW 6.95 COL 120.6 NO-LABEL
     INVOICES.TotalFC AT ROW 8.33 COL 118.6 COLON-ALIGNED
          LABEL "Total"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1.05 TOOLTIP "Invoice Total"
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.InvDesc AT ROW 9.24 COL 20.2 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 500 SCROLLBAR-VERTICAL
          SIZE 76 BY 3.48 TOOLTIP "Detailed Description"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LD_PaidFC AT ROW 9.43 COL 118.6 COLON-ALIGNED HELP
          "Total amount in Local c/y"
     LD_UnclFC AT ROW 10.57 COL 118.6 COLON-ALIGNED HELP
          "Total amount in Control c/y"
     LD_OSFC AT ROW 11.67 COL 118.6 COLON-ALIGNED HELP
          "Total amount in Control c/y"
     ITEMS-BRW AT ROW 12.86 COL 20.2 HELP
          "Invoice details"
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_GLedger AT ROW 22.62 COL 18.2 COLON-ALIGNED
     INVOICES.TotalLC AT ROW 22.62 COL 118.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.SerialNo AT ROW 1.29 COL 118.2 COLON-ALIGNED
          LABEL "s/n" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Record s/n"
          BGCOLOR 7 FGCOLOR 11 
     INVOICES.Fiscal_Year AT ROW 2.91 COL 118.2 COLON-ALIGNED
          LABEL "A/c Doc" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62 TOOLTIP "A/c Document"
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Station_No AT ROW 2.91 COL 124.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Doc_No AT ROW 2.91 COL 131.2 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>"
           VIEW-AS TEXT 
          SIZE 12.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-6 AT ROW 6.76 COL 4.6
     RECT-4 AT ROW 1.1 COL 110
     "Details:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 12.86 COL 11.6
     "Description:" VIEW-AS TEXT
          SIZE 13.2 BY .67 AT ROW 9.24 COL 6.4
     SPACE(127.59) SKIP(13.81)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Invoice".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   1                                                                    */
/* BROWSE-TAB ITEMS-BRW LD_OSFC MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN INVOICES.Cur_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN INVOICES.Doc_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN INVOICES.Fiscal_Year IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN INVOICES.InvDate IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR EDITOR INVOICES.InvDesc IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       INVOICES.InvDesc:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       INVOICES.InvDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR TOGGLE-BOX INVOICES.IsCancelled IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX INVOICES.IsPending IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN LC_AcName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Alert IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLedger IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RefDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_OSFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PayDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_UnclFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN INVOICES.NbrDays IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INVOICES.PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       INVOICES.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN INVOICES.PIN_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-HELP                                       */
ASSIGN 
       INVOICES.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INVOICES.ReferCode IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       INVOICES.ReferCode:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:_INV-REFER-P".

/* SETTINGS FOR FILL-IN INVOICES.Reference IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INVOICES.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN INVOICES.Station_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN INVOICES.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN INVOICES.TotalLC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ITEMS-BRW
/* Query rebuild information for BROWSE ITEMS-BRW
     _TblList          = "ims.INVDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "INVDET.ReferCode = INVOICES.ReferCode
 AND INVDET.SerialNo = INVOICES.SerialNo"
     _FldNameList[1]   > ims.INVDET.InvLine
"INVDET.InvLine" ? ? "integer" 15 4 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"IF (INVOICES.InvType = ""R"") THEN (""CR"") ELSE (""DB"")" "DB/CR" " X(2)" ? ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.INVDET.GL_No
"INVDET.GL_No" "G/Ledger no" "XX-XXX-XX.X" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.INVDET.ItemDesc
"INVDET.ItemDesc" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[5]   = ims.INVDET.ItemQty
     _FldNameList[6]   > ims.INVDET.UnitPrice
"INVDET.UnitPrice" " Unit Price" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.INVDET.AmtFC
"INVDET.AmtFC" "Total Amount in C/y" ? "decimal" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE ITEMS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.INVOICES"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Invoice */
DO:
   APPLY "CHOOSE" TO Btn_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Invoice */
DO:
   APPLY "CHOOSE" TO Btn_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.InvType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.InvType MAIN-FRAME
ON VALUE-CHANGED OF INVOICES.InvType IN FRAME MAIN-FRAME /* Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.IsCancelled
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.IsCancelled MAIN-FRAME
ON VALUE-CHANGED OF INVOICES.IsCancelled IN FRAME MAIN-FRAME /* Cancelled */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.IsPending
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.IsPending MAIN-FRAME
ON VALUE-CHANGED OF INVOICES.IsPending IN FRAME MAIN-FRAME /* UnPosted */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
&Scoped-define SELF-NAME ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON ENTRY OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON VALUE-CHANGED OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE INVDET THEN DO:
      IF INVDET.GL_No <> "" THEN DO:
         RUN lib\GetChart.p (INVDET.GL_NO, no, OUTPUT LC_GLedger).
         DISPLAY LC_GLedger 
            WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LC_GLedger:VISIBLE   = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND INVOICES WHERE INVOICES.ReferCode = PC_ReferCode
                AND INVOICES.SerialNo  = PI_SerialNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE INVOICES THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   IF INVOICES.IsPending THEN
      HIDE INVOICES.TotalLC IN FRAME MAIN-FRAME.
   IF LD_OSFC = 0 THEN
      HIDE LD_PayDate LC_Alert IN FRAME MAIN-FRAME.
   APPLY "ENTRY" TO ITEMS-BRW.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LC_RefDesc LC_PINName LC_CYDesc LC_AcName LC_Status LD_PayDate 
          LC_Alert LC_CurDesc LD_PaidFC LD_UnclFC LD_OSFC LC_GLedger 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE INVOICES THEN 
    DISPLAY INVOICES.InvType INVOICES.ReferCode INVOICES.PIN INVOICES.Reference 
          INVOICES.InvDate INVOICES.NbrDays INVOICES.IsPending 
          INVOICES.IsCancelled INVOICES.Cur_Code INVOICES.PIN_Seq 
          INVOICES.TotalFC INVOICES.InvDesc INVOICES.TotalLC INVOICES.SerialNo 
          INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No 
      WITH FRAME MAIN-FRAME.
  ENABLE INVOICES.InvType Btn_OK INVOICES.IsPending INVOICES.IsCancelled 
         INVOICES.InvDesc ITEMS-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Sign         AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_CYDesc).
   ASSIGN LC_Work = ENTRY(2, LC_CYDesc)
          INVOICES.TotalLC:LABEL = "Total/" + LC_Work
          INVOICES.TotalLC:TOOLTIP = "C/V in " + LC_Work.
   RUN lib\GetCYDes.p (INVOICES.Cur_Code, no, OUTPUT LC_CYDesc).
   ASSIGN LC_CurDesc = ENTRY(1, LC_CYDesc)
          LC_CYDesc  = ENTRY(2, LC_CYDesc)
          INVOICES.TotalFC:LABEL = "Total/" + LC_CYDesc
          LC_GLedger = "".
   IF INVOICES.PIN_Seq = 0 THEN
      ASSIGN LC_AcName = "(No Current a/c)".
   ELSE
      RUN lib\GetAcNam.p (INVOICES.PIN, INVOICES.PIN_Seq, no, OUTPUT LC_AcName).
   RUN lib\GetPName.p (INVOICES.PIN, no, OUTPUT LC_PINName).
   ASSIGN LC_Work = "_INV-REFER-" +  INVOICES.InvType.
   RUN lib\GetFull.p (LC_Work, INVOICES.ReferCode, "0", no, OUTPUT LC_RefDesc).
   FIND CODES WHERE CODES.Tbl_Name = LC_Work
                AND CODES.Code     = INVOICES.ReferCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN
      ASSIGN LC_RefDesc  = "*** Error - Code Not Found ***".
   ELSE 
      ASSIGN LC_RefDesc  = CODES.Eng_Full.

   ASSIGN LD_PaidFC = 0
          LD_UnclFC = 0
          LD_OSFC   = INVOICES.TotalFC
          FRAME MAIN-FRAME:TITLE = (IF INVOICES.InvType = "P" 
                                 THEN "Payable" ELSE "Receivable") +
                             " Invoice"
          ITEMS-BRW:TOOLTIP = "Invoice " + TRIM(STRING(INVOICES.PIN,">>>>>>>9")) +
                              "/" + INVOICES.Reference + " Details"
          LD_PayDate = INVOICES.InvDate + INVOICES.NbrDays
          LI_Work    = LD_PayDate - TODAY
          LC_Alert   = (IF LI_Work >= 0 THEN ("Due in ") 
                                        ELSE ("Late "  )) +
                       TRIM(STRING(ABSOLUTE(LI_Work),">>9")) + " day(s)"
          LC_Alert:FGCOLOR = (IF LI_Work > 0 THEN 11 ELSE 4)
          LD_PayDate:FGCOLOR = (IF LI_Work > 0 THEN 11 ELSE 4).
          LC_Work   = (IF INVOICES.InvType = "P" THEN "MCR#" ELSE "MDR#").

   IF NOT INVOICES.IsPending THEN DO:
      IF INVOICES.PIN_Seq = 0 THEN DO:
         FIND UNPAID WHERE UNPAID.ReferCode = LC_Work
                       AND UNPAID.SerialNo  = INVOICES.SerialNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE UNPAID THEN DO:
               MESSAGE "UNPAID Record is Missing!"
                  VIEW-AS ALERT-BOX ERROR.
            END.
            ELSE DO:
               ASSIGN LI_Sign = (IF INVOICES.InvType = "R" THEN 1 ELSE -1)
                      LD_PaidFC = UNPAID.PaidFC * LI_Sign
                      LD_UnclFC = UNPAID.UnclearedFC * LI_Sign
                      LD_OSFC   = (UNPAID.TotalFC - UNPAID.PaidFC ) * LI_Sign.
            END.
         END.
         ELSE DO:   /* was Posted in urrent a/c */
            ASSIGN LD_PaidFC = INVOICES.TotalFC 
                   LD_UnclFC = 0 
                   LD_OSFC   = 0.
         END.
         IF LD_OSFC <> 0 THEN 
            ASSIGN LC_Status = " UNPAID ".
         ELSE
            ASSIGN LC_Status = (IF INVOICES.IsCancelled THEN "Cancelled" ELSE " PAID ").
      END.
      ELSE DO:
         ASSIGN LC_Status = " PENDING ".
      END.
      ASSIGN LD_OSFC:LABEL = (IF INVOICES.InvType = "R" 
                                 THEN "O/S TO COLLECT"
                                 ELSE "O/S TO PAY").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


