&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: acc\techsum.w
  Purpose: Show Techsum table
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR LC_Work     AS CHAR  NO-UNDO.
DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR LD_Date     AS DATE  NO-UNDO.

DEF VAR LC_Fiscal   AS CHAR  NO-UNDO.
DEF VAR LC_FromProd AS CHAR  NO-UNDO.
DEF VAR LC_ToProd   AS CHAR  NO-UNDO.
DEF VAR LC_LCYShort AS CHAR  NO-UNDO.
DEF VAR LC_LCYDesc  AS CHAR  NO-UNDO.

DEF VAR LC_FCYShort AS CHAR  NO-UNDO.
DEF VAR LC_FCYDesc  AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TECHSUM PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TECHSUM.Product PRODUCT.Prod_Desc ~
(IF LI_View = 1 THEN TECHSUM.NetIssued[LI_Cur] ELSE TECHSUM.TotalPrem[LI_Cur]) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TECHSUM NO-LOCK, ~
      EACH PRODUCT OF TECHSUM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TECHSUM PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TECHSUM


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Close Btn_View LI_Month LI_Year ~
LC_Source LI_View LI_Cur MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS LI_Month LI_Year LC_Source LI_View LI_Cur ~
LD_NetIssued LD_ComPayable LD_Charges LD_PaidCom LD_Cost LD_DiscPayable ~
LD_Fixed LD_OSPrem LD_Stamps LD_OSClaims LD_Tax LD_OSClaimsRet LD_Total ~
LD_OSClaimsRI LD_NetCeded LD_PaidClaims LD_ComRecev LD_PaidClaimsRet ~
LD_PrmReserv LD_PaidClaimsRI LD_PrmReservRI LD_SpclReserv LD_MathReserv 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LI_Month LI_Year LC_Source 
&Scoped-define List-4 LD_NetIssued LD_ComPayable LD_Charges LD_PaidCom ~
LD_Cost LD_Fixed LD_OSPrem LD_Stamps LD_Tax LD_Total 
&Scoped-define List-5 LD_NetCeded LD_ComRecev LD_PrmReserv LD_PrmReservRI ~
LD_SpclReserv LD_MathReserv 
&Scoped-define List-6 LD_DiscPayable LD_OSClaims LD_OSClaimsRet ~
LD_OSClaimsRI LD_PaidClaims LD_PaidClaimsRet LD_PaidClaimsRI 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cloase" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_View 
     LABEL "View" 
     SIZE 16 BY 1.14
     FONT 4.

DEFINE VARIABLE LD_Charges AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Charges" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ComPayable AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Payable" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_ComRecev AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Commissions" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Commissions /Ceded"
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LD_Cost AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Policy Cost" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_DiscPayable AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Discounts" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Payable Discounts"
     BGCOLOR 7 FGCOLOR 11 .

DEFINE VARIABLE LD_Fixed AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Fixed Stamps" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_MathReserv AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Mathematical" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 4 .

DEFINE VARIABLE LD_NetCeded AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Premiums" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 3 FGCOLOR 15 .

DEFINE VARIABLE LD_NetIssued AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net Premium" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_OSClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Claims" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Claims"
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_OSClaimsRet AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Retained" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "O/Retention of O/S Claims"
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_OSClaimsRI AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "R/I Share" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "of O/S Claims"
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_OSPrem AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Premiums" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_PaidClaims AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Claims" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Claims - Recoveries"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_PaidClaimsRet AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Retained" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "O/Retention of Paid Claims"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_PaidClaimsRI AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "R/I Share" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "of Paid Claims"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_PaidCom AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Paid" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_PrmReserv AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Premiums" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05 TOOLTIP "Premium Reserves"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_PrmReservRI AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "R/I Share" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_SpclReserv AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Special" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Stamps AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Prop. Stamps" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Tax AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Taxes" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Total AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Premium" 
     VIEW-AS FILL-IN 
     SIZE 22.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Month AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "Month" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Source AS CHARACTER INITIAL "3" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Direct", "1",
"Accepted", "2",
"All", "3"
     SIZE 17.2 BY 3.19 TOOLTIP "Source of Business"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Cur AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local Currency", 1,
"Control Currency", 2
     SIZE 33.4 BY 1.67 TOOLTIP "Select Currency to view"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_View AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Net Premium", 1,
"Total Premium", 2
     SIZE 17.8 BY 1.67 TOOLTIP "Select Currency to view"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35 BY 2.29.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.6 BY 1.57.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 4.67.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35 BY 3.91.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 3.91.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 3.91.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 7.81.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.6 BY 3.91.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.6 BY 4.76.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40.6 BY 3.52.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 2.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      TECHSUM, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TECHSUM.Product COLUMN-LABEL "Prod" FORMAT "X(6)"
      PRODUCT.Prod_Desc COLUMN-LABEL "Product Name" FORMAT "X(30)"
            COLUMN-FONT 4
      (IF LI_View = 1 THEN TECHSUM.NetIssued[LI_Cur] ELSE TECHSUM.TotalPrem[LI_Cur]) COLUMN-LABEL "Premium" FORMAT "->>>,>>>,>>>,>>9.99<"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 61.8 BY 17.14
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Close AT ROW 1.52 COL 143.4
     Btn_View AT ROW 1.57 COL 77.8
     LI_Month AT ROW 1.62 COL 10.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Year AT ROW 1.62 COL 16.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Source AT ROW 1.81 COL 37.6 NO-LABEL
     LI_View AT ROW 1.81 COL 57.8 NO-LABEL
     LI_Cur AT ROW 3.38 COL 2.4 NO-LABEL
     MAIN-BRW AT ROW 5.62 COL 1.6
     LD_NetIssued AT ROW 5.86 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_ComPayable AT ROW 5.86 COL 124.2 COLON-ALIGNED HELP
          "Payable Commissions on Issued Premiums"
     LD_Charges AT ROW 6.91 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_PaidCom AT ROW 6.91 COL 124.2 COLON-ALIGNED HELP
          "Paid Commissions"
     LD_Cost AT ROW 7.95 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_DiscPayable AT ROW 7.95 COL 124.2 COLON-ALIGNED HELP
          "Payable Discounts on Issued Premiums"
     LD_Fixed AT ROW 9 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_OSPrem AT ROW 9.76 COL 124.2 COLON-ALIGNED HELP
          "O/S Premiums at End of Month"
     LD_Stamps AT ROW 10.05 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_OSClaims AT ROW 10.81 COL 124.2 COLON-ALIGNED HELP
          "O/S Claims less Recoveries"
     LD_Tax AT ROW 11.1 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_OSClaimsRet AT ROW 11.86 COL 124.2 COLON-ALIGNED HELP
          "R/I Share on O/S Claims"
     LD_Total AT ROW 12.14 COL 83.8 COLON-ALIGNED HELP
          "Issued Net Premium"
     LD_OSClaimsRI AT ROW 12.91 COL 124.2 COLON-ALIGNED HELP
          "R/I Share on O/S Claims"
     LD_NetCeded AT ROW 13.62 COL 83.8 COLON-ALIGNED HELP
          "Ceded Net Premium"
     LD_PaidClaims AT ROW 14.33 COL 124.2 COLON-ALIGNED HELP
          "Paid Claims"
     LD_ComRecev AT ROW 14.67 COL 83.8 COLON-ALIGNED HELP
          "Receivable Commissions/Ceded Premiums"
     LD_PaidClaimsRet AT ROW 15.38 COL 124.2 COLON-ALIGNED HELP
          "Paid Claims R/I Share"
     LD_PrmReserv AT ROW 16.1 COL 83.8 COLON-ALIGNED HELP
          "Premium Reserves"
     LD_PaidClaimsRI AT ROW 16.43 COL 124.2 COLON-ALIGNED HELP
          "Paid Claims R/I Share"
     LD_PrmReservRI AT ROW 17.14 COL 83.8 COLON-ALIGNED HELP
          "R/I Share of Premium Reserves"
     LD_SpclReserv AT ROW 18.19 COL 83.8 COLON-ALIGNED HELP
          "Special Reserves"
     LD_MathReserv AT ROW 19.24 COL 83.8 COLON-ALIGNED HELP
          "Life Mathematical Reserves"
     " Source" VIEW-AS TEXT
          SIZE 8.6 BY .67 AT ROW 1 COL 37.4
          FONT 4
     " Display" VIEW-AS TEXT
          SIZE 8.2 BY .67 AT ROW 1 COL 58
          FONT 4
     RECT-2 AT ROW 1.33 COL 1.6
     RECT-3 AT ROW 1.33 COL 36.2
     RECT-4 AT ROW 1.33 COL 56.6
     RECT-10 AT ROW 1.33 COL 77
     " Currency" VIEW-AS TEXT
          SIZE 10 BY .67 AT ROW 2.62 COL 2.8
          FONT 4
     RECT-1 AT ROW 2.95 COL 1.6
     " Issued" VIEW-AS TEXT
          SIZE 8 BY .57 AT ROW 5.38 COL 66
          FONT 4
     " Commissions" VIEW-AS TEXT
          SIZE 13.4 BY .67 AT ROW 5.38 COL 111
          FONT 4
     RECT-5 AT ROW 5.67 COL 64.2
     RECT-6 AT ROW 5.67 COL 109.2
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " Outstanding" VIEW-AS TEXT
          SIZE 13.2 BY .67 AT ROW 9.19 COL 111
          FONT 4
     RECT-7 AT ROW 9.48 COL 109.2
     " Ceded" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 13 COL 66
          FONT 4
     RECT-9 AT ROW 13.38 COL 64.2
     " Paid" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 13.81 COL 111
          FONT 4
     RECT-8 AT ROW 14.14 COL 109.2
     " Reserves" VIEW-AS TEXT
          SIZE 11.2 BY .67 AT ROW 15.57 COL 66
          FONT 4
     RECT-11 AT ROW 15.86 COL 64.2
     SPACE(40.79) SKIP(2.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Monthly Production Technical Data".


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
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-5 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Source IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_ComPayable IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_ComRecev IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_DiscPayable IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_MathReserv IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_NetCeded IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_NetIssued IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_OSClaims IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_OSClaimsRet IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_OSClaimsRI IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_OSPrem IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_PaidClaims IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_PaidClaimsRet IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_PaidClaimsRI IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LD_PaidCom IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_PrmReserv IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_PrmReservRI IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_SpclReserv IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LD_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LD_Total IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN LI_Month IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TECHSUM,ims.PRODUCT OF ims.TECHSUM"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.TECHSUM.Product
"TECHSUM.Product" "Prod" "X(6)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Product Name" "X(30)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF LI_View = 1 THEN TECHSUM.NetIssued[LI_Cur] ELSE TECHSUM.TotalPrem[LI_Cur])" "Premium" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Monthly Production Technical Data */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_View MAIN-FRAME
ON CHOOSE OF Btn_View IN FRAME MAIN-FRAME /* View */
DO:
   RUN Validate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Source
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Source MAIN-FRAME
ON VALUE-CHANGED OF LC_Source IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetToolTip.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Cur MAIN-FRAME
ON VALUE-CHANGED OF LI_Cur IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetToolTip.
   IF AVAILABLE TECHSUM THEN MAIN-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Month MAIN-FRAME
ON LEAVE OF LI_Month IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN LI_Month.
   IF LI_Month < 1 OR LI_Month > 12 THEN DO:
      MESSAGE "Invalid Month of Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN Validate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_View MAIN-FRAME
ON VALUE-CHANGED OF LI_View IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetToolTip.
   IF AVAILABLE TECHSUM THEN MAIN-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year MAIN-FRAME
ON LEAVE OF LI_Year IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Year.
   IF LI_Year = 0 THEN DO:
      MESSAGE "Invalid Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LI_Year < 100 THEN DO:
      LI_Year = LI_Year + 1900.
      DISPLAY LI_Year WITH FRAME MAIN-FRAME.
   END.
   RUN Validate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE TECHSUM THEN DO:
      ASSIGN LD_NetIssued     = TECHSUM.NetIssued[LI_Cur]
             LD_Charges       = TECHSUM.Charges[LI_Cur]
             LD_Cost          = TECHSUM.PolicyCost[LI_Cur]
             LD_Fixed         = TECHSUM.FixedStps[LI_Cur]
             LD_Stamps        = TECHSUM.Stamps[LI_Cur]
             LD_Tax           = TECHSUM.Tax[LI_Cur]
             LD_Total         = TECHSUM.Total[LI_Cur]
             LD_ComPayable    = TECHSUM.ComPayable[LI_Cur]
             LD_PaidCom       = TECHSUM.PaidCom[LI_Cur]
             LD_OSPrem        = TECHSUM.OSPrem[LI_Cur]
             LD_OSClaims      = TECHSUM.OSClaims[LI_Cur]
             LD_OSClaimsRet   = TECHSUM.OSClaimsRet[LI_Cur]
             LD_OSClaimsRI    = TECHSUM.OSClaimsRI[LI_Cur]
             LD_PaidClaims    = TECHSUM.PaidClaims[LI_Cur]
             LD_PaidClaimsRet = TECHSUM.PaidClaimsRet[LI_Cur]
             LD_PaidClaimsRI  = TECHSUM.PaidClaimsRI[LI_Cur]
             LD_PrmReserv     = TECHSUM.PrmReserv[LI_Cur]
             LD_PrmReservRI   = TECHSUM.PrmReservRI[LI_Cur]
             LD_SpclReserv    = TECHSUM.SpclReserv[LI_Cur]
             LD_NetCeded      = TECHSUM.NetCeded[LI_Cur]
             LD_ComRecev      = TECHSUM.ComRecev[LI_Cur]
             LD_MathReserv    = TECHSUM.MathReserv[LI_Cur].
      DISPLAY {&LIST-4} {&LIST-5} {&LIST-6} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-4} {&LIST-5} {&LIST-6} IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN LEAVE MAIN-BLOCK.
   RUN lib\GetCYDes.p (SYSENV.Base_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_LCYShort = ENTRY(2,LC_Work)
          LC_LCYDesc  = ENTRY(1,LC_Work)
          LL_Work     = LI_Cur:REPLACE(LC_LCYDesc, "", "Local Currency").
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_FCYShort = ENTRY(2,LC_Work)
          LC_FCYDesc  = ENTRY(1,LC_Work)
          LL_Work     = LI_Cur:REPLACE(LC_FCYDesc, "", "Control Currency").
   ASSIGN LI_Month = MONTH(TODAY) - 1
          LI_Year  = YEAR(TODAY).
   IF LI_Month = 0 THEN
      ASSIGN LI_Month = 12
             LI_Year = LI_Year - 1.
   ASSIGN LC_Fiscal = STRING(LI_Year,"9999").
   RUN OpenQuery.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Close.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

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
  DISPLAY LI_Month LI_Year LC_Source LI_View LI_Cur LD_NetIssued LD_ComPayable 
          LD_Charges LD_PaidCom LD_Cost LD_DiscPayable LD_Fixed LD_OSPrem 
          LD_Stamps LD_OSClaims LD_Tax LD_OSClaimsRet LD_Total LD_OSClaimsRI 
          LD_NetCeded LD_PaidClaims LD_ComRecev LD_PaidClaimsRet LD_PrmReserv 
          LD_PaidClaimsRI LD_PrmReservRI LD_SpclReserv LD_MathReserv 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Close Btn_View LI_Month LI_Year LC_Source LI_View LI_Cur MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH TECHSUM WHERE TECHSUM.Fiscal_Year = LC_Fiscal
                             AND TECHSUM.Sub_Month =  LI_Month
                             AND TECHSUM.Src_of_Bus = LC_Source NO-LOCK,
              EACH PRODUCT OF TECHSUM NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetToolTip MAIN-FRAME 
PROCEDURE SetToolTip :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MAIN-BRW:ToolTip = ENTRY(INTEGER(LC_Source),"Direct,Accepted,All") + " Business " + 
                      ENTRY(LI_View, "Net,Total") + " Premiums in " +
                      (IF LI_Cur = 1 THEN LC_LCYShort ELSE LC_FCYShort).
END.
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}
          LC_Fiscal = STRING(LI_Year,"9999").
   IF LI_Month < 1 OR LI_Month > 12 THEN DO:
      MESSAGE "Invalid Month of Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_Month.
   END.
   IF LI_Year = 0 THEN DO:
      MESSAGE "Invalid Year!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LI_Year.
   END.
   RUN OpenQuery.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


