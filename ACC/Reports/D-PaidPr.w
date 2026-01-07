&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\reports\D-PaidPr.w
 Description: Paid Premiums, O/S Down Payments, O/S Claim Transactions
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  REFUND-PREMIUM   "REFUND-PREMIUM"

&SCOPED-DEFINE REP_NAME     "UNPREM"
&SCOPED-DEFINE REP_DESC     "Paid Premiums Bordereaux"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   225
&SCOPED-DEFINE PAGE_LENGTH  88
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-PAIDPr.W"
&SCOPED-DEFINE REP_TEMP     "PaidPrm.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.
DEF VAR LC_UserID       AS CHAR NO-UNDO.
DEF VAR LC_Station      AS CHAR NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename     AS CHAR NO-UNDO.
DEF VAR LC_HdrDate      AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF VAR LC_AD           AS CHAR NO-UNDO.
DEF VAR LC_ACDEsc       AS CHAR NO-UNDO.
DEF VAR LC_FromAD       AS CHAR NO-UNDO.
DEF VAR LC_ToAD         AS CHAR NO-UNDO.
DEF VAR LC_InclList     AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR NO-UNDO.
DEF VAR LC_ViewFile     AS CHAR NO-UNDO.
DEF VAR LD_Outstanding      AS DEC      NO-UNDO.
DEF VAR LD_OutstandingLC    AS DEC      NO-UNDO.
DEF VAR LC_StatusList       AS CHAR     NO-UNDO.
DEF VAR LC_Choice           AS CHAR     NO-UNDO.
DEF VAR LC_PrmStatusList    AS CHAR     NO-UNDO.
DEF VAR LI_LCDec            AS INT      NO-UNDO.

DEF TEMP-TABLE T-ACCDEST NO-UNDO
    field Acc_Dest      like    ACCDEST.Acc_Dest
    field Product       like    UNPAID.Product
    field Cur_Code      like    UNPAID.Cur_Code
    field TotalFC       like    UNPAID.TotalFC 
    field TotalLC       like    UNPAID.TotalLC 
    field UnclearedFC   like    UNPAID.UnclearedFC 
    field UnclearedLC   like    UNPAID.UnclearedLC 
    field PaidFC        like    UNPAID.PaidFC 
    field PaidLC        like    UNPAID.PaidLC 
    field Discount      like    UNPAID.Discount 
    field DiscountLC    like    UNPAID.AddDiscountLC 
    index by-AccDest    is primary Acc_Dest Product Cur_Code
    index by-Product    Product cur_code.
    
DEF TEMP-TABLE T-AGING  NO-UNDO
    field Product       like    UNPAID.Product
    field Cur_Code      like    UNPAID.Cur_Code
    field Age           AS INT Format ">9"
    field TotalFC       like    UNPAID.TotalFC 
    field TotalLC       like    UNPAID.TotalLC 
    field UnclearedFC   like    UNPAID.UnclearedFC 
    field UnclearedLC   like    UNPAID.UnclearedLC 
    field PaidFC        like    UNPAID.PaidFC 
    field PaidLC        like    UNPAID.PaidLC 
    field Discount      like    UNPAID.Discount 
    field DiscountLC    like    UNPAID.AddDiscountLC 
    index by-Aging      is primary Product Cur_Code Age
    index by-cur        Cur_Code Age Product.

DEF TEMP-TABLE T-AccBal  NO-UNDO
    field Acc_Dest      like    ACCDEST.Acc_Dest
    field TotalLC       like    UNPAID.TotalLC
    field DiscLC        like    UNPAID.TotalLC
    field RecPrem       like    UNPAID.TotalLC 
    field RefPrem       like    UNPAID.TotalLC 
    index T-AccBal      is primary Acc_Dest.

DEF TEMP-TABLE T-Files  NO-UNDO
    field PFileName     AS CHAR FORMAT "X(28)"
    field PFullName     AS CHAR FORMAT "X(70)"
    index by-Aging      is primary PFileName.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME AGING-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-AGING CURRENCY T-Files ACCDEST PRODUCT ~
T-ACCDEST

/* Definitions for BROWSE AGING-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-AGING-BRW (IF T-AGING.Age = 0 THEN "Total" ELSE (IF T-AGING.Age = 13 THEN " > 12" ELSE " < " + STRING(T-AGING.Age, ">9"))) (IF T-AGING.Age = 0 THEN CURRENCY.Cur_Short ELSE "") T-AGING.TotalFC T-AGING.PaidFC T-AGING.Discount (T-AGING.TotalFC - T-AGING.Discount - T-AGING.PaidFC) T-AGING.UnclearedFC T-AGING.TotalLC T-AGING.PaidLC T-AGING.DiscountLC (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC) T-AGING.UnclearedLC   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGING-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-AGING-BRW
&Scoped-define SELF-NAME AGING-BRW
&Scoped-define OPEN-QUERY-AGING-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-AGING NO-LOCK            EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGING-BRW T-AGING CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-AGING-BRW T-AGING


/* Definitions for BROWSE FILES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-FILES-BRW T-Files.PFileName   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FILES-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-FILES-BRW
&Scoped-define SELF-NAME FILES-BRW
&Scoped-define OPEN-QUERY-FILES-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-Files NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FILES-BRW T-Files
&Scoped-define FIRST-TABLE-IN-QUERY-FILES-BRW T-Files


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ACCDEST.Acc_Dest ACCDEST.Dest_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ACCDEST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ACCDEST
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ACCDEST


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODUCT.Product + " -" + PRODUCT.Prod_Desc CURRENCY.Cur_Short T-ACCDEST.TotalFC T-ACCDEST.PaidFC T-ACCDEST.Discount (T-ACCDEST.TotalFC - T-ACCDEST.Discount - T-ACCDEST.PaidFC) T-ACCDEST.UnclearedFC T-ACCDEST.TotalLC T-ACCDEST.PaidLC T-ACCDEST.DiscountLC (T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC) T-ACCDEST.UnclearedLC   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY {&SELF-NAME}      FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = ACCDEST.Acc_Dest NO-LOCK, ~
                EACH T-ACCDEST WHERE T-ACCDEST.Acc_Dest = ACCDEST.Acc_Dest                           AND T-ACCDEST.Product  = PRODUCT.Product NO-LOCK.          EACH CURRENCY  WHERE CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODUCT T-ACCDEST CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-Nothing FILES-BRW MAIN-BRW PROD-BRW ~
AGING-BRW LD_FromDate LD_ToDate LI_Details LL_PrintAll Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_FromDate LD_ToDate LI_Details ~
LL_PrintAll LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 FILES-BRW MAIN-BRW PROD-BRW AGING-BRW LD_FromDate ~
LD_ToDate LI_Details LL_PrintAll Bn_View 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "Print Paid Premiums":L 
     SIZE 27.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_View 
     LABEL "Select File to View" 
     SIZE 31.4 BY 1.43 TOOLTIP "View Selected file"
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 52.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 52.4 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Details AS INTEGER INITIAL 999999 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "No Details", 999999,
"if #Payments >1", 1,
"All Payments", 0
     SIZE 19.6 BY 3.48 TOOLTIP "Select level of Details"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.2 BY 1.86
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.4 BY 4.1.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 4.1.

DEFINE RECTANGLE RECT-Nothing
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 3.4 BY 1.43 TOOLTIP "This does nothing."
     BGCOLOR 0 .

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print ALL Bordereaux" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.4 BY 1.05 TOOLTIP "Activate to Print All A/c Destinations"
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AGING-BRW FOR 
      T-AGING, 
      CURRENCY SCROLLING.

DEFINE QUERY FILES-BRW FOR 
      T-Files SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      ACCDEST SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      PRODUCT, 
      T-ACCDEST, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE AGING-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AGING-BRW MAIN-FRAME _FREEFORM
  QUERY AGING-BRW DISPLAY
      (IF T-AGING.Age = 0 THEN "Total" 
          ELSE (IF T-AGING.Age = 13 THEN " > 12" ELSE " < " + STRING(T-AGING.Age, ">9")))
                         COLUMN-LABEL "< Months"  FORMAT "X(8)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (IF T-AGING.Age = 0 THEN CURRENCY.Cur_Short  ELSE "")
                         COLUMN-LABEL " C/Y "  FORMAT "X(4)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.TotalFC    COLUMN-LABEL "Total Due"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.PaidFC     COLUMN-LABEL "Total Paid" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.Discount   COLUMN-LABEL "Discounts"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGING.TotalFC - T-AGING.Discount - T-AGING.PaidFC)
                         COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.UnclearedFC COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 116.6 BY 6.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FILES-BRW MAIN-FRAME _FREEFORM
  QUERY FILES-BRW DISPLAY
      T-Files.PFileName  COLUMN-LABEL "Files to View"  FORMAT "X(27)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 31.4 BY 6.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      ACCDEST.Acc_Dest COLUMN-LABEL "Ad" COLUMN-FONT 4
      ACCDEST.Dest_Name COLUMN-LABEL "Accounting Destination" FORMAT "X(50)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 35.4 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Accounting Destinations".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _FREEFORM
  QUERY PROD-BRW DISPLAY
      PRODUCT.Product + " -" +
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(26)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y " FORMAT "X(4)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      T-ACCDEST.TotalFC    COLUMN-LABEL "Total Due"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.PaidFC     COLUMN-LABEL "Total Paid" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.Discount   COLUMN-LABEL "Discounts"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-ACCDEST.TotalFC - T-ACCDEST.Discount - T-ACCDEST.PaidFC)
                         COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.UnclearedFC COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 112.6 BY 9.43
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FILES-BRW AT ROW 15.14 COL 1.6
     MAIN-BRW AT ROW 1.14 COL 1.6
     PROD-BRW AT ROW 5.57 COL 37.4
     AGING-BRW AT ROW 15.14 COL 33.6
     LD_FromDate AT ROW 1.91 COL 44 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 3 COL 44 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Details AT ROW 1.91 COL 62.6 NO-LABEL
     LL_PrintAll AT ROW 1.91 COL 84.8
     Bn_Print AT ROW 1.86 COL 115 HELP
          "Print Report"
     Btn_Cancel AT ROW 1.76 COL 143.2
     Bn_View AT ROW 13.52 COL 1.6
     REP-MSG1 AT ROW 4.24 COL 95.6 COLON-ALIGNED
     LD_Today AT ROW 4.71 COL 44 COLON-ALIGNED
     REP-MSG2 AT ROW 4.91 COL 95.6 COLON-ALIGNED
     RECT-1 AT ROW 1.43 COL 83.8
     RECT-17 AT ROW 1.43 COL 61.6
     RECT-18 AT ROW 1.43 COL 37.4
     RECT-Nothing AT ROW 13.52 COL 33.6
     " Period" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 1.14 COL 38.8
          FONT 4
     " Details" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 1.14 COL 63
          FONT 4
     " Option" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 1.14 COL 85
          FONT 4
     SPACE(57.99) SKIP(19.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Paid Premiums Bordereaux":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB FILES-BRW 1 MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW FILES-BRW MAIN-FRAME */
/* BROWSE-TAB PROD-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB AGING-BRW PROD-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BROWSE AGING-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       AGING-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 2.

/* SETTINGS FOR BUTTON Bn_View IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BROWSE FILES-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LI_Details IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* SETTINGS FOR BROWSE PROD-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       PROD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 2.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AGING-BRW
/* Query rebuild information for BROWSE AGING-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-AGING NO-LOCK
           EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE AGING-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FILES-BRW
/* Query rebuild information for BROWSE FILES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-Files NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE FILES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ACCDEST"
     _FldNameList[1]   > ims.ACCDEST.Acc_Dest
"ACCDEST.Acc_Dest" "Ad" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.ACCDEST.Dest_Name
"ACCDEST.Dest_Name" "Accounting Destination" "X(50)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = ACCDEST.Acc_Dest NO-LOCK,
         EACH T-ACCDEST WHERE T-ACCDEST.Acc_Dest = ACCDEST.Acc_Dest
                          AND T-ACCDEST.Product  = PRODUCT.Product NO-LOCK.
         EACH CURRENCY  WHERE CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "PRODUCT.Acc_Dest = ACCDEST.Acc_Dest"
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Paid Premiums Bordereaux */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print Paid Premiums */
DO:
   ASSIGN LL_PrintAll LD_FromDate LD_ToDate LI_Details.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print
      WITH FRAME MAIN-FRAME.
   
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      RUN util\ViewFilD.w (LC_RepName).
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print
     WITH FRAME MAIN-FRAME.
   HIDE REP-MSG1 REP-MSG2 IN FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_View MAIN-FRAME
ON CHOOSE OF Bn_View IN FRAME MAIN-FRAME /* Select File to View */
DO:
   IF LC_ViewFile <> "" THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_ViewFile).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ELSE DO:
      MESSAGE "No File is Selected!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FILES-BRW
&Scoped-define SELF-NAME FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILES-BRW MAIN-FRAME
ON VALUE-CHANGED OF FILES-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-FILES THEN DO:
      ASSIGN LC_ViewFile = T-FILES.PFullName
             Bn_View:LABEL = "View file " + T-Files.PFileName
             Bn_View:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN LC_ViewFile = ""
             Bn_View:LABEL = "View file... "
             Bn_View:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ACCDEST THEN DO:
      ASSIGN LC_AD     = ACCDEST.Acc_Dest
             LC_ACDesc = ACCDEST.Dest_Name
             PROD-BRW:TOOLTIP = LC_ACDesc + " Paid Premiums by C/Y".
             
      OPEN QUERY PROD-BRW
             FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = ACCDEST.Acc_Dest NO-LOCK,
                 EACH T-ACCDEST WHERE T-ACCDEST.Acc_Dest = ACCDEST.Acc_Dest 
                                  AND T-ACCDEST.Product  = PRODUCT.Product NO-LOCK,
                 EACH CURRENCY  WHERE CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY PROD-BRW
             FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = ? NO-LOCK,
                 EACH T-ACCDEST WHERE T-ACCDEST.Acc_Dest = ?
                                  AND T-ACCDEST.Product  = ? NO-LOCK,
                 EACH CURRENCY  WHERE CURRENCY.Cur_Code = ? NO-LOCK.
   END.
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON VALUE-CHANGED OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-ACCDEST THEN DO:
      ASSIGN AGING-BRW:TOOLTIP = PRODUCT.Prod_Desc + " Paid Prem. /" + CURRENCY.Cur_Short + " by Age".
      OPEN QUERY AGING-BRW
             FOR EACH T-AGING  WHERE T-AGING.Product = T-ACCDEST.Product 
                                 AND T-AGING.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK,
                 EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK.
      
   END.
   ELSE DO:
      OPEN QUERY AGING-BRW
             FOR EACH T-AGING  WHERE T-AGING.Product = ? NO-LOCK,
                 EACH CURRENCY WHERE CURRENCY.Cur_Code = ? NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RECT-Nothing
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RECT-Nothing MAIN-FRAME
ON MOUSE-SELECT-CLICK OF RECT-Nothing IN FRAME MAIN-FRAME
DO:
   MESSAGE "Well, it does say, it does nothing, doesn't it?" SKIP(1)
           "But since you're curious, then now you won't see it." SKIP(1)
           "                Are you Satisfied?" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RECT-Nothing:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGING-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0.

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
   FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   LI_LCDec = CURRENCY.Nbr_Dec.
   RUN lib\CanDoIt.p  ("UNPBRD", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Program!"
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\"
          LL_Started = no
          LC_Choice  = "1"
          LD_FromDate = DATE(MONTH(TODAY),1,YEAR(TODAY))
          LD_ToDate   = TODAY.

   RUN enable_UI.
   RUN SetChoice.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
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
  DISPLAY LD_FromDate LD_ToDate LI_Details LL_PrintAll LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE RECT-Nothing FILES-BRW MAIN-BRW PROD-BRW AGING-BRW LD_FromDate 
         LD_ToDate LI_Details LL_PrintAll Bn_Print Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAccBalances MAIN-FRAME 
PROCEDURE PrintAccBalances :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RecGL    AS CHAR NO-UNDO.
DEF VAR LC_RefGL    AS CHAR NO-UNDO.
DEF VAR LD_Bal      AS DEC  NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = {&GL-END-MONTH}
             AND CODES.Code = {&UNPAID-PREMIUM} NO-LOCK NO-ERROR.
ASSIGN LC_RecGL = ENTRY(2, CODES.Frn_Full).
FIND CODES WHERE CODES.Tbl_Name = {&GL-END-MONTH}
             AND CODES.Code = {&REFUND-PREMIUM} NO-LOCK NO-ERROR.
ASSIGN LC_RefGL= ENTRY(2, CODES.Frn_Full).

DO WITH FRAME MAIN-FRAME:
   FOR EACH CHART WHERE CHART.GL_NO BEGINS LC_RecGL NO-LOCK:
       IF NOT CHART.GL_Detail THEN NEXT.
       ASSIGN LD_Bal  = 0
              LC_Work = SUBSTR(CHART.GL_NO,6,2).
       RUN acc\GetGlBal.p (GC_Fiscal, CHART.GL_NO, "LC", OUTPUT LD_Bal).
       FIND T-ACCBAL WHERE T-ACCBAL.Acc_Dest = LC_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE T-ACCBAL THEN DO:
          CREATE T-ACCBAL.
          ASSIGN T-ACCBAL.Acc_Dest = LC_Work.
       END.
       ASSIGN T-ACCBAL.RecPrem = - LD_Bal.
   END.
   FOR EACH CHART WHERE CHART.GL_NO BEGINS LC_RefGL NO-LOCK:
       IF NOT CHART.GL_Detail THEN NEXT.
       ASSIGN LD_Bal  = 0
              LC_Work = SUBSTR(CHART.GL_NO,6,2).
       RUN acc\GetGlBal.p (GC_Fiscal, CHART.GL_NO, "LC", OUTPUT LD_Bal).
       FIND T-ACCBAL WHERE T-ACCBAL.Acc_Dest = LC_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE T-ACCBAL THEN DO:
          CREATE T-ACCBAL.
          ASSIGN T-ACCBAL.Acc_Dest = LC_Work.
       END.
       ASSIGN T-ACCBAL.RefPrem = LD_Bal.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAccDestSum MAIN-FRAME 
PROCEDURE PrintAccDestSum :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintADSummary MAIN-FRAME 
PROCEDURE PrintADSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_AD           AS CHAR         NO-UNDO.
DEF VAR LC_Cur          AS CHAR         NO-UNDO.
DEF VAR LC_LCY          AS CHAR         NO-UNDO.
DEF VAR LC_FileName     AS CHAR         NO-UNDO.
DEF VAR LI_Page         AS INT          NO-UNDO.
DEF VAR LD_Outstanding  AS DEC          NO-UNDO.
DEF VAR LD_OSLC         AS DEC          NO-UNDO.
DEF VAR i               AS INT          NO-UNDO.
DEF VAR LD_ADOSLC       AS DEC          NO-UNDO.
DEF VAR LD_OSCY         AS DEC          NO-UNDO.
DEF VAR LD_TotLC        AS DEC          NO-UNDO.
DEF VAR LD_ADDiscLC     AS DEC          NO-UNDO.
DEF VAR LD_TotDiscLC    AS DEC          NO-UNDO.
DEF VAR LD_DifLC        AS DEC          NO-UNDO.
DEF VAR LD_TotRec       AS DEC          NO-UNDO.
DEF VAR LD_TotRef       AS DEC          NO-UNDO.
DEF VAR LD_AccOS        AS DEC          NO-UNDO.
DEF VAR LD_TotAccOS     AS DEC          NO-UNDO.
DEF VAR LD_UnpBal       AS DEC          NO-UNDO.
DEF VAR LD_TotUnpBal    AS DEC          NO-UNDO.
DEF VAR LD_TotDif       AS DEC          NO-UNDO.
DEF VAR LD_TotPrem      AS DEC          NO-UNDO.
DEF VAR LD_TotDisc      AS DEC          NO-UNDO.

FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
ASSIGN LC_LCY       = CURRENCY.CUr_Short
       LC_FileName  = LC_FilesLoc + "PaidAdSum.Prn"
       LI_Page      = 1
       LD_TotLC     = 0
       LD_TotDiscLC = 0
       LC_AD        = ""
       LC_Cur       = "".
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-AGHeader.
/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 187
          LC_RepDate                   TO 199   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"     SKIP
        "SUMMARY BY ACCOUNTING DESTINATION"   AT 74
          "Page:"                      TO 187
          STRING(LI_Page,">>,>>9") TO 199 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-AGHeader PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-ACCDEST NO-LOCK,
       EACH ACCDEST WHERE ACCDEST.Acc_Dest   = T-ACCDEST.Acc_Dest NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product    = T-ACCDEST.Product  NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK
       BREAK BY T-ACCDEST.Acc_Dest
             BY T-ACCDEST.Cur_Code
             BY T-ACCDEST.Product:
       IF FIRST-OF(T-ACCDEST.Acc_Dest) THEN DO:
          ASSIGN LD_ADOSLC   = 0
                 LD_ADDiscLC = 0.
       END.
       IF FIRST-OF(T-ACCDEST.Cur_Code) THEN DO:
          ASSIGN LD_OSCY = 0.
       END.
       ASSIGN LD_Outstanding = T-ACCDEST.TotalFC - T-ACCDEST.Discount   - T-ACCDEST.PaidFC
              LD_OSCY        = LD_OSCY + LD_Outstanding
              LD_OSLC        = T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC
              LD_ADOSLC      = LD_ADOSLC + LD_OSLC
              LD_ADDiscLC    = LD_ADDiscLC + T-ACCDEST.DiscountLC
              LC_Cur         = CURRENCY.Cur_Short
              LC_AD          = "".
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          LI_Page = LI_Page + 1.
          PAGE STREAM R-STREAM.
       END.
       DISPLAY STREAM R-STREAM
               T-ACCDEST.Acc_Dest  + "-" +
               ACCDEST.Dest_Name    COLUMN-LABEL "A/C Destination" FORMAT "X(23)"
                                    WHEN FIRST-OF(T-ACCDEST.Acc_Dest)
               T-ACCDEST.Cur_Code + " - " + CURRENCY.Cur_Short
                                    COLUMN-LABEL "Currency" FORMAT "X(8)"
                                    WHEN FIRST-OF(T-ACCDEST.Cur_Code)
               T-ACCDEST.Product + " - " +
               PRODUCT.Prod_Desc    COLUMN-LABEL "Product Name" FORMAT "X(38)"
                                    WHEN FIRST-OF(T-ACCDEST.Product)
               T-ACCDEST.TotalFC    COLUMN-LABEL "Total Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               T-ACCDEST.PaidFC     COLUMN-LABEL "Total Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.PaidFC <> 0
               T-ACCDEST.Discount   COLUMN-LABEL "Total Discounts" FORMAT "->>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.Discount <> 0
               LD_Outstanding       COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               LC_Cur               COLUMN-LABEL "" FORMAT "X(5)"
               LC_AD                COLUMN-LABEL "" FORMAT "X(5)"
               T-ACCDEST.DiscountLC COLUMN-LABEL "Tot.Disc. in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.UnclearedFC <> 0
               LD_OSLC              COLUMN-LABEL "Total O/S in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN 1 = 2
          WITH FRAME REPORT-ADSUM DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

       IF LAST-OF(T-ACCDEST.Cur_Code) AND
          LD_OSCY <> LD_Outstanding THEN DO:
          ASSIGN LC_Cur = CURRENCY.Cur_Short + "*".
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM.
          DISPLAY STREAM R-STREAM
                  LD_OSCY   @ LD_Outstanding
                  LC_Cur
             WITH FRAME REPORT-ADSUM DOWN 
                  WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
       END.

       IF LAST-OF(T-ACCDEST.Acc_Dest) THEN DO:
          ASSIGN LD_TotLC = LD_TotLC + LD_ADOSLC
                 LD_TotDiscLC = LD_TotDiscLC + LD_ADDiscLC
                 LC_AD    = "T(" + T-ACCDEST.Acc_Dest + ")".
          /* DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM. */
          DISPLAY STREAM R-STREAM
                  LC_AD
                  LD_ADDiscLC @ T-ACCDEST.DiscountLC
                  LD_ADOSLC   @ LD_OSLC
             WITH FRAME REPORT-ADSUM DOWN 
                  WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM.
          CREATE T-ACCBAL.
          ASSIGN T-ACCBAL.Acc_Dest = T-ACCDEST.Acc_Dest
                 T-ACCBAL.TotalLC  = LD_ADOSLC
                 T-ACCBAL.DiscLC   = LD_ADDiscLC.
       END.
   END.

   DISPLAY STREAM R-STREAM
           "TOTAL"        AT 155
           LD_TotDiscLC   FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_TotLC       FORMAT "->>>,>>>,>>>,>>9.99<"
      WITH FRAME REPORT-ADSUM1 DOWN 
           WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.

   RUN PrintAccBalances.
   ASSIGN LI_Page      = LI_Page + 1
          LD_TotRec    = 0
          LD_TotRef    = 0
          LD_TotAccOS  = 0
          LD_TotUnpBal = 0
          LD_TotDif    = 0.
          
   PAGE STREAM R-STREAM.
   DISPLAY STREAM R-STREAM
           "" SKIP
           "CONTROLLING RECEIVABLE / REFUND ACCOUNTS:" AT 1 SKIP(1)
      WITH FRAME REPORT-ACC1 DOWN 
           WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   
   FOR EACH T-ACCBAL NO-LOCK,
       EACH ACCDEST WHERE ACCDEST.Acc_Dest = T-ACCBAL.Acc_Dest NO-LOCK:
       ASSIGN LD_TotRec    = LD_TotRec + T-ACCBAL.RecPrem
              LD_TotRef    = LD_TotRef + T-ACCBAL.RefPrem
              LD_AccOS     = T-ACCBAL.RecPrem - T-ACCBAL.RefPrem
              LD_TotAccOS  = LD_TotAccOS + LD_AccOS
              LD_UnpBal    = T-ACCBAL.TotalLC + T-ACCBAL.DiscLC
              LD_TotUnpBal = LD_TotUnpBal + LD_UnpBal
              LD_DifLC     = LD_AccOS - LD_UnpBal
              LD_TotDif    = LD_TotDif + LD_DifLC
              LD_TotPrem   = LD_TotPrem + T-ACCBAL.TotalLC
              LD_TotDisc   = LD_TotDisc + T-ACCBAL.DiscLC.
       DISPLAY STREAM R-STREAM
               T-ACCBAL.Acc_Dest  + "-" +
               ACCDEST.Dest_Name    COLUMN-LABEL "A/C Destination" FORMAT "X(23)"
               T-ACCBAL.RecPrem     COLUMN-LABEL "Accounting!Receivables" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCBAL.RecPrem <> 0
               T-ACCBAL.RefPrem     COLUMN-LABEL "Accounting!Redundable" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCBAL.RefPrem <> 0
               LD_AccOS             COLUMN-LABEL "Accounting!Balance" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN LD_AccOS <> 0
               T-ACCBAL.TotalLC     COLUMN-LABEL "Total O/S!Premiums" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN LD_UnpBal <> 0
               T-ACCBAL.DiscLC      COLUMN-LABEL "Total O/S!Discounts" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN LD_UnpBal <> 0
               LD_UnpBal            COLUMN-LABEL "Total Outstanding!Premiums+Discounts" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN LD_UnpBal <> 0
               LD_DifLC             COLUMN-LABEL "Difference" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN LD_DifLC <> 0
          WITH FRAME REPORT-ACC2 DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
   END.
   DISPLAY STREAM R-STREAM
           "" SKIP
               LD_TotRec      AT 25 FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotRef            FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotAccOS          FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotPrem           FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotDisc           FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotUnpBal         FORMAT "->>>,>>>,>>>,>>9.99<"
               LD_TotDif            FORMAT "->>>,>>>,>>>,>>9.99<"
      WITH FRAME REPORT-ACC3 DOWN 
           WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
   RUN UpdateFiles(LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAgingSummary MAIN-FRAME 
PROCEDURE PrintAgingSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_LCY          AS CHAR         NO-UNDO.
DEF VAR LC_FileName     AS CHAR         NO-UNDO.
DEF VAR LI_Page         AS INT          NO-UNDO.
DEF VAR LD_OSAmtALL     AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSAmtLC      AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSAmt        AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSPct        AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_PrdOSAmt     AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_PrdOSPct     AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_ADOSAmt      AS DEC          NO-UNDO.
DEF VAR LD_ADOSAmtLC    AS DEC          NO-UNDO.
DEF VAR LD_ADOSAmtALL   AS DEC          NO-UNDO.
DEF VAR LD_Outstanding  AS DEC          NO-UNDO.
DEF VAR LD_OSLC         AS DEC          NO-UNDO.
DEF VAR i               AS INT          NO-UNDO.
DEF VAR LD_PrdTotal     AS DEC          NO-UNDO.

FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
ASSIGN LC_LCY      = CURRENCY.CUr_Short
       LC_FileName = LC_FilesLoc + "PaidAgSum.Prn"
       LD_OSAmtALL = 0
       LD_ADOSAmtALL = 0
       LI_Page     = 1.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-AGHeader.
/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 189
          LC_RepDate                   TO 201   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"     SKIP
        "ALL PRODUCTS  AGING SUMMARY"   AT 77
          "Page:"                      TO 189
          STRING(LI_Page,">>,>>9") TO 201 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-AGHeader PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGING NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-AGING.Product NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-Aging.Cur_Code NO-LOCK
       BREAK BY T-AGING.Cur_Code
             BY T-AGING.Product:
       IF FIRST-OF(T-AGING.Cur_Code) THEN DO:
          ASSIGN LD_ADOSAmt  = 0
                 LD_OSAmt    = 0
                 LD_OSPct    = 0
                 LD_OSAmtLC  = 0
                 LD_ADOSAmtLC = 0.
          FOR EACH T-ACCDEST WHERE T-ACCDEST.Cur_Code = T-AGING.Cur_Code NO-LOCK:
             ASSIGN LD_ADOSAmt    = LD_ADOSAmt   + (T-ACCDEST.TotalFC - T-ACCDEST.Discount   - T-ACCDEST.PaidFC)
                    LD_ADOSAmtLC  = LD_ADOSAmtLC + (T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC).
          END.
       END.
       IF FIRST-OF(T-AGING.Product) THEN DO:
          ASSIGN LD_PrdOSPct = 0
                 LD_PrdOSAmt = 0.
       END.
       ASSIGN LI_Work = LOOKUP(STRING(T-AGING.Age,"99"),"01,03,06,09,12,13")
              LD_Outstanding = T-Aging.TotalFC - T-Aging.Discount - T-Aging.PaidFC
              LD_OSLC        = T-Aging.TotalLC - T-Aging.DiscountLC - T-Aging.PaidLC
              LD_OSAmt[LI_work] = LD_OSAmt[LI_work] + LD_Outstanding
              LD_OSAmtLC[LI_work] = LD_OSAmtLC[LI_work] + LD_OSLC
              LD_PrdOSAmt[LI_Work] = LD_Outstanding
              LD_PrdOSPct[LI_Work] = Round(LD_Outstanding * 100 / LD_ADOSAmt,2).
       IF LAST-OF(T-AGING.Product) THEN DO:
          IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
             LI_Page = LI_Page + 1.
             PAGE STREAM R-STREAM.
          END.
          LD_PrdTotal = LD_PrdOSAmt[1] + LD_PrdOSAmt[2] + LD_PrdOSAmt[3] +
                        LD_PrdOSAmt[4] + LD_PrdOSAmt[5] + LD_PrdOSAmt[6].
          DISPLAY STREAM R-STREAM
                  PRODUCT.Product      COLUMN-LABEL "PRD" FORMAT "X(3)"
                  CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
                  LD_PrdTotal          COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_PrdOSAmt[1]          COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[1] <> 0
                  LD_PrdOSPct[1]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[1] <> 0
                  LD_PrdOSAmt[2]          COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[2] <> 0
                  LD_PrdOSPct[2]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[2] <> 0
                  LD_PrdOSAmt[3]          COLUMN-LABEL "O/S < 6 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[3] <> 0
                  LD_PrdOSPct[3]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[3] <> 0
                  LD_PrdOSAmt[4]          COLUMN-LABEL "O/S < 9 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[4] <> 0
                  LD_PrdOSPct[4]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[4] <> 0
                  LD_PrdOSAmt[5]          COLUMN-LABEL "O/S < 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[5] <> 0
                  LD_PrdOSPct[5]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[5] <> 0
                  LD_PrdOSAmt[6]          COLUMN-LABEL "O/S > 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[6] <> 0
                  LD_PrdOSPct[6]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[6] <> 0
                  WITH FRAME PRD-AGING-SUM DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
       END.
       IF LAST-OF(T-AGING.Cur_Code) THEN DO:
          DO i = 1 TO 6:
             LD_OSPct[i] = Round(LD_OSAmt[i] * 100 / LD_ADOSAmt,2).
          END.
          IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
             LI_Page = LI_Page + 1.
             PAGE STREAM R-STREAM.
          END.
          DISPLAY STREAM R-STREAM
                  "" SKIP
                  "   "      
                  CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
                  LD_ADOSAmt           COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_OSAmt[1]          COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[1] <> 0
                  LD_OSPct[1]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[1] <> 0
                  LD_OSAmt[2]          COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[2] <> 0
                  LD_OSPct[2]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[2] <> 0
                  LD_OSAmt[3]          COLUMN-LABEL "O/S < 6 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[3] <> 0
                  LD_OSPct[3]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[3] <> 0
                  LD_OSAmt[4]          COLUMN-LABEL "O/S < 9 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[4] <> 0
                  LD_OSPct[4]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[4] <> 0
                  LD_OSAmt[5]          COLUMN-LABEL "O/S < 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[5] <> 0
                  LD_OSPct[5]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[5] <> 0
                  LD_OSAmt[6]          COLUMN-LABEL "O/S > 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[6] <> 0
                  LD_OSPct[6]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[6] <> 0 SKIP
                  WITH FRAME AGING-SUM DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.

          IF CURRENCY.Cur_Code <> "01" THEN DO:
             DISPLAY STREAM R-STREAM
                     " in"      
                     LC_LCY            COLUMN-LABEL "C/Y" FORMAT "X(4)"
                     LD_ADOSAmtLC      COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                     LD_OSAmtLC[1]     COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[1] <> 0
                     LD_OSPct[1]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2
                     LD_OSAmtLC[2]     COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[2] <> 0
                     LD_OSPct[2]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2
                     LD_OSAmtLC[3]     COLUMN-LABEL "O/S < 6 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[3] <> 0
                     LD_OSPct[3]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2
                     LD_OSAmtLC[4]     COLUMN-LABEL "O/S < 9 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[4] <> 0
                     LD_OSPct[4]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2
                     LD_OSAmtLC[5]     COLUMN-LABEL "O/S < 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[5] <> 0
                     LD_OSPct[5]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2
                     LD_OSAmtLC[6]     COLUMN-LABEL "O/S > 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmtLC[6] <> 0
                     LD_OSPct[6]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN 1 = 2 SKIP(1)
                  WITH FRAME AGING-SUM-LC DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
          END.  
          ELSE DO:
              DISPLAY STREAM R-STREAM
                      ""
                 WITH FRAME PRD-SUM0 DOWN 
                      WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
          END.
          LD_ADOSAmtALL = LD_ADOSAmtALL + LD_ADOSAmtLC.
          DO i = 1 TO 6:
             ASSIGN LD_OSAmtALL[i] = LD_OSAmtALL[i] + LD_OSAmtLC[i].
          END.
       END.
   END.
   DO i = 1 TO 6:
      ASSIGN LD_OSPct[i] = Round(LD_OSAmtALL[i] * 100 / LD_ADOSAmtALL, 2).
   END.
   DISPLAY STREAM R-STREAM
           "ALL"      
           LC_LCY            COLUMN-LABEL "C/Y" FORMAT "X(4)"
           LD_ADOSAmtALL     COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_OSAmtALL[1]     COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[1] <> 0
           LD_OSPct[1]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[1] <> 0
           LD_OSAmtALL[2]     COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[2] <> 0
           LD_OSPct[2]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[2] <> 0
           LD_OSAmtALL[3]     COLUMN-LABEL "O/S < 6 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[3] <> 0
           LD_OSPct[3]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[3] <> 0
           LD_OSAmtALL[4]     COLUMN-LABEL "O/S < 9 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[4] <> 0
           LD_OSPct[4]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[4] <> 0
           LD_OSAmtALL[5]     COLUMN-LABEL "O/S < 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[5] <> 0
           LD_OSPct[5]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[5] <> 0
           LD_OSAmtALL[6]     COLUMN-LABEL "O/S > 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                             WHEN LD_OSAmtALL[6] <> 0
           LD_OSPct[6]       COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                             WHEN LD_OSAmtALL[6] <> 0
      WITH FRAME AGING-SUM-ALL DOWN 
           WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.

   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   RUN UpdateFiles(LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintProductSum MAIN-FRAME 
PROCEDURE PrintProductSum :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_TotFC    AS DEC          NO-UNDO.
DEF VAR LD_TotLC    AS DEC          NO-UNDO.
DEF VAR LD_TotDscFC AS DEC          NO-UNDO.
DEF VAR LD_TotDscLC AS DEC          NO-UNDO.
DEF VAR LD_DscRate  AS DEC          NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           "" SKIP
           "LEGEND: (S) Status: P=Paid, U=Unpaid, W=Waiting,    C=Cancelled" SKIP     
           "------  (M)   Mode: C=Cash, K=Check,  A=In Account, L=Clearing"
           "PRODUCT SUMMARY BY CURRENCY" AT 75 SKIP(1)
      WITH FRAME PROD-SUM WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   FOR EACH T-ACCDEST WHERE T-ACCDEST.Product = PRODUCT.Product NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK:
       ASSIGN LD_TotFC = LD_TotFC + T-ACCDEST.PaidFC
              LD_TotLC = LD_TotLC + T-ACCDEST.PaidLC
              LD_TotDscFC = LD_TotDscFC + T-ACCDEST.Discount
              LD_TotDscLC = LD_TotDscLC + T-ACCDEST.DiscountLC
              LD_DscRate  = ROUND(T-ACCDEST.DiscountLC / T-ACCDEST.Discount, 6).
       DISPLAY STREAM R-STREAM
               CURRENCY.Cur_Code + "   " + CURRENCY.Cur_Short   
                                    COLUMN-LABEL "CURRENCY" FORMAT "X(8)"
               T-ACCDEST.PaidFC     COLUMN-LABEL "Total Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               T-ACCDEST.PaidLC     COLUMN-LABEL "Total Paid / L.CY" FORMAT "->>>,>>>,>>>,>>9.99<"
               T-ACCDEST.Discount   COLUMN-LABEL "Paid Discount C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.Discount <> 0
               T-ACCDEST.DiscountLC COLUMN-LABEL "Paid Discount L/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.DiscountLC <> 0
               LD_DscRate           COLUMN-LABEL "Avg.Rate" FORMAT "->>>,>>9.999999"
                                    WHEN T-ACCDEST.Discount <> 0
         WITH FRAME PRD-SUM DOWN WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
   END.
   DISPLAY STREAM R-STREAM
           "TOTAL/LC"
           LD_TotFC FORMAT "->>>,>>>,>>>,>>9.99<" WHEN 1 = 2
           LD_TotLC FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_TotDscFC FORMAT "->>>,>>>,>>>,>>9.99<" WHEN 1 = 2
           LD_TotDscLC FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_TotDscLC <> 0
         WITH FRAME PRD-SUMLC DOWN NO-LABELS WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_PrmStatus        AS CHAR     NO-UNDO.
DEF VAR LI_NbrRec           AS INT      NO-UNDO.
DEF VAR LI_ADNbrRec         AS INT      NO-UNDO.
DEF VAR LI_Page             AS INT      NO-UNDO.
DEF VAR LC_Product          AS CHAR     NO-UNDO.
DEF VAR LC_Policy           AS CHAR     NO-UNDO.
DEF VAR LC_Payer            AS CHAR     NO-UNDO.
DEF VAR LI_Days             AS INT      NO-UNDO.
DEF VAR LI_NbrPayments      AS INT      NO-UNDO.
DEF VAR LC_Header           AS CHAR     NO-UNDO.
DEF VAR LD_PrvPaid          AS DEC      NO-UNDO.
DEF VAR LD_PaidDate         AS DATE     NO-UNDO.
DEF VAR LC_PayMode          AS CHAR     NO-UNDO.
DEF VAR LC_Mode             AS CHAR     NO-UNDO.
DEF VAR LC_AcName           AS CHAR     NO-UNDO.

/* TEMPLATE CODE ***********************/
ASSIGN LC_RepName = LC_FilesLoc + 
                    (IF LL_PrintAll 
                        THEN  "Paid-00.Prn" 
                        ELSE ("Paid-" + LC_FromAD + ".Prn"))
       LC_Header  = LC_Title + " From: " + STRING(LD_FromDate, "99/99/9999") +
                                 " To: " + STRING(LD_ToDate, "99/99/9999").
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started  = yes
       LL_Stopped  = no
       LI_ADNbrRec = 0.
RUN ResetToZero.

/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 201
          LC_RepDate                   TO 213   FORMAT "X(10)"     SKIP(1)
        LC_Header                      AT 75    FORMAT "X(70)"
        "A/c Destination:" AT 1
           LC_ACDesc                            FORMAT "X(40)"
        "        Product:" AT 1
           LC_Product                           FORMAT "X(40)"
          "Page:"                      TO 201
          STRING(LI_Page,">>,>>9") TO 213 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Totals:"    TO 156
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   FOR EACH ACCDEST WHERE ACCDEST.Acc_Dest >= LC_FromAD
                      AND ACCDEST.Acc_Dest <= LC_ToAD NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Acc_Dest = ACCDEST.Acc_Dest NO-LOCK
       BREAK BY ACCDEST.Acc_Dest:
       ASSIGN LC_ACDesc    = STRING(ACCDEST.Acc_Dest,"99") + "  - " + CAPS(ACCDEST.Dest_Name)
              LC_Product   = CAPS(PRODUCT.Product + " - " + PRODUCT.Prod_Desc)
              LI_Page      = 1
              LI_NbrRec    = 0.
       PAGE STREAM R-STREAM.
       DO i = 1 TO NUM-ENTRIES(LC_StatusList):
          ASSIGN LC_PrmStatus = ENTRY(i,LC_StatusList).
          FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_PrmStatus
                            AND UNPAID.Product    = PRODUCT.Product 
                            AND LOOKUP(UNPAID.ReferCode, LC_InclList) > 0 
                            AND (UNPAID.PaidDate = ? OR
                                 UNPAID.PaidDate >= LD_FromDate) NO-LOCK,
              EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.Serial 
                            AND SUBFYL.Issued <= LD_ToDate NO-LOCK,
              EACH PERSONS  OF UNPAID NO-LOCK,
              EACH CURRENCY OF UNPAID NO-LOCK:
              
              /* IF LOOKUP(UNPAID.ReferCode, LC_InclList) = 0 THEN NEXT. */
              
               /* TEMPLATE CODE ***********************/
               PROCESS EVENTS.
               IF LL_Stopped THEN LEAVE.
               ASSIGN LC_Policy = UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No, ">>>>>>>9")) + 
                                  (IF SUBFYL.Endors_No > 0 
                                      THEN ("-" + TRIM(STRING(SUBFYL.Endors_No, ">>>>>>>9")))
                                      ELSE "")
                      REP-MSG1 = "A/D: " + ACCDEST.Acc_Dest + " - Status: " + ENTRY(i, LC_PrmStatusList) + " - "+ LC_Policy
                      REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 45 THEN "" ELSE REP-MSG2) + ">".
               DISPLAY REP-MSG1
                       REP-MSG2
                  WITH FRAME MAIN-FRAME.
               /* END OF TEMPLATE CODE ****************/

               IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                  LI_Page = LI_Page + 1.
                  PAGE STREAM R-STREAM.
               END.
               ASSIGN LC_Payer = {incl\FullName.i}
                      LI_Days  = UNPAID.PaidDate - UNPAID.DueDate
                      LI_Days  = (IF LI_Days < 0 THEN 0 ELSE LI_Days)
                      LD_Outstanding   = 0
                      LD_OutstandingLC = 0
                      LI_NbrPayments   = 0.
               IF SUBFYL.Pay_Mode = "A" THEN DO:
                  IF SUBFYL.Issued < LD_FromDate OR
                     SUBFYL.Issued > LD_ToDate THEN NEXT.
                  ASSIGN LD_Outstanding   = UNPAID.TotalFC 
                         LD_OutstandingLC = UNPAID.TotalLC
                         LI_NbrPayments   = 0
                         LC_Mode          = "A"
                         LC_PayMode       = "a/c:" +
                                            TRIM(STRING(SUBFYL.Acc_PIN,">>>>>>>9")) + "-" + 
                                            STRING(SUBFYL.Acc_PIN_Seq,"99")
                         LD_PaidDate      = SUBFYL.Issued.
               END.
               ELSE DO:
                  FOR EACH CFLOWSTL WHERE CFLOWSTL.ReferCode = UNPAID.ReferCode
                                      AND CFLOWSTL.SerialNo  = UNPAID.Serial NO-LOCK,
                      EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = CFLOWSTL.CFYear
                                      AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo
                                      AND CFLOWTRN.CFDate >= LD_FromDate
                                      AND CFLOWTRN.CFDate <= LD_ToDate NO-LOCK.
                      ASSIGN LD_Outstanding   = LD_Outstanding   + CFLOWSTL.FCPaid
                             LD_OutstandingLC = LD_OutstandingLC + CFLOWSTL.LCPaid
                             LI_NbrPayments   = LI_NbrPayments   + 1
                             LD_PaidDate      = CFLOWTRN.CFDate
                             LC_Mode          = CFLOWTRN.CFMode
                             LC_PayMode       = STRING(CFLOWTRN.CFYear,"9999") + "/" + 
                                 STRING(STRING(CFLOWTRN.CFDocNo,"99999999999"),"9999/9999999").
                  END.
                  IF UNPAID.PaidDate <> ? THEN LD_PaidDate = UNPAID.PaidDate.
                  IF LI_Details = 0 THEN LD_PaidDate = ?.
                  IF LI_NbrPayments   > LI_Details THEN ASSIGN LC_PayMode  = ""
                                                      LC_Mode     = "".
               END.
               IF LD_Outstanding = 0 AND
                  LD_OutstandingLC = 0 THEN NEXT.

               ASSIGN LI_Printed = LI_Printed + 1
                      LI_NbrRec  = LI_NbrRec  + 1
                      LD_PrvPaid = UNPAID.PaidFC - LD_Outstanding.

               DISPLAY STREAM R-STREAM
                       UNPAID.Policy_No     COLUMN-LABEL "Policy #"
                       SUBFYL.Endors_No     COLUMN-LABEL "Endors #" FORMAT ">>>>>>>>" 
                       UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X" /* WHEN UNPAID.Prm_Status <> "P" */
                       UNPAID.TotalFC       COLUMN-LABEL "Due Amount /CY" FORMAT "->>>,>>>,>>>,>>9.99<"
                       CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
                       UNPAID.Discount      COLUMN-LABEL "Discount /CY" FORMAT "->>>,>>>,>>9.99<"
                                            WHEN UNPAID.Discount <> 0
                       LD_PrvPaid           COLUMN-LABEL "Prev.Payments /CY" FORMAT "->>>,>>>,>>>,>>9.99<"
                                            WHEN LD_PrvPaid <> 0
                       LC_Mode              COLUMN-LABEL "M" FORMAT "X(1)"
                       LD_PaidDate          COLUMN-LABEL "Paid On" FORMAT "99/99/9999"
                       LD_Outstanding       COLUMN-LABEL "Period Payments/CY" FORMAT "->>>,>>>,>>>,>>9.99<"
                       LC_PayMode           COLUMN-LABEL "Document No" FORMAT "X(17)"
                    /* LD_OutstandingLC     COLUMN-LABEL "Paid-Month/LC" FORMAT "->>>,>>>,>>>,>>9.99<" */
                       UNPAID.UnclearedFC   COLUMN-LABEL "Uncleared/CY" FORMAT "->>>,>>>,>>>,>>9.99<"
                                            WHEN UNPAID.UnclearedFC <> 0
                       UNPAID.Agt_Code      COLUMN-LABEL "Agnt" FORMAT "X(4)"
                    /* UNPAID.Col_Code      COLUMN-LABEL "Collc" FORMAT "X(5)"
                       UNPAID.CollectorCode COLUMN-LABEL "Disp." FORMAT "X(5)" */
                       SUBFYL.PIN           COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
                       UNPAID.PIN           COLUMN-LABEL "Payer"    FORMAT ">>>>>>>9"
                                            WHEN UNPAID.PIN <> SUBFYL.PIN
                       LC_Payer             COLUMN-LABEL "Payer Name" FORMAT "X(40)"
                  WITH FRAME REPORT-1 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
               RUN UpdateTotals.
               IF /* SUBFYL.Pay_Mode <> "A" AND */
                  LI_NbrPayments > LI_Details THEN DO:
                  FOR EACH CFLOWSTL WHERE CFLOWSTL.ReferCode = UNPAID.ReferCode
                                      AND CFLOWSTL.SerialNo  = UNPAID.Serial NO-LOCK,
                      EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = CFLOWSTL.CFYear
                                      AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo
                                      AND CFLOWTRN.CFDate >= LD_FromDate
                                      AND CFLOWTRN.CFDate <= LD_ToDate NO-LOCK,
                      EACH CFLOWDET WHERE CFLOWDET.CFYear  = CFLOWSTL.CFYear
                                      AND CFLOWDET.CFDocNo = CFLOWSTL.CFDocNo
                                      AND CFLOWDET.CFSeq   = 1 NO-LOCK:
                      ASSIGN LC_PayMode = STRING(CFLOWTRN.CFYear,"9999") + "/" + 
                                          STRING(STRING(CFLOWTRN.CFDocNo,"999999999"),"99/9999999")
                             LI_Work    = INDEX("CKTAL", CFLOWTRN.CFMode)
                             LC_Mode    = CFLOWTRN.CFMode
                             LC_Payer   = (IF LI_Work > 0 
                                              THEN ENTRY(LI_Work,"- Cash,- Ck#,- Transfer,- A/c,- Clearing")
                                              ELSE "**ERROR**").
                      CASE CFLOWTRN.CFMode:
                           WHEN "C" THEN LC_Payer = LC_Payer + 
                                                    (IF CFLOWDET.SignedBy <> "" THEN (" Bills:" + CFLOWDET.SignedBy) ELSE "").
                           WHEN "K" THEN LC_Payer = (IF CFLOWSTL.FCPaid >= 0
                                                        THEN (LC_Payer + CFLOWDET.ChkNo +
                                                              (IF CFLOWDET.Drawer <> "" THEN (" D:" + CFLOWDET.Drawer) ELSE ""))
                                                        ELSE ("- O/Ck#" + CFLOWDET.ChkNo +
                                                              (IF CFLOWDET.Drawer <> "" THEN (" O:" + CFLOWDET.Drawer) ELSE ""))).
                           WHEN "A" THEN DO:
                                RUN lib\GetAcNam.p(CFLOWTRN.PIN, CFLOWTRN.PIN_Seq, no, OUTPUT LC_AcName).
                                ASSIGN LC_Payer = LC_Payer + ":" + 
                                                  TRIM(STRING(CFLOWTRN.PIN,">>>>>>>9")) + "-" + STRING(CFLOWTRN.PIN_Seq,"99") +
                                                  (IF CFLOWDET.Drawer <> "" 
                                                      THEN (" Ref:" + CFLOWDET.Drawer) 
                                                      ELSE (" " + LC_AcName)).
                            END.
                           WHEN "T" THEN LC_Payer = LC_Payer + " From:" + 
                                                    TRIM(STRING(CFLOWTRN.PIN,">>>>>>>9")) + "-" + STRING(CFLOWTRN.PIN_Seq,"99") +
                                                    (IF CFLOWDET.Drawer <> "" THEN (" Ref:" + CFLOWDET.Drawer) ELSE "").
                      END CASE.

                      DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
                      DISPLAY STREAM R-STREAM
                              LC_PayMode
                              LC_Payer
                              LC_Mode
                              CFLOWTRN.CFDate    @ LD_PaidDate
                              CFLOWSTL.FCPaid    @ LD_Outstanding
                           /* CFLOWSTL.LCPaid    @ LD_OutstandingLC */
                         WITH FRAME REPORT-1 DOWN 
                                    WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
                  END.               
               END.
          END.
       END.
       IF LI_NbrRec > 0 THEN DO:
          RUN PrintProductSum.
          LI_ADNbrRec = LI_ADNbrRec + LI_NbrRec.
       END.
       IF LAST-OF(ACCDEST.Acc_Dest) THEN DO:
          IF NOT LL_PrintAll AND
             LI_ADNbrRec > 0 THEN
             RUN PrintAccDestSum.
       END.
   END.
END.
OUTPUT STREAM R-STREAM CLOSE.
RUN UpdateFiles (LC_RepName).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetToZero MAIN-FRAME 
PROCEDURE ResetToZero :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T-ACCDEST:
    DELETE T-ACCDEST.
END.

FOR EACH T-AGING:
    DELETE T-AGING.
END.
FOR EACH T-ACCBAL:
    DELETE T-ACCBAL.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetChoice MAIN-FRAME 
PROCEDURE SetChoice :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* NOT: Currently ONLY Option 1 is Operational due to the Query Access to
           the SUBFYL */
   CASE LC_Choice:
        WHEN "1" THEN DO:
             ASSIGN LC_InclList = "POL#,REF#"
                    LC_StatusList = "P,W,U,C"
                    LC_PrmStatusList = "Paid,Waiting,Unpaid,Cancelled"
                    LC_Title    = "  PAID PREMIUMS BORDEREAUX"
                    Bn_Print:LABEL = "Print Paid Premiums".
         END.
        WHEN "2" THEN DO:
             ASSIGN LC_InclList = "PAR#"
                    LC_StatusList = "W,U"
                    LC_PrmStatusList = "Waiting,Unpaid"
                    LC_Title    = "OUTSTANDING DOWN PAYMENTS /POLICIES"
                    Bn_Print:LABEL = "Print O/S Down Payments Bordereaux".
         END.
        WHEN "3" THEN DO:
             ASSIGN LC_InclList = "CPA#,CPD#,CRA#,CRD#,PCF#,XPF#"
                    LC_StatusList = "U"
                    LC_PrmStatusList = "Unpaid"
                    LC_Title    = "OUTSTANDING CLAIM SETTLEMENTS/RECOVERIES"
                    Bn_Print:LABEL = "Print O/S Claim Settlements/Recoveries".
         END.
        WHEN "4" THEN DO:
             ASSIGN LC_InclList = "CPA#,CPD#,CRA#,CRD#,PCF#,XPF#"
                    LC_StatusList = "P,W"
                    LC_PrmStatusList = "Paid,Waiting"
                    LC_Title    = "PAID CLAIM SETTLEMENTS/RECOVERIES"
                    Bn_Print:LABEL = "Print Paid Claim Settlements/Recoveries".
         END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateFiles MAIN-FRAME 
PROCEDURE UpdateFiles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.
DEF VAR LC_File AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = R-INDEX(PC_FileName, "\").
   IF LI_Work > 0 THEN
      LC_File = SUBSTR(PC_FileName, LI_Work + 1).
   ELSE
      LC_File = PC_FileName.
   FIND T-Files WHERE T-Files.PFileName = LC_File NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-Files THEN DO:
      CREATE T-Files.
      ASSIGN T-Files.PFileName = LC_File
             T-Files.PFullName = PC_FileName.
   END.
   OPEN QUERY FILES-BRW FOR EACH T-FILES NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTotals MAIN-FRAME 
PROCEDURE UpdateTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Days         AS INT   NO-UNDO.
DEF VAR LI_Age          AS INT   NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND T-ACCDEST WHERE T-ACCDEST.Acc_Dest = PRODUCT.Acc_Dest
                    AND T-ACCDEST.Product  = UNPAID.Product
                    AND T-ACCDEST.Cur_Code = UNPAID.Cur_Code 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-ACCDEST THEN DO:
      CREATE T-ACCDEST.
      ASSIGN T-ACCDEST.Acc_Dest = PRODUCT.Acc_Dest
             T-ACCDEST.Product  = UNPAID.Product
             T-ACCDEST.Cur_Code = UNPAID.Cur_Code.
   END.
   ASSIGN LD_DiscountLC = 0
          LI_Days = (IF UNPAID.PaidDate = ? THEN TODAY ELSE UNPAID.PaidDate) - UNPAID.DueDate
          LI_Days = (IF LI_Days <= 0 THEN 0 ELSE LI_Days)
          LI_Age  = INTEGER(SUBSTR(STRING((LI_Days / 30), "9999.99"),1,4)) + 1.
          LI_Age  = (IF LI_Age > 12 THEN 13 ELSE LI_Age).
   IF      LI_Age > 1 AND LI_Age < 4  THEN LI_Age = 3.
   ELSE IF LI_Age > 3 AND LI_Age < 7  THEN LI_Age = 6.
   ELSE IF LI_Age > 6 AND LI_Age < 10 THEN LI_Age = 9.
   ELSE IF LI_Age > 9 AND LI_Age < 13 THEN LI_Age = 12.
   
   IF UNPAID.Discount <> 0 AND
      SUBFYL.FC_Net   <> 0 THEN DO:
      ASSIGN LD_DiscountLC = ROUND(UNPAID.Discount * SUBFYL.LC_Net / SUBFYL.FC_Net, LI_LCDec).
   END.
   
   ASSIGN T-ACCDEST.TotalFC     =  T-ACCDEST.TotalFC     + UNPAID.TotalFC
          T-ACCDEST.TotalLC     =  T-ACCDEST.TotalLC     + UNPAID.TotalLC 
          T-ACCDEST.UnclearedFC =  T-ACCDEST.UnclearedFC + UNPAID.UnclearedFC
          T-ACCDEST.UnclearedLC =  T-ACCDEST.UnclearedLC + UNPAID.UnclearedLC
          T-ACCDEST.PaidFC      =  T-ACCDEST.PaidFC      + LD_Outstanding
          T-ACCDEST.PaidLC      =  T-ACCDEST.PaidLC      + LD_OutstandingLC.
   IF UNPAID.Prm_Status <> "U" THEN
      ASSIGN T-ACCDEST.Discount    =  T-ACCDEST.Discount    + UNPAID.Discount
             T-ACCDEST.DiscountLC  =  T-ACCDEST.DiscountLC  + LD_DiscountLC.

   FIND T-AGING WHERE T-AGING.Product  = UNPAID.Product
                  AND T-AGING.Cur_Code = UNPAID.Cur_Code 
                  AND T-AGING.Age = LI_Age
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-AGING THEN DO:
      CREATE T-AGING.
      ASSIGN T-AGING.Product  = UNPAID.Product
             T-AGING.Cur_Code = UNPAID.Cur_Code
             T-AGING.Age      = LI_age.
   END.
   ASSIGN T-AGING.TotalFC     =  T-AGING.TotalFC     + UNPAID.TotalFC
          T-AGING.TotalLC     =  T-AGING.TotalLC     + UNPAID.TotalLC 
          T-AGING.UnclearedFC =  T-AGING.UnclearedFC + UNPAID.UnclearedFC
          T-AGING.UnclearedLC =  T-AGING.UnclearedLC + UNPAID.UnclearedLC
          T-AGING.PaidFC      =  T-AGING.PaidFC      + LD_Outstanding
          T-AGING.PaidLC      =  T-AGING.PaidLC      + LD_OutstandingLC
          T-AGING.Discount    =  T-AGING.Discount    + UNPAID.Discount
          T-AGING.DiscountLC  =  T-AGING.DiscountLC  + LD_DiscountLC.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromAD = ""
             LC_ToAD   = "99"
             LC_ACDesc = "All Accounting Destinations".
   END.
   ELSE DO:
      ASSIGN LC_FromAD = LC_AD
             LC_ToAD   = LC_AD.
   END.
   IF LD_FromDate > LD_ToDate THEN DO:
      MESSAGE "Invalid Period Dates!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Print" LC_Title SKIP(1)
           "For:" LC_ACDesc SKIP(1)
           "From:" STRING(LD_FromDate,"99/99/9999") 
             "To:" STRING(LD_ToDate,"99/99/9999") SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


