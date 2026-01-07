&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\GLSOA.w
Description: G/Ledger Statement of A/c
 Parameters: Input BUFFER LEDGER
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER CHART     FOR    CHART.
DEF INPUT PARAMETER  PD_Date   AS DATE NO-UNDO.
&ELSE
DEF VAR PD_Date    AS DATE NO-UNDO.
FIND FIRST CHART WHERE CHART.GL_NO BEGINS "53"
                   AND CHART.GL_Detail = yes NO-LOCK NO-ERROR.
ASSIGN PD_Date = DATE(5,1,1998)
       PD_Date = ?.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR i            AS INT     NO-UNDO.
DEF VAR LC_LCDesc    AS CHAR    NO-UNDO.
DEF VAR LC_CCDesc    AS CHAR    NO-UNDO.
DEF VAR LC_FCDesc    AS CHAR    NO-UNDO.
DEF VAR LD_FCBAL     AS DEC     NO-UNDO.
DEF VAR LD_LCBAL     AS DEC     NO-UNDO.
DEF VAR LD_CCBAL     AS DEC     NO-UNDO.

DEF VAR LL_Posted    AS LOG     NO-UNDO.
DEF VAR LL_All       AS LOG     NO-UNDO.

DEF BUFFER B-CHART FOR CHART.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET GLDOCHDR CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(Substr(String(GLDOCDET.Doc_Date,"99/99/9999"),1,5)) ~
(IF (GLDOCHDR.Posted) THEN ("") ELSE (" No")) GLDOCDET.Doc_Libelle ~
(CURRENCY.Cur_Short + " " + trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) ~
((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount < 0) THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount < 0) THEN (trim(string( - GLDOCDET.CC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE ((IF (GLDOCDET.FC_Amount < 0) THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")))))) ~
("") ~
((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount > 0) THEN (trim(string( GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount > 0) THEN (trim(string( GLDOCDET.CC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE ((IF (GLDOCDET.FC_Amount > 0) THEN (trim(string( GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")))))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.GL_No = CHART.GL_NO ~
AND GLDOCDET.Doc_Date >= LD_FromDate ~
 AND GLDOCDET.Doc_Date <= LD_ToDate NO-LOCK, ~
      EACH GLDOCHDR OF GLDOCDET ~
      WHERE (GLDOCHDR.Posted = LL_Posted) OR LL_All NO-LOCK, ~
      EACH CURRENCY WHERE TRUE /* Join to GLDOCDET incomplete */ NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.GL_No = CHART.GL_NO ~
AND GLDOCDET.Doc_Date >= LD_FromDate ~
 AND GLDOCDET.Doc_Date <= LD_ToDate NO-LOCK, ~
      EACH GLDOCHDR OF GLDOCDET ~
      WHERE (GLDOCHDR.Posted = LL_Posted) OR LL_All NO-LOCK, ~
      EACH CURRENCY WHERE TRUE /* Join to GLDOCDET incomplete */ NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GLDOCDET GLDOCHDR CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GLDOCDET
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW GLDOCHDR
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CHART.GL_Detail CHART.GL_3rdParty 
&Scoped-define ENABLED-TABLES CHART
&Scoped-define FIRST-ENABLED-TABLE CHART
&Scoped-Define ENABLED-OBJECTS LI_Cur Btn_Reports Btn_OK LL_UnPosted ~
LD_FromDate Bn_Today Bn_WholeYear CB_Months Bn_Previous LD_ToDate MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS CHART.GL_No CHART.GL_Desc CHART.GL_Parent ~
CHART.GL_Detail CHART.GL_3rdParty CHART.GL_Official 
&Scoped-define DISPLAYED-TABLES CHART
&Scoped-define FIRST-DISPLAYED-TABLE CHART
&Scoped-Define DISPLAYED-OBJECTS LI_Cur LC_LCur LC_CCur LC_Parent ~
LL_UnPosted LC_FCur LD_FromDate CB_Months LC_OCDesc LI_Fiscal LD_ToDate ~
LC_FCDBBal LC_FCCRBal LC_FCDBBalNow LC_FCCRBalNow 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-6 GLDOCDET.Fiscal_Year GLDOCDET.Station_No ~
GLDOCDET.Doc_No Bn_Document 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Document 
     LABEL "&Open Document":L 
     SIZE 30.6 BY 1.14 TOOLTIP "Open Selected Document"
     FONT 4.

DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons/nextsmlu":U
     IMAGE-DOWN FILE "icons/nextsmld":U
     IMAGE-INSENSITIVE FILE "icons/nextsmlh":U
     LABEL "Next Day":L 
     SIZE 4.4 BY .95 TOOLTIP "Next Day".

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons/prevsmlu":U
     IMAGE-DOWN FILE "icons/prevsmld":U
     IMAGE-INSENSITIVE FILE "icons/prevsmlh":U
     LABEL "Previous Day":L 
     SIZE 4.4 BY .95 TOOLTIP "Previous Day".

DEFINE BUTTON Bn_Statement 
     LABEL "Display &Statement":L 
     SIZE 24.4 BY 1.1 TOOLTIP "Display now"
     FONT 4.

DEFINE BUTTON Bn_Today 
     LABEL "To&day":L 
     SIZE 10.2 BY 2.38 TOOLTIP "Today"
     FONT 4.

DEFINE BUTTON Bn_WholeYear 
     LABEL "&Whole Year":L 
     SIZE 16 BY 1.14 TOOLTIP "Select Whole Fiscal Year"
     FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Done"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "&Period" 
     VIEW-AS COMBO-BOX INNER-LINES 15
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 23 BY 1 TOOLTIP "Select Period"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 10  NO-UNDO.

DEFINE VARIABLE LC_FCCRBal AS CHARACTER FORMAT "X(19)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCCRBalNow AS CHARACTER FORMAT "X(19)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCDBBal AS CHARACTER FORMAT "X(19)":U 
     LABEL "Balance" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCDBBalNow AS CHARACTER FORMAT "X(19)":U 
     LABEL "Balance Now" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_LCur AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_OCDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 44.6 BY 1.05 TOOLTIP "Selected Currency"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Parent AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1.05 TOOLTIP "Parent G/L Description"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&From" 
     VIEW-AS FILL-IN 
     SIZE 14.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&To" 
     VIEW-AS FILL-IN 
     SIZE 14.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Fiscal AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05 TOOLTIP "Fiscal Year"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Cur AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          " &L o c a l", 1,
" &Control", 2,
"&Account", 3
     SIZE 12.8 BY 3.52 TOOLTIP "Select Currency" NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 12.8 BY 1.67.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.2 BY 1.48.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.8 BY 1.48.

DEFINE VARIABLE LL_UnPosted AS LOGICAL INITIAL no 
     LABEL "Show &Unposted":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY 1.14 TOOLTIP "Activate to list unposted documents"
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      GLDOCDET, 
      GLDOCHDR, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (Substr(String(GLDOCDET.Doc_Date,"99/99/9999"),1,5)) COLUMN-LABEL " Date" FORMAT "X(5)":U
      (IF (GLDOCHDR.Posted) THEN ("") ELSE (" No")) COLUMN-LABEL "Postd" FORMAT "X(3)":U
      GLDOCDET.Doc_Libelle COLUMN-LABEL "Transaction Libelle" FORMAT "X(55)":U
            COLUMN-FONT 4
      (CURRENCY.Cur_Short + " " + trim(string(GLDOCDET.OC_Amount,">>>,>>>,>>>,>>9.99<"))) COLUMN-LABEL "Operation Amt" FORMAT "X(24)":U
            COLUMN-FGCOLOR 3
      ((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount < 0) THEN (trim(string( - GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount < 0) THEN (trim(string( - GLDOCDET.CC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE ((IF (GLDOCDET.FC_Amount < 0) THEN (trim(string( - GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")))))) COLUMN-LABEL "D e b i t" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4
      ("") FORMAT "X(1)":U COLUMN-BGCOLOR 7 COLUMN-FONT 4
      ((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount > 0) THEN (trim(string( GLDOCDET.LC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount > 0) THEN (trim(string( GLDOCDET.CC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE (""))) ELSE ((IF (GLDOCDET.FC_Amount > 0) THEN (trim(string( GLDOCDET.FC_Amount,">>>,>>>,>>>,>>9.99<"))) ELSE ("")))))) COLUMN-LABEL "C r e d i t" FORMAT "X(20)":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 142.6 BY 13.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CHART.GL_No AT ROW 1.19 COL 13.8 COLON-ALIGNED
          LABEL "G/Ledger" FORMAT "99-999-99.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CHART.GL_Desc AT ROW 1.19 COL 29 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 65 BY 1.05 TOOLTIP "G/Ledger Description"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LI_Cur AT ROW 1.19 COL 97 HELP
          "Select Currency of Statement" NO-LABEL
     LC_LCur AT ROW 1.19 COL 112.6 COLON-ALIGNED
     Btn_Reports AT ROW 1.38 COL 132.4 HELP
          "Print Balances"
     Btn_OK AT ROW 1.38 COL 138.4 HELP
          "Close Window"
     LC_CCur AT ROW 2.38 COL 112.6 COLON-ALIGNED
     CHART.GL_Parent AT ROW 2.43 COL 13.8 COLON-ALIGNED
          LABEL "Parent G/L" FORMAT "99-999-99.X"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Parent AT ROW 2.43 COL 29 COLON-ALIGNED NO-LABEL
     LL_UnPosted AT ROW 3.43 COL 126.6 HELP
          "Include Not Posted Transactions?"
     LC_FCur AT ROW 3.52 COL 112.6 COLON-ALIGNED
     CHART.GL_Detail AT ROW 3.67 COL 15.8
          VIEW-AS TOGGLE-BOX
          SIZE 11.2 BY .95 TOOLTIP "Active if G/L is a Detail a/c"
          FGCOLOR 4 FONT 4
     CHART.GL_3rdParty AT ROW 3.67 COL 31
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .95 TOOLTIP "Active if G/L is a Third-Party accounts"
          FGCOLOR 4 FONT 4
     CHART.GL_Official AT ROW 3.67 COL 79 COLON-ALIGNED
          LABEL "Official G/L" FORMAT "X(6)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_FromDate AT ROW 4.91 COL 13.8 COLON-ALIGNED HELP
          "Enter Period Starting date" DEBLANK  AUTO-RETURN 
     Bn_Today AT ROW 4.91 COL 31 HELP
          "Show Today's Transactions"
     Bn_WholeYear AT ROW 4.91 COL 47.8 HELP
          "Show Whole Year"
     CB_Months AT ROW 4.91 COL 71 COLON-ALIGNED HELP
          "Select Month, Today, whole year or Period"
     LC_OCDesc AT ROW 4.91 COL 94.8 COLON-ALIGNED NO-LABEL
     Bn_Previous AT ROW 5 COL 42.2 HELP
          "Show Previous Day"
     LI_Fiscal AT ROW 6.14 COL 2.2 NO-LABEL
     LD_ToDate AT ROW 6.14 COL 13.8 COLON-ALIGNED HELP
          "Enter Period Ending Date" DEBLANK  AUTO-RETURN 
     Bn_Next AT ROW 6.14 COL 42.2 HELP
          "Show Next Day"
     LC_FCDBBal AT ROW 6.14 COL 94.8 COLON-ALIGNED
     LC_FCCRBal AT ROW 6.14 COL 118 COLON-ALIGNED NO-LABEL
     Bn_Statement AT ROW 6.19 COL 47.8 HELP
          "Display Statement of Account"
     MAIN-BRW AT ROW 7.43 COL 1.8 HELP
          "Statement of A/c"
     GLDOCDET.Fiscal_Year AT ROW 21.57 COL 13.4 COLON-ALIGNED
          LABEL "Document"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05 TOOLTIP "Fiscal Year"
          BGCOLOR 7 FGCOLOR 14 
     GLDOCDET.Station_No AT ROW 21.57 COL 20.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5 BY 1.05 TOOLTIP "Station"
          BGCOLOR 7 FGCOLOR 14 
     GLDOCDET.Doc_No AT ROW 21.57 COL 26.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.4 BY 1.05 TOOLTIP "Folio"
          BGCOLOR 7 FGCOLOR 14 
     Bn_Document AT ROW 21.57 COL 40.4 HELP
          "Open Document"
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     LC_FCDBBalNow AT ROW 21.57 COL 94.8 COLON-ALIGNED
     LC_FCCRBalNow AT ROW 21.57 COL 118 COLON-ALIGNED NO-LABEL
     RECT-4 AT ROW 1.19 COL 131.8
     RECT-5 AT ROW 21.38 COL 71.8
     RECT-6 AT ROW 21.38 COL 2
     SPACE(74.99) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "General Ledger Statement of Account":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Statement Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Document IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
ASSIGN 
       Bn_Document:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR BUTTON Bn_Next IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Statement IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GLDOCDET.Doc_No IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       GLDOCDET.Doc_No:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN GLDOCDET.Fiscal_Year IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GLDOCDET.Fiscal_Year:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CHART.GL_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CHART.GL_No IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN CHART.GL_Official IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN CHART.GL_Parent IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_CCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCCRBal IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCCRBalNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCDBBal IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCDBBalNow IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_LCur IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OCDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Parent IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Fiscal IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GLDOCDET.Station_No IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       GLDOCDET.Station_No:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GLDOCDET,ims.GLDOCHDR OF ims.GLDOCDET,ims.CURRENCY WHERE ims.GLDOCDET ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.GL_No = CHART.GL_NO
AND GLDOCDET.Doc_Date >= LD_FromDate
 AND GLDOCDET.Doc_Date <= LD_ToDate"
     _Where[2]         = "(GLDOCHDR.Posted = LL_Posted) OR LL_All"
     _FldNameList[1]   > "_<CALC>"
"(Substr(String(GLDOCDET.Doc_Date,""99/99/9999""),1,5))" " Date" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (GLDOCHDR.Posted) THEN ("""") ELSE ("" No""))" "Postd" "X(3)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GLDOCDET.Doc_Libelle
"GLDOCDET.Doc_Libelle" "Transaction Libelle" "X(55)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(CURRENCY.Cur_Short + "" "" + trim(string(GLDOCDET.OC_Amount,"">>>,>>>,>>>,>>9.99<"")))" "Operation Amt" "X(24)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount < 0) THEN (trim(string( - GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount < 0) THEN (trim(string( - GLDOCDET.CC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))) ELSE ((IF (GLDOCDET.FC_Amount < 0) THEN (trim(string( - GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))))))" "D e b i t" "X(20)" ? ? 4 ? ? 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"("""")" ? "X(1)" ? 7 ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"((IF LI_Cur = 1 THEN ((IF (GLDOCDET.LC_Amount > 0) THEN (trim(string( GLDOCDET.LC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))) ELSE (IF LI_Cur = 2 THEN ((IF (GLDOCDET.CC_Amount > 0) THEN (trim(string( GLDOCDET.CC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))) ELSE ((IF (GLDOCDET.FC_Amount > 0) THEN (trim(string( GLDOCDET.FC_Amount,"">>>,>>>,>>>,>>9.99<""))) ELSE (""""))))))" "C r e d i t" "X(20)" ? ? 9 ? ? 9 ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* General Ledger Statement of Account */
DO:
  APPLY "GO" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Document
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Document Main-Dlg
ON CHOOSE OF Bn_Document IN FRAME Main-Dlg /* Open Document */
DO:
   ASSIGN FRAME Main-Dlg:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN FRAME Main-Dlg:VISIBLE = yes.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next Main-Dlg
ON CHOOSE OF Bn_Next IN FRAME Main-Dlg /* Next Day */
DO:
   IF LD_FromDate = LD_ToDate THEN
      ASSIGN LD_FromDate = LD_FromDate + 1
             LD_ToDate   = LD_FromDate.
   ELSE
      ASSIGN LD_FromDate = LD_FromDate + 1.
   ASSIGN Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous Main-Dlg
ON CHOOSE OF Bn_Previous IN FRAME Main-Dlg /* Previous Day */
DO:
   IF LD_FromDate = LD_ToDate THEN
      ASSIGN LD_FromDate = LD_FromDate - 1
             LD_ToDate   = LD_FromDate.
   ELSE
      ASSIGN LD_FromDate = LD_FromDate - 1.
   ASSIGN Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Statement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Statement Main-Dlg
ON CHOOSE OF Bn_Statement IN FRAME Main-Dlg /* Display Statement */
DO:
   RUN GetBalance.
   ASSIGN {&SELF-NAME}:SENSITIVE = no.
   IF LI_Fiscal = YEAR(TODAY) THEN 
      ASSIGN Bn_Next:SENSITIVE      = (LD_ToDate < TODAY) OR (LD_FromDate < LD_ToDate)
             Bn_Previous:SENSITIVE  = (LD_FromDate > DATE(1, 1, LI_Fiscal)).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today Main-Dlg
ON CHOOSE OF Bn_Today IN FRAME Main-Dlg /* Today */
DO:
   ASSIGN LD_FromDate = TODAY
          LD_ToDate   = TODAY
          CB_Months:SCREEN-VALUE = "Today"
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_WholeYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_WholeYear Main-Dlg
ON CHOOSE OF Bn_WholeYear IN FRAME Main-Dlg /* Whole Year */
DO:
   ASSIGN LD_FromDate = DATE( 1,  1,LI_Fiscal)
          LD_ToDate   = (IF LI_Fiscal = YEAR(Today) 
                            THEN TODAY
                            ELSE DATE(12, 31, LI_Fiscal))
          CB_Months:SCREEN-VALUE = "Whole Year"
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months Main-Dlg
ON ENTRY OF CB_Months IN FRAME Main-Dlg /* Period */
DO:
   RUN CloseQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months Main-Dlg
ON VALUE-CHANGED OF CB_Months IN FRAME Main-Dlg /* Period */
DO:
   ASSIGN CB_Months
          LI_Work = CB_Months:LOOKUP(CB_Months).
   CASE LI_Work:
        WHEN 13 THEN DO:
             APPLY "CHOOSE" TO Bn_WholeYear.
             RETURN NO-APPLY.
         END.
        WHEN 14 THEN DO:
             APPLY "CHOOSE" TO Bn_Today.
             RETURN NO-APPLY.
         END.
        WHEN 15 THEN DO:
             RETURN NO-APPLY.
         END.
   END CASE.

   IF LI_Fiscal = YEAR(TODAY) AND
      LI_Work > MONTH(TODAY) THEN DO:
      MESSAGE "Month is yet to come"
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN CB_Months:SCREEN-VALUE = ""
             Bn_Statement:SENSITIVE = no.
      RETURN.
   END.
   ASSIGN LD_FromDate = DATE(LI_Work, 1, LI_Fiscal)
          LD_ToDate   = (IF LI_Work = 12
                            THEN DATE(LI_Work, 31, LI_Fiscal)
                            ELSE DATE(LI_Work + 1, 1, LI_Fiscal) - 1)
          LD_ToDate   = (IF LD_ToDate > TODAY THEN TODAY ELSE LD_ToDate)
          Bn_Statement:SENSITIVE = yes.
   DISPLAY LD_FromDate
           LD_ToDate
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_3rdParty Main-Dlg
ON VALUE-CHANGED OF CHART.GL_3rdParty IN FRAME Main-Dlg /* 3rd Party A/c */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CHART.GL_Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHART.GL_Detail Main-Dlg
ON VALUE-CHANGED OF CHART.GL_Detail IN FRAME Main-Dlg /* Detail */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Main-Dlg
ON ENTRY OF LD_FromDate IN FRAME Main-Dlg /* From */
DO:
   RUN CloseQuery.
   ASSIGN CB_Months = "Defined period"
          Bn_Next:SENSITIVE = no
          Bn_Previous:SENSITIVE = no.
   DISPLAY CB_Months
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Main-Dlg
ON LEAVE OF LD_FromDate IN FRAME Main-Dlg /* From */
DO:
   ASSIGN LD_FromDate.
   IF LD_FromDate = ? OR
      LD_FromDate > TODAY THEN DO:
      ASSIGN Bn_Statement:SENSITIVE = no.
      MESSAGE "Invalid Starting Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   IF LD_FromDate = TODAY THEN DO:
      ASSIGN LD_ToDate = TODAY.
      DISPLAY LD_ToDate
         WITH FRAME {&FRAME-NAME}.
   END.
   ASSIGN LI_Fiscal = YEAR(LD_FromDate).
          Bn_Statement:SENSITIVE = (YEAR(LD_ToDate) = LI_Fiscal).
   DISPLAY LI_Fiscal
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate Main-Dlg
ON ENTRY OF LD_ToDate IN FRAME Main-Dlg /* To */
DO:
   RUN CloseQuery.
   ASSIGN CB_Months = "Defined period"
          Bn_Next:SENSITIVE = no
          Bn_Previous:SENSITIVE = no.
   DISPLAY CB_Months
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate Main-Dlg
ON LEAVE OF LD_ToDate IN FRAME Main-Dlg /* To */
DO:
   ASSIGN LD_ToDate.
   IF LD_ToDate = ? OR
      LD_ToDate < LD_FromDate OR
      LD_ToDate > TODAY THEN DO:
      ASSIGN Bn_Statement:SENSITIVE = no.
      MESSAGE "Invalid Ending Date!"
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
     ASSIGN Bn_Statement:SENSITIVE = (YEAR(LD_ToDate) = LI_Fiscal).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Cur Main-Dlg
ON VALUE-CHANGED OF LI_Cur IN FRAME Main-Dlg
DO:
   ASSIGN LI_Cur
          Bn_Statement:SENSITIVE = yes.
   CASE LI_Cur:
        WHEN 1 THEN ASSIGN LC_OCDesc = LC_LCDesc
                           LC_OCDesc:BGCOLOR = 7
                           LC_OCDesc:FGCOLOR = 14
                           LC_FCCRBal:BGCOLOR = 7
                           LC_FCCRBal:FGCOLOR = 14
                           LC_FCDBBal:BGCOLOR = 7
                           LC_FCDBBal:FGCOLOR = 14
                           LC_FCCRBalNow:BGCOLOR = 7
                           LC_FCCRBalNow:FGCOLOR = 14
                           LC_FCDBBalNow:BGCOLOR = 7
                           LC_FCDBBalNow:FGCOLOR = 14
                           MAIN-BRW:BGCOLOR  = 8
                           MAIN-BRW:FGCOLOR  = 0.
        WHEN 2 THEN ASSIGN LC_OCDesc = LC_CCDesc
                           LC_OCDesc:BGCOLOR = 7
                           LC_OCDesc:FGCOLOR = 10
                           LC_FCCRBal:BGCOLOR = 7
                           LC_FCCRBal:FGCOLOR = 10
                           LC_FCDBBal:BGCOLOR = 7
                           LC_FCDBBal:FGCOLOR = 10
                           LC_FCCRBalNow:BGCOLOR = 7
                           LC_FCCRBalNow:FGCOLOR = 10
                           LC_FCDBBalNow:BGCOLOR = 7
                           LC_FCDBBalNow:FGCOLOR = 10
                           MAIN-BRW:BGCOLOR  = 8
                           MAIN-BRW:FGCOLOR  = 1.
        WHEN 3 THEN ASSIGN LC_OCDesc = LC_FCDesc
                           LC_OCDesc:BGCOLOR = 15
                           LC_OCDesc:FGCOLOR = 4
                           LC_FCCRBal:BGCOLOR = 15
                           LC_FCCRBal:FGCOLOR = 4
                           LC_FCDBBal:BGCOLOR = 15
                           LC_FCDBBal:FGCOLOR = 4
                           LC_FCCRBalNow:BGCOLOR = 15
                           LC_FCCRBalNow:FGCOLOR = 4
                           LC_FCDBBalNow:BGCOLOR = 15
                           LC_FCDBBalNow:FGCOLOR = 4
                           MAIN-BRW:BGCOLOR  = 15
                           MAIN-BRW:FGCOLOR  = 1.
   END CASE.
   ASSIGN MAIN-BRW:TOOLTIP = "Statement in " + TRIM(LC_OCDesc).
   DISPLAY LC_OCDesc
      WITH FRAME {&FRAME-NAME}.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UnPosted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UnPosted Main-Dlg
ON VALUE-CHANGED OF LL_UnPosted IN FRAME Main-Dlg /* Show Unposted */
DO:
   ASSIGN LL_UnPosted
          LL_Posted = NOT LL_UnPosted
          LL_All    = LL_UnPosted
          Bn_Statement:SENSITIVE = yes.
   APPLY "CHOOSE" TO Bn_Statement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE GLDOCDET THEN DO:
      MAIN-REC = RECID(GLDOCDET).
      DISPLAY {&LIST-1}
         WITH FRAME {&FRAME-NAME}.
      ENABLE Bn_Document
         WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      MAIN-REC = ?.
      HIDE {&LIST-1}
        IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
       ASSIGN LC_CCDesc = ENTRY(1, LC_Work)
              LC_CCur   = ENTRY(2, LC_Work)
              LI_Work   = (28 - LENGTH(TRIM(LC_CCDesc)) / 2)
              LC_CCDesc = FILL(" ", LI_WORK) + " " + LC_CCDesc.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
       ASSIGN LC_LCDesc = ENTRY(1, LC_Work)
              LC_LCur   = ENTRY(2, LC_Work)
              LI_Work   = (28 - LENGTH(TRIM(LC_LCDesc)) / 2)
              LC_LCDesc = FILL(" ", LI_WORK) + " " + LC_LCDesc.
   RUN lib\GetCYDes.p (CHART.Cur_Code, no, OUTPUT LC_Work).
       ASSIGN LC_FCDesc   = ENTRY(1, LC_Work)
              LC_FCur     = ENTRY(2, LC_Work)
              LI_Work     = (28 - LENGTH(TRIM(LC_FCDesc)) / 2)
              LC_FCDesc   = FILL(" ", LI_WORK) + " " + LC_FCDesc
              LI_Cur      = 3
              LC_OCDesc   = LC_FCDesc
              LI_Fiscal   = INTEGER(GC_Fiscal)
              LL_UnPosted = no
              LL_Posted   = yes
              LL_All      = no
              LL_Work     = LD_ToDate:MOVE-AFTER-TAB(LD_FromDate:Handle)
              LL_Work     = Bn_Statement:MOVE-AFTER-TAB(LD_ToDate:Handle)
              LL_Work     = LL_UnPosted:MOVE-AFTER-TAB(Bn_Statement:Handle)
              LL_Work     = CB_Months:MOVE-AFTER-TAB(LL_UnPosted:Handle)
              CB_Months:LIST-ITEMS = {incl\Months.i} + ",Whole Year,Today,Defined period"
              MAIN-REC = ?.
              
   IF PD_Date = ? OR 
      PD_Date > TODAY THEN DO:
      ASSIGN LD_FromDate = DATE(MONTH(TODAY), 1, LI_Fiscal)
             LD_ToDate   = TODAY.
   END.
   ELSE DO:
      ASSIGN LD_FromDate = DATE(MONTH(PD_Date), 1, YEAR(PD_Date))
             LD_ToDate   = (IF MONTH(PD_Date) = 12
                               THEN DATE(12, 31, YEAR(PD_Date))
                               ELSE DATE(MONTH(PD_Date) + 1, 1, YEAR(PD_Date)) - 1)
             LI_Fiscal  = YEAR(PD_DATE)  .
   END.
   ASSIGN CB_Months = ENTRY(MONTH(LD_FromDate), CB_Months:LIST-ITEMS)
          MAIN-BRW:TOOLTIP = "Statement in " + TRIM(LC_OCDesc).
   DO WITH FRAME Main-Dlg:
      IF CHART.GL_Level > 1 THEN DO:
         FIND B-CHART WHERE B-CHART.GL_NO = CHART.GL_Parent NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-CHART THEN
            ASSIGN LC_Parent = "*** Parent G/L Not Found ***".
         ELSE
            ASSIGN LC_Parent = B-CHART.GL_Desc.
      END.
      ELSE DO:
         ASSIGN LC_Parent = "Not Applicable".
      END.
      RUN enable_UI.
      ASSIGN Bn_Next:SENSITIVE = (LD_FromDate < LD_ToDate).

      RUN GetBalance.
   END.

   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseQuery Main-Dlg 
PROCEDURE CloseQuery :
/* -----------------------------------------------------------
  Purpose:     

-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
        FOR EACH GLDOCDET WHERE GLDOCDET.PIN = ? NO-LOCK,
            EACH GLDOCHDR OF GLDOCDET
                          WHERE (GLDOCHDR.Posted = LL_Posted) OR LL_All NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Org_Cur  NO-LOCK.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY LI_Cur LC_LCur LC_CCur LC_Parent LL_UnPosted LC_FCur LD_FromDate 
          CB_Months LC_OCDesc LI_Fiscal LD_ToDate LC_FCDBBal LC_FCCRBal 
          LC_FCDBBalNow LC_FCCRBalNow 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CHART THEN 
    DISPLAY CHART.GL_No CHART.GL_Desc CHART.GL_Parent CHART.GL_Detail 
          CHART.GL_3rdParty CHART.GL_Official 
      WITH FRAME Main-Dlg.
  ENABLE LI_Cur Btn_Reports Btn_OK LL_UnPosted CHART.GL_Detail 
         CHART.GL_3rdParty LD_FromDate Bn_Today Bn_WholeYear CB_Months 
         Bn_Previous LD_ToDate MAIN-BRW 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetBalance Main-Dlg 
PROCEDURE GetBalance :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LD_Starting    AS DATE  NO-UNDO.
DEF VAR LD_Balance     AS DEC   NO-UNDO.

DO WITH FRAME Main-Dlg:
   ASSIGN LL_WORK = session:set-wait-state("general").
   FIND LEDGER WHERE LEDGER.Fiscal_Year = STRING(LI_Fiscal,"9999")
                 AND LEDGER.GL_No       = CHART.GL_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      ASSIGN LD_FCBAL   = 0
             LD_LCBAL   = 0
             LD_CCBAL   = 0
             LC_FCDBBal = ""
             LC_FCCRBal = ""
             LC_FCCRBalNow = ""
             LC_FCDBBalNow = "".
      DISPLAY LC_FCDBBal
              LC_FCCRBal
              LC_FCCRBalNow
              LC_FCDBBalNow.
      RUN OpenQuery.
      ASSIGN LL_WORK = session:set-wait-state("").
      RETURN "".
   END.
   /* Get BBF */
   ASSIGN LD_FCBAL = LEDGER.FC_CREDIT[13] - LEDGER.FC_DEBIT[13]
          LD_LCBAL = LEDGER.LC_CREDIT[13] - LEDGER.LC_DEBIT[13]
          LD_CCBAL = LEDGER.CC_CREDIT[13] - LEDGER.CC_DEBIT[13].
          LI_Work  = MONTH(LD_FromDate) - 1.
   IF LI_Work > 0 THEN DO:
      DO i = 1 TO LI_Work:
         ASSIGN LD_FCBAL = LD_FCBAL + LEDGER.FC_CREDIT[i] - LEDGER.FC_DEBIT[i]
                LD_LCBAL = LD_LCBAL + LEDGER.LC_CREDIT[i] - LEDGER.LC_DEBIT[i]
                LD_CCBAL = LD_CCBAL + LEDGER.CC_CREDIT[i] - LEDGER.CC_DEBIT[i].
      END.
   END.
   ASSIGN LD_Starting = DATE(LI_Work + 1, 1, LI_Fiscal).
   /*
   MESSAGE "Balance End Month" LI_Work SKIP
           "Movements up to" LD_Starting.
   */
   FOR EACH GLDOCDET WHERE GLDOCDET.GL_NO = CHART.GL_NO
                       AND GLDOCDET.Doc_Date >= LD_Starting
                       AND GLDOCDET.Doc_Date <  LD_FromDate NO-LOCK,
       EACH GLDOCHDR OF GLDOCDET NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK:
       IF NOT GLDOCHDR.Posted THEN NEXT.
       ASSIGN LD_FCBAL = LD_FCBAL + GLDOCDET.FC_Amount
              LD_LCBAL = LD_LCBAL + GLDOCDET.LC_Amount
              LD_CCBAL = LD_CCBAL + GLDOCDET.CC_Amount.
   END.
   
   ASSIGN LD_Balance = (IF LI_Cur = 1 THEN LD_LCBal
                                      ELSE (IF LI_Cur = 2 THEN LD_CCBal
                                               ELSE LD_FCBal)).
   IF LD_Balance < 0 THEN
      ASSIGN LC_FCDBBal = TRIM(STRING( - LD_Balance, ">>>,>>>,>>>,>>9.99<"))
             LC_FCCRBal = "".
   ELSE
      ASSIGN LC_FCDBBal = ""
             LC_FCCRBal = TRIM(STRING(LD_Balance, ">>>,>>>,>>>,>>9.99<")).
   ASSIGN LC_FCDBBal:LABEL = "Balance at " + String(LD_FromDate - 1,"99/99/9999").
   DISPLAY LC_FCDBBal
           LC_FCCRBal.
   
   FOR EACH GLDOCDET WHERE GLDOCDET.GL_NO = CHART.GL_NO
                       AND GLDOCDET.Doc_Date >= LD_FromDate
                       AND GLDOCDET.Doc_Date <= LD_ToDate NO-LOCK,
       EACH GLDOCHDR OF GLDOCDET NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Org_Cur NO-LOCK:
       IF NOT GLDOCHDR.Posted THEN NEXT.
       ASSIGN LD_FCBAL = LD_FCBAL + GLDOCDET.FC_Amount
              LD_LCBAL = LD_LCBAL + GLDOCDET.LC_Amount
              LD_CCBAL = LD_CCBAL + GLDOCDET.CC_Amount.
   END.
   ASSIGN LD_Balance = (IF LI_Cur = 1 THEN LD_LCBal
                                      ELSE (IF LI_Cur = 2 THEN LD_CCBal
                                               ELSE LD_FCBal)).
   IF LD_Balance < 0 THEN
      ASSIGN LC_FCDBBalNow = TRIM(STRING( - LD_Balance, ">>>,>>>,>>>,>>9.99<"))
             LC_FCCRBalNow = "".
   ELSE
      ASSIGN LC_FCDBBalNow = ""
             LC_FCCRBalNow = TRIM(STRING(LD_Balance, ">>>,>>>,>>>,>>9.99<")).
   ASSIGN LC_FCDBBalNow:LABEL = "Balance at " + String(LD_ToDate,"99/99/9999").
   DISPLAY LC_FCDBBalNow
           LC_FCCRBalNow.
   RUN OpenQuery.
   ASSIGN LL_WORK = session:set-wait-state("").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
        FOR EACH GLDOCDET WHERE GLDOCDET.GL_No = CHART.GL_No
                            AND GLDOCDET.Doc_Date >= LD_FromDate
                            AND GLDOCDET.Doc_Date <= LD_ToDate NO-LOCK,
            EACH GLDOCHDR OF GLDOCDET
                          WHERE (GLDOCHDR.Posted = LL_Posted) OR LL_All NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Org_Cur  NO-LOCK.
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE GLDOCDET THEN
         MAIN-REC = RECID(GLDOCDET).
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
   MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

