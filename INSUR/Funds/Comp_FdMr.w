&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-FUNDMR_DET NO-UNDO LIKE FUNDMR_DET.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\gl\ACSOA.w
Description: 3rd-Party Statement of A/c
 Parameters: Input BUFFER ACCOUNTS
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\getprog.i}
/*{insur\funds\gen_actg.i NEW}*/

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PC_OPTION   AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_OPTION    AS CHAR INIT "M" NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */
/*{insur\funds\gen_actg.i NEW}*/

DEF NEW SHARED TEMP-TABLE A-ORDTRN NO-UNDO LIKE ORDTRN.
DEF NEW SHARED TEMP-TABLE t-fundmr NO-UNDO LIKE fundmr.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LC_LC        AS CHAR    NO-UNDO.
DEF VAR LD_PEOM      AS DATE    NO-UNDO.
DEF VAR LC_msg       AS CHAR    NO-UNDO.
DEF VAR LC_LstFd     AS CHAR    NO-UNDO.

DEF BUFFER B-CURRENCY FOR CURRENCY.
DEF VAR LD_LST_DATE AS DATE NO-UNDO.

{incl\DQ-LOOKUP.I}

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
&Scoped-define INTERNAL-TABLES T-FUNDMR_DET FUNDS PRODUCT CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-FUNDMR_DET.FundCode + " / " + FUNDS.FundDesc ~
IF AVAILABLE PRODUCT THEN (T-FUNDMR_DET.Product + " / " + PRODUCT.Prod_Desc) ELSE "" ~
CURRENCY.Cur_Short T-FUNDMR_DET.FD_Unit_Bal T-FUNDMR_DET.MR_Value ~
Compt_Local() T-FUNDMR_DET.MR_Rate T-FUNDMR_DET.FD_Value_Bal 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-FUNDMR_DET ~
      WHERE T-FUNDMR_DET.MR_TYPE = PC_OPTION ~
 AND T-FUNDMR_DET.MR_DATE = F_DATE NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-FUNDMR_DET.FundCode NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = T-FUNDMR_DET.Product OUTER-JOIN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-FUNDMR_DET.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-FUNDMR_DET ~
      WHERE T-FUNDMR_DET.MR_TYPE = PC_OPTION ~
 AND T-FUNDMR_DET.MR_DATE = F_DATE NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = T-FUNDMR_DET.FundCode NO-LOCK, ~
      EACH PRODUCT WHERE PRODUCT.Product = T-FUNDMR_DET.Product OUTER-JOIN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-FUNDMR_DET.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-FUNDMR_DET FUNDS PRODUCT CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-FUNDMR_DET
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW FUNDS
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS F_DATE MAIN-BRW Bn_Compute Bn_print Bn_ACTG ~
Bn_PRDET Btn_OK Bn_FdRate 
&Scoped-Define DISPLAYED-OBJECTS F_DATE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_DATE 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD Compt_Local Main-Dlg 
FUNCTION Compt_Local RETURNS DECIMAL
  ( /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ACTG 
     LABEL "&Generate Accounting" 
     SIZE 25 BY 1
     FONT 4.

DEFINE BUTTON Bn_Compute 
     LABEL "&Compute" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Bn_FdRate 
     LABEL "Update F/I Rate..." 
     SIZE 22 BY 1
     FONT 4.

DEFINE BUTTON Bn_PRDET 
     LABEL "Print &Detail" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Bn_print 
     LABEL "&Print Summary" 
     SIZE 17 BY 1
     FONT 4.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE VARIABLE f_bal_loc AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<<<<<<<<":U INITIAL 0 
     LABEL "Total In" 
      VIEW-AS TEXT 
     SIZE 23 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE F_DATE AS DATE FORMAT "99/99/9999" 
     LABEL "As Of" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE F_DES AS CHARACTER FORMAT " X(300)":U INITIAL "        Computing  Mathematical  Reserve  Please  Wait...." 
      VIEW-AS TEXT 
     SIZE 79 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 132 BY 1.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-FUNDMR_DET, 
      FUNDS, 
      PRODUCT, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-FUNDMR_DET.FundCode + " / " + FUNDS.FundDesc COLUMN-LABEL "Fund Name" FORMAT "X(40)":U
            WIDTH 30.2
      IF AVAILABLE PRODUCT THEN (T-FUNDMR_DET.Product + " / " + PRODUCT.Prod_Desc) ELSE "" COLUMN-LABEL "Product" FORMAT "x(40)":U
            WIDTH 30.2
      CURRENCY.Cur_Short COLUMN-LABEL "C~\Y" FORMAT "X(5)":U WIDTH 7.2
      T-FUNDMR_DET.FD_Unit_Bal COLUMN-LABEL "To Date Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            WIDTH 16.2
      T-FUNDMR_DET.MR_Value COLUMN-LABEL "To Date Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
      Compt_Local() COLUMN-LABEL "Amount In Local" FORMAT "->>>,>>>,>>>,>>9.99":U
      T-FUNDMR_DET.MR_Rate COLUMN-LABEL "To Date Rate" FORMAT "->>>,>>>,>>9.9<<<<<<":U
      T-FUNDMR_DET.FD_Value_Bal COLUMN-LABEL "Cost Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 132 BY 14.76
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     F_DATE AT ROW 1.62 COL 9.6 COLON-ALIGNED
     MAIN-BRW AT ROW 3.38 COL 3 HELP
          "Statement of A/c"
     Bn_Compute AT ROW 1.71 COL 25.6 HELP
          "Compute"
     Bn_print AT ROW 1.71 COL 92.6 HELP
          "Print Summary"
     Bn_ACTG AT ROW 1.71 COL 66.6 HELP
          "Generate Accounting"
     Bn_PRDET AT ROW 1.71 COL 110.4 HELP
          "Print Detail"
     Btn_OK AT ROW 1.52 COL 128 HELP
          "Close Window"
     F_DES AT ROW 18.33 COL 3 NO-LABEL
     f_bal_loc AT ROW 18.38 COL 110 COLON-ALIGNED
     Bn_FdRate AT ROW 1.71 COL 43.6 HELP
          "Update Funds Rates"
     RECT-158 AT ROW 1.24 COL 3
     SPACE(1.19) SKIP(16.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Compute Mathematical Reserve / Fair Value Change":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-FUNDMR_DET T "NEW SHARED" NO-UNDO ims FUNDMR_DET
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW F_DATE Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN f_bal_loc IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       f_bal_loc:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN F_DATE IN FRAME Main-Dlg
   1                                                                    */
/* SETTINGS FOR FILL-IN F_DES IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       F_DES:HIDDEN IN FRAME Main-Dlg           = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 3
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-FUNDMR_DET,ims.FUNDS WHERE Temp-Tables.T-FUNDMR_DET ...,ims.PRODUCT WHERE Temp-Tables.T-FUNDMR_DET ...,ims.CURRENCY WHERE Temp-Tables.T-FUNDMR_DET ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",, OUTER,"
     _Where[1]         = "Temp-Tables.T-FUNDMR_DET.MR_TYPE = PC_OPTION
 AND Temp-Tables.T-FUNDMR_DET.MR_DATE = F_DATE"
     _JoinCode[2]      = "ims.FUNDS.FundCode = Temp-Tables.T-FUNDMR_DET.FundCode"
     _JoinCode[3]      = "ims.PRODUCT.Product = Temp-Tables.T-FUNDMR_DET.Product"
     _JoinCode[4]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-FUNDMR_DET.Cur_Code"
     _FldNameList[1]   > "_<CALC>"
"T-FUNDMR_DET.FundCode + "" / "" + FUNDS.FundDesc" "Fund Name" "X(40)" ? ? ? ? ? ? ? no "Fund Name or Description" no no "30.2" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF AVAILABLE PRODUCT THEN (T-FUNDMR_DET.Product + "" / "" + PRODUCT.Prod_Desc) ELSE """"" "Product" "x(40)" ? ? ? ? ? ? ? no ? no no "30.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C\Y" "X(5)" "character" ? ? ? ? ? ? no ? no no "7.2" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-FUNDMR_DET.FD_Unit_Bal
"T-FUNDMR_DET.FD_Unit_Bal" "To Date Units" ? "decimal" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-FUNDMR_DET.MR_Value
"T-FUNDMR_DET.MR_Value" "To Date Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"Compt_Local()" "Amount In Local" "->>>,>>>,>>>,>>9.99" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-FUNDMR_DET.MR_Rate
"T-FUNDMR_DET.MR_Rate" "To Date Rate" "->>>,>>>,>>9.9<<<<<<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-FUNDMR_DET.FD_Value_Bal
"T-FUNDMR_DET.FD_Value_Bal" "Cost Value" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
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
ON END-ERROR OF FRAME Main-Dlg /* Compute Mathematical Reserve / Fair Value Change */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Compute Mathematical Reserve / Fair Value Change */
DO:
  RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Compute Mathematical Reserve / Fair Value Change */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ACTG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ACTG Main-Dlg
ON CHOOSE OF Bn_ACTG IN FRAME Main-Dlg /* Generate Accounting */
DO:
  DEF VAR LC_param      AS CHAR     NO-UNDO.
  DEF VAR LL_Work       AS LOG      NO-UNDO.
  DEF VAR LD_CALC_DATE  AS DATE     NO-UNDO.
  DEF VAR LC_DOCSRC     AS CHAR     NO-UNDO.
  ASSIGN LD_CALC_DATE  = TODAY
         LC_DOCSRC     = (IF PC_OPTION = "M" THEN "MR" ELSE "FV").
  FIND FIRST T-FUNDMR WHERE T-FUNDMR.MR_TYPE   = PC_OPTION
                        AND T-FUNDMR.MR_Status <> "C" NO-LOCK NO-ERROR.
  IF AVAILABLE T-FUNDMR THEN RETURN "".
  IF F_DATE = LD_PEOM THEN DO:
     LL_Work = no.
     MESSAGE "Generating Accounting as of The End Of Previous Month, Proceed?" 
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
             UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
     ASSIGN LD_CALC_DATE = LD_PEOM.
  END.
  ELSE DO:
     LL_Work = no.
     MESSAGE "Generating Accounting Proceed With The Operation?" 
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
             UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
  END.
  
  ASSIGN LC_PARAM = "TYPE = " + PC_OPTION + "#" +
                    "PROCS_DATE = "  + STRING(f_date)       + "#" +
                    "ACTG_DATE = "   + STRING(LD_CALC_DATE) + "#".
  RUN insur\funds\GEN_FUND_ACTG.P(LC_DOCSRC,LC_PARAM).
  IF RETURN-VALUE <> "" THEN DO:
     MESSAGE RETURN-VALUE.
     RETURN NO-APPLY.
  END.
  RUN COPY_file.
  APPLY "CHOOSE" TO Btn_OK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute Main-Dlg
ON CHOOSE OF Bn_Compute IN FRAME Main-Dlg /* Compute */
DO: 
  DEF VAR LC_MSG       AS CHAR    INIT "" NO-UNDO.
  DEF VAR LL_CANCEL    AS CHAR    INIT NO NO-UNDO.
  DEF VAR LD_TOT       AS DEC             NO-UNDO.
  ASSIGN F_DES:SCREEN-VALUE = (IF PC_OPTION = "M" 
                               THEN "        Computing  Mathematical  Reserve  Please  Wait...."
                               ELSE "        Computing  Fair  Value  Change   Please  Wait....")
         f_Des:VISIBLE      = YES.
         F_DES:SCREEN-VALUE = (IF PC_OPTION = "M" 
                               THEN "        Computing  Mathematical  Reserve  Please  Wait...."
                               ELSE "        Computing  Fair  Value  Change   Please  Wait....").
    RUN CK_UPDATE.
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE.
       RETURN NO-APPLY.
    END.
    CASE PC_OPTION:
      WHEN "M" THEN DO:
          RUN INSUR\FUNDS\COMPUTMR-det.P(F_DATE,"M",OUTPUT LC_MSG).
          IF LC_MSG <> "" THEN DO:
               RUN UTIL\INPEDIT.W("Error Message", "Computing Mathematical Reserve", INPUT-OUTPUT LC_msg, 
                                   INPUT-OUTPUT ll_cancel).
               ASSIGN f_des:VISIBLE = NO.
               RETURN "error".
          END.
          ASSIGN f_des:VISIBLE = NO.
      END.
      WHEN "F" THEN DO:
          RUN INSUR\FUNDS\COMPUTFV.P(F_DATE,"M","",OUTPUT LC_MSG).
          IF LC_MSG <> "" THEN DO:
               RUN UTIL\INPEDIT.W("Error Message", "Computing Fair Value Change", INPUT-OUTPUT LC_msg, 
                                   INPUT-OUTPUT ll_cancel).
               ASSIGN f_des:VISIBLE = NO.
               RETURN "error".
          END.
          ASSIGN f_des:VISIBLE = NO.

      END.
  END.
  RUN OpenQuery.
  RUN CALC_TOT(OUTPUT LD_TOT).
  ASSIGN f_bal_loc:VISIBLE = YES
         F_BAL_LOC:SCREEN-VALUE = STRING(LD_TOT,"->>>,>>>,>>>,>>9.99")
         F_BAL_LOC.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FdRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FdRate Main-Dlg
ON CHOOSE OF Bn_FdRate IN FRAME Main-Dlg /* Update F/I Rate... */
DO:
   RUN UpdateFdRate.
   FOR EACH T-FUNDMR_DET:
       DELETE T-FUNDMR_DET.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PRDET
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRDET Main-Dlg
ON CHOOSE OF Bn_PRDET IN FRAME Main-Dlg /* Print Detail */
DO:
    DEF VAR LC_REPNAME AS CHAR NO-UNDO.
    DEF VAR LC_filedoc  AS CHAR NO-UNDO.

    RUN LIB\GETPARAM.P("_SYSTEM.INI","_documents-dir",OUTPUT LC_filedoc).
    IF RETURN-VALUE <> "" OR LC_filedoc = "" THEN do:
       MESSAGE "Could not Define Documents Directory".
       RETURN NO-APPLY.
    END.
    lc_filedoc = lc_filedoc + "\FUNDMR\".

    HIDE FRAME Main-Dlg.
    ASSIGN LC_RepName  = LC_filedoc + "MR" + STRING(YEAR(F_DATE),"9999") + 
                                             STRING(MONTH(F_DATE),"99") + 
                                             STRING(DAY(F_DATE),"99") + ".PRN".
    RUN util\ViewFilD.w (LC_RepName).
    VIEW FRAME Main-Dlg.
    RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_print Main-Dlg
ON CHOOSE OF Bn_print IN FRAME Main-Dlg /* Print Summary */
DO:
    DEF VAR LC_SORT     AS CHAR     NO-UNDO.

/*     FIND T-FUNDMR WHERE T-FUNDMR.MR_TYPE = "M" AND T-FUNDMR.MR_DATE = F_DATE NO-LOCK NO-ERROR. */
/*     IF AVAILABLE T-FUNDMR THEN RUN insur\funds\prt_fndmr.p(pc_option,F_date,LC_sort,"*").      */
    ASSIGN LC_SORT = "F".
    RUN insur\funds\prt_fndmr.p(pc_option,F_date,LC_sort,"*").

    /*RUN UPDATE_BUTTONS.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f_bal_loc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f_bal_loc Main-Dlg
ON LEAVE OF f_bal_loc IN FRAME Main-Dlg /* Total In */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_DATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DATE Main-Dlg
ON ENTRY OF F_DATE IN FRAME Main-Dlg /* As Of */
DO:
  RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DATE Main-Dlg
ON LEAVE OF F_DATE IN FRAME Main-Dlg /* As Of */
DO:
    DEF BUFFER B-FUNDMR  FOR FUNDMR.
    ASSIGN {&SELF-NAME}
           LD_LST_DATE = 01/01/2000.
    
    RUN DELETE-TEMP.
    ASSIGN f_bal_loc:SCREEN-VALUE = ""
           f_bal_loc
           f_bal_loc:VISIBLE      = NO.
    FIND LAST FUNDMR WHERE FUNDMR.MR_TYPE = PC_OPTION  NO-LOCK NO-ERROR.
    IF AVAILABLE FUNDMR THEN ASSIGN LD_LST_DATE = FUNDMR.MR_DATE.
    IF f_date <= LD_LST_DATE THEN DO:
        FIND B-FUNDMR WHERE B-FUNDMR.MR_TYPE   = PC_OPTION 
                        AND B-fundmr.mr_date   = f_date
                         NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-fundmr THEN DO:
            MESSAGE "Date Must be Greater Then : " + STRING(LD_LST_DATE,"99/99/9999") SKIP
                    "Or Equal To A Previous One".
            ASSIGN f_date:SCREEN-VALUE = STRING(TODAY,"99/99/9999")
                   f_date.
            RUN OpenQuery.
            RETURN NO-APPLY.
        END.
    END.
    IF F_DATE > TODAY /*+ 365*/ THEN DO:
        MESSAGE "Date Must be Less Or Equal Then : " + STRING(TODAY,"99/99/9999").
        ASSIGN f_date:SCREEN-VALUE = STRING(TODAY,"99/99/9999")
               f_date.
        RUN OpenQuery.
        RETURN NO-APPLY.
    END.
    RUN CK_UPDATE.
    RUN OpenQuery.
    APPLY "ENTRY" TO BN_COMPUTE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_DES
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_DES Main-Dlg
ON LEAVE OF F_DES IN FRAME Main-Dlg
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/* FIND T-FUNDMR WHERE T-FUNDMR.MR_TYPE = "M"                       */
/*                 AND T-FUNDMR.MR_DATE = PD_DATE NO-LOCK NO-ERROR. */
/* IF NOT AVAILABLE T-FUNDMR THEN RETURN "ERROR".                   */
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

       ASSIGN MAIN-REC = ?
              f_des:VISIBLE = NO
              F_DES  = "        Computing  Mathematical  Reserve  Please  Wait...."
              F_DATE:SCREEN-VALUE  = STRING(TODAY,"99/99/9999")
              F_DATE
              FRAME Main-Dlg:TITLE = "Compute " +
                                     (IF PC_Option = "M"
                                         THEN "Mathematical Reserves..."
                                         ELSE "Fair Value Change...").
   RUN prev_eom.
   RUN UPDATE_BUTTONS.
   RUN enable_UI.
   APPLY "ENTRY" TO F_DATE.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CALC_TOT Main-Dlg 
PROCEDURE CALC_TOT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER LD_BAL_LOC  AS DEC  NO-UNDO.
DEF VAR LC_RATE     AS CHAR NO-UNDO.
DEF VAR LD_RATE     AS DEC  NO-UNDO.

ASSIGN LD_BAL_LOC = 0.
FIND T-FUNDMR WHERE T-FUNDMR.MR_TYPE = PC_OPTION
                AND T-FUNDMR.MR_DATE = F_DATE NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-FUNDMR THEN ASSIGN LD_BAL_LOC = 0.
GET FIRST MAIN-BRW.
DO WHILE AVAILABLE(T-FUNDMR_DET):
    ASSIGN LC_RATE    = DQ-LOOKUP(T-FUNDMR_DET.Cur_Code,  T-FUNDMR.MR_CURLIST, "", "=#") 
           LD_RATE    = DEC(LC_RATE)
           LD_BAL_LOC = LD_BAL_LOC + ROUND(T-FUNDMR_DET.MR_Value * LD_RATE,2).
    GET NEXT MAIN-BRW.
END.
RUN LOCAL_CUR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CK_UPDATE Main-Dlg 
PROCEDURE CK_UPDATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN LC_msg = ""
       LC_lstfd = "".
FOR EACH FUNDS WHERE FUNDS.FundType = "2" NO-LOCK:
    find fundrate where Fundrate.RateYear   = STRING(year(F_DATE),"9999") AND 
                        Fundrate.FundCode   = funds.FUNDCODE AND
                        Fundrate.FundMonth  = month(F_DATE) no-lock no-error. 
    IF NOT AVAILABLE FUNDRATE or FUNDRATE.Updatd_Rate[DAY(F_DATE)] <> "Y"  THEN
       assign Lc_msg = "PLease Update Funds Rate".
    ASSIGN  LC_LstFd = LC_LstFd + "," + FUNDS.FUNDCODE.
END.
ASSIGN LC_LstFd = SUBSTR(LC_LstFd,2). 
RETURN LC_msg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE copy_file Main-Dlg 
PROCEDURE copy_file :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR sourcefilename  AS CHAR     NO-UNDO.
DEF VAR copyfilename    AS CHAR     NO-UNDO.
DEF VAR INTSOURCE       AS CHAR     NO-UNDO.
DEF VAR LC_return       AS CHAR     NO-UNDO.

RUN LIB\GETPARAM.P("_SYSTEM.INI","_documents-dir",OUTPUT LC_RETURN).
IF RETURN-VALUE = "" AND LC_RETURN = "" THEN RETURN "".

ASSIGN  INTSOURCE      = "MR" + STRING(YEAR(F_DATE),"9999") + 
                         STRING(MONTH(F_DATE),"99") + STRING(DAY(F_DATE),"99") + ".PRN"
        sourcefilename = GC_Dir + "MR" + STRING(YEAR(F_DATE),"9999") + 
                         STRING(MONTH(F_DATE),"99") + STRING(DAY(F_DATE),"99") + ".PRN"
        copyfilename   = LC_RETURN + "\fundmr\" + INTSOURCE.
OS-COPY VALUE(sourcefilename) VALUE(copyfilename).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DELETE-TEMP Main-Dlg 
PROCEDURE DELETE-TEMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FOR EACH T-FUNDMR:
        DELETE T-FUNDMR.
    END.
    FOR EACH T-FUNDMR_DET:
        DELETE T-FUNDMR_DET.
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
  DISPLAY F_DATE 
      WITH FRAME Main-Dlg.
  ENABLE F_DATE MAIN-BRW Bn_Compute Bn_print Bn_ACTG Bn_PRDET Btn_OK Bn_FdRate 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOCAL_CUR Main-Dlg 
PROCEDURE LOCAL_CUR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND SYSENV WHERE   SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN DO:
    IF LOCKED SYSENV THEN DO:
        MESSAGE "Please Try Again Later".
        RETURN "error".
    END.
    ELSE DO:
        MESSAGE "Please Contact Your Data Administration".
        RETURN "error".
    END.
END.
ASSIGN LC_lc =   SYSENV.Base_Cur.
DO WITH FRAME MAIN-dlg:
    FIND b-CURRENCY WHERE b-CURRENCY.CUR_CODE = LC_LC NO-LOCK NO-ERROR.
    IF NOT AVAILABLE b-CURRENCY THEN DO:
        IF LOCKED b-CURRENCY THEN MESSAGE "CURRENCY Record Is Locked Please Try Again Later".
                             ELSE MESSAGE "CURRENCY Record Not Available".
        RETURN "error".
    END.
    ASSIGN F_BAL_LOC:LABEL = "Total In " +  b-CURRENCY.Cur_Short.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
def var ld_rate   as dec no-undo.
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
       FOR EACH T-FUNDMR_DET  WHERE T-FUNDMR_DET.MR_TYPE = PC_OPTION
                                AND T-FUNDMR_DET.MR_DATE = F_DATE         NO-LOCK,
           EACH FUNDS    WHERE FUNDS.FundCode    = T-FUNDMR_DET.FundCode  NO-LOCK,
           EACH PRODUCT  WHERE PRODUCT.Product   = T-FUNDMR_DET.Product OUTER-JOIN  NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = T-FUNDMR_DET.Cur_Code  NO-LOCK. 

   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE T-FUNDMR_DET THEN
         MAIN-REC = RECID(T-FUNDMR_DET).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE prev_eom Main-Dlg 
PROCEDURE prev_eom :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_PMPONTH      AS INT      NO-UNDO.
DEF VAR LI_YEAR         AS INT      NO-UNDO.
DEF VAR LI_DAY          AS INT      NO-UNDO.
DEF VAR LD_INTER        AS DATE     NO-UNDO.
DEF VAR Last_day        AS INT      NO-UNDO.
/*
ASSIGN LI_PMPONTH = MONTH(TODAY) - 1
       LI_YEAR    = YEAR(TODAY)
       LI_DAY     = 1
       LD_INTER   = DATE(LI_PMPONTH, LI_DAY , LI_YEAR).
RUN lib\LastDay.p (LD_INTER, OUTPUT Last_day).
ASSIGN LD_PEOM = DATE(LI_PMPONTH, Last_day , LI_YEAR).
*/
ASSIGN LI_PMPONTH = MONTH(TODAY)
       LI_YEAR    = YEAR(TODAY)
       LI_DAY     = 1
       LD_PEOM = DATE(LI_PMPONTH, LI_DAY , LI_YEAR) - 1.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateFdRate Main-Dlg 
PROCEDURE UpdateFdRate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

 /*ASSIGN LC_LstFd = "A,B,GF-LBP,_CA-02".  */
  /* MAIN-dlg:VISIBLE = NO.*/
   HIDE FRAME Main-Dlg.
   RUN INSUR\FUNDS\SetFdRate.w (LC_LstFd,F_DATE) . /* Proc_Date */
    VIEW FRAME Main-Dlg.
   /*ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         Main-DLG:VISIBLE = yes.*/
   /*APPLY "ENTRY" TO MAIN-BRW IN FRAME Main-Dlg.*/

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons Main-Dlg 
PROCEDURE Update_Buttons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    FIND FIRST t-fundmr_det NO-LOCK NO-ERROR.
    ASSIGN Bn_print:SENSITIVE = (AVAILABLE T-FUNDMR_DET)
           Bn_ACTG:SENSITIVE  = (AVAILABLE T-FUNDMR_DET /* AND (F_DATE = TODAY OR F_DATE = LD_PEOM) */
                                 AND NOT CAN-FIND(FIRST T-FUNDMR WHERE T-FUNDMR.MR_TYPE   = PC_OPTION
                                                                   AND T-FUNDMR.MR_Status <> "C"))
           Bn_PRDET:SENSITIVE = (AVAILABLE T-FUNDMR_DET)
           Bn_Compute:SENSITIVE = (f_date <> ?)
           Bn_PRDET:VISIBLE = (pc_option = "M").
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION Compt_Local Main-Dlg 
FUNCTION Compt_Local RETURNS DECIMAL
  ( /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR P_RETURN    AS DEC  NO-UNDO.
DEF VAR LD_BAL      AS DEC  NO-UNDO.
DEF VAR LD_BAL_LOC  AS DEC  NO-UNDO.
DEF VAR LC_RATE     AS CHAR NO-UNDO.
DEF VAR LD_RATE     AS DEC  NO-UNDO.

ASSIGN ld_bal     = 0
       ld_bal_loc = 0
       P_RETURN   = 0.
FIND T-FUNDMR WHERE T-FUNDMR.MR_TYPE = PC_OPTION
                AND T-FUNDMR.MR_DATE = F_DATE NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-FUNDMR THEN RETURN P_RETURN.
ASSIGN LD_BAL     = T-FUNDMR_DET.MR_Value 
       LC_RATE    = DQ-LOOKUP(T-FUNDMR_DET.Cur_Code,  T-FUNDMR.MR_CURLIST, "", "=#") 
       LD_RATE    = DEC(LC_RATE)
       LD_BAL_LOC = ROUND(T-FUNDMR_DET.MR_Value * LD_RATE,2).

ASSIGN P_RETURN = LD_BAL_LOC.
RETURN P_RETURN.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

