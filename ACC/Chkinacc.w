&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE CHECKS NO-UNDO LIKE CFLOWDET.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\CHKINACC.w
Description: Checks In Account 
 Parameters: Output PL_Cancel
     Author: Antoine W. Jabbour 
    Created: 08/12/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}

DEF INPUT  PARAMETER BNK-DESCRIP AS CHAR NO-UNDO.

&SCOPED-DEFINE GL-CHECKS        "_GL-CASH"
&SCOPED-DEFINE GL-CHECKS-SENT   "CHECKS-COLLECTION"
&SCOPED-DEFINE BANKS-ACC        "_GL-BANKS"
&SCOPED-DEFINE BANK-CHARGES     "BANK-CHARGES"

&IF DEFINED(UIB_is_Running) NE 0 &THEN
GL_Develop = yes.
RUN util\SesSetup.p.
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LC_Work1 AS CHAR NO-UNDO.
DEF VAR LI_Work  AS INT  NO-UNDO.
DEF VAR LI_TST  AS INT  NO-UNDO.
DEF VAR LL_Work  AS LOG  NO-UNDO.
DEF VAR LD_Rate  AS DEC  NO-UNDO.
DEF VAR LD_Date  AS DATE NO-UNDO.
DEF VAR LR_WORK           AS RECID            NO-UNDO.
DEF VAR LI_Doc_No         AS INT              NO-UNDO.
DEF VAR LI_DocDetail      AS INT              NO-UNDO.
DEF VAR LI_NbrDetails     AS INT              NO-UNDO.
DEF VAR LD_TotDBLC        AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC        AS DEC              NO-UNDO.
DEF VAR LC_CCurCode       AS CHAR             NO-UNDO.
DEF VAR LC_ChecksGLNo     AS CHAR             NO-UNDO.
DEF VAR LD_CCurRate       AS DEC              NO-UNDO.
DEF VAR LD_CCAmount       AS DEC              NO-UNDO.
DEF VAR LD_OCAmount       AS DEC              NO-UNDO.
DEF VAR LD_LCAmount       AS DEC              NO-UNDO.
DEF VAR LD_FCAmount       AS DEC              NO-UNDO.
DEF VAR LD_LCurRate       AS DEC              NO-UNDO.
DEF VAR LD_AmountLC       AS DEC              NO-UNDO.
DEF VAR LC_OPCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_ACCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_ChargesAcc     AS CHAR             NO-UNDO.
DEF VAR LI_TOTCHK         AS INT              NO-UNDO.
DEF VAR LL_GETVALUE       AS LOG              NO-UNDO.
DEF VAR LR_HdrRecID       AS RECID            NO-UNDO.
DEF VAR LI_CCDec    AS INT   NO-UNDO.
DEF VAR LI_LCDec    AS INT   NO-UNDO.
DEF VAR LI_FCDec    AS INT   NO-UNDO.
DEF VAR LD_CCRate   AS DEC   NO-UNDO.
DEF VAR LD_FCRate   AS DEC   NO-UNDO.


{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME CHECKS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CHECKS CURRENCY

/* Definitions for BROWSE CHECKS-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-CHECKS-BRW CHECKS.ChkNo ~
CURRENCY.Cur_Short +  " "  + Trim(String(CHECKS.CheckAmt, ">>>,>>>,>>>,>>9.99<")) ~
CHECKS.Drawer CHECKS.ChkDate ~
IF (CHECKS.CFStatus = " ") THEN ("      ") ELSE ("In A/C") ~
IF (CHECKS.ChkDate >= CHECKS.ValueDate) THEN ("***") ELSE ("") ~
IF (CHECKS.CFStatus =  "I" ) THEN (String(CHECKS.ValueDate,"99/99/9999")) ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHECKS-BRW 
&Scoped-define QUERY-STRING-CHECKS-BRW FOR EACH CHECKS NO-LOCK, ~
      EACH CURRENCY OF CHECKS NO-LOCK
&Scoped-define OPEN-QUERY-CHECKS-BRW OPEN QUERY CHECKS-BRW FOR EACH CHECKS NO-LOCK, ~
      EACH CURRENCY OF CHECKS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHECKS-BRW CHECKS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-CHECKS-BRW CHECKS
&Scoped-define SECOND-TABLE-IN-QUERY-CHECKS-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-CHECKS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Reference LI_nbrchk LD_ValueDate ~
LI_chksamt LI_BankFees LI_NetInAcc CHECKS-BRW B_Reports B_Help Bn_SelectAll ~
B_Done Bn_Unselect 
&Scoped-Define DISPLAYED-OBJECTS LC_Reference LI_nbrchk LD_ValueDate ~
LI_chksamt LI_BankFees LI_NetInAcc LI_DESTBK LC_DestName LC_Curdes ~
LI_totamt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_SelectAll 
     LABEL "Select All Checks" 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Unselect 
     LABEL "Unselect All Checks" 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "Commit":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Commit Transaction"
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Done 
     LABEL "Cancel":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Cancel Transaction"
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Curdes AS CHARACTER FORMAT "X(50)":U 
     LABEL "Currency" 
     VIEW-AS FILL-IN 
     SIZE 34.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_DestName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73.6 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Reference AS CHARACTER FORMAT "X(25)":U 
     LABEL "Ref:" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 29.8 BY 1.05 TOOLTIP "Bank Advice Reference"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_ValueDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Value Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_BankFees AS DECIMAL FORMAT ">>>,>>9.99<":U INITIAL 0 
     LABEL "- Collection Fees" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.8 BY 1.05 TOOLTIP "Bank Advice Amount"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_chksamt AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.8 BY 1.05 TOOLTIP "Bank Advice Amount"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DESTBK AS INTEGER FORMAT ">>>>":U INITIAL 0 
     LABEL "Bank no" 
     VIEW-AS FILL-IN 
     SIZE 10.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_nbrchk AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "#Checks" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.2 BY 1.05 TOOLTIP "#Checks on Advice"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_NetInAcc AS DECIMAL FORMAT ">>>,>>9.99<":U INITIAL 0 
     LABEL "= Net in A/c" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.8 BY 1.05 TOOLTIP "Bank Advice Amount"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_totamt AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Total Selected/USD" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.8 BY 1.05 TOOLTIP "Total of Selected Checks so far"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.4 BY 6.05.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.8 BY 6.05.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHECKS-BRW FOR 
      CHECKS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHECKS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHECKS-BRW Main-Dlg _STRUCTURED
  QUERY CHECKS-BRW NO-LOCK DISPLAY
      CHECKS.ChkNo FORMAT "X(15)":U
      CURRENCY.Cur_Short +  " "  + Trim(String(CHECKS.CheckAmt, ">>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Check Amount" FORMAT "X(25)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CHECKS.Drawer COLUMN-LABEL "Drawer Name" FORMAT "X(32)":U
            COLUMN-FONT 4
      CHECKS.ChkDate FORMAT "99/99/9999":U
      IF (CHECKS.CFStatus = " ") THEN ("      ") ELSE ("In A/C") COLUMN-LABEL "Status" FORMAT "X(6)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      IF (CHECKS.ChkDate >= CHECKS.ValueDate) THEN ("***") ELSE ("") COLUMN-LABEL "Err" FORMAT "X(3)":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      IF (CHECKS.CFStatus =  "I" ) THEN (String(CHECKS.ValueDate,"99/99/9999")) ELSE ("") COLUMN-LABEL " Value  date" FORMAT "X(11)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 117.8 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Reference AT ROW 5.86 COL 29.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_nbrchk AT ROW 2.57 COL 73.2 RIGHT-ALIGNED
     LD_ValueDate AT ROW 2.57 COL 85.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_chksamt AT ROW 3.67 COL 100.8 RIGHT-ALIGNED DEBLANK  AUTO-RETURN 
     LI_BankFees AT ROW 4.76 COL 100.8 RIGHT-ALIGNED DEBLANK  AUTO-RETURN 
     LI_NetInAcc AT ROW 5.86 COL 100.8 RIGHT-ALIGNED DEBLANK  AUTO-RETURN 
     CHECKS-BRW AT ROW 7.33 COL 118.6 RIGHT-ALIGNED HELP
          "Checks Journal"
     LI_DESTBK AT ROW 1.38 COL 15 COLON-ALIGNED HELP
          "Clearing Destination number" DEBLANK  AUTO-RETURN 
     LC_DestName AT ROW 1.38 COL 100.8 RIGHT-ALIGNED NO-LABEL
     B_Reports AT ROW 1.38 COL 103.8 HELP
          "Reporting"
     B_Help AT ROW 1.38 COL 113 HELP
          "Help"
     LC_Curdes AT ROW 2.57 COL 50.4 RIGHT-ALIGNED
     Btn_OK AT ROW 3.62 COL 103.8 HELP
          "Commit Transfer"
     LI_totamt AT ROW 3.67 COL 50.4 RIGHT-ALIGNED
     Bn_SelectAll AT ROW 4.71 COL 2.8
     B_Done AT ROW 5.86 COL 103.8 HELP
          "Exit Process"
     Bn_Unselect AT ROW 5.91 COL 2.8
     RECT-2 AT ROW 1.19 COL 1.8
     RECT-24 AT ROW 1.19 COL 102.8
     "(***) Value Date <= Check Date" VIEW-AS TEXT
          SIZE 30.4 BY .67 AT ROW 19.57 COL 89.2
          FGCOLOR 9 FONT 4
     SPACE(0.39) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Bank Checks in Account Credit Advice":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: CHECKS T "SHARED" NO-UNDO ims CFLOWDET
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
/* BROWSE-TAB CHECKS-BRW LI_NetInAcc Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "CHKINACC-FORM".

/* SETTINGS FOR BROWSE CHECKS-BRW IN FRAME Main-Dlg
   ALIGN-R                                                              */
ASSIGN 
       CHECKS-BRW:HIDDEN  IN FRAME Main-Dlg                = TRUE.

/* SETTINGS FOR FILL-IN LC_Curdes IN FRAME Main-Dlg
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LC_DestName IN FRAME Main-Dlg
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LI_BankFees IN FRAME Main-Dlg
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_chksamt IN FRAME Main-Dlg
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_DESTBK IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_nbrchk IN FRAME Main-Dlg
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_NetInAcc IN FRAME Main-Dlg
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_totamt IN FRAME Main-Dlg
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHECKS-BRW
/* Query rebuild information for BROWSE CHECKS-BRW
     _TblList          = "Temp-Tables.CHECKS,ims.CURRENCY OF Temp-Tables.CHECKS"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,"
     _FldNameList[1]   > Temp-Tables.CHECKS.ChkNo
"CHECKS.ChkNo" ? "X(15)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(CHECKS.CheckAmt, "">>>,>>>,>>>,>>9.99<""))" "Check Amount" "X(25)" ? 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.CHECKS.Drawer
"CHECKS.Drawer" "Drawer Name" "X(32)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = Temp-Tables.CHECKS.ChkDate
     _FldNameList[5]   > "_<CALC>"
"IF (CHECKS.CFStatus = "" "") THEN (""      "") ELSE (""In A/C"")" "Status" "X(6)" ? ? 4 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF (CHECKS.ChkDate >= CHECKS.ValueDate) THEN (""***"") ELSE ("""")" "Err" "X(3)" ? 15 12 4 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF (CHECKS.CFStatus =  ""I"" ) THEN (String(CHECKS.ValueDate,""99/99/9999"")) ELSE ("""")" " Value  date" "X(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CHECKS-BRW */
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
ON END-ERROR OF FRAME Main-Dlg /* Bank Checks in Account Credit Advice */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelectAll Main-Dlg
ON CHOOSE OF Bn_SelectAll IN FRAME Main-Dlg /* Select All Checks */
DO:
   RUN Validate.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LI_totamt = 0
          LI_TOTCHK = 0.
   FOR EACH CHECKS:
       ASSIGN LI_TotAmt = LI_TotAmt + CHECKS.CheckAmt
              LI_TOTCHK = LI_TOTCHK + 1
              CHECKS.CFStatus = "I"
              CHECKS.ValueDate = LD_ValueDate.
   END.
   DISPLAY LI_TotAmt WITH FRAME Main-Dlg.
   CHECKS-BRW:REFRESH(). 
   APPLY "ENTRY" TO CHECKS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unselect
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unselect Main-Dlg
ON CHOOSE OF Bn_Unselect IN FRAME Main-Dlg /* Unselect All Checks */
DO:
   IF LI_TotAmt = 0 THEN DO:
      MESSAGE "No Check is Selected Yet!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_totamt = 0
          LI_TOTCHK = 0.
   FOR EACH CHECKS:
       ASSIGN CHECKS.CFStatus = ""
              CHECKS.ValueDate = CHECKS.ChkDate + 1.
   END.
   DISPLAY LI_TotAmt WITH FRAME Main-Dlg.
   CHECKS-BRW:REFRESH().
   APPLY "ENTRY" TO CHECKS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Commit */
DO:
  IF LC_Reference = "" THEN DO:
     MESSAGE "Bank Reference is Mandatory!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LD_ValueDate = ? THEN DO:
     MESSAGE "Value Date is Mandatory!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF NOT (LI_TOTAMT = LI_ChksAmt AND 
          LI_TOTCHK = LI_NbrChk  AND 
          LI_NbrChk  > 0         AND 
          (LI_NetInAcc = (LI_ChksAmt - LI_BankFees))) THEN DO:
     RUN OPENQUERY.
     RETURN NO-APPLY.
  END.
  RUN CHK_INACC.
  IF RETURN-VALUE <> "" THEN DO:
     MESSAGE "Error [" RETURN-VALUE "] while Commiting Transaction" SKIP(1) 
             "             Operation was Aborted!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     RETURN NO-APPLY.
  END.
  APPLY "CHOOSE" TO B_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done Main-Dlg
ON CHOOSE OF B_Done IN FRAME Main-Dlg /* Cancel */
DO:
   APPLY "GO" TO FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help Main-Dlg
ON CHOOSE OF B_Help IN FRAME Main-Dlg /* Help */
OR HELP OF FRAME {&FRAME-NAME}
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHECKS-BRW
&Scoped-define SELF-NAME CHECKS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECKS-BRW Main-Dlg
ON ENTER OF CHECKS-BRW IN FRAME Main-Dlg
DO:
  RUN Validate.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  IF CHECKS.CFSTATUS = " " THEN DO:
     ASSIGN LD_DATE   = LD_ValueDate.
     IF LD_DATE < CHECKS.ChkDate THEN
        MESSAGE "Value Date is BEHIND Check Date!" SKIP(1)
                "     This is just a Warning" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.      
     ASSIGN CHECKS.CFSTATUS = "I"
            LI_TOTAMT = LI_TOTAMT + CHECKS.CheckAmt
            LI_TOTCHK = LI_TOTCHK + 1
            CHECKS.ValueDate = LD_DATE.
     /*
     RUN UTIL\INPDATE.W ("Check Value Date","Enter Value Date","99/99/9999",
           "Enter the check value date as per the Bank Advice",
           INPUT-OUTPUT LD_DATE).
     IF RETURN-VALUE = "" THEN DO:
        IF LD_DATE < CHECKS.ChkDate THEN
             MESSAGE "Invalid Check Value Date " VIEW-AS ALERT-BOX ERROR.      
        ELSE DO:
              ASSIGN CHECKS.CFSTATUS = "I"
                           LI_TOTAMT = LI_TOTAMT + CHECKS.CheckAmt
                           LI_TOTCHK = LI_TOTCHK + 1
                           CHECKS.ValueDate = LD_DATE.
        END.
    END.
    */
  END.                                  
  ELSE DO:
       ASSIGN CHECKS.CFSTATUS = " "
              LI_TOTAMT = LI_TOTAMT - CHECKS.CheckAmt
              LI_TOTCHK = LI_TOTCHK - 1.
  END.                
  RUN OPENQUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECKS-BRW Main-Dlg
ON ENTRY OF CHECKS-BRW IN FRAME Main-Dlg
DO:
  RUN OPENQUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHECKS-BRW Main-Dlg
ON MOUSE-SELECT-DBLCLICK OF CHECKS-BRW IN FRAME Main-Dlg
DO:
  APPLY "ENTER" TO CHECKS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Reference
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Reference Main-Dlg
ON LEAVE OF LC_Reference IN FRAME Main-Dlg /* Ref: */
DO:
  ASSIGN LC_Reference.
  IF LC_Reference = "" THEN DO:
     MESSAGE "Bank Reference is Mandatory!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.      
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ValueDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ValueDate Main-Dlg
ON LEAVE OF LD_ValueDate IN FRAME Main-Dlg /* Value Date */
DO:
   ASSIGN LD_ValueDate NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Value Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LD_ValueDate = ?.
   END.
   IF LD_ValueDate < TODAY OR
      (LD_ValueDate - TODAY) > 10 THEN DO:
      MESSAGE "Attention! Value Date might be Wrong" SKIP(1)
              "       This is just a Warning."
         VIEW-AS ALERT-BOX WARNING.
   END.
   FOR EACH CHECKS WHERE CHECKS.CFStatus = "I":
       IF LD_ValueDate < CHECKS.ChkDate THEN
          MESSAGE "Check no:" CHECKS.ChkNo "Dated:" STRING(CHECKS.ChkDate,"99/99/9999")
                  "Amount:" TRIM(STRING(CHECKS.CheckAmt,">>>,>>>,>>>,>>9.99<")) SKIP(1)
                  "     Value Date is BEHIND Check Date!" SKIP(1)
                  "           This is just a Warning" SKIP(1)
             VIEW-AS ALERT-BOX WARNING.      
       ASSIGN CHECKS.ValueDate = LD_ValueDate.
   END.
   CHECKS-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_BankFees
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_BankFees Main-Dlg
ON LEAVE OF LI_BankFees IN FRAME Main-Dlg /* - Collection Fees */
DO:
    ASSIGN LI_BankFees.
    IF LI_BankFees >= LI_ChksAmt then do:
       MESSAGE "Invalid Bank Fees Amount!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_chksamt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_chksamt Main-Dlg
ON LEAVE OF LI_chksamt IN FRAME Main-Dlg /* Total Amount */
DO:
  ASSIGN LI_ChksAmt.
  IF LI_ChksAmt <= 0 then do:
     MESSAGE "Invalid Total Checks Amount!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_nbrchk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_nbrchk Main-Dlg
ON LEAVE OF LI_nbrchk IN FRAME Main-Dlg /* #Checks */
DO:
  ASSIGN LI_NbrChk.
  IF Li_NbrChk < 0 then do:
     MESSAGE "Invalid Number of Checks!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NetInAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NetInAcc Main-Dlg
ON LEAVE OF LI_NetInAcc IN FRAME Main-Dlg /* = Net in A/c */
DO:
  ASSIGN LI_NetInAcc.
  IF LI_NetInAcc <> (LI_chksamt  - LI_BankFees) OR
     LI_NetInAcc < 0 then do:
     MESSAGE "Invalid Amounts - Please Check your Entries" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur.
RUN lib\GetCYDes.p (LC_CCurCode, no, OUTPUT LC_Work).
ASSIGN LI_CCDec = INTEGER(ENTRY(3,LC_WORK)).
RUN lib\GetGLAcc.p ({&BANKS-ACC}, {&BANK-CHARGES}, "", OUTPUT LC_ChargesAcc).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  
   find first checks.
   ASSIGN LC_DESTNAME = BNK-DESCRIP
          LI_DESTBK   = CHECKS.BANKNO
          LI_TOTAMT = 0
          LI_TOTCHK = 0
          LI_TST = 0.
   RUN lib\GetCYDes.p (CHECKS.Cur_Code, no,OUTPUT LC_WORK).             
   ASSIGN LC_curdes  = ENTRY(1,LC_WORK)
          LI_FCDec   = INTEGER(ENTRY(3,LC_WORK))
          LI_chksamt:LABEL = "Total Checks/" + ENTRY(2,LC_WORK)
          LI_totamt:LABEL  = "Total Selected/" + ENTRY(2,LC_WORK).
   RUN lib\GetCYDes.p ("01", no,OUTPUT LC_WORK).             
   ASSIGN LI_LCDec   = INTEGER(ENTRY(3,LC_WORK)).
   IF LI_FCDec = 3 THEN 
      ASSIGN LI_BankFees:FORMAT = ">>>,>>>,>>9.99<"
             LI_chksamt:FORMAT  = ">>>,>>>,>>9.99<"
             LI_NetInAcc:FORMAT = ">>>,>>>,>>9.99<"
             LI_totamt:FORMAT   = ">>>,>>>,>>9.99<".
   ELSE
      ASSIGN LI_BankFees:FORMAT = ">>>,>>>,>>9.99"
             LI_chksamt:FORMAT  = ">>>,>>>,>>9.99"
             LI_NetInAcc:FORMAT = ">>>,>>>,>>9.99"
             LI_totamt:FORMAT   = ">>>,>>>,>>9.99".
             
   RUN enable_UI.
   APPLY "ENTRY" TO LC_Reference.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHK_INACC Main-Dlg 
PROCEDURE CHK_INACC :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_FeesOC   AS DEC NO-UNDO.
DEF VAR LD_FeesFC   AS DEC NO-UNDO.
DEF VAR LD_FeesLC   AS DEC NO-UNDO.
DEF VAR LD_FeesCC   AS DEC NO-UNDO.
DEF VAR LC_DOCNO    AS CHAR FORMAT "X(12)" NO-UNDO.
DEF BUFFER E-CURRENCY FOR CURRENCY.

INACC-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO INACC-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO INACC-LOOP, RETURN "ERROR"
   ON STOP   UNDO INACC-LOOP, RETURN "ERROR"
   ON QUIT   UNDO INACC-LOOP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CHECKS.BankNo 
                      AND BANKCLR.Cur_Code = CHECKS.Cur_Code
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
               
   IF NOT AVAILABLE BANKCLR THEN DO:
      IF LOCKED BANKCLR THEN DO:
         MESSAGE "Clearing Destination is Locked by another User!" SKIP(1)
                 "             Please Try Sometimes Later!" 
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Clearing Destination record Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
  
   IF BANKCLR.STOPPED THEN DO:
      MESSAGE "Clearing Destination is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
  
   FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      MESSAGE "Invalid Central Bank No!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
   RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK1).
  
   FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN 
                   AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq NO-LOCK NO-ERROR.
 
   IF NOT AVAILABLE ACCOUNTS OR ACCOUNTS.Acc_Status THEN DO:
      MESSAGE "Invalid Bank A/c No!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.  
  
   /* Compute  Bank Fees  */
   ASSIGN LD_FeesFC = 0 
          LD_FeesOC = LI_BankFees.
   IF LI_BankFees = 0 THEN DO:
      ASSIGN LD_FeesLC = 0
             LD_FeesCC = 0.
   END.
   ELSE DO:
      RUN lib\GetCYRat.p (TODAY, LC_CCurCode, OUTPUT LD_CCRate).
      FIND CHART WHERE CHART.GL_No = LC_ChargesAcc NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART OR
         NOT CHART.GL_Detail THEN DO:
         MESSAGE "Missing G/L a/c: " + String(LC_ChargesAcc,"99-999-99.9") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
         UNDO INACC-LOOP,RETURN "ERROR".
      END.
      IF ACCOUNTS.Cur_Code = LC_CCurCode THEN DO:
         ASSIGN LD_FeesCC = LD_FeesOC
                LD_FeesLC = ROUND(LD_FeesCC * LD_CCRate, LI_LCDec).
         /* MESSAGE "CC:" LD_FeesCC  "x" LD_CCRate "= LC:" LD_FeesLC. */
      END.
      ELSE DO:
         IF ACCOUNTS.Cur_Code = "01" THEN DO:
            ASSIGN LD_FeesLC = LD_FeesOC
                   LD_FeesCC = ROUND(LD_FeesLC / LD_CCRate, LI_CCDec).
         END.
         ELSE DO:
            RUN lib\GetCYRat.p (TODAY, ACCOUNT.Cur_Code, OUTPUT LD_FCRate).
            ASSIGN LD_FeesLC = ROUND(LD_FeesOC * LD_FCRate, LI_LCDec)
                   LD_FeesCC = ROUND(LD_FeesLC / LD_CCRate, LI_CCDec).
         END.
      END.
      CASE CHART.Cur_Code:
           WHEN "01"        THEN LD_FeesFC = LD_FeesLC.
           WHEN LC_CCurCode THEN LD_FeesFC = LD_FeesCC.
           OTHERWISE DO:
                RUN lib\GetCYRat.p (TODAY, CHART.Cur_Code, OUTPUT LD_FCRate).
                ASSIGN LD_FeesFC = ROUND(LD_FeesLC / LD_FCRate, LI_FCDec).
           END.
      END CASE.
   END.
   
   /*   Create Header Document */
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.

   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
                         ELSE LI_Doc_No = 1.
   
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Desc     = "Checks in A/C, Bank: " + Trim(LC_WORK1) +
           " A/c# " + trim(string(BANKS.PIN,">>>>>>>9")) + "-" + STRING(BANKCLR.PIN_Seq,"99") +
           /* " Sess# " + Trim(STRING(CHECKS.ClearSession,">>>>>>9")) */
           " Ref: " + LC_Reference + " w/" + (IF LI_BankFees > 0 THEN "" ELSE "o " ) + "Fees"
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Doc_Source   = "K2"
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Posted       = no
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0
          LD_CCAmount           = 0
          LD_OCAmount           = 0
          LD_LCAmount           = 0
          LD_FCAmount           = 0
          LR_HdrRecID = RECID(GLDOCHDR).

  /*   End of Header Document */
  /*   A/C Movement */

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = yes
          GLDOCDET.PIN         = BANKS.PIN
          GLDOCDET.PIN_Seq     = BANKCLR.PIN_Seq
          GLDOCDET.GL_No       = ACCOUNTS.GL_No
          GLDOCDET.Cur_Code    = ACCOUNTS.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = "in Account"
          GLDOCDET.Org_Cur     = CHECKS.Cur_Code
          GLDOCDET.OC_Amount   = 0
          GLDOCDET.FC_Amount   = 0
          GLDOCDET.LC_Amount   = 0
          GLDOCDET.CC_Amount   = 0
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".
   
   IF LI_nbrchk = 1 THEN 
      ASSIGN GLDOCDET.Doc_Libelle = "Ref: " + LC_Reference + " - 1 check in a/c".
   ELSE 
      ASSIGN GLDOCDET.Doc_Libelle = " Ref: " + LC_Reference + " - " + 
                           TRIM(STRING(LI_nbrchk,">>>>>>9")) + " checks in a/c".

  /*   End of A/C Movement */

   ASSIGN LI_WORK = 0.
   GET FIRST CHECKS-BRW.

   DO WHILE AVAILABLE CHECKS:
  
      IF CHECKS.CFSTATUS = "I" THEN DO:
      
         FIND CFLOWDET WHERE CFLOWDET.CFYEAR = CHECKS.CFYEAR AND 
                             CFLOWDET.CFDOCNO = CHECKS.CFDOCNO AND 
                             CFLOWDET.CFSEQ = CHECKS.CFSEQ 
                             EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

         IF NOT AVAILABLE CFLOWDET THEN DO:
            IF LOCKED CFLOWDET THEN DO:
               MESSAGE "Check record is Locked by Another User!" SKIP(1) 
                       "        Please try sometime later !" 
                  VIEW-AS ALERT-BOX INFORMATION.
            END.
            ELSE DO:
                 MESSAGE "Check record Not Found!" SKIP(1) 
                         "May it was Removed by another user!" 
                    VIEW-AS ALERT-BOX ERROR.      
            END.
            UNDO INACC-LOOP,RETURN "ERROR".         
         END.
         FIND E-CURRENCY WHERE  E-CURRENCY.Cur_Code = CFLOWDET.Cur_Code NO-LOCK NO-ERROR.
         IF NOT AVAILABLE E-CURRENCY THEN DO:
            MESSAGE "Invalid CURRENCY CODE!" SKIP(1) 
               VIEW-AS ALERT-BOX ERROR.      
            UNDO INACC-LOOP,RETURN "ERROR".         
         END.
         ASSIGN CFLOWDET.ValueDate = CHECKS.ValueDate
                CFLOWDET.CFStatus  = "2"
                LD_CCAmount        = LD_CCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.CC_Amt / CFLOWDET.OC_Amt,LI_CCDec) /*CFLOWDET.CC_Amt*/ /*naja req# 8110 cf Arope*/
                LD_OCAmount        = LD_OCAmount + CFLOWDET.CheckAmt /*ABSOLUTE(CFLOWDET.OC_Amt)*/
                LD_FCAmount        = LD_FCAmount + CFLOWDET.CheckAmt
                LD_LCAmount        = LD_LCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.LC_Amt / CFLOWDET.OC_Amt, E-CURRENCY.Nbr_Dec) /*CFLOWDET.LC_Amt*/
                LR_WORK = RECID(CFLOWDET).
          FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK   NO-LOCK NO-ERROR.
          ASSIGN LI_WORK = LI_WORK + 1.
      END.     

      GET NEXT CHECKS-BRW.

  END.
   
  ASSIGN GLDOCDET.OC_Amount   =    LD_OCAmount - LD_FeesOC
         GLDOCDET.FC_Amount   = - (LD_FCAmount - LD_FeesOC)
         GLDOCDET.LC_Amount   = - (LD_LCAmount - LD_FeesLC)
         GLDOCDET.CC_Amount   = - (LD_CCAmount - LD_FeesCC).

  IF GLDOCDET.LC_Amount < 0 THEN 
              ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
      ELSE    ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  IF LI_BankFees > 0 THEN DO:
     CREATE GLDOCDET.
     ASSIGN LI_DocDetail         = LI_DocDetail + 1
            GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
            GLDOCDET.Station_No  = GLDOCHDR.Station_No
            GLDOCDET.Doc_No      = LI_Doc_No
            GLDOCDET.Doc_Seq     = LI_DocDetail
            GLDOCDET.Third_Party = no
            GLDOCDET.PIN         = 0
            GLDOCDET.PIN_Seq     = 0
            GLDOCDET.GL_No       = LC_ChargesAcc
            GLDOCDET.Cur_Code    = CHART.Cur_Code
            GLDOCDET.Doc_Date    = TODAY          
            GLDOCDET.Doc_Libelle = "Check(s) Collection Fees Ref: " + LC_Reference
            GLDOCDET.Org_Cur     = ACCOUNTS.Cur_Code
            GLDOCDET.OC_Amount   = LD_FeesOC
            GLDOCDET.FC_Amount   = - LD_FeesFC
            GLDOCDET.LC_Amount   = - LD_FeesLC
            GLDOCDET.CC_Amount   = - LD_FeesCC
            GLDOCDET.Anl_Status  = ""
            GLDOCDET.Formula_ID  = "".
     IF GLDOCDET.LC_Amount < 0 THEN 
        ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
      ELSE
        ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
  END.
  
  GET FIRST CHECKS-BRW.
   
  RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-SENT}, CHECKS.Cur_Code,
                       OUTPUT LC_ChecksGLNo).

  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "Missing G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO INACC-LOOP,RETURN "ERROR".
  END.

  FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN DO:
     MESSAGE "Missing G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO INACC-LOOP,RETURN "ERROR".
  END.   

/*  LEDGER A/C Movement */
  
   ASSIGN LC_WORK1 = GLDOCDET.Doc_Libelle.

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CHECKS.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = LC_WORK1 
          GLDOCDET.Org_Cur     = CHECKS.Cur_Code
          GLDOCDET.OC_Amount   = LD_OCAmount
          GLDOCDET.FC_Amount   = LD_FCAmount
          GLDOCDET.LC_Amount   = LD_LCAmount
          GLDOCDET.CC_Amount   = LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF GLDOCDET.LC_Amount < 0 THEN 
      ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
   ELSE 
      ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
         GLDOCHDR.LC_Credit    = LD_TotCRLC
         GLDOCHDR.LC_Debit     = LD_TotDBLC
         GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
         LR_WORK               = RECID(GLDOCHDR).
          
  IF NOT GLDOCHDR.Balanced THEN DO:
     /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                 LC Amounts              Date: Sep. 27th, 1999 */
     RUN acc\gl\DocAdjLC.p (LR_WORK).    /* Try to Adjust */
     IF RETURN-VALUE = "" THEN DO:
        ASSIGN LD_TotDBLC = 0
               LD_TotCRLC = 0.
        FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
            IF GLDOCDET.LC_Amount < 0
               THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
               ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
        END.
        ASSIGN GLDOCHDR.LC_Debit    = LD_TotDBLC 
               GLDOCHDR.LC_Credit   = LD_TotCRLC
               GLDOCHDR.Balanced    = (GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit).
        IF NOT GLDOCHDR.Balanced THEN DO:
           MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                   "Please Inform Data Quest Immediately." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           LC_Work = GC_Dir + "GLDocErr.txt".
           RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
           RUN util\ViewFilD.w (LC_WORK).
           UNDO INACC-LOOP,RETURN "ERROR".
        END.
     END.
     ELSE DO:
        LC_Work = RETURN-VALUE.
        MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        LC_Work = GC_Dir + "GLDocErr.txt".
        RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO INACC-LOOP,RETURN "ERROR".
     END.
  END. 
  
  RUN acc\gl\DOC-POST.p (LR_WORK).
  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "An ERROR Occured while Posting Document!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO INACC-LOOP,RETURN "ERROR".
  END.
  
  ASSIGN LR_WORK = RECID(BANKCLR).
  FIND FIRST BANKCLR WHERE RECID(BANKCLR) = LR_WORK  NO-LOCK NO-ERROR. 
  IF LL_RollBack THEN DO:
     LL_WORK = no.
     MESSAGE " ROLL-BACK OPTION" SKIP(1)
             "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Roll-Back Option..."
      UPDATE LL_WORK.
     IF NOT LL_WORK THEN DO:
        RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO INACC-LOOP, RETURN "ABORTED-BY-USER".
     END.
  END.
END. 
DO WITH FRAME MAIN-DLG:
    ASSIGN LC_DOCNO = GC_Station + "-" + STRING(LI_DOC_NO).
    MESSAGE LC_DOCNO VIEW-AS ALERT-BOX 
       TITLE "Document No.".
END.
RETURN "".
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
  DISPLAY LC_Reference LI_nbrchk LD_ValueDate LI_chksamt LI_BankFees LI_NetInAcc 
          LI_DESTBK LC_DestName LC_Curdes LI_totamt 
      WITH FRAME Main-Dlg.
  ENABLE LC_Reference LI_nbrchk LD_ValueDate LI_chksamt LI_BankFees LI_NetInAcc 
         CHECKS-BRW B_Reports B_Help Bn_SelectAll B_Done Bn_Unselect 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Main-Dlg 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF LI_TOTAMT = LI_ChksAmt AND 
      LI_TOTCHK = LI_NbrChk  AND 
      LI_NbrChk  > 0         AND 
      (LI_NetInAcc = (LI_ChksAmt - LI_BankFees)) THEN  
      ASSIGN Btn_OK:SENSITIVE = yes.
   ELSE  
      ASSIGN Btn_OK:SENSITIVE = no.
   DISPLAY LI_TOTAMT WITH FRAME Main-Dlg.
   CHECKS-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate Main-Dlg 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  IF LD_ValueDate = ? THEN DO:
     MESSAGE "Please Define Value Date First!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  IF LI_nbrchk = 0 THEN DO:
     MESSAGE "Please Define Nbr. of Checks First!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  IF LI_ChksAmt = 0 THEN DO:
     MESSAGE "Please Define Advice Total First!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  IF LI_BankFees >= LI_chksamt then do:
     MESSAGE "Invalid Bank Fees Amount!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  IF LI_NetInAcc <> (LI_chksamt  - LI_BankFees) OR
     LI_NetInAcc < 0 then do:
     MESSAGE "Invalid Amounts - Please Check your Entries" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

