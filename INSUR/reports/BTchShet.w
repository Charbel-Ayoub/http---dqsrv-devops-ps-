&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE CODES.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\BTchShet.w
  Description: Technical Sheets Batch Printing
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}
/* ***************************  Definitions  ************************** */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */
DEF VAR LC_Program          AS CHAR NO-UNDO.
DEF VAR LC_FileName         AS CHAR NO-UNDO.
DEF VAR LC_FromProduct      AS CHAR NO-UNDO.
DEF VAR LC_ToProduct        AS CHAR NO-UNDO.
DEF VAR LI_FromUser         AS INT  NO-UNDO.
DEF VAR LI_ToUser           AS INT  NO-UNDO.
DEF VAR LC_FromStatus       AS CHAR NO-UNDO.
DEF VAR LC_ToStatus         AS CHAR NO-UNDO.
DEF VAR LL_Work             AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.
DEF VAR LD_Date             AS DATE NO-UNDO.
DEF VAR LC_ProdList         AS CHAR NO-UNDO.
DEF VAR i                   AS INT  NO-UNDO.
DEF VAR LC_Product          AS CHAR NO-UNDO.
DEF VAR LC_ListHdr          AS CHAR NO-UNDO.
DEF VAR LL_Proposals        AS LOG  NO-UNDO.
DEF VAR LC_Statuses         AS CHAR NO-UNDO.
DEF VAR LC_SCodes           AS CHAR NO-UNDO.
DEF VAR LC_PrpDesc          AS CHAR NO-UNDO.
DEF VAR LC_PolDesc          AS CHAR NO-UNDO.
DEF VAR LC_ListSubHdr       AS CHAR NO-UNDO.
DEF VAR LC_OrderKey         AS CHAR NO-UNDO.
DEF VAR LC_ColCode          AS CHAR NO-UNDO.
DEF VAR LC_Payer            AS CHAR NO-UNDO.
DEF VAR LI_Payer            AS INT  NO-UNDO.
DEF VAR LC_UnitsCodes       AS CHAR NO-UNDO.
DEF VAR LC_Unit             AS CHAR NO-UNDO.
DEF VAR LC_Branch           AS CHAR NO-UNDO.
DEF VAR LC_AccDest          AS CHAR NO-UNDO.
DEF VAR LL_Skip             AS LOG  NO-UNDO.
DEF VAR LC_String1          AS CHAR NO-UNDO.
DEF VAR LC_String2          AS CHAR NO-UNDO.
DEF VAR LC_String3          AS CHAR NO-UNDO.
DEF VAR LC_Query            AS CHAR NO-UNDO.
DEF VAR LL_Medical          AS LOG  NO-UNDO.
DEF VAR LC_DocType          AS CHAR NO-UNDO.
DEF VAR LL_Stopped          AS LOG  NO-UNDO.

DEF STREAM R-STREAM.
{insur\reports\PolSerNo.i "NEW"}

/*** REPORTS VARIABLES ***/
DEF VAR LC_UW           AS CHAR   NO-UNDO.
DEF VAR LC_UWReq        AS CHAR   NO-UNDO.
DEF VAR LI_Days         AS INT    NO-UNDO.
DEF VAR LL_Acc          AS LOG    NO-UNDO.
DEF VAR LL_NewPage      AS LOG    NO-UNDO.
DEF VAR LI_NbrPrinted   AS INT    NO-UNDO.
DEF VAR LC_Endors       AS CHAR   NO-UNDO.
DEF VAR LC_Status       AS CHAR   NO-UNDO.
DEF VAR LD_StatusDate   AS Date   NO-UNDO.
DEF VAR LI_NProd        AS INT    NO-UNDO.
DEF VAR LC_Entity       AS CHAR   NO-UNDO.
DEF VAR LC_SetSrc       AS CHAR   NO-UNDO. /* Set Source: (P)OLCOM or (S)UBFYL */
DEF VAR LR_Recid        AS RECID  NO-UNDO.
DEF VAR LR_POLRecid     AS RECID  NO-UNDO.
DEF VAR LR_SUBRecid     AS RECID  NO-UNDO.
DEF VAR LI_NbrSelected  AS INT    NO-UNDO.
DEF VAR LC_InsName      AS CHAR   NO-UNDO.

DEF VAR dNet        AS DEC   NO-UNDO.
DEF VAR dChrg       AS DEC   NO-UNDO.
DEF VAR dCost       AS DEC   NO-UNDO.
DEF VAR dFixd       AS DEC   NO-UNDO.
DEF VAR dStmp       AS DEC   NO-UNDO.
DEF VAR dTax        AS DEC   NO-UNDO.
DEF VAR dTot        AS DEC   NO-UNDO.

DEF VAR LD_Unpaid       AS DEC    NO-UNDO.
DEF VAR LD_LossRatio    AS DEC    NO-UNDO.
DEF VAR LC_PolicyName   AS CHAR   NO-UNDO.
DEF VAR LL_Running      AS LOG    NO-UNDO.

/*** REPORTS FORMS ***/

   FORM HEADER
        CAPS(GC_CoName)           AT 1    FORMAT "X(45)"
          "Date:"                 AT 132
          TODAY                   TO 147     FORMAT "99/99/9999" SKIP
        LC_ListHdr    AT 52 FORMAT "X(65)"
          "User:"                 AT 132
          TRIM(STRING(GI_UserNo)) FORMAT "X(6)"
        LC_ListSubHdr AT 1  FORMAT "X(110)"
          "Page:"                 AT 132
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 11 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.Product AT 11 COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        LC_Endors            COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        POLCOM.Agt_Code      COLUMN-LABEL "AGNT"
        LL_Acc               COLUMN-LABEL "SRC" FORMAT "ACC/"
        POLCOM.Total_Premium COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>9.99<"  
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Fac_Share     COLUMN-LABEL "FAC. %"     FORMAT ">>9.99"
        LC_UW                COLUMN-LABEL "UNDRWRTR" FORMAT "X(8)"
        LC_Status            COLUMN-LABEL "S" FORMAT "X(1)"
        LD_StatusDate        COLUMN-LABEL "T A T U S" FORMAT "99/99/99"   
        LI_Days              COLUMN-LABEL "#Days"     FORMAT ">>>>>"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"     FORMAT "X(5)"
        POLCOM.PIN           COLUMN-LABEL "P/Holder"  FORMAT ">>>>>>9"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(30)"  
        LC_InsName           COLUMN-LABEL "INSURED" FORMAT "X(24)"  
   WITH FRAME REP-PolicyNo  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.PIN     AT 11 COLUMN-LABEL "P/Holder"  FORMAT ">>>>>>9"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        LC_Endors            COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        POLCOM.Agt_Code      COLUMN-LABEL "AGNT"
        LL_Acc               COLUMN-LABEL "SRC" FORMAT "ACC/"
        POLCOM.Total_Premium COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Fac_Share     COLUMN-LABEL "FAC. %"     FORMAT ">>9.99"
        LC_UW                COLUMN-LABEL "UNDRWRTR" FORMAT "X(8)"
        LC_Status            COLUMN-LABEL "S" FORMAT "X(1)"
        LD_StatusDate        COLUMN-LABEL "T A T U S" FORMAT "99/99/9999"
        LI_Days              COLUMN-LABEL "#Days"     FORMAT ">>>>>"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"     FORMAT "X(5)"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(48)"
   WITH FRAME REP-PHolder   DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.Agt_Code AT 11 COLUMN-LABEL "AGNT"
        POLCOM.PIN           COLUMN-LABEL "P/Holder"  FORMAT ">>>>>>9"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        LC_Endors            COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        LL_Acc               COLUMN-LABEL "SRC" FORMAT "ACC/"
        POLCOM.Total_Premium COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Fac_Share     COLUMN-LABEL "FAC. %"     FORMAT ">>9.99"
        LC_UW                COLUMN-LABEL "UNDRWRTR" FORMAT "X(8)"
        LC_Status            COLUMN-LABEL "S" FORMAT "X(1)"
        LD_StatusDate        COLUMN-LABEL "T A T U S" FORMAT "99/99/99"
        LI_Days              COLUMN-LABEL "#Days"     FORMAT ">>>>>"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"     FORMAT "X(5)"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(30)"
        LC_InsName           COLUMN-LABEL "INSURED" FORMAT "X(24)"  
   WITH FRAME REP-PAgtPHldr DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.Agt_Code AT 11 COLUMN-LABEL "AGNT"
        POLCOM.PIN           COLUMN-LABEL "P/Holder"  FORMAT ">>>>>>9"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        POLCOM.Total_Premium COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Inception     COLUMN-LABEL "Inception" FORMAT "99/99/99"
        POLCOM.Expiry        COLUMN-LABEL "Expiry"    FORMAT "99/99/99"
        POLCOM.Pay_Frq       COLUMN-LABEL "F"         FORMAT "X"
        LD_LossRatio         COLUMN-LABEL "L/Ratio"   FORMAT ">>9.99%"
        LD_Unpaid            COLUMN-LABEL "Unpaid"    FORMAT ">>>,>>>,>>9.99<"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"     FORMAT "X(5)"
        LC_PolicyName        COLUMN-LABEL "POLICY HOLDER" FORMAT "X(30)"
        LC_InsName           COLUMN-LABEL "INSURED" FORMAT "X(20)" 
   WITH FRAME REP-RenewList DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_ColCode     AT 11 COLUMN-LABEL "Colct"     FORMAT "X(5)"
        LI_Payer             COLUMN-LABEL "Payer"  FORMAT ">>>>>>9"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        LC_Endors            COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        POLCOM.Agt_Code      COLUMN-LABEL "AGNT"
        LL_Acc               COLUMN-LABEL "SRC" FORMAT "ACC/"
        POLCOM.Total_Premium COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Fac_Share     COLUMN-LABEL "FAC. %"     FORMAT ">>9.99"
        LC_UW                COLUMN-LABEL "UNDRWRTR" FORMAT "X(8)"
        LC_Status            COLUMN-LABEL "S" FORMAT "X(1)"
        LD_StatusDate        COLUMN-LABEL "T A T U S" FORMAT "99/99/9999"
        LI_Days              COLUMN-LABEL "#Days"     FORMAT ">>>>>"
        LC_Payer             COLUMN-LABEL "PAYER NAME" FORMAT "X(48)"
   WITH FRAME REP-Collector  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM 
        POLCOM.Product AT 11 COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        LC_Endors            COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"         FORMAT "XXXX"
        dNet                 COLUMN-LABEL "Net Premium" FORMAT "->>>,>>>,>>9.99<"
        dChrg                COLUMN-LABEL "Charges" FORMAT "->>>,>>>,>>9.99<"
        dCost                COLUMN-LABEL "Cost"    FORMAT "->>,>>9.99<"
        dFixd                COLUMN-LABEL "Fixed"   FORMAT "->,>>9.99<"
        dStmp            COLUMN-LABEL "Stamps"    FORMAT "->,>>>,>>9.99<"
        dTax             COLUMN-LABEL "Tax"       FORMAT "->,>>>,>>9.99<"
        dTot             COLUMN-LABEL "Total"  FORMAT "->>>,>>>,>>9.99<"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(23)"
   WITH FRAME REP-Premiums DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ACC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCDEST BRANCH PRODUCT T-POLSERNO POLCOM ~
CURRENCY T-SELECTED SUBFYL UNITS

/* Definitions for BROWSE ACC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ACC-BRW ACCDEST.Acc_Dest 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ACC-BRW 
&Scoped-define QUERY-STRING-ACC-BRW FOR EACH ACCDEST NO-LOCK
&Scoped-define OPEN-QUERY-ACC-BRW OPEN QUERY ACC-BRW FOR EACH ACCDEST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ACC-BRW ACCDEST
&Scoped-define FIRST-TABLE-IN-QUERY-ACC-BRW ACCDEST


/* Definitions for BROWSE BRANCH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BRANCH-BRW BRANCH.Br_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRANCH-BRW 
&Scoped-define QUERY-STRING-BRANCH-BRW FOR EACH BRANCH NO-LOCK
&Scoped-define OPEN-QUERY-BRANCH-BRW OPEN QUERY BRANCH-BRW FOR EACH BRANCH NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRANCH-BRW BRANCH
&Scoped-define FIRST-TABLE-IN-QUERY-BRANCH-BRW BRANCH


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.Group_Pol = FALSE ~
AND (PRODUCT.Issue_Unit = GC_UserDept ~
 OR CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)) NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.Group_Pol = FALSE ~
AND (PRODUCT.Issue_Unit = GC_UserDept ~
 OR CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for BROWSE POLSET-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-POLSET-BRW POLCOM.Product + "/" + Trim(string(POLCOM.Policy_No)) T-POLSERNO.ToPrint POLCOM.PolicyName POLCOM.Issued POLCOM.Inception POLCOM.Expiry POLCOM.Total_Premium CURRENCY.Cur_Short   
&Scoped-define ENABLED-FIELDS-IN-QUERY-POLSET-BRW   
&Scoped-define SELF-NAME POLSET-BRW
&Scoped-define QUERY-STRING-POLSET-BRW FOR EACH T-POLSERNO NO-LOCK, ~
             EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK, ~
             EACH CURRENCY OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-POLSET-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-POLSERNO NO-LOCK, ~
             EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK, ~
             EACH CURRENCY OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-POLSET-BRW T-POLSERNO POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-POLSET-BRW T-POLSERNO
&Scoped-define SECOND-TABLE-IN-QUERY-POLSET-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-POLSET-BRW CURRENCY


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-SELECTED.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define QUERY-STRING-SEL-BRW FOR EACH T-SELECTED NO-LOCK
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for BROWSE SUBSET-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-SUBSET-BRW POLCOM.Product + "/" + Trim(string(POLCOM.Policy_No)) SUBFYL.Endors_No T-POLSERNO.ToPrint POLCOM.PolicyName SUBFYL.Issued SUBFYL.Inception SUBFYL.Expiry SUBFYL.FC_Total CURRENCY.Cur_Short   
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUBSET-BRW   
&Scoped-define SELF-NAME SUBSET-BRW
&Scoped-define QUERY-STRING-SUBSET-BRW FOR EACH T-POLSERNO NO-LOCK, ~
             EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-SUBSERNO.SubSerNo NO-LOCK, ~
             EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK, ~
             EACH CURRENCY OF SUBFYL NO-LOCK
&Scoped-define OPEN-QUERY-SUBSET-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-POLSERNO NO-LOCK, ~
             EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-SUBSERNO.SubSerNo NO-LOCK, ~
             EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK, ~
             EACH CURRENCY OF SUBFYL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SUBSET-BRW T-POLSERNO SUBFYL POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-SUBSET-BRW T-POLSERNO
&Scoped-define SECOND-TABLE-IN-QUERY-SUBSET-BRW SUBFYL
&Scoped-define THIRD-TABLE-IN-QUERY-SUBSET-BRW POLCOM
&Scoped-define FOURTH-TABLE-IN-QUERY-SUBSET-BRW CURRENCY


/* Definitions for BROWSE UNITS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-UNITS-BRW UNITS.Unit_ID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNITS-BRW 
&Scoped-define QUERY-STRING-UNITS-BRW FOR EACH UNITS ~
      WHERE LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0 NO-LOCK
&Scoped-define OPEN-QUERY-UNITS-BRW OPEN QUERY UNITS-BRW FOR EACH UNITS ~
      WHERE LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNITS-BRW UNITS
&Scoped-define FIRST-TABLE-IN-QUERY-UNITS-BRW UNITS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-ACC-BRW}~
    ~{&OPEN-QUERY-BRANCH-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}~
    ~{&OPEN-QUERY-UNITS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW LC_PropType LC_Type SEL-BRW ~
LC_RecType LC_Select LC_PropStatus LC_Order LI_PageSize LL_SkipPage ~
Bn_Select LL_Agent LL_User Btn_LoadSet Btn_Help Btn_Close 
&Scoped-Define DISPLAYED-OBJECTS LC_PropType LC_Type LC_RecType LC_Select ~
LC_PropStatus LC_Order LI_PageSize LL_SkipPage LC_Desc LC_Agent LC_AgtDes ~
LL_Agent LI_User LC_UserDesc LL_User 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_RecType LC_PropStatus 
&Scoped-define List-6 Btn_LoadSet Btn_SaveSet Btn_Help Btn_Close 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CurrentMonth 
     LABEL "Current Month" 
     SIZE 18 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Export 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Export" 
     SIZE 7.2 BY 1.62 TOOLTIP "Export to Excel".

DEFINE BUTTON Bn_PrevMonth 
     LABEL "Previous Month" 
     SIZE 18 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Select 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Select" 
     SIZE 7.2 BY 1.62 TOOLTIP "Run Query".

DEFINE BUTTON Bn_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Process".

DEFINE BUTTON Bn_Today 
     LABEL "Today" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Flip 
     IMAGE-UP FILE "icons\switch_u":U
     IMAGE-DOWN FILE "icons\switch_d":U
     IMAGE-INSENSITIVE FILE "icons\switch_h":U
     LABEL "Flip" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print / Don't Print"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 .

DEFINE BUTTON Btn_LoadSet 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "Load Query" 
     SIZE 5.6 BY 1.24 TOOLTIP "Load Query"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Generate Listing"
     BGCOLOR 8 .

DEFINE BUTTON Btn_SaveSet 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Query"
     BGCOLOR 8 .

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_SelectAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtDes AS CHARACTER FORMAT "X(256)":U INITIAL "All Agents" 
     VIEW-AS FILL-IN 
     SIZE 53 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Issuing Unit" 
     VIEW-AS FILL-IN 
     SIZE 47.6 BY 1
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_QueryName AS CHARACTER FORMAT "X(10)":U 
     LABEL "Query Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_UserDesc AS CHARACTER FORMAT "X(256)":U INITIAL "All Users" 
     VIEW-AS FILL-IN 
     SIZE 53 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Between" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "and" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Nbr AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "#Proposals" 
     VIEW-AS FILL-IN 
     SIZE 8.8 BY 1 TOOLTIP "#Records in Set"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_User AS INTEGER FORMAT ">>>>>>":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Order AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy no", "1",
"PolicyHolder", "2",
"Agent/PolicyHolder", "3",
"Collector/Payer", "4"
     SIZE 22.4 BY 3.05 TOOLTIP "Printing Order"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolSCod AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "were &Issued/Amended", "1",
"were &Cancelled", "2",
"&were Expired", "4",
"will E&xpire", "3"
     SIZE 26 BY 3.95 TOOLTIP "What Kind of Report you want?"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PropStatus AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "with Data &Error", "0",
"Missing &U/Documents", "2",
"&Needing Risk Evaluation", "3",
"on &2nd U/writer's Desk", "4",
"&Waiting for R/I Process", "5",
"on &3rd U/writer's Desk", "6",
"Ready to Issue", "9",
"All but Ready to Issue", "B",
"All Proposals", "A"
     SIZE 28.2 BY 7.48 TOOLTIP "Select Proposals Status to Print"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PropType AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Proposals", "A",
"New Business", "N",
"Amendments", "E",
"Renewals", "R"
     SIZE 18.4 BY 3 TOOLTIP "Select Type of Proposals"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RecType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Proposals", "0",
"P&olicies", "1"
     SIZE 17 BY 1.91 TOOLTIP "Print"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&All Policies", "1",
"Accepted &Bus. Only", "2",
"&Direct Bus. Only", "4",
"w/&Facultative R/I", "3"
     SIZE 23.4 BY 2.86 TOOLTIP "Select an Option"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Select AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Products", "P",
"/Branch", "B",
"/Acc.Dest.", "A",
"/Iss. Unit", "U"
     SIZE 15 BY 3.33 TOOLTIP "View Products by"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Listing", "1",
"&Technical Sheets", "2",
"Due From", "3",
"ID Cards", "4",
"Send to Print Queue", "5",
"Premiums", "6"
     SIZE 23.6 BY 4.76 TOOLTIP "Select what to Print"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PageSize AS INTEGER INITIAL 70 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Lazer", 70,
"LineFlow", 85
     SIZE 12.8 BY 1.57 TOOLTIP "Select Paper"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.2 BY 14.29.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.8 BY 11.76.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 5.91.

DEFINE RECTANGLE RECT-76
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 3.62.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.4 BY 3.05.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.4 BY 1.91.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 9.2 BY 3.91.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL no 
     LABEL "One Agent:" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Select One Agent Only?"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SkipPage AS LOGICAL INITIAL no 
     LABEL "S&kip Page" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 TOOLTIP "Skip Page /Product?"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_User AS LOGICAL INITIAL no 
     LABEL "One   User:" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Select One User Only?"
     FGCOLOR 0 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ACC-BRW FOR 
      ACCDEST SCROLLING.

DEFINE QUERY BRANCH-BRW FOR 
      BRANCH SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY POLSET-BRW FOR 
      T-POLSERNO, 
      POLCOM, 
      CURRENCY SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.

DEFINE QUERY SUBSET-BRW FOR 
      T-POLSERNO, 
      SUBFYL, 
      POLCOM, 
      CURRENCY SCROLLING.

DEFINE QUERY UNITS-BRW FOR 
      UNITS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ACC-BRW MAIN-FRAME _STRUCTURED
  QUERY ACC-BRW DISPLAY
      ACCDEST.Acc_Dest COLUMN-LABEL "A/c Dest" FORMAT "99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "A/c Destinations".

DEFINE BROWSE BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRANCH-BRW MAIN-FRAME _STRUCTURED
  QUERY BRANCH-BRW DISPLAY
      BRANCH.Br_Code COLUMN-LABEL "Brch.Cod" FORMAT "X":U LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 4 FONT 4 TOOLTIP "Insurance Branches".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      PRODUCT.Product FORMAT "X(3)":U COLUMN-FONT 4
      PRODUCT.Prod_Desc FORMAT "X(35)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 45.4 BY 9.86
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "All Insurance Products".

DEFINE BROWSE POLSET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS POLSET-BRW MAIN-FRAME _FREEFORM
  QUERY POLSET-BRW NO-LOCK DISPLAY
      POLCOM.Product +  "/" + Trim(string(POLCOM.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(15)"
      T-POLSERNO.ToPrint  COLUMN-LABEL "Prn" FORMAT "/no"  COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(51)" COLUMN-FONT 4
      POLCOM.Issued COLUMN-LABEL "Issued on"
      POLCOM.Inception COLUMN-LABEL "  Inception"
      POLCOM.Expiry COLUMN-LABEL "Expiry   on"
      POLCOM.Total_Premium COLUMN-LABEL "Total Premium"
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 137.6 BY 7.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Query Result Set".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW MAIN-FRAME _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-SELECTED.Code COLUMN-LABEL " Print" FORMAT "X(5)":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 9.6 BY 9.86
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".

DEFINE BROWSE SUBSET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUBSET-BRW MAIN-FRAME _FREEFORM
  QUERY SUBSET-BRW NO-LOCK DISPLAY
      POLCOM.Product +  "/" + Trim(string(POLCOM.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(15)"
      SUBFYL.Endors_No COLUMN-LABEL "Endors #" FORMAT ">>>>>>>>"
      T-POLSERNO.ToPrint  COLUMN-LABEL "Prn" FORMAT "/no"  COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(38)" COLUMN-FONT 4
      SUBFYL.Issued COLUMN-LABEL "Issued on"
      SUBFYL.Inception COLUMN-LABEL "  Inception"
      SUBFYL.Expiry COLUMN-LABEL "Expiry   on"
      SUBFYL.FC_Total COLUMN-LABEL "Total Premium"
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 137.6 BY 7.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Query Result Set".

DEFINE BROWSE UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNITS-BRW MAIN-FRAME _STRUCTURED
  QUERY UNITS-BRW NO-LOCK DISPLAY
      UNITS.Unit_ID COLUMN-LABEL "Issu. Unit" FORMAT "XX":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 7.38
         BGCOLOR 15 FGCOLOR 3 FONT 4 TOOLTIP "Issuing Units".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 2.1 COL 17.6
     LC_PropType AT ROW 11.67 COL 90.2 NO-LABEL
     Bn_Stop AT ROW 15.91 COL 81.8
     Bn_Export AT ROW 15.91 COL 81.8
     ACC-BRW AT ROW 5.67 COL 3.8
     BRANCH-BRW AT ROW 5.67 COL 3.8
     LC_Type AT ROW 2 COL 114.6 NO-LABEL
     UNITS-BRW AT ROW 5.67 COL 3.8
     B_SelectAll AT ROW 3.67 COL 64
     B_SelectOne AT ROW 5.1 COL 64
     B_DeSelectOne AT ROW 8.24 COL 64
     B_DeSelectAll AT ROW 9.62 COL 64
     SEL-BRW AT ROW 2.1 COL 70
     LC_RecType AT ROW 2.1 COL 81.6 NO-LABEL
     LC_Select AT ROW 2.1 COL 2.4 NO-LABEL
     LC_PropStatus AT ROW 4.05 COL 85 NO-LABEL
     LC_PolSCod AT ROW 4.05 COL 85 NO-LABEL
     LC_Scope AT ROW 7.91 COL 88.6 NO-LABEL
     LC_Order AT ROW 7.67 COL 114.6 NO-LABEL
     Bn_PrevMonth AT ROW 11.19 COL 81.8
     Bn_CurrentMonth AT ROW 11.19 COL 100.4
     Bn_Today AT ROW 11.19 COL 119
     LD_FromDate AT ROW 12.43 COL 97.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 13.52 COL 97.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_PageSize AT ROW 13.19 COL 114.6 NO-LABEL
     LL_SkipPage AT ROW 14.81 COL 118.4
     Bn_Select AT ROW 13.95 COL 81.8
     LC_Desc AT ROW 12.1 COL 30.2 COLON-ALIGNED
     LC_Agent AT ROW 13.52 COL 15.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_AgtDes AT ROW 13.52 COL 25.4 COLON-ALIGNED NO-LABEL
     LL_Agent AT ROW 13.57 COL 2.2
     LI_User AT ROW 14.57 COL 15.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_UserDesc AT ROW 14.57 COL 25.4 COLON-ALIGNED NO-LABEL
     LL_User AT ROW 14.67 COL 2.2
     Btn_LoadSet AT ROW 16.05 COL 2.2
     Btn_SaveSet AT ROW 16.05 COL 8.2
     Btn_Flip AT ROW 16.05 COL 114
     Btn_Print AT ROW 16.05 COL 119.8
     Btn_Help AT ROW 16.05 COL 126
     Btn_Close AT ROW 16.05 COL 132
     LC_QueryName AT ROW 16.19 COL 27.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Nbr AT ROW 16.19 COL 102.6 COLON-ALIGNED
     POLSET-BRW AT ROW 17.71 COL 1.6
     SUBSET-BRW AT ROW 17.71 COL 1.6
     RECT-1 AT ROW 1.52 COL 80.8
     RECT-74 AT ROW 1.52 COL 1.6
     RECT-75 AT ROW 1.52 COL 113.6
     RECT-76 AT ROW 7.33 COL 113.6
     RECT-77 AT ROW 12.76 COL 113.6
     RECT-78 AT ROW 15.71 COL 1.6
     RECT-79 AT ROW 13.71 COL 80.8
     " View" VIEW-AS TEXT
          SIZE 6.2 BY .67 AT ROW 1.24 COL 2.6
          FONT 4
     " Insurance Products" VIEW-AS TEXT
          SIZE 20.8 BY .67 AT ROW 1.24 COL 17
          FONT 4
     " Options" VIEW-AS TEXT
          SIZE 8.6 BY .67 AT ROW 1.24 COL 82.2
          FONT 4
     " Print" VIEW-AS TEXT
          SIZE 5.6 BY .67 AT ROW 1.24 COL 114.6
          FONT 4
     " Order by" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 7 COL 114.6
          FONT 4
     " Paper" VIEW-AS TEXT
          SIZE 7.2 BY .67 AT ROW 12.43 COL 114.6
          FONT 4
     SPACE(18.39) SKIP(11.89)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Insurance Portfolio Batch Printing...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: T-SELECTED T "?" NO-UNDO ims CODES
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* BROWSE-TAB ACC-BRW Bn_Export MAIN-FRAME */
/* BROWSE-TAB BRANCH-BRW ACC-BRW MAIN-FRAME */
/* BROWSE-TAB UNITS-BRW LC_Type MAIN-FRAME */
/* BROWSE-TAB SEL-BRW B_DeSelectAll MAIN-FRAME */
/* BROWSE-TAB POLSET-BRW LI_Nbr MAIN-FRAME */
/* BROWSE-TAB SUBSET-BRW POLSET-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BROWSE ACC-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       ACC-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR BUTTON Bn_CurrentMonth IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_CurrentMonth:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Export IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_PrevMonth IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_PrevMonth:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Stop IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Today:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE BRANCH-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       BRANCH-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR BUTTON Btn_Close IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_Flip IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Help IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       Btn_Help:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       Btn_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BATCH-PRINTING".

/* SETTINGS FOR BUTTON Btn_LoadSet IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_SaveSet IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Agent:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Agent".

/* SETTINGS FOR FILL-IN LC_AgtDes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Order:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Order".

/* SETTINGS FOR RADIO-SET LC_PolSCod IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_PolSCod:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_PolSCod:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PolScod".

/* SETTINGS FOR RADIO-SET LC_PropStatus IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_PropStatus:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PropStatus".

/* SETTINGS FOR FILL-IN LC_QueryName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_QueryName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LC_RecType IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       LC_RecType:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RecType".

/* SETTINGS FOR RADIO-SET LC_Scope IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Scope:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_Scope:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Scope".

/* SETTINGS FOR FILL-IN LC_UserDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_FromDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LD_FromDate:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "FromDate".

/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_ToDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LD_ToDate:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ToDate".

/* SETTINGS FOR FILL-IN LI_Nbr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Nbr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LI_PageSize:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Paper".

/* SETTINGS FOR FILL-IN LI_User IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_User:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "User".

ASSIGN 
       LL_Agent:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "OneAgent".

ASSIGN 
       LL_SkipPage:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SkipPage".

ASSIGN 
       LL_User:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "OneUser".

/* SETTINGS FOR BROWSE POLSET-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       POLSET-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-76 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-77 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME MAIN-FRAME           = 
                "SEL-BRW".

/* SETTINGS FOR BROWSE SUBSET-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       SUBSET-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR BROWSE UNITS-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       UNITS-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ACC-BRW
/* Query rebuild information for BROWSE ACC-BRW
     _TblList          = "ims.ACCDEST"
     _FldNameList[1]   > ims.ACCDEST.Acc_Dest
"ACCDEST.Acc_Dest" "A/c Dest" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE ACC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRANCH-BRW
/* Query rebuild information for BROWSE BRANCH-BRW
     _TblList          = "ims.BRANCH"
     _FldNameList[1]   > ims.BRANCH.Br_Code
"BRANCH.Br_Code" "Brch.Cod" ? "character" ? ? ? ? ? 4 no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE BRANCH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _Where[1]         = "PRODUCT.Group_Pol = FALSE
AND (PRODUCT.Issue_Unit = GC_UserDept
 OR CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit))"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(35)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE POLSET-BRW
/* Query rebuild information for BROWSE POLSET-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-POLSERNO NO-LOCK,
      EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
      EACH CURRENCY OF POLCOM NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.POLCOM.Pol_SerNo = ims.REPOINTR.Rep_Pointer"
     _Query            is NOT OPENED
*/  /* BROWSE POLSET-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > Temp-Tables.T-SELECTED.Code
"T-SELECTED.Code" " Print" "X(5)" "character" 15 9 4 9 15 ? no "" no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUBSET-BRW
/* Query rebuild information for BROWSE SUBSET-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-POLSERNO NO-LOCK,
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-SUBSERNO.SubSerNo NO-LOCK,
      EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK,
      EACH CURRENCY OF SUBFYL NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.POLCOM.Pol_SerNo = ims.REPOINTR.Rep_Pointer"
     _Query            is NOT OPENED
*/  /* BROWSE SUBSET-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNITS-BRW
/* Query rebuild information for BROWSE UNITS-BRW
     _TblList          = "ims.UNITS"
     _Options          = "NO-LOCK"
     _Where[1]         = "LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0"
     _FldNameList[1]   > ims.UNITS.Unit_ID
"UNITS.Unit_ID" "Issu. Unit" ? "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE UNITS-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insurance Portfolio Batch Printing... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&Scoped-define SELF-NAME ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON ENTRY OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW MAIN-FRAME
ON VALUE-CHANGED OF ACC-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ACCDEST THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_AccDest <> ACCDEST.Acc_Dest THEN DO:
         ASSIGN LC_AccDest = ACCDEST.Acc_Dest
                LC_Desc:LABEL = "A/c Dest"
                LC_Desc:SCREEN-VALUE = ACCDEST.Dest_Name
                LC_Desc:TOOLTIP = "A/c Destination"
                MAIN-BRW:TOOLTIP = ACCDEST.Dest_Name + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = LC_AccDest NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CurrentMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CurrentMonth MAIN-FRAME
ON CHOOSE OF Bn_CurrentMonth IN FRAME MAIN-FRAME /* Current Month */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LD_FromDate = DATE(MONTH(TODAY),1,YEAR(TODAY)).
   IF LC_PolSCod <> "3" THEN DO:
      ASSIGN LD_ToDate = TODAY.
   END.
   ELSE DO:
      RUN lib\LastDay.p (TODAY, OUTPUT LI_Work).
      ASSIGN LD_ToDate = DATE(MONTH(TODAY), LI_Work, YEAR(TODAY)).
   END.
   DISPLAY LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_FromDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Export
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Export MAIN-FRAME
ON CHOOSE OF Bn_Export IN FRAME MAIN-FRAME /* Export */
DO:
  APPLY "ENTRY" TO SEL-BRW.
  RUN ExportLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrevMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrevMonth MAIN-FRAME
ON CHOOSE OF Bn_PrevMonth IN FRAME MAIN-FRAME /* Previous Month */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   IF LC_PolSCod <> "3" THEN DO:
      ASSIGN LD_ToDate   = DATE(MONTH(TODAY),1,YEAR(TODAY)) - 1
             LD_FromDate = DATE(MONTH(LD_ToDate),1,YEAR(LD_ToDate)).
   END.
   ELSE DO:
      ASSIGN LD_ToDate   = DATE(MONTH(TODAY),1,YEAR(TODAY)).
      RUN lib\LastDay.p (LD_ToDate, OUTPUT LI_Work).
      ASSIGN LD_FromDate = DATE(MONTH(TODAY),LI_Work,YEAR(TODAY)) + 1.
      RUN lib\LastDay.p (LD_FromDate, OUTPUT LI_Work).
      ASSIGN LD_ToDate = DATE(MONTH(LD_FromDate),LI_Work,YEAR(LD_FromDate)).
   END.
   DISPLAY LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_FromDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Select MAIN-FRAME
ON CHOOSE OF Bn_Select IN FRAME MAIN-FRAME /* Select */
DO:
  APPLY "ENTRY" TO SEL-BRW.
  LL_Stopped = no.
  RUN SelectLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Stop MAIN-FRAME
ON CHOOSE OF Bn_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today MAIN-FRAME
ON CHOOSE OF Bn_Today IN FRAME MAIN-FRAME /* Today */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   IF LC_PolSCod <> "3" THEN DO:
      ASSIGN LD_FromDate = TODAY
             LD_ToDate   = TODAY.
   END.
   ELSE DO:
      ASSIGN LD_ToDate = DATE(MONTH(TODAY),1,YEAR(TODAY)).
      RUN lib\LastDay.p (LD_ToDate, OUTPUT LI_Work).
      ASSIGN LD_FromDate = DATE(MONTH(TODAY),LI_Work,YEAR(TODAY)) + 1
             LD_Date   = LD_FromDate.  
      RUN lib\LastDay.p (LD_FromDate, OUTPUT LI_Work).
      ASSIGN LD_FromDate = DATE(MONTH(LD_FromDate),LI_Work,YEAR(LD_FromDate))
             LI_Work = MONTH(LD_FromDate) + 2.
      IF LI_Work > 12 THEN 
         ASSIGN LI_Work = LI_Work - 12
                LD_FromDate = DATE(LI_Work,1,YEAR(TODAY) + 1).
      ELSE
         ASSIGN LD_FromDate = DATE(LI_Work,1,YEAR(TODAY)).
      RUN lib\LastDay.p (LD_FromDate, OUTPUT LI_Work).
      ASSIGN LD_ToDate = DATE(MONTH(LD_FromDate),LI_Work,YEAR(LD_FromDate))
             LD_FromDate = LD_Date.
   END.
   DISPLAY LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_FromDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRANCH-BRW
&Scoped-define SELF-NAME BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON ENTRY OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW MAIN-FRAME
ON VALUE-CHANGED OF BRANCH-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE BRANCH THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_Branch <> BRANCH.Br_Code THEN DO:
         ASSIGN LC_Branch = BRANCH.Br_Code
                LC_Desc:LABEL = "Branch"
                LC_Desc:SCREEN-VALUE = BRANCH.Eng_Desc
                LC_Desc:TOOLTIP = "Branch Description"
                MAIN-BRW:TOOLTIP = BRANCH.Eng_Desc + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Br_Code = LC_Branch NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Flip
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Flip MAIN-FRAME
ON CHOOSE OF Btn_Flip IN FRAME MAIN-FRAME /* Flip */
DO:
   RUN UpdateRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help MAIN-FRAME
ON CHOOSE OF Btn_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN GetHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadSet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadSet MAIN-FRAME
ON CHOOSE OF Btn_LoadSet IN FRAME MAIN-FRAME /* Load Query */
DO:
   RUN LoadSet.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SaveSet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SaveSet MAIN-FRAME
ON CHOOSE OF Btn_SaveSet IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveSet.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll MAIN-FRAME
ON CHOOSE OF B_DeSelectAll IN FRAME MAIN-FRAME /* << */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   FOR EACH T-SELECTED:
       DELETE T-SELECTED.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-FRAME.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne MAIN-FRAME
ON CHOOSE OF B_DeSelectOne IN FRAME MAIN-FRAME /* < */
DO:
   LC_Work = T-SELECTED.Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
      DELETE T-SELECTED.
      LI_NbrSelected  = LI_NbrSelected - 1.
      OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
      FIND LAST T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                              AND T-SELECTED.Code <= LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE T-SELECTED THEN DO:
         REPOSITION SEL-BRW TO RECID RECID(T-SELECTED).
         APPLY "ENTRY" TO SEL-BRW.
      END.
      ELSE 
         DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectAll MAIN-FRAME
ON CHOOSE OF B_SelectAll IN FRAME MAIN-FRAME /* >> */
DO:
   RUN SelectAll.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne MAIN-FRAME
ON CHOOSE OF B_SelectOne IN FRAME MAIN-FRAME /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Code = PRODUCT.Product NO-LOCK)
      THEN DO:
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
      CREATE T-SELECTED.
      ASSIGN T-SELECTED.Code = PRODUCT.Product
             LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
   DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-FRAME
ON HELP OF LC_Agent IN FRAME MAIN-FRAME
DO:
   RUN help\Agents.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work)
             LC_AgtDes:SCREEN-VALUE    = ENTRY(2,LC_Work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent MAIN-FRAME
ON LEAVE OF LC_Agent IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent.
   IF LC_Work <> {&SELF-NAME} THEN 
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent
          LC_AgtDes = "All Agents".
   IF LC_Agent <> "" THEN DO:
      RUN lib\GetAName.p (LC_Agent, no, OUTPUT LC_AgtDes).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN LC_AgtDes = "All Agents"
             LL_Agent  = no.
      DISABLE LC_Agent WITH FRAME MAIN-FRAME.
      DISPLAY LL_Agent WITH FRAME MAIN-FRAME.
   END.
   DISPLAY LC_AgtDes WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Order MAIN-FRAME
ON VALUE-CHANGED OF LC_Order IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work = {&SELF-NAME} THEN RETURN NO-APPLY.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   IF LC_Order = "2" THEN DO:
      LL_SkipPage = no.
      DISPLAY LL_SkipPage WITH FRAME MAIN-FRAME.
      DISABLE LL_SkipPage WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ENABLE LL_SkipPage WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PolSCod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PolSCod MAIN-FRAME
ON VALUE-CHANGED OF LC_PolSCod IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work = {&SELF-NAME} THEN RETURN NO-APPLY.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   RUN SetPrint.
   IF LC_PolScod <> "3" THEN DO:
      ASSIGN Bn_CurrentMonth:LABEL = "Current Month" 
             Bn_PrevMonth:LABEL    = "Previous Month"
             Bn_Today:LABEL        = "Today".
      APPLY "CHOOSE" TO Bn_CurrentMonth.
   END.
   ELSE DO:
      ASSIGN Bn_CurrentMonth:LABEL = "Current Month" 
             Bn_PrevMonth:LABEL    = "Next Month"
             Bn_Today:LABEL        = "Next 3 Months".
      APPLY "CHOOSE" TO Bn_PrevMonth.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PropStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PropStatus MAIN-FRAME
ON VALUE-CHANGED OF LC_PropStatus IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work <> {&SELF-NAME} THEN
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   CASE LC_PropStatus:
        WHEN "A" THEN ASSIGN LC_FromStatus = "0"
                             LC_ToStatus   = "9".
        WHEN "B" THEN ASSIGN LC_FromStatus = "0"
                             LC_ToStatus   = "6".
        WHEN "R" THEN ASSIGN LC_FromStatus = "0"
                             LC_ToStatus   = "9".
        OTHERWISE     ASSIGN LC_FromStatus = LC_PropStatus
                             LC_ToStatus   = LC_PropStatus.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PropType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PropType MAIN-FRAME
ON VALUE-CHANGED OF LC_PropType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work <> {&SELF-NAME} THEN
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_RecType MAIN-FRAME
ON VALUE-CHANGED OF LC_RecType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work = {&SELF-NAME} THEN RETURN NO-APPLY.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   IF LC_RecType = "0" THEN DO:     /* Proposals */
      ASSIGN LL_Proposals = yes
             LI_Nbr:LABEL = "#Proposals"
             LC_Order     = "1".     /* Always by Policy no */
      HIDE LC_Scope LD_FromDate LD_ToDate LC_PolSCod Bn_CurrentMonth Bn_PrevMonth Bn_Today
        IN FRAME MAIN-FRAME.
      DISPLAY LL_User LC_PropStatus LI_User LC_UserDesc LC_PropType
         WITH FRAME MAIN-FRAME.
      ENABLE  LL_User LC_PropStatus LC_PropType WITH FRAME MAIN-FRAME.
      ENABLE LC_Order WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LL_Proposals = no
             LI_Nbr:LABEL = "#Policies".
      HIDE LL_User LC_PropStatus LI_User LC_UserDesc LC_PropType IN FRAME MAIN-FRAME.
      DISPLAY LC_PolSCod LD_FromDate LD_ToDate LC_Order LC_Scope
              Bn_CurrentMonth Bn_PrevMonth Bn_Today
         WITH FRAME MAIN-FRAME.
      ENABLE  LC_PolSCod LD_FromDate LD_ToDate LC_Order LC_Scope
              Bn_CurrentMonth Bn_PrevMonth Bn_Today
        WITH FRAME MAIN-FRAME.
   END.
   RUN SetPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Scope MAIN-FRAME
ON VALUE-CHANGED OF LC_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          {&SELF-NAME}.
   IF LC_Work = {&SELF-NAME} THEN RETURN NO-APPLY.
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   RUN SetPrint.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Select MAIN-FRAME
ON VALUE-CHANGED OF LC_Select IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Select.
   RUN SetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type MAIN-FRAME
ON VALUE-CHANGED OF LC_Type IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Type.
   CASE LC_Type:
        WHEN "1" THEN DO:
             ASSIGN Btn_Print:TOOLTIP = "Generate Listing".
             ENABLE  LL_SkipPage WITH FRAME MAIN-FRAME.
        END.
        WHEN "2" THEN DO:
             ASSIGN Btn_Print:TOOLTIP = "Print Technical Sheets".
             DISABLE LL_SkipPage WITH FRAME MAIN-FRAME.
        END.
        WHEN "3" THEN DO:
             ASSIGN Btn_Print:TOOLTIP = "Print Due From".
             DISABLE LL_SkipPage WITH FRAME MAIN-FRAME.
        END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* Between */
DO:
   ASSIGN LD_Date = {&SELF-NAME}
          {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Correct & Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_Date <> {&SELF-NAME} THEN
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* and */
DO:
   ASSIGN LD_Date = {&SELF-NAME}
          {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Correct & Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LD_Date <> {&SELF-NAME} THEN
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   IF LD_ToDate < LD_FromDate THEN DO:
      MESSAGE "Invalid Dates!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PageSize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PageSize MAIN-FRAME
ON VALUE-CHANGED OF LI_PageSize IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_PageSize.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_User
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_User MAIN-FRAME
ON HELP OF LI_User IN FRAME MAIN-FRAME
DO:
   RUN help\UserIdNo.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work)
             LC_UserDesc:SCREEN-VALUE    = ENTRY(2,LC_Work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_User MAIN-FRAME
ON LEAVE OF LI_User IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Work = LI_User
          LI_User.
   IF LI_Work <> LI_User THEN 
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LC_UserDesc = "All Users".
   IF LI_User > 0 THEN DO:
      RUN lib\GetUser.p (LI_User, no, OUTPUT LC_UserDesc).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN LC_UserDesc = "All Users".
             LL_User = no.
      DISABLE LI_User WITH FRAME MAIN-FRAME.
      DISPLAY LL_User WITH FRAME MAIN-FRAME.
   END.
   DISPLAY LC_UserDesc WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent MAIN-FRAME
ON VALUE-CHANGED OF LL_Agent IN FRAME MAIN-FRAME /* One Agent: */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LL_Agent.
   IF LL_Agent THEN DO:
      ENABLE LC_Agent WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Agent.
   END.
   ELSE DO:
      ASSIGN LC_Agent  = ""
             LC_AgtDes = "All Agents".
      DISABLE LC_Agent WITH FRAME MAIN-FRAME.
      DISPLAY LC_Agent LC_AgtDes WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SkipPage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SkipPage MAIN-FRAME
ON VALUE-CHANGED OF LL_SkipPage IN FRAME MAIN-FRAME /* Skip Page */
DO:
   ASSIGN LL_SkipPage.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_User
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_User MAIN-FRAME
ON VALUE-CHANGED OF LL_User IN FRAME MAIN-FRAME /* One   User: */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LL_User.
   IF LL_User THEN DO:
      ENABLE LI_User WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LI_User.
   END.
   ELSE DO:
      ASSIGN LI_User  = 0
             LC_UserDesc = "All Users".
      DISABLE LI_User WITH FRAME MAIN-FRAME.
      DISPLAY LI_User LC_UserDesc WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO MAIN-BRW.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                               AND T-SELECTED.Code = PRODUCT.Product NO-LOCK) THEN
         DISABLE B_SelectOne WITH FRAME MAIN-FRAME.
      ELSE 
         ENABLE B_SelectOne WITH FRAME MAIN-FRAME.
      ASSIGN LC_Desc:LABEL = "Product"
             LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
             LC_Desc:TOOLTIP = "Product Description".
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME POLSET-BRW
&Scoped-define SELF-NAME POLSET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON DELETE-CHARACTER OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   IF T-POLSERNO.ToPrint = yes AND
      Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON ENTRY OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON INSERT-MODE OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   IF T-POLSERNO.ToPrint = no AND
      Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON RETURN OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLSET-BRW MAIN-FRAME
ON VALUE-CHANGED OF POLSET-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE Bn_Export WITH FRAME MAIN-FRAME.
   IF AVAILABLE T-POLSERNO THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LR_POLRecid = RECID(T-POLSERNO).
   END.
   ELSE DO:
      LR_POLRecid = ?.
      DISABLE Btn_Flip Bn_Export WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON ENTRY OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-FRAME.
   /*APPLY "VALUE-CHANGED" TO SEL-BRW.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON RETURN OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW MAIN-FRAME
ON VALUE-CHANGED OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SELECTED THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         ASSIGN LC_Desc:LABEL = "Product"
                LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
                LC_Desc:TOOLTIP = "Product Description".
      END.
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUBSET-BRW
&Scoped-define SELF-NAME SUBSET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON DELETE-CHARACTER OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   IF T-POLSERNO.ToPrint = yes AND
      Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON ENTRY OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON INSERT-MODE OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   IF T-POLSERNO.ToPrint = no AND
      Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON RETURN OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Flip:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Flip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBSET-BRW MAIN-FRAME
ON VALUE-CHANGED OF SUBSET-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-POLSERNO THEN DO:
      LR_SUBRecid = RECID(T-POLSERNO).
      ENABLE Btn_Flip WITH FRAME MAIN-FRAME.
      IF (LC_RecType = "1") AND 
         (LI_NbrSelected = 1) THEN 
         ENABLE  Bn_Export WITH FRAME MAIN-FRAME.
      ELSE
         DISABLE Bn_Export WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      LR_SUBRecid = ?.
      DISABLE Btn_Flip WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNITS-BRW
&Scoped-define SELF-NAME UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON ENTRY OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW MAIN-FRAME
ON VALUE-CHANGED OF UNITS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE UNITS THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-FRAME.
      IF LC_Unit <> UNITS.Unit_ID THEN DO:
         ASSIGN LC_Unit = UNITS.Unit_ID
                LC_Desc:LABEL = "Issuing Unit"
                LC_Desc:SCREEN-VALUE = UNITS.Unit_Name
                LC_Desc:TOOLTIP = "Issuing Unit"
                MAIN-BRW:TOOLTIP = "Products Issued by " + UNITS.Unit_Name.
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Issue_Unit = LC_Unit NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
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
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   LI_NbrSelected = 0.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   RUN SetPrint.
   APPLY "VALUE-CHANGED" TO LC_Select.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckScope MAIN-FRAME 
PROCEDURE CheckScope :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cAgent   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LL_Skip = no.
   IF LC_Agent <> "" AND            /* One Agent Only */
      cAgent <> LC_Agent THEN DO:
      LL_Skip = yes.
      RETURN "".
   END.
   IF LC_Scope = "2" AND            /* Accepted Bus. Only */
      POLCOM.Src_of_Bus <> "1" THEN DO:
      LL_Skip = yes.
      RETURN "".
   END.
   IF LC_Scope = "3" THEN DO:       /* with Facultative */
      LD_Date = (IF LC_PolScod = "2" THEN POLCOM.Status_Date ELSE POLCOM.Issued).
      IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno
                                     AND FACESS.FCStatus >= "5" 
                                     AND FACESS.CSign <= 3
                                     AND FACESS.StatusDate = LD_Date NO-LOCK) 
         THEN LL_Skip = yes.
   END. 
   IF LC_Scope = "4" AND            /* Direct Bus. Only */
      POLCOM.Src_of_Bus <> "0" THEN DO:
      LL_Skip = yes.
      RETURN "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanPointers MAIN-FRAME 
PROCEDURE CleanPointers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LI_Nbr = 0
       LC_ProdList = "".
FOR EACH T-SELECTED NO-LOCK:
    LC_ProdList = LC_ProdList + "," + T-SELECTED.Code.
END.
IF LC_ProdList = "" THEN DO:
   MESSAGE "No Product was Selested!" SKIP
           "Please Select Product(s) and Retry" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
LC_ProdList = SUBSTR(LC_ProdList,2).
FOR EACH T-POLSERNO:
    DELETE T-POLSERNO.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePointer MAIN-FRAME 
PROCEDURE CreatePointer :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iPolSerNo AS INT  NO-UNDO.
DEF INPUT PARAMETER iSubSerNo AS INT  NO-UNDO.
DEF INPUT PARAMETER cOrderKey AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   CREATE T-POLSERNO.
   ASSIGN LI_Nbr = LI_Nbr + 1
          T-POLSERNO.PolSerNo = iPolSerNo
          T-POLSERNO.SubSerNo = iSubSerNo
          T-POLSERNO.OrderKey = cOrderKey
          T-POLSERNO.ToPrint  = yes.
   DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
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
  DISPLAY LC_PropType LC_Type LC_RecType LC_Select LC_PropStatus LC_Order 
          LI_PageSize LL_SkipPage LC_Desc LC_Agent LC_AgtDes LL_Agent LI_User 
          LC_UserDesc LL_User 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW LC_PropType LC_Type SEL-BRW LC_RecType LC_Select 
         LC_PropStatus LC_Order LI_PageSize LL_SkipPage Bn_Select LL_Agent 
         LL_User Btn_LoadSet Btn_Help Btn_Close 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportIDCard MAIN-FRAME 
PROCEDURE ExportIDCard :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   EXPORT STREAM R-STREAM DELIMITER ","
          POLCOM.Product
          POLCOM.Policy_No
          PERSONS.PIN
          PERSONS.Gender 
          PERSONS.Per_Title 
          PERSONS.FirstName 
          PERSONS.Father 
          PERSONS.Family 
          PERSONS.Maiden 
          PERSONS.DOB_Day 
          PERSONS.DOB_Month 
          PERSONS.DOB_Year 
          PERSONS.Cor_Lang 
          PERSONS.Blood 
          PERSONS.Email 
          PERSONS.ID_Card
          .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportLogic MAIN-FRAME 
PROCEDURE ExportLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cDirName   AS CHAR       NO-UNDO.
DEF VAR cFileName  AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work  = 0
          cDirName = GC_Dir.
   FOR EACH T-SELECTED NO-LOCK:
       ASSIGN LC_Work = T-SELECTED.Code
              LI_Work = LI_Work + 1.
   END.
   IF LI_Work > 1 THEN DO:
      MESSAGE "File Export to Excel is Valid for ONE Product at a Time!" SKIP(1)
              "Please Select One Product and Retry" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_EXPORT-PRODUCT"
                AND CODES.Code     = LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "No File Export Exists for the Product:" LC_Work SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN LC_Program = GetProgram(CODES.Eng_Short, GL_Develop)
          cFileName  = "IMSX-" + LC_Work + ".txt".
   IF SEARCH(LC_Program) = ? THEN DO:
      MESSAGE "Export Program:" LC_Program "was Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   SYSTEM-DIALOG GET-FILE cFileName
                 TITLE "Save Export File as..."
                 FILTERS "Text Files"  "*.txt"
                 DEFAULT-EXTENSION "txt"
                 INITIAL-DIR cDirName
              /* RETURN-TO-START-DIR */
                 ASK-OVERWRITE
                 SAVE-AS
                 UPDATE OK_Pressed.
   IF NOT OK_Pressed THEN RETURN "ERROR".
   ASSIGN LC_FileName = LC(cFileName).
   IF LC_FileName = "" THEN DO:
      MESSAGE "You must Define the Export File Name!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN VALUE(LC_Program) (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetHelp MAIN-FRAME 
PROCEDURE GetHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetLossRatio MAIN-FRAME 
PROCEDURE GetLossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PD_LRatio AS DEC  NO-UNDO.

DEF VAR LD_LRPremiums   AS DEC  NO-UNDO.
DEF VAR LD_LRClaimsPaid AS DEC  NO-UNDO.
DEF VAR LD_LROSClaims   AS DEC  NO-UNDO.
DEF VAR LD_LRTotClaims  AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN insur\claims\PolLossR.p (BUFFER POLCOM, yes,
                                POLCOM.Inception, POLCOM.Expiry, 0,
                                OUTPUT LD_LRPremiums,
                                OUTPUT LD_LRClaimsPaid,
                                OUTPUT LD_LROSClaims,
                                OUTPUT PD_LRatio).
   ASSIGN LD_LRTotClaims = LD_LRClaimsPaid + LD_LROSClaims.           
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetUnpaid MAIN-FRAME 
PROCEDURE GetUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PD_TotUnpaid  AS DEC  NO-UNDO.
DEF VAR LD_Unpaid AS DEC NO-UNDO.
ASSIGN PD_TotUnpaid = 0.
FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                  AND UNPAID.Product = POLCOM.Product
                  AND UNPAID.Policy_No = POLCOM.Policy_No NO-LOCK:
    IF UNPAID.PIN <> POLCOM.PIN AND
       UNPAID.PIN <> POLCOM.InsPIN AND
       UNPAID.PIN <> POLCOM.Acc_PIN THEN NEXT.
    ASSIGN LD_Unpaid = UNPAID.TotalFC - (UNPAID.Discount + UNPAID.PaidFC) + 
                       (IF UNPAID.TotalFC > 0 THEN UNPAID.UnclearedFC ELSE 0).
    IF LOOKUP(UNPAID.ReferCode, "POL#,REF#") > 0 THEN DO:
       ASSIGN PD_TotUnpaid = PD_TotUnpaid + LD_Unpaid.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListingByAgt MAIN-FRAME 
PROCEDURE ListingByAgt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   VIEW STREAM R-STREAM FRAME REP-Header.

   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = (IF LL_Proposals THEN "Prop." ELSE "Pol.")
          LI_Nbr:LABEL = "Remaining".
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY SUBSTR(T-POLSERNO.OrderKey,1,4)
             BY SUBSTR(T-POLSERNO.OrderKey,5):
       IF FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-PAgtPHldr.
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       ASSIGN LC_UW    = TRIM(STRING(POLCOM.User_No)) + "/" + STRING(POLCOM.UWLevel,"9")
              LI_Days  = TODAY - POLCOM.Status_Date
              LL_Acc   = (POLCOM.Src_of_Bus = "1")
              i = INDEX(LC_SCodes, POLCOM.Status_Code)
              LC_Status = (IF i = 0 THEN ""
                              ELSE SUBSTR(LC_Statuses,i,1)).

       RUN lib\GetPName.p (POLCOM.InsPIN, NO, OUTPUT LC_InsName).
       RUN SetEndorsement.
       DISPLAY STREAM R-STREAM
               POLCOM.Agt_Code  WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) OR LL_NewPage    
               POLCOM.PIN  WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,5)) OR LL_NewPage
               POLCOM.Product   
               POLCOM.Policy_No
               LC_Endors 
               LL_Acc
               POLCOM.Total_Premium 
               CURRENCY.Cur_Short   
               POLCOM.Fac_Share     WHEN POLCOM.Fac_Share > 0
               LC_UW
               LC_Status
               LD_StatusDate
               LI_Days              WHEN LL_Proposals
               POLCOM.Col_Code
               POLCOM.PolicyName WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,5)) OR LL_NewPage
               LC_InsName           WHEN POLCOM.PIN <> POLCOM.InsPIN
          WITH FRAME REP-PAgtPHldr.
       DOWN STREAM R-STREAM  WITH FRAME REP-PAgtPHldr.
       LL_NewPage = no.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) THEN DO:
          ASSIGN LC_Endors = LC_Entity.
          DOWN STREAM R-STREAM  1 WITH FRAME REP-PAgtPHldr.
          DISPLAY STREAM R-STREAM
                  "***"    @ POLCOM.Product
                  LI_NProd @ POLCOM.Policy_No
                  LC_Endors
             WITH FRAME REP-PAgtPHldr.
          IF LL_SkipPage THEN DO:
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "LEGEND:" AT 11 
                     LC_Work   FORMAT "X(125)"
                WITH FRAME REP-Legend DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
             DOWN STREAM R-STREAM  WITH FRAME REP-Legend.
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.
          END.
          ELSE DO:
             DOWN STREAM R-STREAM  1 WITH FRAME REP-PAgtPHldr.
          END.
       END.
   END.
   IF NOT LL_SkipPage THEN DO:
      ASSIGN LC_Entity = (IF LL_Proposals THEN "Proposals" ELSE "Policies")
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
      DISPLAY STREAM R-STREAM
              "" SKIP
              "  LEGEND:" AT 11 
                LC_Work     FORMAT "X(125)"
              "PRODUCTS:" AT 11
                LC_ProdList FORMAT "X(125)"
              TRIM(STRING(LI_NbrPrinted,">>>,>>9")) + " Listed " + LC_Entity + " in All." AT 21 FORMAT "X(80)"
         WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListingByCol MAIN-FRAME 
PROCEDURE ListingByCol :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   VIEW STREAM R-STREAM FRAME REP-Header.

   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = (IF LL_Proposals THEN "Prop." ELSE "Pol.")
          LI_Nbr:LABEL = "Remaining".
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY SUBSTR(T-POLSERNO.OrderKey,1,5)
             BY SUBSTR(T-POLSERNO.OrderKey,6):
       IF FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,5)) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-Collector.
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1
              LC_ColCode = SUBSTR(T-POLSERNO.OrderKey,1,5)
              LI_Payer   = INTEGER(SUBSTR(T-POLSERNO.OrderKey,6)).
       RUN lib\GetPName.p (LI_Payer, no, OUTPUT LC_Payer).
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       ASSIGN LC_UW    = TRIM(STRING(POLCOM.User_No)) + "/" + STRING(POLCOM.UWLevel,"9")
              LI_Days  = TODAY - POLCOM.Status_Date
              LL_Acc   = (POLCOM.Src_of_Bus = "1")
              i = INDEX(LC_SCodes, POLCOM.Status_Code)
              LC_Status = (IF i = 0 THEN ""
                              ELSE SUBSTR(LC_Statuses,i,1)).
       RUN SetEndorsement.
       DISPLAY STREAM R-STREAM
               LC_ColCode        WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,5)) OR LL_NewPage
               LI_Payer          WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,6)) OR LL_NewPage
               POLCOM.Product   
               POLCOM.Policy_No
               LC_Endors 
               LL_Acc
               POLCOM.Total_Premium 
               CURRENCY.Cur_Short   
               POLCOM.Agt_Code      WHEN LL_Agent = no
               POLCOM.Fac_Share     WHEN POLCOM.Fac_Share > 0
               LC_UW                WHEN LL_Proposals
               LC_Status
               LD_StatusDate
               LI_Days              WHEN LL_Proposals
               LC_Payer     WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,6)) OR LL_NewPage 
          WITH FRAME REP-Collector.
       DOWN STREAM R-STREAM  WITH FRAME REP-Collector.
       LL_NewPage = no.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,1,5)) THEN DO:
          ASSIGN LC_Endors = LC_Entity.
          DOWN STREAM R-STREAM  1 WITH FRAME REP-Collector.
          DISPLAY STREAM R-STREAM
                  "***"    @ POLCOM.Product
                  LI_NProd @ POLCOM.Policy_No
                  LC_Endors
             WITH FRAME REP-Collector.
          IF LL_SkipPage THEN DO:
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "LEGEND:" AT 11 
                     LC_Work   FORMAT "X(125)"
                WITH FRAME REP-Legend DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
             DOWN STREAM R-STREAM  WITH FRAME REP-Legend.
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.
          END.
          ELSE DO:
             DOWN STREAM R-STREAM  1 WITH FRAME REP-Collector.
          END.
       END.
   END.
   IF NOT LL_SkipPage THEN DO:
      ASSIGN LC_Entity = (IF LL_Proposals THEN "Proposals" ELSE "Policies")
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
      DISPLAY STREAM R-STREAM
              "" SKIP
              "  LEGEND:" AT 11 
                LC_Work     FORMAT "X(125)"
              "PRODUCTS:" AT 11
                LC_ProdList FORMAT "X(125)"
              TRIM(STRING(LI_NbrPrinted,">>>,>>9")) + " Listed " + LC_Entity + " in All." AT 21 FORMAT "X(80)"
         WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListingByPIN MAIN-FRAME 
PROCEDURE ListingByPIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   VIEW STREAM R-STREAM FRAME REP-Header.

   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = (IF LL_Proposals THEN ".Prop" ELSE ".Pol.")
          LI_Nbr:LABEL = "Remaining".
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY T-POLSERNO.OrderKey:
       IF FIRST-OF(T-POLSERNO.OrderKey) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-PHolder.
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       ASSIGN LC_UW    = TRIM(STRING(POLCOM.User_No)) + "/" + STRING(POLCOM.UWLevel,"9")
              LI_Days  = TODAY - POLCOM.Status_Date
              LL_Acc   = (POLCOM.Src_of_Bus = "1")
              i = INDEX(LC_SCodes, POLCOM.Status_Code)
              LC_Status = (IF i = 0 THEN ""
                              ELSE SUBSTR(LC_Statuses,i,1)).
       RUN SetEndorsement.
       DISPLAY STREAM R-STREAM
               POLCOM.PIN     WHEN FIRST-OF(T-POLSERNO.OrderKey) OR LL_NewPage
               POLCOM.Product   
               POLCOM.Policy_No
               LC_Endors 
               POLCOM.Agt_Code      WHEN LL_Agent = no
               LL_Acc
               POLCOM.Total_Premium 
               CURRENCY.Cur_Short   
               POLCOM.Fac_Share     WHEN POLCOM.Fac_Share > 0
               LC_UW                WHEN LL_Agent = no
               LC_Status
               LD_StatusDate
               LI_Days              WHEN LL_Proposals
               POLCOM.Col_Code
               POLCOM.PolicyName WHEN FIRST-OF(T-POLSERNO.OrderKey) OR LL_NewPage
          WITH FRAME REP-PHolder.
       DOWN STREAM R-STREAM  WITH FRAME REP-PHolder.
       LL_NewPage = no.
       IF LAST-OF(T-POLSERNO.OrderKey) THEN DO:
          IF LI_NProd > 1 THEN DO:
             ASSIGN LC_Endors = LC_Entity.
             DOWN STREAM R-STREAM  1 WITH FRAME REP-PHolder.
             DISPLAY STREAM R-STREAM
                     "***"    @ POLCOM.Product
                     LI_NProd @ POLCOM.Policy_No
                     LC_Endors
                WITH FRAME REP-PHolder.
             DOWN STREAM R-STREAM  1 WITH FRAME REP-PHolder.
          END.
       END.
   END.
   IF NOT LL_SkipPage THEN DO:
      ASSIGN LC_Entity = (IF LL_Proposals THEN "Proposals" ELSE "Policies")
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
      DISPLAY STREAM R-STREAM
              "" SKIP
              "  LEGEND:" AT 11 
                LC_Work     FORMAT "X(125)"
              "PRODUCTS:" AT 11
                LC_ProdList FORMAT "X(125)"
              TRIM(STRING(LI_NbrPrinted,">>>,>>9")) + " Listed " + LC_Entity + " in All." AT 21 FORMAT "X(80)"
         WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListingByPol MAIN-FRAME 
PROCEDURE ListingByPol :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   VIEW STREAM R-STREAM FRAME REP-Header.

   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = (IF LL_Proposals THEN ".Prop" ELSE ".Pol.")
          LI_Nbr:LABEL = "Remaining".
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY SUBSTR(T-POLSERNO.OrderKey,1,3):
       IF FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-PolicyNo.
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       ASSIGN LC_UW    = TRIM(STRING(POLCOM.User_No)) + "/" + STRING(POLCOM.UWLevel,"9")
              LI_Days  = TODAY - POLCOM.Status_Date
              LL_Acc   = (POLCOM.Src_of_Bus = "1")
              i = INDEX(LC_SCodes, POLCOM.Status_Code)
              LC_Status = (IF i = 0 THEN ""
                              ELSE SUBSTR(LC_Statuses,i,1)).
              RUN lib\GetPName.p (POLCOM.InsPIN, NO, OUTPUT LC_InsName).
       RUN SetEndorsement.
       DISPLAY STREAM R-STREAM
               POLCOM.Product   WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) OR LL_NewPage
               POLCOM.Policy_No
               LC_Endors 
               POLCOM.Agt_Code      WHEN LL_Agent = no
               LL_Acc
               POLCOM.Total_Premium 
               CURRENCY.Cur_Short   
               POLCOM.Fac_Share     WHEN POLCOM.Fac_Share > 0
               LC_UW                WHEN LL_Proposals
               LC_Status
               LD_StatusDate
               LI_Days              WHEN LL_Proposals
               POLCOM.Col_Code
               POLCOM.PIN
               POLCOM.PolicyName
               LC_InsName           WHEN POLCOM.PIN <> POLCOM.InsPIN
          WITH FRAME REP-PolicyNo.
       DOWN STREAM R-STREAM  WITH FRAME REP-PolicyNo.
       LL_NewPage = no.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) THEN DO:
          ASSIGN LC_Endors = POLCOM.Product + LC_Entity.
          DOWN STREAM R-STREAM  1 WITH FRAME REP-PolicyNo.
          DISPLAY STREAM R-STREAM
                  "***"    @ POLCOM.Product
                  LI_NProd @ POLCOM.Policy_No
                  LC_Endors
             WITH FRAME REP-PolicyNo.
          IF LL_SkipPage THEN DO:
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "LEGEND:" AT 11 
                     LC_Work   FORMAT "X(125)"
                WITH FRAME REP-Legend DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
             DOWN STREAM R-STREAM  WITH FRAME REP-Legend.
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.
          END.
          ELSE DO:
             DOWN STREAM R-STREAM  1 WITH FRAME REP-PolicyNo.
          END.
       END.
   END.
   IF NOT LL_SkipPage THEN DO:
      ASSIGN LC_Entity = (IF LL_Proposals THEN "Proposals" ELSE "Policies")
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
      DISPLAY STREAM R-STREAM
              "" SKIP
              "  LEGEND:" AT 11 
                LC_Work     FORMAT "X(125)"
              "PRODUCTS:" AT 11
                LC_ProdList FORMAT "X(125)"
              TRIM(STRING(LI_NbrPrinted,">>>,>>9")) + " Listed " + LC_Entity + " in All." AT 21 FORMAT "X(80)"
         WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ListPrmByPol MAIN-FRAME 
PROCEDURE ListPrmByPol :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   VIEW STREAM R-STREAM FRAME REP-Header.

   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = (IF LL_Proposals THEN ".Prop" ELSE ".Pol.")
          LI_Nbr:LABEL = "Remaining".
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY SUBSTR(T-POLSERNO.OrderKey,1,3):
       IF FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-Premiums.
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       ASSIGN LC_UW    = TRIM(STRING(POLCOM.User_No)) + "/" + STRING(POLCOM.UWLevel,"9")
              LI_Days  = TODAY - POLCOM.Status_Date
              LL_Acc   = (POLCOM.Src_of_Bus = "1")
              i = INDEX(LC_SCodes, POLCOM.Status_Code)
              LC_Status = (IF i = 0 THEN ""
                              ELSE SUBSTR(LC_Statuses,i,1)).
       IF LL_Proposals THEN DO:
          FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                         AND POLSPCL.RecType = "P"
                         AND POLSPCL.RecNo = 1
                         AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
          IF AVAILABLE POLSPCL THEN DO:
             ASSIGN dNet  = DECIMAL(ENTRY(1, POLSPCL.Details,"|"))
                    dChrg = DECIMAL(ENTRY(2, POLSPCL.Details,"|"))
                    dCost = DECIMAL(ENTRY(3, POLSPCL.Details,"|"))
                    dFixd = DECIMAL(ENTRY(6, POLSPCL.Details,"|"))
                    dStmp = DECIMAL(ENTRY(7, POLSPCL.Details,"|"))
                    dTax  = DECIMAL(ENTRY(8, POLSPCL.Details,"|"))
                    dTot  = DECIMAL(ENTRY(9, POLSPCL.Details,"|")).
          END.
          ELSE DO:
             ASSIGN dNet  = 0
                    dChrg = 0
                    dCost = 0
                    dFixd = 0
                    dStmp = 0
                    dTax  = 0
                    dTot  = 0.
          END.
       END.
       ELSE DO:
          FIND B-SUBFYL WHERE B-SUBFYL.Sub_SerNo = T-POLSERNO.SubSerNo NO-LOCK NO-ERROR.
          IF AVAILABLE B-SUBFYL THEN DO:
             ASSIGN dNet  = B-SUBFYL.FC_Net
                    dChrg = B-SUBFYL.FC_Charges 
                    dCost = B-SUBFYL.FC_Cost 
                    dFixd = B-SUBFYL.FC_Fixed
                    dStmp = B-SUBFYL.FC_Stamps 
                    dTax  = B-SUBFYL.FC_Tax 
                    dTot  = B-SUBFYL.FC_Total. 
          END.
          ELSE DO:
             ASSIGN dNet  = 0
                    dChrg = 0
                    dCost = 0
                    dFixd = 0
                    dStmp = 0
                    dTax  = 0
                    dTot  = 0.
          END.
       END.
       RUN SetEndorsement.
       DISPLAY STREAM R-STREAM
               POLCOM.Product   WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) OR LL_NewPage
               POLCOM.Policy_No 
               LC_Endors 
               CURRENCY.Cur_Short   
               dNet             
               dChrg
               dCost
               dFixd
               dStmp
               dTax
               dTot
               POLCOM.PolicyName
          WITH FRAME REP-Premiums.
       DOWN STREAM R-STREAM  WITH FRAME REP-Premiums.
       LL_NewPage = no.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,1,3)) THEN DO:
          ASSIGN LC_Endors = POLCOM.Product + LC_Entity.
          DOWN STREAM R-STREAM  1 WITH FRAME REP-Premiums.
          IF LL_SkipPage THEN DO:
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "LEGEND:" AT 11 
                     LC_Work   FORMAT "X(125)"
                WITH FRAME REP-Legend DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
             DOWN STREAM R-STREAM  WITH FRAME REP-Legend.
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.
          END.
          ELSE DO:
             DOWN STREAM R-STREAM  1 WITH FRAME REP-Premiums.
          END.
       END.
   END.
   IF NOT LL_SkipPage THEN DO:
      ASSIGN LC_Entity = (IF LL_Proposals THEN "Proposals" ELSE "Policies")
             LC_Work = (IF LL_Proposals THEN LC_PrpDesc ELSE LC_PolDesc).
      DISPLAY STREAM R-STREAM
              "" SKIP
              "  LEGEND:" AT 11 
                LC_Work     FORMAT "X(125)"
              "PRODUCTS:" AT 11
                LC_ProdList FORMAT "X(125)"
              TRIM(STRING(LI_NbrPrinted,">>>,>>9")) + " Listed " + LC_Entity + " in All." AT 21 FORMAT "X(80)"
         WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
      DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadSet MAIN-FRAME 
PROCEDURE LoadSet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPolicySet MAIN-FRAME 
PROCEDURE OpenPolicySet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY POLSET-BRW
          FOR EACH T-POLSERNO NO-LOCK,
              EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
              EACH CURRENCY OF POLCOM NO-LOCK.
   HIDE SUBSET-BRW IN FRAME MAIN-FRAME.
   DISPLAY POLSET-BRW WITH FRAME MAIN-FRAME.
   ENABLE  POLSET-BRW WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO POLSET-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenSubfylSet MAIN-FRAME 
PROCEDURE OpenSubfylSet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY SUBSET-BRW
          FOR EACH T-POLSERNO NO-LOCK,
              EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-POLSERNO.SubSerNo NO-LOCK,
              EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK,
              EACH CURRENCY OF SUBFYL NO-LOCK.
   HIDE POLSET-BRW IN FRAME MAIN-FRAME.
   DISPLAY SUBSET-BRW WITH FRAME MAIN-FRAME.
   ENABLE  SUBSET-BRW WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO SUBSET-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print4GLDueFrom MAIN-FRAME 
PROCEDURE Print4GLDueFrom :
/*------------------------------------------------------------------------------
  Purpose: 4GL Due From
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to Print Due Froms?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   FOR EACH T-POLSERNO WHERE T-POLSERNO.SubSerNo > 0 
                         AND T-POLSERNO.ToPrint = yes NO-LOCK,
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-POLSERNO.SubSerNo NO-LOCK:
       CREATE T-SUBFYL.
       BUFFER-COPY   SUBFYL
                TO T-SUBFYL
            ASSIGN T-SUBFYL.Acc_Dest = T-POLSERNO.OrderKey.
       LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_Program  = GetProgram("insur\reports\D-DueFrm.w", GL_Develop)
          LC_FileName = GC_Dir + "DueFrom.Prn".
   RUN VALUE(LC_Program) (LC_FileName, ?).
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDueFrom MAIN-FRAME 
PROCEDURE PrintDueFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE GC_CoDir:
        WHEN "AROPE" THEN DO:
             RUN PrintRBDueFrom.     /* REPORT-BUILDER Version */
        END.
        OTHERWISE DO:
             RUN Print4GLDueFrom.    /* 4GL Version */
        END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintIDCards MAIN-FRAME 
PROCEDURE PrintIDCards :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_IDCards    AS CHAR NO-UNDO.
DEF VAR LC_NoIDCards  AS CHAR NO-UNDO.
DEF VAR LC_Medical    AS CHAR NO-UNDO.
DEF VAR LC_Group      AS CHAR NO-UNDO.
DEF VAR LI_NExport    AS INT  NO-UNDO.
DEF VAR LI_Err        AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LC_NoIDCards = ""
          LC_IDCards = ""
          LC_Medical = ""
          LI_NExport = 0
          LI_Err     = 0.
   MESSAGE "Sure you want to Export ID Cards to Excel?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   FOR EACH T-SELECTED NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK:
       FIND CODES WHERE CODES.Tbl_Name = "_ID-CARDS"
                    AND CODES.Code     = T-SELECTED.Code NO-LOCK NO-ERROR.
       IF AVAILABLE CODES THEN DO:
          LC_IDCards = LC_IDCards + "," + T-SELECTED.Code.
          IF PRODUCT.Group_Pol THEN
             LC_Group   = LC_Group   + "," + T-SELECTED.Code.
          IF PRODUCT.Category = "H" THEN
             LC_Medical = LC_Medical + "," + T-SELECTED.Code.
       END.
       ELSE
          LC_NoIDCards = LC_NoIDCards + "," + T-SELECTED.Code.
   END.
   IF LC_IDCards = "" THEN DO:
      MESSAGE "None of the Selected Products Support ID Cards!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF LC_NoIDCards <> "" THEN DO:
      ASSIGN LC_NoIDCards = SUBSTR(LC_NoIDCards,2)
             LL_Work = no.
      MESSAGE "The following Product(s) do(es) Not Support ID Cards," SKIP
              "and will be Excluded from the Query." SKIP(1)
              "Products:" LC_NoIDCards SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
   END.
   IF SEARCH(LC_FileName) <> ? THEN DO:
      LL_Work = ?.
      MESSAGE "The file:" LC_FileName SKIP(1)
              "        Already Exists." SKIP(1)
              "Would you like to Overwrite it?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN "ERROR".
      IF LL_Work THEN
         OUTPUT STREAM R-STREAM TO VALUE(LC_FileName).
      ELSE
         OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) APPEND.
   END.
   ELSE OUTPUT STREAM R-STREAM TO VALUE (LC_FileName).
   IF LC_Medical <> "" THEN LC_Medical = SUBSTR(LC_Medical,2).
   IF LC_Group   <> "" THEN LC_Group   = SUBSTR(LC_Group,  2).

   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes NO-LOCK,
       EACH POLCOM  WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK
       BY T-POLSERNO.OrderKey:
       IF LC_NoIDCards <> "" AND
          LOOKUP(POLCOM.Product, LC_NoIDCards) > 0 THEN NEXT.
       ASSIGN LL_Medical = (LOOKUP(POLCOM.Product, LC_Medical) > 0)
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF NOT LL_Medical THEN DO:
          FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PERSONS THEN DO:
             LI_Err = LI_Err + 1.
             NEXT.
          END.
          RUN ExportIDCard.
          LI_NExport = LI_NExport + 1.
       END.
       ELSE DO:
          IF LOOKUP(POLCOM.Product, LC_Group) > 0 THEN
             ASSIGN LC_Work = "_GR"
                    LI_Work = POLCOM.Proposal.
          ELSE
             ASSIGN LC_Work = POLCOM.Product
                    LI_Work = POLCOM.Policy_No.
          FOR EACH INSURED WHERE INSURED.Product = LC_Work
                             AND INSURED.Policy_No = LI_Work NO-LOCK,
              EACH PERSONS WHERE PERSONS.PIN = INSURED.PIN NO-LOCK:
              RUN ExportIDCard.
              LI_NExport = LI_NExport + 1.
          END.
       END.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   LC_Work = (IF LI_Err = 0 THEN "" ELSE ("Note: " + TRIM(STRING(LI_Err,">>>,>>9")) + " Insureds Not Found on File!")).
   IF LI_NExport > 0 THEN 
      MESSAGE TRIM(STRING(LI_NExport)) "ID Card(s) were Exported to" SKIP(1)
              "the File:" LC_FileName SKIP
              LC_Work SKIP
              "Open this file in Excel and Print the ID Cards." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   ELSE
      MESSAGE "No ID Card was Exported!" SKIP
              "the File:" LC_FileName SKIP
              LC_Work SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLogic MAIN-FRAME 
PROCEDURE PrintLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_SaveNbr    AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_SaveNbr = LI_Nbr.
   DISABLE Btn_Print.
   CASE LC_Type:
        WHEN "1" THEN DO:
             ASSIGN LC_FileName = GC_Dir + "PolList.prn".
             CASE LC_Order:
                  WHEN "1" THEN RUN ListingByPol.
                  WHEN "2" THEN RUN ListingByPIN.
                  WHEN "3" THEN DO:
                       IF LC_RecType = "0" OR
                          (LC_RecType = "1" AND
                           LC_PolSCod < "3") THEN DO:
                           RUN ListingByAgt.
                       END.
                       ELSE DO:
                           ASSIGN LC_FileName = GC_Dir + "RenewList.prn".
                           RUN RenewalByAgt.
                       END.
                   END.
                  WHEN "4" THEN RUN ListingByCol.
             END CASE.
        END.
        WHEN "2" THEN DO:
             LC_FileName = GC_Dir + "BTechSht.prn".
             RUN VALUE(LC_Program) (LC_FileName, 0).
        END.
        WHEN "3" THEN DO:
             LC_FileName = GC_Dir + "DueFrom.prn".
             RUN PrintDueFrom.
        END.
        WHEN "4" THEN DO:
             ASSIGN LC_FileName = GC_Dir + "IDCards.txt".
             RUN PrintIDCards.
        END.
        WHEN "5" THEN DO:
             RUN SendToQueue.
        END.
        WHEN "6" THEN DO:
             ASSIGN LC_FileName = GC_Dir + "PolPrem.prn".
             RUN ListPrmByPol.
        END.
  END CASE.
  ENABLE Btn_Print.
  ASSIGN LI_Nbr = LI_SaveNbr.
  DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RenewalByAgt MAIN-FRAME 
PROCEDURE RenewalByAgt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_AGT_TYPE AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
   ASSIGN LI_NbrPrinted = 0
          LI_NProd = 0
          LC_Entity = "Policies"
          LI_Nbr:LABEL = "Remaining"
          LL_SkipPage = yes.
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes USE-INDEX by-OrderKey NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-POLSERNO.PolSerNo NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK,
       EACH CURRENCY OF POLCOM NO-LOCK
       BREAK BY SUBSTR(T-POLSERNO.OrderKey,1,4)
             BY SUBSTR(T-POLSERNO.OrderKey,5):
       IF FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) THEN DO:
          RUN lib\GetAName.p (SUBSTR(T-POLSERNO.OrderKey,1,4), no, OUTPUT LC_ListSubHdr).
          ASSIGN LC_Agt_Type = POLCOM.Agt_Type.
          FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
          IF AVAIL AGENTS THEN ASSIGN LC_Agt_Type = AGENTS.Agt_Type.
          FIND CODES WHERE CODES.Tbl_Name = "Agent Type" 
                       AND CODES.Code     = LC_Agt_Type NO-LOCK NO-ERROR.
          IF AVAIL CODE  THEN ASSIGN  LC_ListSubHdr = LC_ListSubHdr + "       Agent Type : " + CODES.Eng_Full.
          LC_ListSubHdr = "Agent: " + SUBSTR(T-POLSERNO.OrderKey,1,4) + " - " + LC_ListSubHdr.
          VIEW STREAM R-STREAM FRAME REP-Header.          
          LI_NProd = 0.
       END.
       ASSIGN LI_NProd = LI_NProd + 1
              LI_NbrPrinted = LI_NbrPrinted + 1
              LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
       IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 8) THEN DO:
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
          LL_NewPage = yes.
       END.
       LC_PolicyName = POLCOM.PolicyName.
       RUN GetLossRatio (OUTPUT LD_LossRatio).
       IF LD_LossRatio >= 1000 THEN LD_LossRatio = 999.99.
       RUN GetUnpaid (OUTPUT LD_Unpaid).
       RUN lib\GetPName.p (POLCOM.InsPIN, NO, OUTPUT LC_InsName).
       DISPLAY STREAM R-STREAM
               POLCOM.Agt_Code  WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) OR LL_NewPage    
               POLCOM.PIN  WHEN FIRST-OF(SUBSTR(T-POLSERNO.OrderKey,5)) OR LL_NewPage
               POLCOM.Product   
               POLCOM.Policy_No
               POLCOM.Total_Premium 
               CURRENCY.Cur_Short
               POLCOM.Inception
               POLCOM.Expiry
               POLCOM.Pay_Frq
               LD_LossRatio  WHEN LD_LossRatio <> 0
               LD_Unpaid     WHEN LD_Unpaid > 0
               POLCOM.Col_Code
               LC_PolicyName
               LC_InsName           WHEN POLCOM.PIN <> POLCOM.InsPIN
          WITH FRAME REP-RenewList.
       DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
       IF POLCOM.PIN <> POLCOM.Acc_PIN THEN DO:
          RUN lib\GetPName.p (POLCOM.Acc_PIN, no, OUTPUT LC_PolicyName).
          IF POLCOM.Pay_Mode = "A" THEN
             LC_PolicyName = "A/C:" + TRIM(STRING(POLCOM.Acc_PIN)) + "-" + 
                                      STRING(POLCOM.Acc_PIN_Seq,"99") + " " +
                                      LC_PolicyName.
          ELSE
             LC_PolicyName = TRIM(STRING(POLCOM.Acc_PIN)) + " " + 
                             LC_PolicyName.
          DISPLAY STREAM R-STREAM
                  "Payer:" @ POLCOM.Col_Code
                  LC_PolicyName
             WITH FRAME REP-RenewList.
          DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
       END.
       FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                      AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ADDRESS THEN DO:
          FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                         AND ADDRESS.Adr_Seq = PERSONS.Col_Adr NO-LOCK NO-ERROR.
       END.
       IF AVAILABLE ADDRESS THEN DO:
          IF ADDRESS.Adr_Line1 <> "" THEN DO:
             LC_PolicyName = ADDRESS.Adr_Line1.
             DISPLAY STREAM R-STREAM
                     LC_PolicyName
                WITH FRAME REP-RenewList.
             DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
          END.
          IF ADDRESS.Adr_Line2 <> "" THEN DO:
             LC_PolicyName = ADDRESS.Adr_Line2.
             DISPLAY STREAM R-STREAM
                     LC_PolicyName
                WITH FRAME REP-RenewList.
             DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
          END.
          IF ADDRESS.Adr_Line3 <> "" THEN DO:
             LC_PolicyName = ADDRESS.Adr_Line3.
             DISPLAY STREAM R-STREAM
                     LC_PolicyName
                WITH FRAME REP-RenewList.
             DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
          END.
          IF ADDRESS.Adr_Phone[1] <> "" OR
             ADDRESS.Adr_Phone[2] <> "" OR 
             ADDRESS.Adr_Phone[3] <> "" THEN DO:
             LC_PolicyName = TRIM(ADDRESS.Adr_Phone[1]) +
                             (IF ADDRESS.Adr_Phone[2] <> "" 
                                 THEN (", " + TRIM(ADDRESS.Adr_Phone[2]))
                                 ELSE "") +
                             (IF ADDRESS.Adr_Phone[3] <> "" 
                                 THEN (", " + TRIM(ADDRESS.Adr_Phone[3]))
                                 ELSE "").
             DISPLAY STREAM R-STREAM
                     "Tel:" @ POLCOM.Col_Code
                     LC_PolicyName
                WITH FRAME REP-RenewList.
             DOWN STREAM R-STREAM  WITH FRAME REP-RenewList.
          END.
       END.
       LL_NewPage = no.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,5)) THEN DO:
          DOWN STREAM R-STREAM  1 WITH FRAME REP-RenewList.
       END.
       IF LAST-OF(SUBSTR(T-POLSERNO.OrderKey,1,4)) THEN DO:
          ASSIGN LC_Endors = LC_Entity.
          DOWN STREAM R-STREAM  1 WITH FRAME REP-RenewList.
          DISPLAY STREAM R-STREAM
                  "***"     @ POLCOM.Product
                  LI_NProd  @ POLCOM.Policy_No
                  LC_Endors @ POLCOM.Total_Premium
             WITH FRAME REP-RenewList.
          IF LL_SkipPage THEN DO:
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.
          END.
          ELSE DO:
             DOWN STREAM R-STREAM  1 WITH FRAME REP-RenewList.
          END.
       END.
   END.
   LI_Nbr:LABEL = "#Records".
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveSet MAIN-FRAME 
PROCEDURE SaveSet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll MAIN-FRAME 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_NbrSelected  = 0.
   GET FIRST MAIN-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
      IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                                   AND T-SELECTED.Code = PRODUCT.Product NO-LOCK)
         THEN DO:
         CREATE T-SELECTED.
         ASSIGN T-SELECTED.Code = PRODUCT.Product
                LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT MAIN-BRW NO-LOCK.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectLogic MAIN-FRAME 
PROCEDURE SelectLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_SelCode    AS CHAR  NO-UNDO.
DEF VAR LI_SubSerNo   AS INT   NO-UNDO.
DEF VAR i             AS INT   NO-UNDO.
DEF VAR LC_Header     AS CHAR  NO-UNDO.
DEF VAR j             AS INT   NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Nbr = 0.
   RUN CleanPointers.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   IF LL_Proposals THEN DO:
      ASSIGN LI_Work = NUM-ENTRIES(LC_ProdList)
             LC_ListHdr  = "       PENDING PROPOSALS AS AT: " + STRING(TODAY,"99/99/9999")
             LC_SetSrc   = "P"
             LI_SubSerNo = 0.
      CASE LC_PropType:
           WHEN "N" THEN
                LC_ListHdr  = "  NEW BUSINESS PROPOSALS AS AT: " + STRING(TODAY,"99/99/9999").
           WHEN "E" THEN
                LC_ListHdr  = "     AMENDMENT PROPOSALS AS AT: " + STRING(TODAY,"99/99/9999").
           WHEN "R" THEN 
                LC_ListHdr  = "       RENEWAL PROPOSALS AS AT: " + STRING(TODAY,"99/99/9999").
      END.
      IF LI_User = 0 THEN
         ASSIGN LI_FromUser = 1
                LI_ToUser   = 999999.
      ELSE 
         ASSIGN LI_FromUser = LI_User
                LI_ToUser   = LI_User.
      DISABLE Bn_Select {&LIST-6} WITH FRAME MAIN-FRAME.
      DISPLAY Bn_Stop WITH FRAME MAIN-FRAME.
      HIDE    Bn_Export IN FRAME MAIN-FRAME.
      ENABLE  Bn_Stop WITH FRAME MAIN-FRAME.
      MAIN-LOOP:
      DO i = 1 TO LI_Work:
         LC_Product = ENTRY(i, LC_ProdList).
         FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
         IF NOT AVAILABLE PRODUCT THEN NEXT MAIN-LOOP.
         FOR EACH POLCOM WHERE POLCOM.Rec_Type = "0"
                           AND POLCOM.Product  = LC_Product 
                           AND POLCOM.PIN > 1 
                           AND POLCOM.User_No >= LI_FromUser
                           AND POLCOM.User_No <= LI_ToUser 
                           AND POLCOM.Status_Code >= LC_FromStatus
                           AND POLCOM.Status_Code <= LC_ToStatus NO-LOCK:
             PROCESS EVENTS.
             IF LL_Stopped THEN LEAVE MAIN-LOOP.
             IF LC_Agent <> "" AND 
                POLCOM.Agt_Code <> LC_Agent THEN NEXT.
             CASE LC_PropType:
                  WHEN "N" THEN DO:
                       IF POLCOM.OldSystem THEN NEXT.
                       IF POLCOM.Policy_Seq <> 0 THEN DO:
                          IF NOT (PRODUCT.Category = "M" AND PRODUCT.Open_Cover) THEN NEXT.
                       END.
                   END.
                  WHEN "E" THEN DO:
                       IF POLCOM.OldSystem OR
                          POLCOM.Policy_Seq MODULO 100 = 0 THEN NEXT.
                       IF PRODUCT.Category = "M" AND PRODUCT.Open_Cover THEN NEXT.
                   END.
                  WHEN "R" THEN DO:
                       IF POLCOM.OldSystem OR
                          POLCOM.Policy_Seq = 0 OR
                          (POLCOM.Policy_Seq MODULO 100) <> 0 THEN NEXT.
                       IF PRODUCT.Category = "M" AND PRODUCT.Open_Cover THEN NEXT.
                   END.
             END CASE.
             RUN SetPolicyOrder (LC_Order, OUTPUT LC_OrderKey).
             RUN CreatePointer(POLCOM.Pol_SerNo, LI_SubSerNo, LC_OrderKey).
         END.
      END.
   END.
   ELSE DO:                                   /* Policies */
      IF LD_FromDate = ? OR
         LD_ToDate = ?   OR
         LD_ToDate < LD_FromDate THEN DO:
         MESSAGE "Invalid Dates!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_FromDate.
         RETURN "ERROR".
      END.
      DISABLE Bn_Select {&LIST-6} WITH FRAME MAIN-FRAME.
      DISPLAY Bn_Stop WITH FRAME MAIN-FRAME.
      HIDE    Bn_Export IN FRAME MAIN-FRAME.
      ENABLE  Bn_Stop WITH FRAME MAIN-FRAME.
      ASSIGN LI_Work = NUM-ENTRIES(LC_ProdList)
             LC_ListHdr = "POLICIES ISSUED BETWEEN: " + STRING(LD_FromDate,"99/99/9999") +
                          " AND: " + STRING(LD_ToDate,"99/99/9999").
      MAIN-POL-LOOP:
      DO i = 1 TO LI_Work:
         ASSIGN LC_Work = ENTRY(i, LC_ProdList).
         CASE LC_PolSCod:
              WHEN "1" THEN DO:      /* ISSUED */
                   ASSIGN LC_SetSrc  = "S"
                          LC_ListHdr = "POLICIES ISSUED/AMENDED BETWEEN: ".
                   FIND PRODUCT WHERE PRODUCT.Product = LC_Work NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE PRODUCT THEN NEXT.
                   FIND BRANCH  WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE BRANCH THEN NEXT.
                   FOR EACH SUBFYL  WHERE SUBFYL.Sub_Journal = BRANCH.Sub_Journal 
                                      AND SUBFYL.Issued >= LD_FromDate
                                      AND SUBFYL.Issued <= LD_ToDate 
                                      AND SUBFYL.Product = PRODUCT.Product
                                      AND SUBFYL.Sub_Type <= "3"
                                      AND SUBFYL.FC_Net <> 0 NO-LOCK,
                       EACH POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK:
                       PROCESS EVENTS.
                       IF LL_Stopped THEN LEAVE MAIN-POL-LOOP.
                       RUN CheckScope (SUBFYL.Agt_Code).
                        IF LL_Skip THEN NEXT.
                       LI_SubSerNo = SUBFYL.Sub_SerNo.
                       RUN SetSubfylOrder (LC_Order, OUTPUT LC_OrderKey).
                       RUN CreatePointer(SUBFYL.Pol_SerNo, LI_SubSerNo, LC_OrderKey).
                   END.
              END.
              WHEN "2" THEN DO:      /* CANCELLED */
                   ASSIGN LC_SetSrc   = "P"
                          LC_ListHdr  = "POLICIES CANCELLED BETWEEN: ".
                   FOR EACH POLCOM WHERE POLCOM.Product = LC_Work
                                     AND POLCOM.Rec_Type = "1"
                                     AND POLCOM.Status_Code = "C"
                                     AND POLCOM.Status_Date >= LD_FromDate
                                     AND POLCOM.Status_Date <= LD_ToDate NO-LOCK.
                       PROCESS EVENTS.
                       IF LL_Stopped THEN LEAVE MAIN-POL-LOOP.
                       RUN CheckScope (POLCOM.Agt_Code).
                        IF LL_Skip THEN NEXT.
                       ASSIGN LI_SubSerNo = 0.
                       FIND LAST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                          AND SUBFYL.Policy_No = POLCOM.Policy_No
                                          AND SUBFYL.Sub_Type = "6"
                                          AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
                       IF AVAILABLE SUBFYL THEN LI_SubSerNo = SUBFYL.Sub_SerNo.
                       RUN SetPolicyOrder (LC_Order, OUTPUT LC_OrderKey).
                       RUN CreatePointer(POLCOM.Pol_SerNo, LI_SubSerNo, LC_OrderKey).
                   END.
              END.
              WHEN "3" THEN DO:
                  ASSIGN LI_SubSerNo = 0
                         LC_SetSrc   = "P"
                         LC_ListHdr = "POLICIES EXPIRING BETWEEN: "
                         LC_SelCode = "I,A".
                  DO j = 1 TO NUM-ENTRIES(LC_SelCode):
                      FOR EACH POLCOM WHERE POLCOM.Product     = LC_Work
                                        AND POLCOM.Rec_Type    = "1"
                                        AND POLCOM.Status_Code = ENTRY(j, LC_SelCode)
                                        AND POLCOM.Expiry     >= LD_FromDate
                                        AND POLCOM.Expiry     <= LD_ToDate NO-LOCK.
                           PROCESS EVENTS.
                           IF LL_Stopped THEN LEAVE MAIN-POL-LOOP.
                           RUN CheckScope (POLCOM.Agt_Code).
                           IF LL_Skip THEN NEXT.
                           RUN SetPolicyOrder (LC_Order, OUTPUT LC_OrderKey).
                           RUN CreatePointer(POLCOM.Pol_SerNo, LI_SubSerNo, LC_OrderKey).
                      END.
                  END.
              END.
              WHEN "4" THEN DO:      /* RENEWABLE */
                   ASSIGN LI_SubSerNo = 0
                          LC_SetSrc   = "P"
                          LC_ListHdr = "POLICIES THAT WERE EXPIRED BETWEEN: "
                          LC_SelCode = "X".
                   FOR EACH POLCOM WHERE POLCOM.Product = LC_Work
                                     AND POLCOM.Rec_Type = "1"
                                     AND POLCOM.Status_Code = LC_SelCode
                                     AND POLCOM.Next_Premium >= LD_FromDate
                                     AND POLCOM.Next_Premium <= LD_ToDate NO-LOCK.
                       PROCESS EVENTS.
                       IF LL_Stopped THEN LEAVE MAIN-POL-LOOP.
                       IF (INDEX("HQM", POLCOM.Pay_Frq) > 0 AND
                           MONTH(POLCOM.Next_Premium) <> MONTH(POLCOM.Expiry)) OR
                          (POLCOM.Expiry < LD_FromDate OR
                           POLCOM.Expiry > LD_ToDate) THEN NEXT.
                       RUN CheckScope (POLCOM.Agt_Code).
                        IF LL_Skip THEN NEXT.
                       RUN SetPolicyOrder (LC_Order, OUTPUT LC_OrderKey).
                       RUN CreatePointer(POLCOM.Pol_SerNo, LI_SubSerNo, LC_OrderKey).
                   END.
              END.
         END CASE.
      END.
      ASSIGN LC_ListHdr = LC_ListHdr + STRING(LD_FromDate,"99/99/9999") +
                            " AND: " + STRING(LD_ToDate,"99/99/9999").

   END.
   IF LL_Stopped THEN DO:
      FOR EACH T-POLSERNO:
          DELETE T-POLSERNO.
      END.
   END.
   
   LC_ListSubHdr = (IF LC_Agent = "" THEN "" ELSE "AGENT: " + LC_Agent + " - " + CAPS(LC_AgtDes)) +
                   (IF LI_User  = 0  THEN "" 
                       ELSE (IF LC_Agent = "" 
                                THEN ""
                                ELSE "    -    ") + "USER: " + CAPS(LC_UserDesc)).
   IF NOT LL_Proposals THEN DO:
      CASE LC_Scope:
          WHEN "1" THEN
               LC_Header = "ALL POLICIES.".
          WHEN "2" THEN
               LC_Header = "ACCEPTED BUSINESS ONLY.".
          WHEN "3" THEN
               LC_Header = "WITH FACULTATIVE R/I.".
          WHEN "4" THEN
               LC_Header = "DIRECT BUSINESS ONLY.".
      END CASE.
      LC_ListSubHdr = (IF LC_ListSubHdr <> ""
                          THEN (LC_ListSubHdr + "   -   ")
                          ELSE "") + LC_Header.

      /*IF LC_Scope = "1" THEN
         LC_ListSubHdr = (IF LC_ListSubHdr <> ""
                             THEN (LC_ListSubHdr + "   -   ")
                             ELSE "") + "ALL POLICIES.".
      ELSE
         LC_ListSubHdr = (IF LC_ListSubHdr <> "" 
                             THEN (LC_ListSubHdr + "   -   ")
                             ELSE "") +
                         (IF LC_Scope = "2"
                             THEN "ACCEPTED BUSINESS ONLY."
                             ELSE "WITH FACULTATIVE R/I.").*/
   END.
   DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
   IF LI_Nbr > 0 THEN DO:
      LC_Work = (IF LL_Proposals THEN "Proposals" ELSE "Policies").
      ENABLE Btn_Print Btn_SaveSet WITH FRAME MAIN-FRAME.
      /* IF GL_Develop THEN DO:
         OUTPUT TO VALUE(GC_Dir + "PolSerNo.d").
         FOR EACH T-POLSERNO USE-INDEX BY-OrderKey NO-LOCK:
             EXPORT T-POLSERNO.
         END.
         OUTPUT TO CLOSE.
      END. */
   END.
   ELSE DO:
      DISABLE Btn_Print Btn_SaveSet WITH FRAME MAIN-FRAME.
      LC_Work = (IF LC_RecType = "0" THEN "Proposal" ELSE "Policy").
      MESSAGE "No" LC_Work "was Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   IF LC_SetSrc = "P" THEN DO:
      RUN OpenPolicySet.
   END.
   ELSE DO:
      RUN OpenSubfylSet.
   END.
   ENABLE Bn_Select {&LIST-6} WITH FRAME MAIN-FRAME.
   VIEW    Bn_Export IN FRAME MAIN-FRAME.
   HIDE Bn_Stop IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SendToQueue MAIN-FRAME 
PROCEDURE SendToQueue :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_What     AS CHAR NO-UNDO.
DEF VAR LC_SDocType AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS ("S" + GC_Station + LC_DocType) NO-LOCK) THEN DO:
      MESSAGE "At least One Printing Session is Still Pending" SKIP
              "         Confirmation in the Print Queue!" SKIP(1)
              "Please Confirm ALL Pending Sessions and Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   LC_SDocType = LC_DocType.
   IF LC_DocType = "01" THEN DO:
      ASSIGN LL_Work = no LC_What = "4".
      RUN util\InpRadio.w ("23", "Send Query to Print Queue...",
                           "Send Policies and Receipts,Send Policy Renewals Receipts Only,Send Frequency Premium Receipts Only,Do Nothing - Changed my Mind|1,2,3,4",
                           "- Send Policies and Receipts will Send ALL New and Renewed Policies along with their Receipts," + chr(10) +
                           "- Send Policy Renewals... will Send Only Renewed Policies RECEIPTS," + chr(10) +
                           "- Send Frequency Premium... will Send Frequency Premium Receipts Only.",
                           INPUT-OUTPUT LC_What,
                           INPUT-OUTPUT LL_Work).
      IF LL_Work OR LC_What = "4" THEN RETURN "ERROR".
      IF LC_What > "1" THEN LC_DocType = "03".
   END.
   ELSE DO:
      MESSAGE "Sure you want to Send Selected Documents" SKIP
              "              to the Print Queue?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN RETURN "".
   END.
   LC_Program = GetProgram("insur\reports\SendToQ.p", GL_Develop).
   FOR EACH T-POLSERNO WHERE T-POLSERNO.ToPrint = yes 
                         AND T-POLSERNO.SubSerNo > 0 NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNO = T-POLSERNO.PolSerNo NO-LOCK,
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-POLSERNO.SubSerNo NO-LOCK:
       CASE LC_What:
            WHEN "1" THEN DO:
                 IF SUBFYL.Sub_Type = "3" THEN NEXT.
             END.
            WHEN "2" THEN DO:
                 IF NOT (SUBFYL.Sub_Type = "1" AND
                         ((POLCOM.Policy_Seq MODULO 100) = 0) AND
                         SUBFYL.Pay_Mode <> "K") THEN NEXT.
             END.
            WHEN "3" THEN DO:
                 IF SUBFYL.Sub_Type <> "3" OR
                    SUBFYL.Pay_Mode = "K" THEN NEXT.
             END.
       END CASE.
       RUN VALUE(LC_Program) (BUFFER POLCOM,
                              LC_DocType,
                              T-POLSERNO.SubSerNo, ""). 
       LI_Nbr = LI_Nbr - 1.
       DISPLAY LI_Nbr WITH FRAME MAIN-FRAME.
   END.
   LC_DocType = LC_SDocType.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEndorsement MAIN-FRAME 
PROCEDURE SetEndorsement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LD_StatusDate = POLCOM.Status_Date.
   IF LL_Proposals THEN DO:
      IF POLCOM.Policy_Seq = 0 THEN DO:
         LC_Endors = "  NEW".
         IF POLCOM.OldSystem THEN LC_Endors = "**OLD**".
      END.
      ELSE DO:
         IF (POLCOM.Policy_Seq MODULO 100) = 0 THEN DO:
             IF PRODUCT.Category = "M" AND
                PRODUCT.Open_Cover THEN DO:
                LC_Endors = "Crt#" + STRING(POLCOM.Policy_Seq,">>>9").
             END.
             ELSE DO:
                IF POLCOM.Issued <> ? AND
                   POLCOM.Proposal > 0 AND
                   POLCOM.Proposal = POLCOM.Endors_No THEN DO:
                   ASSIGN LC_Endors = TRIM(STRING(POLCOM.Proposal,">>>>>>>9"))
                          LC_Status = "I"
                          LD_StatusDate = POLCOM.Issued
                          LI_Days = 0.
                END.
                ELSE DO:
                   LC_Endors = "    R#" + SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2).
                END.
             END.
         END.
         ELSE DO:
             IF PRODUCT.Category = "M" AND
                PRODUCT.Open_Cover THEN
                LC_Endors = "Crt#" + STRING(POLCOM.Policy_Seq,">>>9").
             ELSE
                LC_Endors = "Amendmt".
         END.
         IF POLCOM.OldSystem THEN LC_Endors = "**OLD**".
      END.
   END.
   ELSE DO:
      LC_Endors = TRIM(STRING(POLCOM.Endors_No, ">>>>>>>>")).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program     = GetProgram("insur\reports\TechShet.w", GL_Develop)
          LI_FromUser    = GI_UserNo
          LI_ToUser      = GI_UserNo
          LC_FromProduct = ""
          LC_ToProduct   = "ZZZ"
          LD_FromDate    = DATE(MONTH(TODAY), 1, YEAR(TODAY))
          LD_ToDate      = TODAY
          LC_FromStatus = "0"
          LC_ToStatus   = "9"
          LL_Proposals  = yes
          LC_SCodes     = "01234569ACIRX"
          LC_Statuses   = "*MWE2R3>ACIDX"
          LC_UnitsCodes = ""
          LC_PrpDesc    = "*=Error, M=Missing Doc, W=Waiting/Client, E=Needs Eval, 2=w/2nd u/w, R=Waiting R/I, 3=w/3rd u/w, >=Ready to Issue, I=Issued"
          LC_PolDesc    = "I=In Force, A=Amended, C=Cancelled, D=Declined, X=Expired"
          LC_Order      = "1".      /* Default to Product/PolicyNo */
   FOR EACH PRODUCT /* WHERE PRODUCT.Group_Pol = no 
                       OR PRODUCT.Prod_Scod <> "X" */ NO-LOCK:
       IF LOOKUP(PRODUCT.Issue_Unit, LC_UnitsCodes) = 0 THEN
          ASSIGN LC_UnitsCodes = LC_UnitsCodes + "," + PRODUCT.Issue_Unit.
   END.
   IF LC_UnitsCodes = "" THEN DO:
      MESSAGE "Could Not Find any Issuing Unit!" SKIP(1)
              "   IMS.2 Setup is Incomplete." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   LC_UnitsCodes = SUBSTR(LC_UnitsCodes,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPolicyOrder MAIN-FRAME 
PROCEDURE SetPolicyOrder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\reports\SetOrder.i "POLCOM"}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPrint MAIN-FRAME 
PROCEDURE SetPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_RecType = "0" THEN DO:
      ASSIGN LC_Type = (IF LC_Type = "3" THEN "1" ELSE LC_Type)
             LC_Query = ""
             LL_Work = LC_Type:DISABLE("Due From")
             LL_Work = LC_Type:DISABLE("ID Cards")
             LL_Work = LC_Type:DISABLE("Send to Print Queue").
      DISPLAY LC_Type WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      CASE LC_PolSCod:
           WHEN "1" THEN DO:        /* Issued */
                ASSIGN LC_DocType = "01"
                       LL_Work = LC_Type:ENABLE("Due From")
                       LL_Work = LC_Type:ENABLE("ID Cards")
                       LL_Work = LC_Type:ENABLE("Send to Print Queue").
           END.
           WHEN "2" THEN DO:        /* Cancelled */
                ASSIGN LC_DocType = "11"
                       LL_Work = LC_Type:DISABLE("Due From")
                       LL_Work = LC_Type:DISABLE("ID Cards")
                       LL_Work = LC_Type:ENABLE("Send to Print Queue").
           END.
           WHEN "3" OR
           WHEN "4" THEN DO:        /* Exipring on.. */
                ASSIGN LC_DocType = ""
                       LL_Work = LC_Type:DISABLE("Due From")
                       LL_Work = LC_Type:DISABLE("ID Cards")
                       LL_Work = LC_Type:DISABLE("Send to Print Queue").
           END.
      END CASE.
      IF LC_Scope = "2" THEN
         ASSIGN LL_Work = LC_Type:DISABLE("Due From")
                LL_Work = LC_Type:DISABLE("ID Cards").
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQuery MAIN-FRAME 
PROCEDURE SetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE LC_Select:
        WHEN "B" THEN DO:
             HIDE ACC-BRW UNITS-BRW IN FRAME MAIN-FRAME.
             DISPLAY BRANCH-BRW WITH FRAME MAIN-FRAME.
             ENABLE  BRANCH-BRW WITH FRAME MAIN-FRAME.
             LC_Branch = "".
             APPLY "ENTRY" TO BRANCH-BRW.
        END.
        WHEN "A" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW IN FRAME MAIN-FRAME.
             DISPLAY ACC-BRW WITH FRAME MAIN-FRAME.
             ENABLE  ACC-BRW WITH FRAME MAIN-FRAME.
             LC_AccDest = "".
             APPLY "ENTRY" TO ACC-BRW.
        END.
        WHEN "U" THEN DO:
             HIDE BRANCH-BRW ACC-BRW IN FRAME MAIN-FRAME.
             DISPLAY UNITS-BRW WITH FRAME MAIN-FRAME.
             ENABLE  UNITS-BRW WITH FRAME MAIN-FRAME.
             LC_Unit = "".
             APPLY "ENTRY" TO UNITS-BRW.
        END.
        WHEN "P" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW ACC-BRW IN FRAME MAIN-FRAME.
             OPEN QUERY MAIN-BRW
                    FOR EACH PRODUCT NO-LOCK.
             MAIN-BRW:TOOLTIP = "All Insurance Products".
             APPLY "ENTRY" TO MAIN-BRW.
        END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSubfylOrder MAIN-FRAME 
PROCEDURE SetSubfylOrder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\reports\SetOrder.i "SUBFYL"}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "Sure you wanr to Stop the Running Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Stop Query Process..."
    UPDATE LL_Stopped.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRecord MAIN-FRAME 
PROCEDURE UpdateRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LR_Recid = (IF LC_SetSrc = "P" THEN LR_POLRecid ELSE LR_SUBRecid).
   FIND T-POLSERNO WHERE RECID(T-POLSERNO) = LR_Recid EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-POLSERNO THEN DO:
      T-POLSERNO.ToPrint = NOT T-POLSERNO.ToPrint.
      FIND T-POLSERNO WHERE RECID(T-POLSERNO) = LR_Recid NO-LOCK NO-ERROR.
   END.
   IF LC_SetSrc = "P" THEN DO:
      POLSET-BRW:REFRESH().
      APPLY "ENTRY" TO POLSET-BRW.
   END.
   ELSE DO:
      SUBSET-BRW:REFRESH().
      APPLY "ENTRY" TO SUBSET-BRW.
   END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

