&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CURRENCY FOR CURRENCY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\reports\D-Unpaid.w
 Description: Unpaid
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
&SCOPED-DEFINE REP_DESC     "Unpaid Premiums Bordereaux"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   260
&SCOPED-DEFINE PAGE_LENGTH  80
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-UNPAID.W"
&SCOPED-DEFINE REP_TEMP     "UNPREM.PRN"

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

DEF VAR LC_AD            AS CHAR NO-UNDO.
DEF VAR LC_ACDEsc        AS CHAR NO-UNDO.
DEF VAR LC_FromAD        AS CHAR NO-UNDO.
DEF VAR LC_ToAD          AS CHAR NO-UNDO.
DEF VAR LC_InclList      AS CHAR NO-UNDO.
DEF VAR LC_Choice        AS CHAR NO-UNDO.
DEF VAR LC_Title         AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc      AS CHAR NO-UNDO.
DEF VAR LC_ViewFile      AS CHAR NO-UNDO.
DEF VAR LD_Started       AS DATE NO-UNDO.
DEF VAR LD_Outstanding   AS DEC  NO-UNDO.
DEF VAR LD_OutstandingLC AS DEC  NO-UNDO.
DEF VAR LD_PaidFC        AS DEC  NO-UNDO.
DEF VAR LD_PaidLC        AS DEC  NO-UNDO.
DEF VAR LD_Discount      AS DEC  NO-UNDO.
DEF VAR LD_DiscountLC    AS DEC  NO-UNDO.
DEF VAR LD_UnclFC        AS DEC  NO-UNDO.
DEF VAR LD_UnclLC        AS DEC  NO-UNDO.
DEF VAR LC_Prm_Status    AS CHAR NO-UNDO.
DEF VAR LI_LCDec         AS INT  NO-UNDO.
DEF VAR LL_ECollect      AS LOG  NO-UNDO.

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
&Scoped-define FIELDS-IN-QUERY-AGING-BRW (IF T-AGING.Age = 0 THEN "Total" ELSE (IF LC_Aging = "1" THEN (IF T-AGING.Age = 13 THEN " > 12" ELSE " < " + STRING(T-AGING.Age, ">9")) ELSE (IF T-AGING.Age = 6 THEN " >= 5" ELSE " < " + STRING(T-AGING.Age, ">9")) )) (IF T-AGING.Age = 0 THEN CURRENCY.Cur_Short ELSE "") T-AGING.TotalFC T-AGING.PaidFC T-AGING.Discount (T-AGING.TotalFC - T-AGING.Discount - T-AGING.PaidFC) T-AGING.UnclearedFC T-AGING.TotalLC T-AGING.PaidLC T-AGING.DiscountLC (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC) T-AGING.UnclearedLC   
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
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Bn_Print Btn_Cancel LL_PrintAll ~
LD_Today LL_PrintDetails LC_Aging PROD-BRW Bn_View FILES-BRW AGING-BRW 
&Scoped-Define DISPLAYED-OBJECTS LL_PrintAll LD_Today LL_PrintDetails ~
LC_Aging 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 MAIN-BRW LL_PrintAll LD_Today LL_PrintDetails ~
PROD-BRW Bn_View FILES-BRW AGING-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Accdest 
     LABEL "Print A/c Destination Summary" 
     SIZE 38.8 BY 1.14 TOOLTIP "Print Summary by A/c Destination"
     FONT 4.

DEFINE BUTTON Bn_Aging 
     LABEL "Print Aging Summary" 
     SIZE 38.8 BY 1.14 TOOLTIP "Print Aging Summary"
     FONT 4.

DEFINE BUTTON Bn_Print 
     LABEL "Print O/S Premiums Bordereaux":L 
     SIZE 38.8 BY 2.76
     FONT 4.

DEFINE BUTTON Bn_View 
     LABEL "View file..." 
     SIZE 35.4 BY 1.43
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 57.2 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 57.2 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Aging AS CHARACTER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Quarters", "1",
"Months", "2"
     SIZE 36.2 BY .81 TOOLTIP "Select Aging"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.6 BY 5.19
     FGCOLOR 9 .

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print All O/S Premiums Bordereaux as at:" 
     VIEW-AS TOGGLE-BOX
     SIZE 48.8 BY 1.05 TOOLTIP "Activate to Print All A/c Destinations"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_PrintDetails AS LOGICAL INITIAL yes 
     LABEL "Print &Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .81 TOOLTIP "Check to Print O/S Details"
     FGCOLOR 1 FONT 23 NO-UNDO.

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
          ELSE (IF LC_Aging = "1"
                   THEN (IF T-AGING.Age = 13 THEN " > 12" ELSE " < " + STRING(T-AGING.Age, ">9"))
                   ELSE (IF T-AGING.Age = 6  THEN " >= 5" ELSE " < " + STRING(T-AGING.Age, ">9")) ))
                         COLUMN-LABEL "< Months"  FORMAT "X(8)" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      (IF T-AGING.Age = 0 THEN CURRENCY.Cur_Short  ELSE "")
                         COLUMN-LABEL " C/Y "  FORMAT "X(4)" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGING.TotalFC    COLUMN-LABEL "Total Due"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.PaidFC     COLUMN-LABEL "Total Paid" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGING.Discount   COLUMN-LABEL "Discounts"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGING.TotalFC - T-AGING.Discount - T-AGING.PaidFC)
                         COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.UnclearedFC COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
      T-AGING.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGING.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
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
      ACCDEST.Dest_Name COLUMN-LABEL "Accounting Destination" FORMAT "X(27)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 35.4 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Accounting Destinations".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _FREEFORM
  QUERY PROD-BRW DISPLAY
      PRODUCT.Product + " -" +
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(26)" COLUMN-FGCOLOR 9 COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y " FORMAT "X(4)" COLUMN-FGCOLOR 9 COLUMN-FONT 4
      T-ACCDEST.TotalFC    COLUMN-LABEL "Total Due"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.PaidFC     COLUMN-LABEL "Total Paid" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-ACCDEST.Discount   COLUMN-LABEL "Discounts"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-ACCDEST.TotalFC - T-ACCDEST.Discount - T-ACCDEST.PaidFC)
                         COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.UnclearedFC COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
      T-ACCDEST.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-ACCDEST.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-ACCDEST.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 112.6 BY 8.52
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.14 COL 1.6
     Bn_Print AT ROW 1.14 COL 37.4 HELP
          "Print Report"
     Btn_Cancel AT ROW 1.29 COL 143.2
     LL_PrintAll AT ROW 1.48 COL 78.2
     LD_Today AT ROW 1.48 COL 125.6 COLON-ALIGNED NO-LABEL
     LL_PrintDetails AT ROW 2.76 COL 78.2
     LC_Aging AT ROW 2.76 COL 111.8 NO-LABEL
     REP-MSG1 AT ROW 3.91 COL 89.8 COLON-ALIGNED
     Bn_Accdest AT ROW 3.95 COL 37.4
     REP-MSG2 AT ROW 5.05 COL 89.8 COLON-ALIGNED
     Bn_Aging AT ROW 5.19 COL 37.4
     PROD-BRW AT ROW 6.43 COL 37.4
     Bn_View AT ROW 13.52 COL 1.6
     FILES-BRW AT ROW 15.14 COL 1.6
     AGING-BRW AT ROW 15.14 COL 33.6
     RECT-1 AT ROW 1.14 COL 76.4
     "Aging:" VIEW-AS TEXT
          SIZE 7 BY .81 AT ROW 2.76 COL 103.8
     SPACE(40.19) SKIP(17.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Outstanding Premiums Bordereaux":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-CURRENCY B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-1 MAIN-FRAME */
/* BROWSE-TAB PROD-BRW Bn_Aging MAIN-FRAME */
/* BROWSE-TAB FILES-BRW Bn_View MAIN-FRAME */
/* BROWSE-TAB AGING-BRW FILES-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BROWSE AGING-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       AGING-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 2.

/* SETTINGS FOR BUTTON Bn_Accdest IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Aging IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_View IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE FILES-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintDetails IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE PROD-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       PROD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 2.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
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
"ACCDEST.Dest_Name" "Accounting Destination" "X(27)" "character" ? ? 4 ? ? ? no ?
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
ON END-ERROR OF FRAME MAIN-FRAME /* Outstanding Premiums Bordereaux */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Accdest
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accdest MAIN-FRAME
ON CHOOSE OF Bn_Accdest IN FRAME MAIN-FRAME /* Print A/c Destination Summary */
DO:
   IF CAN-FIND(FIRST T-AGING NO-LOCK) THEN DO:
      RUN PrintADSummary.
      Bn_AccDest:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Aging
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Aging MAIN-FRAME
ON CHOOSE OF Bn_Aging IN FRAME MAIN-FRAME /* Print Aging Summary */
DO:
   IF CAN-FIND(FIRST T-AGING NO-LOCK) THEN DO:
      RUN PrintAgingSummary.
      Bn_Aging:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print O/S Premiums Bordereaux */
DO:
   ASSIGN LL_PrintAll LD_Today LC_Aging LL_PrintDetails.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print LC_Aging
      WITH FRAME MAIN-FRAME.
   
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      /* ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_RepName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes. */
      ASSIGN Bn_Accdest:SENSITIVE = LL_PrintAll AND NOT LL_Stopped
             Bn_Aging:SENSITIVE   = LL_PrintAll AND NOT LL_Stopped.
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print LC_Aging
     WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_View MAIN-FRAME
ON CHOOSE OF Bn_View IN FRAME MAIN-FRAME /* View file... */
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


&Scoped-define SELF-NAME LC_Aging
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Aging MAIN-FRAME
ON VALUE-CHANGED OF LC_Aging IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Aging.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Today MAIN-FRAME
ON LEAVE OF LD_Today IN FRAME MAIN-FRAME
DO:
   ASSIGN LD_Today NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Correct & Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_Today > TODAY THEN DO:
      MESSAGE "How in Goodness do you want me to know?" SKIP(1)
              "But if you insist, the Report will be" SKIP
              "Ready in" TRIM(STRING(LD_Today - TODAY)) "Days!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintDetails MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintDetails IN FRAME MAIN-FRAME /* Print Details */
DO:
   ASSIGN {&SELF-NAME}.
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
             PROD-BRW:TOOLTIP = LC_ACDesc + " O/S Premiums by C/Y".
             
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
      ASSIGN AGING-BRW:TOOLTIP = PRODUCT.Prod_Desc + " O/S Prem. /" + CURRENCY.Cur_Short + " by Age".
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


&Scoped-define BROWSE-NAME AGING-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_UserDir  = SESSION:TEMP-DIRECTORY 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY,"99/99/9999")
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
      MESSAGE "You're Not Allowed to Run this Program!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\"
          LL_Started = no
          LC_Choice  = "1".
   CASE LC_Choice:
        WHEN "1" THEN DO:
             ASSIGN LC_InclList = "POL#,REF#"
                    LC_Title    = "OUTSTANDING PREMIUMS BORDEREAUX".
         END.
        WHEN "2" THEN DO:
             ASSIGN LC_InclList = "PAR#"
                    LC_Title    = "OUTSTANDING DOWN PAYMENTS /POLICIES".
         END.
        WHEN "3" THEN DO:
             ASSIGN LC_InclList = "CPA#,CPD#,CRA#,CRD#,PCF#,XPF#"
                    LC_Title    = "OUTSTANDING CLAIM SETTLEMENTS/RECOVERIES".
         END.
   END.

   RUN lib\GetStart.p (GC_CoDir, OUTPUT LD_Started).
   
   RUN enable_UI.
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
  DISPLAY LL_PrintAll LD_Today LL_PrintDetails LC_Aging 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW Bn_Print Btn_Cancel LL_PrintAll LD_Today LL_PrintDetails 
         LC_Aging PROD-BRW Bn_View FILES-BRW AGING-BRW 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetOSPremium MAIN-FRAME 
PROCEDURE GetOSPremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_PaidFC = UNPAID.PaidFC
          LD_PaidLC = UNPAID.PaidLC
          LD_UnclFC = UNPAID.UnclearedFC
          LD_UnclLC = UNPAID.UnclearedLC.
   FOR EACH CFLOWSTL FIELDS (CFYear CFDocNo FCPaid LCPaid)
                     WHERE CFLOWSTL.ReferCode = UNPAID.ReferCode
                       AND CFLOWSTL.SerialNo  = UNPAID.SerialNo NO-LOCK,
       EACH CFLOWTRN FIELDS (CFMode) 
                     WHERE CFLOWTRN.CFYear  = CFLOWSTL.CFYear
                       AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo
                       AND CFLOWTRN.CFDate  > LD_Today NO-LOCK:
       IF CFLOWTRN.CFMode = "K" THEN DO:
          FIND CFLOWDET WHERE CFLOWDET.CFYear  = CFLOWSTL.CFYear
                          AND CFLOWDET.CFDocNo = CFLOWSTL.CFDocNo
                          AND CFLOWDET.CFSeq   = 1 NO-LOCK NO-ERROR.
          IF AVAILABLE CFLOWDET AND
             CFLOWDET.CFStatus = "5" THEN NEXT. /* Returned Check */
       END.
       ASSIGN LD_PaidFC = LD_PaidFC - CFLOWSTL.FCPaid 
              LD_PaidLC = LD_PaidLC - CFLOWSTL.LCPaid.
       IF CFLOWTRN.CFMode = "K" THEN
          ASSIGN LD_UnclFC = LD_UnclFC - CFLOWSTL.FCPaid
                 LD_UnclLC = LD_UnclLC - CFLOWSTL.LCPaid.
   END.
END.
RETURN "".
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
       RUN acc\GetGlBeM.p (GC_Fiscal, CHART.GL_NO, "LC", MONTH(LD_Today), OUTPUT LD_Bal).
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
       RUN acc\GetGlBeM.p (GC_Fiscal, CHART.GL_NO, "LC", MONTH(LD_Today), OUTPUT LD_Bal).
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

FIND B-CURRENCY WHERE B-CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
ASSIGN LC_LCY       = B-CURRENCY.CUr_Short
       LC_FileName  = LC_FilesLoc + "UnpAdSum.Prn"
       LI_Page      = 1
       LD_TotLC     = 0
       LD_TotDiscLC = 0
       LC_AD        = ""
       LC_Cur       = "".
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-AGHeader.
/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT 1     FORMAT "X(40)"
          "Date:"                      TO 187
          LC_RepDate                   TO 201   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"     SKIP
        "SUMMARY BY ACCOUNTING DESTINATION AS AT:"   AT 74
          STRING(LD_Today,"99/99/9999") FORMAT "X(10)"
          LC_RepTime AT 185 FORMAT "X(15)"
          "Page:"                      TO 187
          STRING(LI_Page,">>,>>9") TO 199 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-AGHeader PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-ACCDEST NO-LOCK,
       EACH ACCDEST WHERE ACCDEST.Acc_Dest   = T-ACCDEST.Acc_Dest NO-LOCK,
       EACH PRODUCT FIELDS (Prod_Desc)
                    WHERE PRODUCT.Product    = T-ACCDEST.Product  NO-LOCK,
       EACH B-CURRENCY FIELDS(Cur_Short)
                    WHERE B-CURRENCY.Cur_Code = T-ACCDEST.Cur_Code NO-LOCK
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
       ASSIGN LD_Outstanding = T-ACCDEST.TotalFC - T-ACCDEST.Discount   - T-ACCDEST.PaidFC + T-ACCDEST.UnclearedFC
              LD_OSCY        = LD_OSCY + LD_Outstanding
              LD_OSLC        = T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC + T-ACCDEST.UnclearedLC
              LD_ADOSLC      = LD_ADOSLC + LD_OSLC
              LD_ADDiscLC    = LD_ADDiscLC + T-ACCDEST.DiscountLC
              LC_Cur         = B-CURRENCY.Cur_Short
              LC_AD          = "".
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          LI_Page = LI_Page + 1.
          PAGE STREAM R-STREAM.
       END.
       DISPLAY STREAM R-STREAM
               T-ACCDEST.Acc_Dest  + "-" +
               ACCDEST.Dest_Name    COLUMN-LABEL "A/C Destination" FORMAT "X(23)"
                                    WHEN FIRST-OF(T-ACCDEST.Acc_Dest)
               T-ACCDEST.Cur_Code + " - " + B-CURRENCY.Cur_Short
                                    COLUMN-LABEL "Currency" FORMAT "X(8)"
                                    WHEN FIRST-OF(T-ACCDEST.Cur_Code)
               T-ACCDEST.Product + " - " +
               PRODUCT.Prod_Desc    COLUMN-LABEL "Product Name" FORMAT "X(38)"
                                    WHEN FIRST-OF(T-ACCDEST.Product)
               T-ACCDEST.TotalFC    COLUMN-LABEL "Total Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               (T-ACCDEST.PaidFC - T-ACCDEST.UnclearedFC)
                                    COLUMN-LABEL "Total Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN (T-ACCDEST.PaidFC - T-ACCDEST.UnclearedFC) <> 0
               T-ACCDEST.Discount   COLUMN-LABEL "Total Discounts" FORMAT "->>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.Discount <> 0
               LD_Outstanding       COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               LC_Cur               COLUMN-LABEL "" FORMAT "X(5)"
               LC_AD                COLUMN-LABEL "" FORMAT "X(5)"
               T-ACCDEST.DiscountLC COLUMN-LABEL "Tot.Disc. in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN T-ACCDEST.DiscountLC <> 0
               LD_OSLC              COLUMN-LABEL "Total O/S in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN 1 = 2
          WITH FRAME REPORT-ADSUM DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

       IF LAST-OF(T-ACCDEST.Cur_Code) AND
          LD_OSCY <> LD_Outstanding THEN DO:
          ASSIGN LC_Cur = B-CURRENCY.Cur_Short + "*".
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM.
          DISPLAY STREAM R-STREAM
                  LD_OSCY   @ LD_Outstanding
                  LC_Cur
             WITH FRAME REPORT-ADSUM DOWN 
                  WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          /* DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM. */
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
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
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
DEF VAR LD_PrdOSAmtLC   AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_PrdOSPct     AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_ADOSAmt      AS DEC          NO-UNDO.
DEF VAR LD_ADOSAmtLC    AS DEC          NO-UNDO.
DEF VAR LD_ADOSAmtALL   AS DEC          NO-UNDO.
DEF VAR LD_Outstanding  AS DEC          NO-UNDO.
DEF VAR LD_OSLC         AS DEC          NO-UNDO.
DEF VAR i               AS INT          NO-UNDO.
DEF VAR LD_PrdTotal     AS DEC          NO-UNDO.
DEF VAR LD_PrdTotalLC   AS DEC          NO-UNDO.
DEF VAR LC_AgingString  AS CHAR         NO-UNDO.
DEF VAR LC_AgingHdr     AS CHAR         NO-UNDO.


FIND B-CURRENCY WHERE B-CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
ASSIGN LC_LCY      = B-CURRENCY.Cur_Short
       LC_FileName = LC_FilesLoc + "UnpAgSum.Prn"
       LD_OSAmtALL = 0
       LD_ADOSAmtALL = 0
       LI_Page     = 1.
IF LC_Aging = "1" THEN
   ASSIGN LC_AgingString = "01,03,06,09,12,13"
          LC_AgingHdr    = "(IN QUARTERS)".
ELSE
   ASSIGN LC_AgingString = "01,02,03,04,05,06"
          LC_AgingHdr    = "(IN MONTHS)".
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-AGHeader.
/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT 1     FORMAT "X(40)"
          "Date:"                      TO 189
          LC_RepDate                   TO 201   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"     SKIP
        "ALL PRODUCTS  AGING SUMMARY AS AT:" AT 77
          STRING(LD_Today,"99/99/9999") FORMAT "X(10)"
          LC_AgingHdr FORMAT "X(15)"
          LC_RepTime AT 185 FORMAT "X(15)"
          "Page:"                      TO 189
          STRING(LI_Page,">>,>>9") TO 201 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-AGHeader PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGING NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-AGING.Product NO-LOCK,
       EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = T-Aging.Cur_Code NO-LOCK
       BREAK BY T-AGING.Cur_Code
             BY T-AGING.Product:
       IF FIRST-OF(T-AGING.Cur_Code) THEN DO:
          ASSIGN LD_ADOSAmt  = 0
                 LD_OSAmt    = 0
                 LD_OSPct    = 0
                 LD_OSAmtLC  = 0
                 LD_ADOSAmtLC = 0.
          FOR EACH T-ACCDEST WHERE T-ACCDEST.Cur_Code = T-AGING.Cur_Code NO-LOCK:
             ASSIGN LD_ADOSAmt    = LD_ADOSAmt   + (T-ACCDEST.TotalFC - T-ACCDEST.Discount   - T-ACCDEST.PaidFC + T-ACCDEST.UnclearedFC) 
                    LD_ADOSAmtLC  = LD_ADOSAmtLC + (T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC + T-ACCDEST.UnclearedLC).
          END.
       END.
       IF FIRST-OF(T-AGING.Product) THEN DO:
          ASSIGN LD_PrdOSPct = 0
                 LD_PrdOSAmt = 0.
       END.
       ASSIGN LI_Work = LOOKUP(STRING(T-AGING.Age,"99"),LC_AgingString)
              LD_Outstanding = T-Aging.TotalFC - T-Aging.Discount   - T-Aging.PaidFC + T-Aging.UnclearedFC
              LD_OSLC        = T-Aging.TotalLC - T-Aging.DiscountLC - T-Aging.PaidLC + T-Aging.UnclearedLC
              LD_OSAmt[LI_work] = LD_OSAmt[LI_work] + LD_Outstanding
              LD_OSAmtLC[LI_work] = LD_OSAmtLC[LI_work] + LD_OSLC
              LD_PrdOSAmt[LI_Work] = LD_Outstanding
              LD_PrdOSAmtLC[LI_Work] = LD_OSLC
              LD_PrdOSPct[LI_Work] = Round(LD_Outstanding * 100 / LD_ADOSAmt,2).
       IF LAST-OF(T-AGING.Product) THEN DO:
          IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
             LI_Page = LI_Page + 1.
             PAGE STREAM R-STREAM.
          END.
          LD_PrdTotal = LD_PrdOSAmt[1] + LD_PrdOSAmt[2] + LD_PrdOSAmt[3] +
                        LD_PrdOSAmt[4] + LD_PrdOSAmt[5] + LD_PrdOSAmt[6].
          LD_PrdTotalLC = LD_PrdOSAmtLC[1] + LD_PrdOSAmtLC[2] + LD_PrdOSAmtLC[3] +
                        LD_PrdOSAmtLC[4] + LD_PrdOSAmtLC[5] + LD_PrdOSAmtLC[6].
          
          IF LC_Aging = "1" THEN
             DISPLAY STREAM R-STREAM
                  PRODUCT.Product      COLUMN-LABEL "PRD" FORMAT "X(3)"
                  B-CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)"
                  LD_PrdTotal          COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_PrdTotalLC        COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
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
                WITH FRAME PRD-AGING-SUM1 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          ELSE
             DISPLAY STREAM R-STREAM
                  PRODUCT.Product      COLUMN-LABEL "PRD" FORMAT "X(3)"
                  B-CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)"
                  LD_PrdTotal          COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_PrdTotalLC        COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_PrdOSAmt[1]          COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[1] <> 0
                  LD_PrdOSPct[1]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[1] <> 0
                  LD_PrdOSAmt[2]          COLUMN-LABEL "O/S < 2 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[2] <> 0
                  LD_PrdOSPct[2]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[2] <> 0
                  LD_PrdOSAmt[3]          COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[3] <> 0
                  LD_PrdOSPct[3]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[3] <> 0
                  LD_PrdOSAmt[4]          COLUMN-LABEL "O/S < 4 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[4] <> 0
                  LD_PrdOSPct[4]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[4] <> 0
                  LD_PrdOSAmt[5]          COLUMN-LABEL "O/S < 5 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[5] <> 0
                  LD_PrdOSPct[5]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[5] <> 0
                  LD_PrdOSAmt[6]          COLUMN-LABEL "O/S >= 5 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_PrdOSAmt[6] <> 0
                  LD_PrdOSPct[6]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_PrdOSAmt[6] <> 0
                WITH FRAME PRD-AGING-SUM2 DOWN 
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
                  B-CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)"
                  LD_ADOSAmt           COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_ADOSAmtLC         COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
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

          IF B-CURRENCY.Cur_Code <> "01" THEN DO:
             DISPLAY STREAM R-STREAM
                     " in"      
                     LC_LCY            COLUMN-LABEL "C/Y" FORMAT "X(4)"
                     LD_ADOSAmtLC      COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                     LD_ADOSAmtLC      COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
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
DEF VAR LD_OSAmt         AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSPct         AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_ADOSAmt       AS DEC          NO-UNDO.
DEF VAR LD_ADOSAmtLC     AS DEC          NO-UNDO.
DEF VAR LD_Outstanding   AS DEC          NO-UNDO.
/*DEF VAR LD_OutstandingLC AS DEC          NO-UNDO.*/
DEF VAR LC_AgingString   AS CHAR         NO-UNDO.
DEF VAR LC_AgingHdr      AS CHAR         NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LC_Aging = "1" THEN
      ASSIGN LC_AgingString = "01,03,06,09,12,13"
             LC_AgingHdr    = "(IN QUARTERS)".
   ELSE
      ASSIGN LC_AgingString = "01,02,03,04,05,06"
             LC_AgingHdr    = "(IN MONTHS)".
   DISPLAY STREAM R-STREAM
           "" SKIP
           "PRODUCT SUMMARY BY CURRENCY" AT 75 
           LC_AgingHdr FORMAT "X(15)" SKIP(1)
      WITH FRAME PROD-SUM WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   FOR EACH T-AGING WHERE T-AGING.Product = PRODUCT.Product NO-LOCK,
       EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK
       BREAK BY T-AGING.Cur_Code:
       IF FIRST-OF(T-AGING.Cur_Code) THEN DO:
          FIND T-ACCDEST WHERE T-ACCDEST.Acc_Dest = PRODUCT.Acc_Dest
                           AND T-ACCDEST.Product  = PRODUCT.Product
                           AND T-ACCDEST.Cur_Code = T-AGING.Cur_Code NO-LOCK NO-ERROR.
          IF AVAILABLE T-ACCDEST THEN DO:
             ASSIGN LD_ADOSAmt   = T-ACCDEST.TotalFC - T-ACCDEST.Discount - T-ACCDEST.PaidFC
                    LD_ADOSAmtLC = T-ACCDEST.TotalLC - T-ACCDEST.DiscountLC - T-ACCDEST.PaidLC
                    LD_OSAmt     = 0
                    LD_OSPct     = 0.
          END.
       END.
       
       ASSIGN LI_Work = LOOKUP(STRING(T-AGING.Age,"99"),LC_AgingString)
              LD_Outstanding    = T-Aging.TotalFC - T-Aging.Discount - T-Aging.PaidFC
              /*LD_OutstandingLC  = T-Aging.TotalLC - T-Aging.DiscountLC - T-Aging.PaidLC*/
              LD_OSAmt[LI_work] = LD_Outstanding
              LD_OSPct[LI_Work] = Round(LD_Outstanding * 100 / LD_ADOSAmt,2).

       IF LAST-OF(T-AGING.Cur_Code) THEN DO:
          IF LC_Aging = "1" THEN
             DISPLAY STREAM R-STREAM
                  B-CURRENCY.Cur_Code + "   " + B-CURRENCY.Cur_Short   
                                       COLUMN-LABEL "CURRENCY" FORMAT "X(8)"
                  LD_ADOSAmt           COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_ADOSAmtLC         COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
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
                                       WHEN LD_OSAmt[6] <> 0
                WITH FRAME PRD-SUM1 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          ELSE
             DISPLAY STREAM R-STREAM
                  B-CURRENCY.Cur_Code + "   " + B-CURRENCY.Cur_Short   
                                       COLUMN-LABEL "CURRENCY" FORMAT "X(8)"
                  LD_ADOSAmt           COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_ADOSAmtLC         COLUMN-LABEL "Total O/S CV(LC)" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_OSAmt[1]          COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[1] <> 0
                  LD_OSPct[1]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[1] <> 0
                  LD_OSAmt[2]          COLUMN-LABEL "O/S < 2 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[2] <> 0
                  LD_OSPct[2]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[2] <> 0
                  LD_OSAmt[3]          COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[3] <> 0
                  LD_OSPct[3]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[3] <> 0
                  LD_OSAmt[4]          COLUMN-LABEL "O/S < 4 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[4] <> 0
                  LD_OSPct[4]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[4] <> 0
                  LD_OSAmt[5]          COLUMN-LABEL "O/S < 5 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[5] <> 0
                  LD_OSPct[5]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[5] <> 0
                  LD_OSAmt[6]          COLUMN-LABEL "O/S >= 5 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_OSAmt[6] <> 0
                  LD_OSPct[6]          COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_OSAmt[6] <> 0
                WITH FRAME PRD-SUM2 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
       END.
   END.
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

DEF VAR LC_StatusList       AS CHAR     NO-UNDO.
DEF VAR LC_PrmStatus        AS CHAR     NO-UNDO.
DEF VAR LI_NbrRec           AS INT      NO-UNDO.
DEF VAR LI_ADNbrRec         AS INT      NO-UNDO.
DEF VAR LI_Page             AS INT      NO-UNDO.
DEF VAR LC_Product          AS CHAR     NO-UNDO.
DEF VAR LC_Policy           AS CHAR     NO-UNDO.
DEF VAR LC_Payer            AS CHAR     NO-UNDO.
DEF VAR LI_Days             AS INT      NO-UNDO.
DEF VAR LD_OSNow            AS DEC      NO-UNDO.
DEF VAR LL_Skip             AS LOG      NO-UNDO.
DEF VAR LD_Rate             AS DEC      NO-UNDO.
DEF VAR LD_PaidAmt          AS DEC      NO-UNDO.

/* TEMPLATE CODE ***********************/
ASSIGN LC_RepName = LC_FilesLoc + 
                    (IF LL_PrintAll 
                        THEN  "UnpAd-00.Prn" 
                        ELSE ("UnpAd-" + LC_FromAD + ".Prn")).
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started  = yes
       LL_Stopped  = no
       LI_ADNbrRec = 0.
RUN ResetToZero.

/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT 1     FORMAT "X(40)"
          "Date:"                      TO 189
          LC_RepDate                   TO 201   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"
        "A/c Destination:" AT 1
           LC_ACDesc                            FORMAT "X(40)"
        "AS AT:" AT 82 
          STRING(LD_Today,"99/99/9999") FORMAT "X(10)"
          LC_RepTime AT 185 FORMAT "X(15)"
        "        Product:" AT 1
           LC_Product                           FORMAT "X(40)"
           STRING(LL_PrintDetails,"/(SUMMARY ONLY)") AT 83 FORMAT "X(15)"
          "Page:"                      TO 189
          STRING(LI_Page,">>,>>9") TO 201 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Totals:"    TO 156
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_StatusList = (IF LD_Today < TODAY THEN "U,P,C,W" ELSE "U,W").
   MAIN-LOOP:
   FOR EACH ACCDEST WHERE ACCDEST.Acc_Dest >= LC_FromAD
                      AND ACCDEST.Acc_Dest <= LC_ToAD NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Acc_Dest = ACCDEST.Acc_Dest NO-LOCK
       BREAK BY ACCDEST.Acc_Dest:
       ASSIGN LC_ACDesc    = STRING(ACCDEST.Acc_Dest,"99") + "  - " + ACCDEST.Dest_Name
              LC_Product   = PRODUCT.Product + " - " + PRODUCT.Prod_Desc
              LI_Page      = 1
              LI_NbrRec    = 0.
       PAGE STREAM R-STREAM.
       DO i = 1 TO NUM-ENTRIES(LC_StatusList):
          ASSIGN LC_PrmStatus = ENTRY(i,LC_StatusList).
          UNPAID-RECORD:
          FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_PrmStatus
                            AND UNPAID.Product    = PRODUCT.Product 
                            AND LOOKUP(UNPAID.ReferCode, LC_InclList) > 0 NO-LOCK,
              EACH SUBFYL   FIELDS(PIN Endors_No LC_Net FC_Net)
                            WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo 
                              AND SUBFYL.Issued   <= LD_Today NO-LOCK,
              EACH PERSONS  FIELDS(FirstName Father Family Gender Maiden Marital)
                            WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK,
              EACH CURRENCY WHERE CURRENCY.Cur_Code = UNPAID.Cur_Code NO-LOCK:
              
               /* TEMPLATE CODE ***********************/
               ASSIGN LI_Printed = LI_Printed + 1
                      LI_NbrRec  = LI_NbrRec  + 1
                      LL_ECollect = (UNPAID.Prm_Status = "W") AND (SUBSTR(UNPAID.CollectorCode,1,1) = "_").
               PROCESS EVENTS.
               IF LL_Stopped THEN LEAVE MAIN-LOOP.
               ASSIGN LC_Policy = UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No, ">>>>>>>9")) + 
                                  (IF SUBFYL.Endors_No > 0 
                                      THEN ("-" + TRIM(STRING(SUBFYL.Endors_No, ">>>>>>>9")))
                                      ELSE "")
                      REP-MSG1 = "(" + LC_PrmStatus + ") " + LC_Policy
                      REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
               DISPLAY REP-MSG1
                       REP-MSG2
                  WITH FRAME MAIN-FRAME.
               /* END OF TEMPLATE CODE ****************/

               IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                  LI_Page = LI_Page + 1.
                  PAGE STREAM R-STREAM.
               END.
               LD_DiscountLC = 0.
               IF UNPAID.Discount <> 0 AND
                  SUBFYL.FC_Net   <> 0 THEN DO:
                  ASSIGN LD_Rate = SUBFYL.LC_Net / SUBFYL.FC_Net
                         LD_DiscountLC = ROUND(UNPAID.Discount * LD_Rate, LI_LCDec).
               END.
               ASSIGN LL_Skip = no
                      LD_DiscountLC = LD_DiscountLC + UNPAID.AddDiscountLC.
              
               IF UNPAID.Prm_Status = "C" THEN DO:
                  IF UNPAID.PaidDate > LD_Today THEN DO:
                     ASSIGN LD_PaidFC = 0
                            LD_PaidLC = 0
                            LD_UnclFC = 0
                            LD_UnclLC = 0
                            LD_OSNow  = UNPAID.TotalFC.
                  END.
                  ELSE DO:
                     LL_Skip = yes.
                  END.
               END.
               ELSE DO:
                  RUN GetOSPremium.
               END.

               IF NOT LL_Skip THEN DO:
                  ASSIGN LC_Payer = {incl\FullName.i}
                         LI_Days  = LD_Today - UNPAID.DueDate
                         LI_Days  = (IF LI_Days < 0 THEN 0 ELSE LI_Days) 
                         LD_Discount      = UNPAID.Discount + UNPAID.AddDiscountFC 
                         LD_Outstanding   = UNPAID.TotalFC - LD_Discount   - LD_PaidFC  + (IF LL_ECollect THEN LD_UnclFC ELSE 0)
                         LD_OutstandingLC = UNPAID.TotalLC - LD_DiscountLC - LD_PaidLC  + (IF LL_ECollect THEN LD_UnclLC ELSE 0)
                         LD_OSNow         = UNPAID.TotalFC - LD_Discount   - UNPAID.PaidFC + (IF LL_ECollect THEN UNPAID.UnclearedFC ELSE 0).
                  IF LD_Outstanding = 0 THEN LL_Skip = yes.
               END.
               IF NOT LL_Skip THEN DO:
                  ASSIGN LC_Prm_Status    = "U"
                         LD_Outstanding   = LD_Outstanding   + UNPAID.AddDiscountFC
                         LD_OutstandingLC = LD_OutstandingLC + UNPAID.AddDiscountLC
                         LD_OSNow         = LD_OSNow         + UNPAID.AddDiscountFC
                         LD_PaidAmt       = LD_PaidFC - (IF LL_ECollect THEN LD_UnclFC ELSE 0).
                  IF LL_PrintDetails THEN
                     DISPLAY STREAM R-STREAM
                       UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X" WHEN UNPAID.Prm_Status <> "U"
                       UNPAID.Policy_No     COLUMN-LABEL "Policy #"
                       SUBFYL.Endors_No     COLUMN-LABEL "Endors #" FORMAT ">>>>>>>>" 
                       CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
                       UNPAID.TotalFC       COLUMN-LABEL "Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                       LD_PaidAmt           COLUMN-LABEL "Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_PaidAmt <> 0
                       LD_Discount          COLUMN-LABEL "Discount in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN LD_Discount <> 0
                       LD_Outstanding       COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<"
                    /* LD_UnclFC            COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_UnclFC <> 0 */
                       LD_OSNow             COLUMN-LABEL "O/S Amount Today" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_OSNow <> 0
                       UNPAID.DueDate       COLUMN-LABEL "Due Date" FORMAT "99/99/9999"
                       LI_Days              COLUMN-LABEL "Late" FORMAT ">>>>"
                       UNPAID.Agt_Code      COLUMN-LABEL "Agnt" FORMAT "X(5)"
                     /*LD_OutstandingLC     COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" */
                       SUBFYL.PIN           COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
                       UNPAID.PIN           COLUMN-LABEL "Payer"    FORMAT ">>>>>>>9" WHEN UNPAID.PIN <> SUBFYL.PIN
                       LC_Payer             COLUMN-LABEL "Payer Name" FORMAT "X(40)"
                        WITH FRAME REPORT-1 DOWN 
                                WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */
                  RUN UpdateTotals.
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
/*** END OF REPORT MAIN-LOGIC ********************************************/
IF LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   DOWN STREAM R-STREAM 1 WITH FRAME REP-STOPPED.
END.

/* CLOSE PRINTER FILE */
OUTPUT STREAM R-STREAM CLOSE.
ASSIGN LL_Started = no
       REP-MSG1 = (IF LL_Stopped 
                      THEN "Printing was Stopped by User."
                      ELSE (IF LI_Printed > 0 
                               THEN "Printing Normally Terminated."
                               ELSE "Nothing to Print!"))
       REP-MSG2:VISIBLE = no.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.
IF LI_ADNbrRec > 0 THEN
   RUN UpdateFiles(LC_RepName).
RETURN "".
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
   ASSIGN LI_Days = LD_Today - UNPAID.DueDate
          LI_Days = (IF LI_Days <= 0 THEN 0 ELSE LI_Days)
          LI_Age  = INTEGER(SUBSTR(STRING((LI_Days / 30), "9999.99"),1,4)) + 1.
          LI_Age  = (IF LI_Age > 12 THEN 13 ELSE LI_Age).

   IF LC_Aging = "1" THEN DO:
      IF      LI_Age > 1 AND LI_Age <= 3  THEN LI_Age = 3.
      ELSE IF LI_Age > 3 AND LI_Age <= 6  THEN LI_Age = 6.
      ELSE IF LI_Age > 6 AND LI_Age <= 9  THEN LI_Age = 9.
      ELSE IF LI_Age > 9 AND LI_Age <= 12 THEN LI_Age = 12.
   END.
   ELSE DO:
      IF LI_Age > 5 THEN LI_Age = 6.
   END.
   
   ASSIGN T-ACCDEST.TotalFC     =  T-ACCDEST.TotalFC     + UNPAID.TotalFC
          T-ACCDEST.TotalLC     =  T-ACCDEST.TotalLC     + UNPAID.TotalLC 
          T-ACCDEST.UnclearedFC =  T-ACCDEST.UnclearedFC + (IF LL_ECollect THEN 0 ELSE LD_UnclFC)
          T-ACCDEST.UnclearedLC =  T-ACCDEST.UnclearedLC + (IF LL_ECollect THEN 0 ELSE LD_UnclLC)
          T-ACCDEST.PaidFC      =  T-ACCDEST.PaidFC      + (IF LL_ECollect THEN 0 ELSE LD_PaidFC)
          T-ACCDEST.PaidLC      =  T-ACCDEST.PaidLC      + (IF LL_ECollect THEN 0 ELSE LD_PaidLC)
          T-ACCDEST.Discount    =  T-ACCDEST.Discount    + LD_Discount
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
          T-AGING.UnclearedFC =  T-AGING.UnclearedFC + (IF LL_ECollect THEN 0 ELSE LD_UnclFC)
          T-AGING.UnclearedLC =  T-AGING.UnclearedLC + (IF LL_ECollect THEN 0 ELSE LD_UnclLC)
          T-AGING.PaidFC      =  T-AGING.PaidFC      + (IF LL_ECollect THEN 0 ELSE LD_PaidFC)
          T-AGING.PaidLC      =  T-AGING.PaidLC      + (IF LL_ECollect THEN 0 ELSE LD_PaidLC)
          T-AGING.Discount    =  T-AGING.Discount    + LD_Discount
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
   IF LD_Today < LD_Started THEN DO:
      MESSAGE "Date is prior to IMS.2 Starting Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LD_Today > TODAY THEN DO:
      MESSAGE "Date is yet to Come!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_RepTime = (IF LD_Today = TODAY 
                    THEN "Time:  " + STRING(TIME, "HH:MM:SS") ELSE "").
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromAD = ""
             LC_ToAD   = "99"
             LC_ACDesc = "All Accounting Destinations".
   END.
   ELSE DO:
      ASSIGN LC_FromAD = LC_AD
             LC_ToAD   = LC_AD.
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Print" LC_Title SKIP(1)
           "For:" LC_ACDesc STRING(LL_PrintDetails,"/ (Without Details)") SKIP
           "As at:" STRING(LD_Today,"99/99/9999") SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


