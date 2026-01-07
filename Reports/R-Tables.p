/*------------------------------------------------------------------------
         File: reports\R-Tables.p
  Description: System Tables & Codes
       Author: E. Irani
 
------------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER P_TableNames  AS CHAR NO-UNDO.
DEF INPUT PARAMETER P_Title       AS CHAR NO-UNDO.

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "SysTables"
&SCOPED-DEFINE REP_DESC     "System Tables and Codes"
&SCOPED-DEFINE REP_TABLE    TABLES
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "reports\reports.prl"
&SCOPED-DEFINE PROG_NAME    "R-TABLES.P"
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
ASSIGN
    LC_RepLib = {&REP_LIB}
    LC_RepName = {&Rep_Name}
    LC_Title = (IF P_Title <> "" THEN P_Title
                   ELSE (IF NUM-ENTRIES(P_TableNames) = 1 
                            THEN ("System Table: " + P_TableNames)
                            ELSE "System Tables..."))
    LC_FilterType = "O"     /* O=Override   E=Entire report  S=use report filter   ?=get input from user */
    LC_Filter = "LOOKUP(CODES.Tbl_Name, " + '"'+ P_TableNames + '") > 0'
    /* String separated with CHR(10) ex: "SubTitle = testing" + chr(10) + "username = elie" ... */
    LC_OtherParameters = "SubTitle = " + P_Title
    LI_Copies = 0. /* Set to 0 to enable the user to choose */

/* Call the report engine routine */
run util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                    LC_FilterType, LC_Filter, 
                    LC_OtherParameters, LI_Copies).
