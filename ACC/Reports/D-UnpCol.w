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
        File: acc\reports\D-UnpAgt.w
 Description: Unpaid
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  REFUND-PREMIUM   "REFUND-PREMIUM"

&SCOPED-DEFINE REP_NAME     "UNPAGT"
&SCOPED-DEFINE REP_DESC     "Collectors Unpaid Premiums Bordereaux"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   220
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

DEF VAR LC_AD           AS CHAR NO-UNDO.
DEF VAR LC_ACDEsc       AS CHAR NO-UNDO.
DEF VAR LC_FromAD       AS CHAR NO-UNDO.
DEF VAR LC_ToAD         AS CHAR NO-UNDO.
DEF VAR LC_InclList     AS CHAR NO-UNDO.
DEF VAR LC_Choice       AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR NO-UNDO.
DEF VAR LC_ViewFile     AS CHAR NO-UNDO.
DEF VAR LL_NewPage      AS LOG  NO-UNDO.
DEF VAR LD_Started      AS DATE NO-UNDO.
DEF VAR LL_AllPrinted   AS LOG  NO-UNDO.

DEF VAR LD_Outstanding   AS DEC  NO-UNDO.
DEF VAR LD_OutstandingLC AS DEC  NO-UNDO.
DEF VAR LD_PaidFC        AS DEC  NO-UNDO.
DEF VAR LD_PaidLC        AS DEC  NO-UNDO.
DEF VAR LD_Discount      AS DEC  NO-UNDO.
DEF VAR LD_DiscountLC    AS DEC  NO-UNDO.
DEF VAR LD_UnclFC        AS DEC  NO-UNDO.
DEF VAR LD_UnclLC        AS DEC  NO-UNDO.
DEF VAR LC_Prm_Status    AS CHAR NO-UNDO.
DEF VAR LC_SubTitle      AS CHAR NO-UNDO.
DEF VAR LI_CurDec        AS INT  NO-UNDO.
DEF VAR LI_LCDec         AS INT  NO-UNDO.

DEF TEMP-TABLE T-AGTUNP NO-UNDO
    field Agt_Code      like    AGENTS.Agt_Code
    field Product       like    UNPAID.Product
    field Cur_Code      like    UNPAID.Cur_Code
    field Agt_Type      like    AGENTS.Agt_Type 
    field Bordereau_Agt like    AGENTS.Borderau_Agt 
    field Agt_Area      like    AGENTS.Agt_Area
    field TotalFC       like    UNPAID.TotalFC 
    field TotalLC       like    UNPAID.TotalLC 
    field UnclearedFC   like    UNPAID.UnclearedFC 
    field UnclearedLC   like    UNPAID.UnclearedLC 
    field PaidFC        like    UNPAID.PaidFC 
    field PaidLC        like    UNPAID.PaidLC 
    field Discount      like    UNPAID.Discount 
    field DiscountLC    like    UNPAID.AddDiscountLC 
    field Commission    like    UNPAID.TotalFC
    field CommissionLC  like    UNPAID.TotalLC
    index by-Agent      is primary Agt_Code Cur_Code Product
    /* index by-AgtBord    Bordereau_Agt Cur_Code Product */
    index by-AgtType    Agt_Type Cur_Code Product
    index by-AgtArea    Agt_Area Cur_Code Product
    index by-Product    Product cur_code.
    
DEF TEMP-TABLE T-AGING  NO-UNDO
    field Agt_Code      like    AGENTS.Agt_Code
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
    field Commission    like    UNPAID.TotalFC
    field CommissionLC  like    UNPAID.TotalLC
    index by-Aging      is primary Agt_Code Cur_Code Product Age
    index by-cur        Cur_Code Age Product.

DEF TEMP-TABLE T-Coll  NO-UNDO
    field Col_Code      like    COLLECTOR.COL_Code
    field Pin           like    COLLECTOR.PIN
    index by-code       COL_Code.

DEF TEMP-TABLE T-Files  NO-UNDO
    field PFileName     AS CHAR FORMAT "X(28)"
    field PFullName     AS CHAR FORMAT "X(70)"
    index by-Aging      is primary PFileName.

DEF TEMP-TABLE T-OUT    NO-UNDO
    field Cur_Code      AS CHAR
    field LD_OSPrm      AS DECIMAL
    field Cur_Short     AS CHAR
    index By_Cur        is primary Cur_Code.

DEF VAR cFileName    AS CHAR NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.
{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM X-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME AGING-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-AGING CURRENCY T-Files T-COLL PERSONS ~
T-AGTUNP PRODUCT

/* Definitions for BROWSE AGING-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-AGING-BRW (IF T-AGING.Age = 0 THEN "Total" ELSE (IF LC_Aging = "1" THEN (IF T-AGING.Age = 13 THEN " > 12" ELSE " < " + STRING(T-AGING.Age, ">9")) ELSE (IF T-AGING.Age = 6 THEN " >= 5" ELSE " < " + STRING(T-AGING.Age, ">9")) )) (IF T-AGING.Age = 0 THEN CURRENCY.Cur_Short ELSE "") T-AGING.TotalFC T-AGING.PaidFC T-AGING.Discount (T-AGING.TotalFC - T-AGING.Discount - T-AGING.PaidFC) T-AGING.UnclearedFC T-AGING.Commission T-AGING.TotalLC T-AGING.PaidLC T-AGING.DiscountLC (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC) T-AGING.UnclearedLC T-AGING.CommissionLC   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGING-BRW   
&Scoped-define SELF-NAME AGING-BRW
&Scoped-define QUERY-STRING-AGING-BRW FOR EACH T-AGING NO-LOCK            EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-AGING-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-AGING NO-LOCK            EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGING-BRW T-AGING CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-AGING-BRW T-AGING
&Scoped-define SECOND-TABLE-IN-QUERY-AGING-BRW CURRENCY


/* Definitions for BROWSE FILES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-FILES-BRW T-Files.PFileName   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FILES-BRW   
&Scoped-define SELF-NAME FILES-BRW
&Scoped-define QUERY-STRING-FILES-BRW FOR EACH T-Files NO-LOCK
&Scoped-define OPEN-QUERY-FILES-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-Files NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FILES-BRW T-Files
&Scoped-define FIRST-TABLE-IN-QUERY-FILES-BRW T-Files


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-COLL.COL_Code PERSONS.FirstName + " " + PERSONS.Family   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-COLL NO-LOCK, ~
             EACH PERSONS OF T-COLL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-COLL NO-LOCK, ~
             EACH PERSONS OF T-COLL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-COLL PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-COLL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODUCT.Product + " -" + PRODUCT.Prod_Desc CURRENCY.Cur_Short T-AGTUNP.TotalFC T-AGTUNP.PaidFC T-AGTUNP.Discount (T-AGTUNP.TotalFC - T-AGTUNP.Discount - T-AGTUNP.PaidFC) T-AGTUNP.UnclearedFC T-AGTUNP.Commission T-AGTUNP.TotalLC T-AGTUNP.PaidLC T-AGTUNP.DiscountLC (T-AGTUNP.TotalLC - T-AGTUNP.DiscountLC - T-AGTUNP.PaidLC) T-AGTUNP.UnclearedLC T-AGTUNP.CommissionLC   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW   
&Scoped-define SELF-NAME PROD-BRW
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH T-AGTUNP WHERE T-AGTUNP.Agt_Code = T-COLL.COL_CODE NO-LOCK, ~
                EACH PRODUCT  WHERE PRODUCT.Product = T-AGTUNP.Product  NO-LOCK, ~
                EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGTUNP.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-AGTUNP WHERE T-AGTUNP.Agt_Code = T-COLL.COL_CODE NO-LOCK, ~
                EACH PRODUCT  WHERE PRODUCT.Product = T-AGTUNP.Product  NO-LOCK, ~
                EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGTUNP.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW T-AGTUNP PRODUCT CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW T-AGTUNP
&Scoped-define SECOND-TABLE-IN-QUERY-PROD-BRW PRODUCT
&Scoped-define THIRD-TABLE-IN-QUERY-PROD-BRW CURRENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Bn_Print Btn_Cancel LD_Today ~
Bn_Excel LL_PrintAll LL_PrintDetails LL_PrintComRate LC_Aging ~
LL_PrintWaiting PROD-BRW Bn_View FILES-BRW AGING-BRW 
&Scoped-Define DISPLAYED-OBJECTS LD_Today LL_PrintAll LL_PrintDetails ~
LL_BankFormat LL_PrintComRate LL_LessCom LC_Aging LL_PrintWaiting 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 MAIN-BRW LD_Today LL_PrintAll LL_PrintDetails ~
PROD-BRW Bn_View FILES-BRW AGING-BRW 
&Scoped-define List-3 Bn_Excel 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Accdest 
     LABEL "Print Collectors Summary" 
     SIZE 28.8 BY 1.14 TOOLTIP "Print Summary by Collector"
     FONT 4.

DEFINE BUTTON Bn_Excel 
     IMAGE-UP FILE "icons\xls":U
     LABEL "Send to Excel" 
     SIZE 6.8 BY 1.62 TOOLTIP "Send to Excel".

DEFINE BUTTON Bn_Print 
     LABEL "Print O/S Premiums Bord.":L 
     SIZE 28.8 BY 2.71 TOOLTIP "Print O/S Premiums Bordereaux"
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
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Aging AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Quarters", "1",
"Months", "2"
     SIZE 12.2 BY 2.29 TOOLTIP "Select Aging"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.4 BY 5.24
     FGCOLOR 9 .

DEFINE VARIABLE LL_BankFormat AS LOGICAL INITIAL no 
     LABEL "Do not include payments" 
     VIEW-AS TOGGLE-BOX
     SIZE 34.4 BY .62 TOOLTIP "Activate to Consider Payments as at Today"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_LessCom AS LOGICAL INITIAL no 
     LABEL "Less Payable Commissions" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.4 BY .62 TOOLTIP "Check to Compute O/S - Payable Commission"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print & ALL Collectors    Outstandings as at:" 
     VIEW-AS TOGGLE-BOX
     SIZE 51.6 BY .81 TOOLTIP "Activate to Print All Collectors"
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LL_PrintComRate AS LOGICAL INITIAL yes 
     LABEL "Print Com. Rates" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintDetails AS LOGICAL INITIAL yes 
     LABEL "Print &Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .62 TOOLTIP "Check to Print O/S Details"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintWaiting AS LOGICAL INITIAL no 
     LABEL "Include Paid and Waiting" 
     VIEW-AS TOGGLE-BOX
     SIZE 28.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AGING-BRW FOR 
      T-AGING, 
      CURRENCY SCROLLING.

DEFINE QUERY FILES-BRW FOR 
      T-Files SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-COLL, 
      PERSONS SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      T-AGTUNP, 
      PRODUCT, 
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
      T-AGING.Commission COLUMN-LABEL "Payable Com." FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 1
      T-AGING.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGING.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGING.TotalLC - T-AGING.DiscountLC - T-AGING.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGING.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
      T-AGING.CommissionLC COLUMN-LABEL "Payable Com/LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 115.8 BY 6.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FILES-BRW MAIN-FRAME _FREEFORM
  QUERY FILES-BRW DISPLAY
      T-Files.PFileName  COLUMN-LABEL "Files to View"  FORMAT "X(27)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 31.8 BY 6.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-COLL.COL_Code FORMAT "x(6)" COLUMN-FONT 4
      PERSONS.FirstName +  " "  + PERSONS.Family COLUMN-LABEL "Collector Name" FORMAT "X(55)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 35.4 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Collectors".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _FREEFORM
  QUERY PROD-BRW DISPLAY
      PRODUCT.Product + " -" +
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(26)" COLUMN-FGCOLOR 9 COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y " FORMAT "X(4)" COLUMN-FGCOLOR 9 COLUMN-FONT 4
      T-AGTUNP.TotalFC    COLUMN-LABEL "Total Due"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGTUNP.PaidFC     COLUMN-LABEL "Total Paid" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGTUNP.Discount   COLUMN-LABEL "Discounts"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGTUNP.TotalFC - T-AGTUNP.Discount - T-AGTUNP.PaidFC)
                         COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGTUNP.UnclearedFC COLUMN-LABEL "Uncleared" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
      T-AGTUNP.Commission  COLUMN-LABEL "Payable Com." FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 1
      T-AGTUNP.TotalLC    COLUMN-LABEL "Total Due /LC"  FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGTUNP.PaidLC     COLUMN-LABEL "Total Paid /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 9
      T-AGTUNP.DiscountLC COLUMN-LABEL "Discounts /LC"  FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      (T-AGTUNP.TotalLC - T-AGTUNP.DiscountLC - T-AGTUNP.PaidLC)
                         COLUMN-LABEL "Outstanding /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 4
      T-AGTUNP.UnclearedLC COLUMN-LABEL "Uncleared /LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 12
      T-AGTUNP.CommissionLC COLUMN-LABEL "Payable Com/LC" FORMAT "->>>,>>>,>>>,>>9.99<" COLUMN-FONT 4 COLUMN-FGCOLOR 1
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
     LD_Today AT ROW 1.33 COL 116.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_Excel AT ROW 1.33 COL 135.2
     LL_PrintAll AT ROW 1.48 COL 67.6
     LL_PrintDetails AT ROW 2.57 COL 67.6
     LL_BankFormat AT ROW 2.57 COL 98.2
     LL_PrintComRate AT ROW 3.29 COL 71.4
     LL_LessCom AT ROW 3.29 COL 98.2
     LC_Aging AT ROW 3.86 COL 136.6 NO-LABEL
     Bn_Accdest AT ROW 4 COL 37.4
     LL_PrintWaiting AT ROW 4 COL 98.2
     PROD-BRW AT ROW 6.57 COL 37.6
     Bn_View AT ROW 13.52 COL 1.6
     FILES-BRW AT ROW 15.14 COL 1.6
     AGING-BRW AT ROW 15.14 COL 34.4
     REP-MSG1 AT ROW 4.81 COL 79.6 COLON-ALIGNED
     REP-MSG2 AT ROW 5.52 COL 79.6 COLON-ALIGNED
     RECT-1 AT ROW 1.14 COL 66.6
     "__ Aging ___" VIEW-AS TEXT
          SIZE 12.4 BY .67 AT ROW 3.1 COL 136.4
     SPACE(2.19) SKIP(17.60)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Collection Outstanding Premiums Bordereaux":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-CURRENCY B "?" ? ims CURRENCY
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW RECT-1 MAIN-FRAME */
/* BROWSE-TAB PROD-BRW LL_PrintWaiting MAIN-FRAME */
/* BROWSE-TAB FILES-BRW Bn_View MAIN-FRAME */
/* BROWSE-TAB AGING-BRW FILES-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BROWSE AGING-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       AGING-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 4.

/* SETTINGS FOR BUTTON Bn_Accdest IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Excel IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Bn_View IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE FILES-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_BankFormat IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_LessCom IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_PrintAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintDetails IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR BROWSE PROD-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       PROD-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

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
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-COLL NO-LOCK,
      EACH PERSONS OF T-COLL NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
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
     FOR EACH T-AGTUNP WHERE T-AGTUNP.Agt_Code = T-COLL.COL_CODE NO-LOCK,
         EACH PRODUCT  WHERE PRODUCT.Product = T-AGTUNP.Product  NO-LOCK,
         EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGTUNP.Cur_Code NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "PRODUCT.Acc_Dest = ACCDEST.Acc_Dest"
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Collection Outstanding Premiums Bordereaux */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGING-BRW
&Scoped-define SELF-NAME AGING-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGING-BRW MAIN-FRAME
ON ENTRY OF AGING-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Accdest
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accdest MAIN-FRAME
ON CHOOSE OF Bn_Accdest IN FRAME MAIN-FRAME /* Print Collectors Summary */
DO:
   IF CAN-FIND(FIRST T-AGING NO-LOCK) THEN DO:
      RUN PrintAGSummary.
      /* Bn_AccDest:SENSITIVE = no. */
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Excel MAIN-FRAME
ON CHOOSE OF Bn_Excel IN FRAME MAIN-FRAME /* Send to Excel */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print O/S Premiums Bord. */
DO:
   ASSIGN LL_PrintAll.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} LL_BankFormat LL_PrintComRate Bn_Print LL_LessCom Bn_Accdest 
           LC_Aging LL_PrintWaiting
      WITH FRAME MAIN-FRAME.
   
   RUN ReportLogic.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print LC_Aging LL_PrintWaiting
          LL_LessCom WHEN NOT (LL_PrintAll OR LL_PrintDetails)
          Bn_Accdest WHEN NOT LL_Stopped
          LL_BankFormat   WHEN LD_Today < TODAY
          LL_PrintComRate WHEN LL_PrintDetails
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
ON ENTRY OF FILES-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   ASSIGN LD_Today.
   IF LD_Today > TODAY THEN DO:
      MESSAGE "How in Goodness do you want me to know?" SKIP(1)
              "But if you insist, the Report will be" SKIP
              "Ready in" TRIM(STRING(LD_Today - TODAY)) "Days!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      IF LD_Today < TODAY THEN 
         ENABLE  LL_BankFormat WITH FRAME MAIN-FRAME.
      ELSE DO:
         DISABLE LL_BankFormat WITH FRAME MAIN-FRAME.
         LL_BankFormat = no.
         DISPLAY LL_BankFormat WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BankFormat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BankFormat MAIN-FRAME
ON VALUE-CHANGED OF LL_BankFormat IN FRAME MAIN-FRAME /* Do not include payments */
DO:
   ASSIGN LL_BankFormat.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_LessCom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_LessCom MAIN-FRAME
ON VALUE-CHANGED OF LL_LessCom IN FRAME MAIN-FRAME /* Less Payable Commissions */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintAll MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintAll IN FRAME MAIN-FRAME /* Print  ALL Collectors    Outstandings as at: */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} OR LL_PrintDetails THEN
      ASSIGN LL_LessCom = no
             LL_LessCom:SCREEN-VALUE = "no"
             LL_LessCom:SENSITIVE = no.
   ELSE
      ASSIGN LL_LessCom:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintComRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintComRate MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintComRate IN FRAME MAIN-FRAME /* Print Com. Rates */
DO:
   ASSIGN LL_PrintComRate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintDetails MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintDetails IN FRAME MAIN-FRAME /* Print Details */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} OR LL_PrintAll THEN
      ASSIGN LL_LessCom = no
             LL_LessCom:SCREEN-VALUE = "no"
             LL_LessCom:SENSITIVE = no
             LL_PrintComRate:SENSITIVE = yes.
   ELSE
      ASSIGN LL_LessCom:SENSITIVE = yes
             LL_PrintComRate = no
             LL_PrintComRate:SCREEN-VALUE = "no"
             LL_PrintComRate:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintWaiting
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintWaiting MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintWaiting IN FRAME MAIN-FRAME /* Include Paid and Waiting */
DO:
   ASSIGN LL_PrintWaiting.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
     {\dqprog\incl\tm-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-COLL THEN DO:
      ASSIGN LC_AD     = T-COLL.COL_Code
             LC_ACDesc = PERSONS.FirstName + " " + PERSONS.Family
             PROD-BRW:TOOLTIP = LC_ACDesc + " O/S Premiums by C/Y".
             
      OPEN QUERY PROD-BRW
             FOR EACH T-AGTUNP WHERE T-AGTUNP.Agt_Code = T-COLL.COL_Code NO-LOCK,
                 EACH PRODUCT  WHERE PRODUCT.Product   = T-AGTUNP.Product NO-LOCK,
                 EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGTUNP.Cur_Code NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY PROD-BRW
             FOR EACH T-AGTUNP WHERE T-AGTUNP.Agt_Code = ? NO-LOCK,
                 EACH PRODUCT  WHERE PRODUCT.Product   = ? NO-LOCK,
                 EACH CURRENCY WHERE CURRENCY.Cur_Code = ? NO-LOCK.
   END.
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON ENTRY OF PROD-BRW IN FRAME MAIN-FRAME
DO:
    {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON VALUE-CHANGED OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-AGTUNP THEN DO:
      ASSIGN AGING-BRW:TOOLTIP = PRODUCT.Prod_Desc + " O/S Prem. /" + CURRENCY.Cur_Short + " by Age".
      OPEN QUERY AGING-BRW
             FOR EACH T-AGING  WHERE T-AGING.Agt_Code  = T-AGTUNP.Agt_Code
                                 AND T-AGING.Product   = T-AGTUNP.Product 
                                 AND T-AGING.Cur_Code  = T-AGTUNP.Cur_Code NO-LOCK,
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
       LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0
       LL_AllPrinted = no.

FOR EACH T-COLL:
   DELETE T-COLL.
END.
FOR EACH collector NO-LOCK:
   CREATE T-COLL.
   ASSIGN T-COLL.COL_CODE = COLLECTOR.COL_CODE
   T-COLL.PIN  = COLLECTOR.PIN.
END.          
FOR EACH AGENTS  NO-LOCK:
   CREATE T-COLL.
   ASSIGN T-COLL.COL_CODE = "%" + AGENTS.Agt_Code 
   T-COLL.PIN      = AGENTS.PIN.
END.                          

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
   RUN lib\CanDoIt.p  ("UNPBYAGT", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Program!"
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
    ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\".
   
   ASSIGN LL_Started = no
          LC_Choice  = "1"
          LL_PrintComRate = (IF GC_Codir = "ADIR" THEN no ELSE yes).
   CASE LC_Choice:
        WHEN "1" THEN DO:
             ASSIGN LC_InclList = "POL#,REF#"
                    LC_Title    = "OUTSTANDING PREMIUMS BORDEREAUX AS AT:".
         END.
        WHEN "2" THEN DO:
             ASSIGN LC_InclList = "PAR#"
                    LC_Title    = "OUTSTANDING DOWN PAYMENTS /POLICIES AS AT:".
         END.
        WHEN "3" THEN DO:
             ASSIGN LC_InclList = "CPA#,CPD#,CRA#,CRD#,PCF#,XPF#"
                    LC_Title    = "OUTSTANDING CLAIM SETTLEMENTS/RECOVERIES AS AT:".
         END.
   END.

   RUN lib\GetStart.p (GC_CoDir, OUTPUT LD_Started).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-LC-CY".
   ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
   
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

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("acc\reports\ColAging.xls", GL_Develop)
          cXLSFile    = GC_Dir + "ColAging.xls"
          cXLSCaption = "Collectors Unpaid Aging as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LD_Today LL_PrintAll LL_PrintDetails LL_BankFormat LL_PrintComRate 
          LL_LessCom LC_Aging LL_PrintWaiting 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW Bn_Print Btn_Cancel LD_Today Bn_Excel LL_PrintAll 
         LL_PrintDetails LL_PrintComRate LC_Aging LL_PrintWaiting PROD-BRW 
         Bn_View FILES-BRW AGING-BRW 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
DEF VAR LC_Name  AS CHAR  NO-UNDO.
DEF VAR LC_Age   AS CHAR  NO-UNDO.
DEF VAR LC_Area  AS CHAR  NO-UNDO.
DEF VAR LC_Type  AS CHAR  NO-UNDO.

DEF VAR dOutstanding   LIKE UNPAID.TotalFC NO-UNDO.
DEF VAR dOutstandingLC LIKE UNPAID.TotalFC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "ColAging.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-AGING NO-LOCK,
       EACH T-COLL  WHERE T-COLL.COL_Code = T-Aging.Agt_Code NO-LOCK,
       EACH PERSONS WHERE PERSONS.PIN = T-COLL.PIN NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-Aging.Product NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-Aging.Cur_Code NO-LOCK:
       ASSIGN LC_Age = STRING(T-Aging.Age,"z9") + " months"
              LC_Name = T-AGING.Agt_Code + " - " + 
                       (IF INDEX("MF",PERSONS.Gender) > 0
                           THEN TRIM(PERSONS.Family) + ", " + TRIM(PERSONS.FirstName)
                           ELSE TRIM(PERSONS.FirstName)) + " (" + TRIM(STRING(PERSONS.PIN)) + ")"
              dOutstanding   = T-Aging.TotalFC - T-Aging.PaidFC + T-Aging.UnclearedFC - T-Aging.Discount
              dOutstandingLC = T-Aging.TotalLC - T-Aging.PaidLC + T-Aging.UnclearedLC - T-Aging.DiscountLC.
       IF LC_Aging = "2" THEN DO:
          IF T-Aging.Age = 6 THEN 
             LC_Age = "5+ months".
       END.
       ELSE DO:
          IF T-Aging.Age = 12 THEN 
             LC_Age = "12 months".
          IF T-Aging.Age = 13 THEN 
             LC_Age = "12 months+".
       END.
       IF T-COLL.COL_CODE BEGINS "%" AND CAN-FIND(AGENTS WHERE AGENTS.AGT_CODE = SUBSTR(T-COLL.COL_CODE,2)) THEN DO:
          FIND AGENTS WHERE AGENTS.AGT_CODE = SUBSTR(T-COLL.COL_CODE,2) NO-LOCK NO-ERROR.
          RUN lib\GetFFull.p ("Agent Area", AGENTS.Agt_Area, 0, no, OUTPUT LC_Area).
          IF RETURN-VALUE <> "" THEN
             LC_Area = AGENTS.Agt_Area + " - Not Found".
          ELSE
             LC_Area = AGENTS.Agt_Area + " - " + ENTRY(2,LC_Area).
          RUN lib\GetFFull.p ("Agent Type", AGENTS.Agt_Type, 0, no, OUTPUT LC_Type).
          IF RETURN-VALUE <> "" THEN
             LC_Type = AGENTS.Agt_Area + " - Not Found".
          ELSE
             LC_Type = AGENTS.Agt_Area + " - " + ENTRY(2,LC_Type).
       END.      
       ELSE ASSIGN LC_TYPE = ""
                   LC_AREA = "".
          FIND AGENTS WHERE AGENTS.AGT_CODE = SUBSTR(T-COLL.COL_CODE,2) NO-LOCK NO-ERROR.
          IF AVAILABLE AGENTS THEN DO: 
          RUN lib\GetFFull.p ("Agent Area", AGENTS.Agt_Area, 0, no, OUTPUT LC_Area).
          IF RETURN-VALUE <> "" THEN
             LC_Area = AGENTS.Agt_Area + " - Not Found".
          ELSE
             LC_Area = AGENTS.Agt_Area + " - " + ENTRY(2,LC_Area).
          RUN lib\GetFFull.p ("Agent Type", AGENTS.Agt_Type, 0, no, OUTPUT LC_Type).
          IF RETURN-VALUE <> "" THEN
             LC_Type = AGENTS.Agt_Area + " - Not Found".
          ELSE
             LC_Type = AGENTS.Agt_Area + " - " + ENTRY(2,LC_Type).
       END.
       EXPORT STREAM X-STREAM DELIMITER ","
              LC_Name
              STRING(PRODUCT.Product, "XXX") + " - " + PRODUCT.Prod_Desc
              LC_Type 
              LC_Area
              LC_Age
              CURRENCY.Cur_Short
              T-Aging.TotalFC
              T-Aging.UnclearedFC
              T-Aging.PaidFC
              T-Aging.Discount
              dOutstanding
              T-Aging.Commission
              T-Aging.TotalLC
              T-Aging.UnclearedLC
              T-Aging.PaidLC
              T-Aging.DiscountLC
              dOutstandingLC
              T-Aging.CommissionLC.
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "AgtAgingHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM")
          "d" + STRING(LD_Today, "99/99/9999")
          "LBP".
   EXPORT STREAM X-STREAM DELIMITER ","
          ""
          ""
          (IF LL_BankFormat THEN "" ELSE "NOT") + " Including Payments as at Today"
          ""
          "".
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "AgtAgingHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,S" /* Destination Sheet Column */
          cXLSNRec       = "2," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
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
       IF NOT LL_BankFormat THEN DO:
          ASSIGN LD_PaidFC = LD_PaidFC - CFLOWSTL.FCPaid 
                 LD_PaidLC = LD_PaidLC - CFLOWSTL.LCPaid.
          IF CFLOWTRN.CFMode = "K" THEN
             ASSIGN LD_UnclFC = LD_UnclFC - CFLOWSTL.FCPaid
                    LD_UnclLC = LD_UnclLC - CFLOWSTL.LCPaid.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAgentSum MAIN-FRAME 
PROCEDURE PrintAgentSum :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYOSAmt      AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_CYOSPct      AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSAmt        AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_OSPct        AS DEC EXTENT 6 NO-UNDO.
DEF VAR LD_ADOSAmt      AS DEC          NO-UNDO.
DEF VAR LD_CYADOSAmt    AS DEC          NO-UNDO.
DEF VAR LD_Outstanding  AS DEC          NO-UNDO.
DEF VAR i               AS INT          NO-UNDO.
DEF VAR LC_AgingString  AS CHAR         NO-UNDO.
DEF VAR LC_AgingHdr     AS CHAR         NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF LC_Aging = "1" THEN
      ASSIGN LC_AgingString = "01,03,06,09,12,13"
             LC_AgingHdr    = "(IN QUARTERS)".
   ELSE
      ASSIGN LC_AgingString = "01,02,03,04,05,06"
             LC_AgingHdr    = "(IN MONTHS)".
   DISPLAY STREAM R-STREAM
           "" SKIP
           "Collector O/S AGING SUMMARY BY CURRENCY" AT 75 
           LC_AgingHdr FORMAT "X(14)" SKIP(1)
      WITH FRAME PROD-SUM WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
   FOR EACH T-AGING WHERE T-AGING.Agt_Code = T-Coll.Col_Code NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-AGING.Cur_Code NO-LOCK
       BREAK BY T-AGING.Cur_Code
             BY T-AGING.Product:
       IF FIRST-OF(T-AGING.Cur_Code) THEN DO:
          ASSIGN LD_CYOSAmt   = 0
                 LD_CYOSPct   = 0.
                 LD_CYADOSAmt = 0.
       END.
       IF FIRST-OF(T-AGING.Product) THEN DO:
          ASSIGN LD_OSAmt   = 0
                 LD_OSPct   = 0
                 LD_ADOSAmt = 0.
       END.

       ASSIGN LI_Work = LOOKUP(STRING(T-AGING.Age,"99"),LC_AgingString)
              LD_Outstanding = T-Aging.TotalFC - T-Aging.Discount - T-Aging.PaidFC
                               - (IF LL_LessCom THEN T-Aging.Commission ELSE 0)
              LD_OSAmt[LI_work] = LD_Outstanding
              LD_ADOSAmt        = LD_ADOSAmt   + LD_Outstanding
              LD_CYADOSAmt      = LD_CYADOSAmt + LD_Outstanding.

       IF LAST-OF(T-AGING.Product) THEN DO:
          DO i = 1 TO 6:
             ASSIGN LD_OSPct  [i] = Round(LD_OSAmt[i] * 100 / LD_ADOSAmt,2)
                    LD_CYOSAmt[i] = LD_CYOSAmt[i] + LD_OSAmt[i].
          END.
          IF LC_Aging = "1" THEN 
             DISPLAY STREAM R-STREAM
                  CURRENCY.Cur_Short + " " + T-AGING.Product   
                                       COLUMN-LABEL "C/Y  PRD" FORMAT "X(8)"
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
                                       WHEN LD_OSAmt[6] <> 0
                WITH FRAME AGTPRD-SUM1 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          ELSE
             DISPLAY STREAM R-STREAM
                  CURRENCY.Cur_Short + " " + T-AGING.Product   
                                       COLUMN-LABEL "C/Y  PRD" FORMAT "X(8)"
                  LD_ADOSAmt           COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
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
                WITH FRAME AGTPRD-SUM2 DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
       END.
       
       IF LAST-OF(T-AGING.Cur_Code) THEN DO:
          DO i = 1 TO 6:
             ASSIGN LD_CYOSPct[i] = Round(LD_CYOSAmt[i] * 100 / LD_CYADOSAmt,2).
          END.
          DISPLAY STREAM R-STREAM
                  "" SKIP
                  "*** " + CURRENCY.Cur_Short   
                                       COLUMN-LABEL "CURRENCY" FORMAT "X(8)"
                  LD_CYADOSAmt         COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                  LD_CYOSAmt[1]        COLUMN-LABEL "O/S < 1 Month" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[1] <> 0
                  LD_CYOSPct[1]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[1] <> 0
                  LD_CYOSAmt[2]        COLUMN-LABEL "O/S < 3 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[2] <> 0
                  LD_CYOSPct[2]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[2] <> 0
                  LD_CYOSAmt[3]        COLUMN-LABEL "O/S < 6 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[3] <> 0
                  LD_CYOSPct[3]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[3] <> 0
                  LD_CYOSAmt[4]        COLUMN-LABEL "O/S < 9 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[4] <> 0
                  LD_CYOSPct[4]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[4] <> 0
                  LD_CYOSAmt[5]        COLUMN-LABEL "O/S < 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[5] <> 0
                  LD_CYOSPct[5]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[5] <> 0
                  LD_CYOSAmt[6]        COLUMN-LABEL "O/S > 12 Months" FORMAT "->>>,>>>,>>>,>>9.99<"
                                       WHEN LD_CYOSAmt[6] <> 0
                  LD_CYOSPct[6]        COLUMN-LABEL "%(Total)" FORMAT "->>9.99%"
                                       WHEN LD_CYOSAmt[6] <> 0 SKIP(1)
                  WITH FRAME AGTCY-SUM DOWN 
                             WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAGSummary MAIN-FRAME 
PROCEDURE PrintAGSummary :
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
       LC_FileName  = LC_FilesLoc + 
                      (IF LL_AllPrinted 
                          THEN "UnpAgSum.Prn" 
                          ELSE ("Unp-" + LC_FromAD + "S.Prn"))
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
          LC_RepDate                   TO 199   FORMAT "X(10)"     SKIP(1)
        LC_Title                       AT 75    FORMAT "X(40)"
          STRING(LD_Today,"99/99/9999") FORMAT "X(10)"
          LC_RepTime AT 183 FORMAT "X(15)"
        "O/S PREMIUMS SUMMARY BY COLLECTOR"   AT 76
          LC_SubTitle FORMAT "X(40)"
          "Page:"                      TO 187
          STRING(LI_Page,">>,>>9") TO 199 FORMAT "X(6)" SKIP
        STRING(LL_LessCom,"(LESS PAYABLE COMMISSIONS)/") FORMAT "X(30)" AT 77 SKIP(1)
   WITH FRAME REP-AGHeader PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AGTUNP NO-LOCK,
       EACH T-COLL   WHERE T-COLL.COL_Code   = T-AGTUNP.Agt_Code NO-LOCK,
       EACH PERSONS  WHERE PERSONS.PIN       = T-COLL.PIN        NO-LOCK,
       EACH PRODUCT  WHERE PRODUCT.Product   = T-AGTUNP.Product  NO-LOCK,
       EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = T-AGTUNP.Cur_Code NO-LOCK
       BREAK BY T-AGTUNP.Agt_Code
             BY T-AGTUNP.Cur_Code
             BY T-AGTUNP.Product:
       IF FIRST-OF(T-AGTUNP.Agt_Code) THEN DO:
          ASSIGN LD_ADOSLC   = 0
                 LD_ADDiscLC = 0.
       END.
       IF FIRST-OF(T-AGTUNP.Cur_Code) THEN DO:
          ASSIGN LD_OSCY = 0.
       END.
       ASSIGN LD_Outstanding = T-AGTUNP.TotalFC - T-AGTUNP.Discount   - T-AGTUNP.PaidFC + T-AGTUNP.UnclearedFC
                               - (IF LL_LessCom THEN T-AGTUNP.Commission ELSE 0)
              LD_OSCY        = LD_OSCY + LD_Outstanding
              LD_OSLC        = T-AGTUNP.TotalLC - T-AGTUNP.DiscountLC - T-AGTUNP.PaidLC + T-AGTUNP.UnclearedLC
                               - (IF LL_LessCom THEN T-AGTUNP.CommissionLC ELSE 0)
              LD_ADOSLC      = LD_ADOSLC + LD_OSLC
              LD_ADDiscLC    = LD_ADDiscLC + T-AGTUNP.DiscountLC
              LC_Cur         = B-CURRENCY.Cur_Short
              LC_AD          = ""
              LL_NewPage     = no.
              
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          ASSIGN LI_Page = LI_Page + 1
                 LL_NewPage = yes.
          PAGE STREAM R-STREAM.
       END.
       DISPLAY STREAM R-STREAM
               T-AGTUNP.Agt_Code  + "-" + PERSONS.FirstName + " " + PERSONS.Family
                                    COLUMN-LABEL "Collector     " FORMAT "X(35)"
                                    WHEN FIRST-OF(T-AGTUNP.Agt_Code) OR LL_NewPage
               T-AGTUNP.Cur_Code + " - " + B-CURRENCY.Cur_Short
                                    COLUMN-LABEL "Currency" FORMAT "X(8)"
                                    WHEN FIRST-OF(T-AGTUNP.Cur_Code) OR LL_NewPage
               T-AGTUNP.Product + " - " +
               PRODUCT.Prod_Desc    COLUMN-LABEL "Product Name" FORMAT "X(24)"
                                    WHEN FIRST-OF(T-AGTUNP.Product) OR LL_NewPage
               T-AGTUNP.TotalFC    COLUMN-LABEL "Total Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               (T-AGTUNP.PaidFC - T-AGTUNP.UnclearedFC) 
                                   COLUMN-LABEL "Total Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN (T-AGTUNP.PaidFC - T-AGTUNP.UnclearedFC) <> 0
               T-AGTUNP.Discount   COLUMN-LABEL "Total Discounts" FORMAT "->>>,>>>,>>9.99<"
                                    WHEN T-AGTUNP.Discount <> 0
               LD_Outstanding       COLUMN-LABEL "Total O/S in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
               LC_Cur               COLUMN-LABEL "" FORMAT "X(5)"
               LC_AD                COLUMN-LABEL "" FORMAT "X(7)"
               T-AGTUNP.DiscountLC COLUMN-LABEL "Tot.Disc. in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN 1 = 2
               LD_OSLC              COLUMN-LABEL "Total O/S in L/C" FORMAT "->>>,>>>,>>>,>>9.99<"
                                    WHEN 1 = 2
          WITH FRAME REPORT-ADSUM DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

       IF LAST-OF(T-AGTUNP.Cur_Code) AND
          LD_OSCY <> LD_Outstanding THEN DO:
          ASSIGN LC_Cur = B-CURRENCY.Cur_Short + "*".
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM.
          DISPLAY STREAM R-STREAM
                  LD_OSCY   @ LD_Outstanding
                  LC_Cur
             WITH FRAME REPORT-ADSUM DOWN 
                  WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
       END.

       IF LAST-OF(T-AGTUNP.Agt_Code) THEN DO:
          ASSIGN LD_TotLC = LD_TotLC + LD_ADOSLC
                 LD_TotDiscLC = LD_TotDiscLC + LD_ADDiscLC
                 LC_AD    = "T(" + T-AGTUNP.Agt_Code + ")".
          /* DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM. */
          DISPLAY STREAM R-STREAM
                  LC_AD
                  LD_ADDiscLC @ T-AGTUNP.DiscountLC
                  LD_ADOSLC   @ LD_OSLC
             WITH FRAME REPORT-ADSUM DOWN 
                  WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-ADSUM.
       END.
   END.

   DISPLAY STREAM R-STREAM
           "TOTAL"        AT 155
           LD_TotDiscLC   FORMAT "->>>,>>>,>>>,>>9.99<"
           LD_TotLC       FORMAT "->>>,>>>,>>>,>>9.99<"
      WITH FRAME REPORT-ADSUM1 DOWN 
           WIDTH {&PAGE_WIDTH} NO-BOX NO-LABELS STREAM-IO.

   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
   RUN UpdateFiles(LC_FileName).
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
DEF VAR LI_PinCount         AS INT      NO-UNDO.
DEF VAR LD_OSNow            AS DEC      NO-UNDO.
DEF VAR LD_OSPrint          AS DEC      NO-UNDO.
DEF VAR LL_NewStatus        AS LOG      NO-UNDO.
DEF VAR LL_Skip             AS LOG      NO-UNDO.
DEF VAR LD_PaidAmt          AS DEC      NO-UNDO.
DEF VAR LL_Exist            AS LOG      NO-UNDO.
DEF VAR LL_Last             AS LOG      NO-UNDO INIT FALSE.
DEF VAR LC_Poldesc          AS CHAR     NO-UNDO.
DEF VAR LC_CUR              AS CHAR     NO-UNDO.
DEF VAR LC_PHONE            AS CHAR     NO-UNDO.

/* TEMPLATE CODE ***********************/
ASSIGN LC_RepName = LC_FilesLoc + 
                    (IF LL_PrintAll 
                        THEN  "Unp-colS.Prn" 
                        ELSE ("Unp-" + LC_FromAD + ".Prn")).
ASSIGN 
    LC_RepName = REPLACE(LC_RepName,"%","_")  
    LC_RepName = REPLACE(LC_RepName,"$","_")
    LC_RepName = REPLACE(LC_RepName,"/","_").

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
          STRING(LD_Today,"99/99/9999") FORMAT "X(10)"
          STRING(not LL_BankFormat, "(INCLUDING PAYMENTS AS AT TODAY)/") FORMAT "X(35)"
          LC_RepTime AT 185 FORMAT "X(15)"
           STRING(LL_PrintDetails,"/(Summary Only)") AT 75 FORMAT "X(15)"
           STRING(LL_LessCom,     "(LESS PAYABLE COMMISSIONS)/") FORMAT "X(27)"
        "  Collector: " AT 1
           LC_ACDesc                            FORMAT "X(70)"
        "   Code:" AT 1 T-COLL.Col_Code
           "    Pin:" T-COLL.PIN
           "        " ""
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
    
   ASSIGN LL_PRINTDETAILS.     
   
   ASSIGN LC_StatusList = (IF LD_Today < TODAY THEN "U,P,C,W" ELSE "U,W").
   
   FOR EACH CURRENCY NO-LOCK:
       CREATE T-OUT.
       ASSIGN T-OUT.CUR_Code  = CURRENCY.Cur_Code
              T-OUT.Cur_Short = CURRENCY.Cur_Short.
   END.

   MAIN-LOOP:
    FOR EACH T-COLL WHERE T-COLL.COL_Code >= LC_FromAD
                      AND T-COLL.COL_Code <= LC_ToAD NO-LOCK
       BREAK BY T-COLL.Col_Code:
       RUN lib\GetPName.p (T-COLL.PIN, no, OUTPUT LC_ACDesc).
       ASSIGN LI_Page      = 1
              LI_NbrRec    = 0
              Ll_Exist     = FALSE.

       DO i = 1 TO NUM-ENTRIES(LC_StatusList):
          

        yyy:
        FOR EACH UNPAID WHERE UNPAID.Prm_Status = ENTRY(i,LC_StatusList) AND
                                         UNPAID.CollectorCode   = T-COLL.Col_Code
                                     AND LOOKUP(UNPAID.ReferCode, LC_InclList) > 0 NO-LOCK :
        
              IF CAN-FIND(FIRST SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo 
                                           AND SUBFYL.Issued   <= LD_Today) THEN DO:
                    ASSIGN LL_Exist = TRUE
                              i = 1000.
                    LEAVE YYY.          
              END.              
        END. /* for each unpaid */          
       END. /* do i */       
       
       IF LL_Exist THEN DO:
            PAGE STREAM R-STREAM.
            
            DO i = 1 TO NUM-ENTRIES(LC_StatusList):
                 ASSIGN LC_PrmStatus = ENTRY(i,LC_StatusList)
                        LL_NewStatus = yes.

                 UNPAID-RECORD:
                 FOR EACH UNPAID WHERE UNPAID.Prm_Status = LC_PrmStatus
                                   AND UNPAID.CollectorCode   = T-COLL.Col_Code
                                   AND LOOKUP(UNPAID.ReferCode, LC_InclList) > 0 NO-LOCK,
                     EACH SUBFYL  FIELDS(PIN Endors_No LC_Net FC_Net Com_Rate IntrodAgt IntrodComRate)
                                  WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo
                                    AND SUBFYL.Issued   <= LD_Today NO-LOCK,
                     EACH PERSONS  FIELDS(FirstName Father Family Pin Gender Marital Maiden Col_Adr)
                                   WHERE PERSONS.PIN = UNPAID.PIN NO-LOCK,
                     EACH CURRENCY OF UNPAID NO-LOCK
                     BREAK BY UNPAID.PIN BY UNPAID.CollectorCode:
                     
                      /* TEMPLATE CODE ***********************/
                      ASSIGN LI_Printed = LI_Printed + 1
                             LI_NbrRec  = LI_NbrRec  + 1
                             LI_CurDec  = CURRENCY.Nbr_Dec.
                      PROCESS EVENTS.
                      IF LL_Stopped THEN LEAVE MAIN-LOOP.
                      ASSIGN LC_Policy = T-COLL.Col_Code + " - " + UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No, ">>>>>>>9")) + 
                                         (IF SUBFYL.Endors_No > 0 
                                             THEN ("-" + TRIM(STRING(SUBFYL.Endors_No, ">>>>>>>9")))
                                             ELSE "")
                             LL_NewPage = no
                             REP-MSG1 = "(" + LC_PrmStatus + ") " + LC_Policy
                             REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
                      DISPLAY REP-MSG1
                              REP-MSG2
                         WITH FRAME MAIN-FRAME.
                      /* END OF TEMPLATE CODE ****************/
             
                      IF FIRST-OF(UNPAID.PIN) THEN DO:
                         ASSIGN LI_PinCount = 0.
                      END.

                      IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                         ASSIGN LI_Page = LI_Page + 1
                                LL_NewPage = yes.
                         PAGE STREAM R-STREAM.
                      END.
             
                      LD_DiscountLC = 0.
                      IF UNPAID.Discount <> 0 AND
                         SUBFYL.FC_Net   <> 0 THEN DO:
                         ASSIGN LD_DiscountLC = ROUND(UNPAID.Discount * SUBFYL.LC_Net / SUBFYL.FC_Net, LI_LCDec).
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
                            IF LL_BankFormat THEN LL_Skip = yes.
                         END.
                         ELSE DO:
                            LL_Skip = yes.
                         END.
                      END.
                      ELSE DO:
                         RUN GetOSPremium.
                      END.
                   
                      IF NOT LL_Skip THEN DO:
                         RUN lib\GetPhone.P (PERSONS.PIN, PERSONS.Col_Adr, FALSE, OUTPUT LC_Phone).
                         ASSIGN LC_Payer = {incl\FullName.i}
                                LC_Payer = LC_Payer + (IF LC_PHONE <> "" THEN " Tel# " + LC_Phone ELSE "")
                                LI_Days  = LD_Today - UNPAID.DueDate
                                LI_Days  = (IF LI_Days < 0 THEN 0 ELSE LI_Days)
                                LD_Discount      = UNPAID.Discount + UNPAID.AddDiscountFC
                                LD_Outstanding   = UNPAID.TotalFC - LD_Discount   - LD_PaidFC + (IF LL_PrintWaiting THEN LD_UnclFC ELSE 0)
                                LD_OutstandingLC = UNPAID.TotalLC - LD_DiscountLC - LD_PaidLC + (IF LL_PrintWaiting THEN LD_UnclLC ELSE 0)
                                LD_OSNow         = UNPAID.TotalFC - LD_Discount   - UNPAID.PaidFC + (IF LL_PrintWaiting THEN UNPAID.UnclearedFC ELSE 0).
                         IF LD_Outstanding = 0 THEN LL_Skip = yes.
                         IF LD_OSNow = 0 AND LL_BankFormat THEN LL_Skip = yes.
                      END.
                      IF NOT LL_Skip THEN DO:
                         ASSIGN LC_Prm_Status    = "U"
                                LD_Outstanding   = LD_Outstanding   + UNPAID.AddDiscountFC - (IF LL_PrintWaiting THEN LD_UnclFC ELSE 0)
                                LD_OutstandingLC = LD_OutstandingLC + UNPAID.AddDiscountLC - (IF LL_PrintWaiting THEN LD_UnclLC ELSE 0)
                                LD_OSNow         = LD_OSNow         + UNPAID.AddDiscountFC - (IF LL_PrintWaiting THEN UNPAID.UnclearedFC ELSE 0).
                                LD_PaidAmt       = LD_PaidFC. /* - (IF LL_PrintWaiting THEN LD_UnclFC ELSE 0). */
                         IF LL_LessCom THEN
                            ASSIGN LD_Outstanding   = LD_Outstanding   - ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100, LI_CurDec) 
                                   LD_OutstandingLC = LD_OutstandingLC - ROUND(SUBFYL.LC_Net * SUBFYL.Com_Rate / 100, LI_LCDec). 
                         IF LL_PrintDetails THEN DO:
                            ASSIGN LI_PinCount = LI_PinCount + 1
                                   LD_OSPrint  = (IF LL_BankFormat THEN LD_OSNow ELSE LD_Outstanding)
                                   LC_POLDESC  = UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No,">>>>>>>>9"))
                                   LC_CUR      = CURRENCY.CUR_SHORT.
                                 
                            DISPLAY STREAM R-STREAM
                              UNPAID.PIN           COLUMN-LABEL "Payer"    FORMAT ">>>>>>>9"
                                                   WHEN FIRST-OF(UNPAID.PIN) OR LL_NewPage OR LL_NewStatus 
                              SUBFYL.PIN           COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
                                                   WHEN UNPAID.PIN <> SUBFYL.PIN AND NOT LL_LAST
                              UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X" WHEN UNPAID.Prm_Status <> "U" AND NOT LL_LAST
                              LC_PolDesc           COLUMN-LABEL "Policy No" FORMAT "X(13)"
                              SUBFYL.Endors_No     COLUMN-LABEL "Endors #" FORMAT ">>>>>>>>"  WHEN NOT LL_LAST
                              UNPAID.TotalFC       COLUMN-LABEL "Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN NOT LL_LAST
                              LC_CUR               COLUMN-LABEL "C/Y" FORMAT "X(4)"
                              LD_PaidAmt           COLUMN-LABEL "Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_PaidAmt <> 0 AND NOT LL_LAST
                              LD_Discount          COLUMN-LABEL "Discount in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN LD_Discount <> 0 AND NOT LL_LAST
                           /* LD_Outstanding       COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" */
                           /* LD_OSNow             COLUMN-LABEL "O/S Amount Today" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_OSNow <> 0 */
                              LD_OSPrint           COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_OSPrint <> 0
                              UNPAID.DueDate       COLUMN-LABEL "Due Date" FORMAT "99/99/9999" WHEN NOT LL_LAST
                              LI_Days              COLUMN-LABEL "Late" FORMAT ">>>>" WHEN NOT LL_LAST
                              UNPAID.AGT_code      COLUMN-LABEL "Agt." FORMAT "X(5)" WHEN NOT LL_LAST
                              LC_Payer             COLUMN-LABEL "Payer Name" FORMAT "X(55)"
                                                   WHEN FIRST-OF(UNPAID.PIN) OR LL_NewPage OR LL_NewStatus 
                               WITH FRAME REPORT-1 DOWN WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
                            FIND T-OUT WHERE T-OUT.CUR_CODE = CURRENCY.Cur_Code NO-ERROR.
                            IF AVAILABLE T-OUT THEN ASSIGN T-OUT.LD_OSPrm = T-OUT.LD_OSPrm + LD_OSPrint.   
                         END.
                         RUN UpdateTotals.
                         LL_NewStatus = no.
                      END.
                      IF (LAST-OF(UNPAID.PIN) AND
                          LI_PinCount > 1) THEN DO:
                         IF LL_PrintDetails THEN DO:
                            ASSIGN LL_LAST    = TRUE
                                   LC_POLDESC = "*** Sub Total".
                            DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.       
                            FOR EACH T-OUT WHERE T-OUT.LD_OSPrm <> 0:
                               ASSIGN LD_OSPrint = T-OUT.LD_OSPrm
                                      LC_CUR     = T-OUT.CUR_SHORT.
                               DISPLAY STREAM R-STREAM
                                  UNPAID.PIN           COLUMN-LABEL "Payer"    FORMAT ">>>>>>>9"
                                                       WHEN FIRST-OF(UNPAID.PIN) OR LL_NewPage OR LL_NewStatus
                                  SUBFYL.PIN           COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
                                                       WHEN UNPAID.PIN <> SUBFYL.PIN AND NOT LL_LAST
                                  UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X" WHEN UNPAID.Prm_Status <> "U" AND NOT LL_LAST
                                  LC_PolDesc           COLUMN-LABEL "Policy No" FORMAT "X(13)"
                                  SUBFYL.Endors_No     COLUMN-LABEL "Endors #" FORMAT ">>>>>>>>"  WHEN NOT LL_LAST
                                  UNPAID.TotalFC       COLUMN-LABEL "Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN NOT LL_LAST
                                  LC_CUR               COLUMN-LABEL "C/Y" FORMAT "X(4)"
                                  LD_PaidAmt           COLUMN-LABEL "Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_PaidAmt <> 0 AND NOT LL_LAST
                                  LD_Discount          COLUMN-LABEL "Discount in C/Y" FORMAT "->>>,>>>,>>9.99<" WHEN LD_Discount <> 0 AND NOT LL_LAST
                               /* LD_Outstanding       COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" */
                               /* LD_OSNow             COLUMN-LABEL "O/S Amount Today" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_OSNow <> 0 */
                                  LD_OSPrint           COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<" WHEN LD_OSPrint <> 0
                                  UNPAID.DueDate       COLUMN-LABEL "Due Date" FORMAT "99/99/9999" WHEN NOT LL_LAST
                                  LI_Days              COLUMN-LABEL "Late" FORMAT ">>>>" WHEN NOT LL_LAST
                                  UNPAID.AGT_code      COLUMN-LABEL "Agt." FORMAT "X(5)" WHEN NOT LL_LAST
                                  LC_Payer             COLUMN-LABEL "Payer Name" FORMAT "X(45)"
                                                       WHEN FIRST-OF(UNPAID.PIN) OR LL_NewPage OR LL_NewStatus 
                                  WITH FRAME REPORT-1 DOWN WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
                                 DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
/*                               DISPLAY STREAM R-STREAM "*** SUB TOTAL " + T-OUT.CUR_SHORT + STRING(,">>>,>>>,>>>,>>9.99<") at 90 FORMAT "x(40)"
 *                                        WITH FRAME REPORT-X DOWN WIDTH {&PAGE_WIDTH} NO-BOX NO-LABEL STREAM-IO.*/
                               ASSIGN T-OUT.LD_OSPrm = 0.        
                            END.       
                            ASSIGN LL_LAST = FALSE.
                            DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
                         END.
                      END.
                      IF LAST-OF(UNPAID.CollectorCode) THEN DO:
                         ASSIGN LI_PinCount = 0
                                LL_NewPage  = yes.
                            FOR EACH T-OUT WHERE T-OUT.LD_OSPrm <> 0:
                                   ASSIGN T-OUT.LD_OSPrm = 0.
                            end.
                      END.
                      
                 END.
            END.
       END.
       IF LAST-OF(T-COLL.Col_Code) THEN DO:
          IF LI_NbrRec > 0 THEN DO:
             ASSIGN LI_ADNbrRec = LI_ADNbrRec + LI_NbrRec.
             RUN PrintAgentSum.
          END.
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
ELSE DO:
   LL_AllPrinted = LL_PrintAll.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportSub MAIN-FRAME 
PROCEDURE ReportSub :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetToZero MAIN-FRAME 
PROCEDURE ResetToZero :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T-AGTUNP:
    DELETE T-AGTUNP.
END.

FOR EACH T-AGING:
    DELETE T-AGING.
END.
FOR EACH T-OUT:
    DELETE T-OUT.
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
DEF VAR LD_DiscountLC   AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND T-AGTUNP WHERE T-AGTUNP.Agt_Code = UNPAID.Collector
                   AND T-AGTUNP.Product  = UNPAID.Product
                   AND T-AGTUNP.Cur_Code = UNPAID.Cur_Code 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-AGTUNP THEN DO:
      CREATE T-AGTUNP.
      ASSIGN T-AGTUNP.Agt_Code = UNPAID.Collector
             T-AGTUNP.Product  = UNPAID.Product
             T-AGTUNP.Cur_Code = UNPAID.Cur_Code
             T-AGTUNP.Agt_Type = ""
             T-AGTUNP.Bordereau_Agt = ""
             T-AGTUNP.Agt_Area = "".
   END.
   ASSIGN LD_DiscountLC = 0
          LI_Days = LD_Today - UNPAID.DueDate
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
   
   ASSIGN T-AGTUNP.TotalFC     =  T-AGTUNP.TotalFC     + UNPAID.TotalFC
          T-AGTUNP.TotalLC     =  T-AGTUNP.TotalLC     + UNPAID.TotalLC 
          T-AGTUNP.UnclearedFC =  T-AGTUNP.UnclearedFC + LD_UnclFC
          T-AGTUNP.UnclearedLC =  T-AGTUNP.UnclearedLC + LD_UnclLC
          T-AGTUNP.PaidFC      =  T-AGTUNP.PaidFC      + LD_PaidFC
          T-AGTUNP.PaidLC      =  T-AGTUNP.PaidLC      + LD_PaidLC
          T-AGTUNP.Discount    =  T-AGTUNP.Discount    + LD_Discount
          T-AGTUNP.DiscountLC  =  T-AGTUNP.DiscountLC  + LD_DiscountLC
          T-AGTUNP.Commission  =  T-AGTUNP.Commission  + 
                                  ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100, LI_CurDec) 
          T-AGTUNP.CommissionLC = T-AGTUNP.CommissionLC  + 
                                  ROUND(SUBFYL.LC_Net * SUBFYL.Com_Rate / 100, LI_LCDec).

   FIND T-AGING WHERE T-AGING.Agt_Code = UNPAID.Collector
                  AND T-AGING.Product  = UNPAID.Product
                  AND T-AGING.Cur_Code = UNPAID.Cur_Code 
                  AND T-AGING.Age = LI_Age
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-AGING THEN DO:
      CREATE T-AGING.
      ASSIGN T-AGING.Agt_Code = UNPAID.Collector
             T-AGING.Product  = UNPAID.Product
             T-AGING.Cur_Code = UNPAID.Cur_Code
             T-AGING.Age      = LI_age.
   END.
   ASSIGN T-AGING.TotalFC     =  T-AGING.TotalFC     + UNPAID.TotalFC
          T-AGING.TotalLC     =  T-AGING.TotalLC     + UNPAID.TotalLC 
          T-AGING.UnclearedFC =  T-AGING.UnclearedFC + LD_UnclFC
          T-AGING.UnclearedLC =  T-AGING.UnclearedLC + LD_UnclLC
          T-AGING.PaidFC      =  T-AGING.PaidFC      + LD_PaidFC
          T-AGING.PaidLC      =  T-AGING.PaidLC      + LD_PaidLC
          T-AGING.Discount    =  T-AGING.Discount    + LD_Discount
          T-AGING.DiscountLC  =  T-AGING.DiscountLC  + LD_DiscountLC
          T-AGING.Commission  =  T-AGING.Commission  + 
                                  ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100, LI_CurDec) 
          T-AGING.CommissionLC = T-AGING.CommissionLC  + 
                                  ROUND(SUBFYL.LC_Net * SUBFYL.Com_Rate / 100, LI_LCDec).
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
   ASSIGN LL_PrintAll LL_PrintDetails LL_LessCom
          LD_Today    LC_Aging
          LC_SubTitle = (IF LL_PrintAll THEN "" ELSE "(" + T-COLL.COL_Code + " ONLY)").

   IF LD_Today < LD_Started THEN DO:
      MESSAGE "Date is prior to IMS.2 Starting Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   IF LD_Today > TODAY THEN DO:
      MESSAGE "Date is yet to Come!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   LC_RepTime = (IF LD_Today = TODAY 
                    THEN "Time:  " + STRING(TIME, "HH:MM:SS") ELSE "").

   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromAD = ""
             LC_ToAD   = "____"
             LC_ACDesc = "All Collectors Bordereaux".
   END.
   ELSE DO:
      ASSIGN LC_FromAD = LC_AD
             LC_ToAD   = LC_AD.
   END.

   LL_Work = no.
   MESSAGE "Sure you want to Print" LC_Title SKIP(1)
           "For:" LC_ACDesc 
           String(LL_PrintDetails,"With/Without") "Details" SKIP
           String(LL_LessCom,"(LESS PAYABLE COMMISSIONS)/") SKIP
           "As At:" STRING(LD_Today,"99/99/9999") SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

