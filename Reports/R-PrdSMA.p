/*------------------------------------------------------------------------
         File: reports\R-PrdSMA.p
  Description: Insurance Components
       Author: N. Salloum
 
------------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER P_Product AS CHAR NO-UNDO.
DEF INPUT PARAMETER P_StrNo   AS INT  NO-UNDO.

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "ProdSMA"
&SCOPED-DEFINE REP_DESC     "Product Subject Assured Design"
&SCOPED-DEFINE REP_TABLE    PRODSMA
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "reports\reports.prl"
&SCOPED-DEFINE PROG_NAME    "ProdSMA"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "reports\reports.prl"

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO.
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

/* Set the report parameters: */
FIND PRODUCT WHERE PRODUCT.Product = P_Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN
    LC_RepLib = {&REP_LIB}
    LC_RepName = {&Rep_Name}
    LC_Title = PRODUCT.Prod_Desc + " Strategy: " + TRIM(STRING(P_StrNo,">>>9"))
    LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
    LC_Filter = "PRODSMA.Product = " + '"' + P_Product + '" AND PRODSMA.Str_No = ' + TRIM(STRING(P_StrNo,">>>9"))
    /* String separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
    LC_OtherParameters = "SubTitle = " + LC_Title
    LI_Copies = 0. /* Set to 0 to enable the user to choose */

/* Call the report engine routine */
run util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                    LC_FilterType, LC_Filter, 
                    LC_OtherParameters, LI_Copies).
