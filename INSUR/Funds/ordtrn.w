&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN
       FIELD RBALUNIT AS DEC
       FIELD RBALVALUE AS DEC
       field proflos as dec
       field detdesc as char.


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
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER Pc_Fiscal  AS char  NO-UNDO.
DEF INPUT  PARAMETER PC_station AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER Pi_no      AS int   NO-UNDO.
DEF INPUT PARAMETER  Pi_seq     AS int   NO-UNDO.
&ELSE
DEF VAR Pc_Fiscal  AS char  NO-UNDO.
DEF VAR PC_station AS CHAR  NO-UNDO.
DEF VAR Pi_no      AS int   NO-UNDO.
DEF VAR Pi_seq     AS int   NO-UNDO.

FIND FIRST ORDTRN NO-LOCK NO-ERROR.
IF AVAILABLE ORDTRN THEN ASSIGN Pc_Fiscal  = ORDTRN.ORDTRN_FISCAL
                                PC_station = ORDTRN.ORDTRN_STATION
                                Pi_no      = ORDTRN.ORDTRN_NO
                                Pi_seq     = ORDTRN.ORDTRN_SEQ
                                .
                                
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR    NO-UNDO.
DEF VAR LI_Work      AS INT     NO-UNDO.
DEF VAR LL_Work      AS LOG     NO-UNDO.
DEF VAR MAIN-REC     AS RECID   NO-UNDO.
DEF VAR i            AS INT     NO-UNDO.
DEF VAR LD_FCUNIT    AS DEC     NO-UNDO.
DEF VAR LD_FCVALUE   AS DEC     NO-UNDO.
DEF VAR LD_balUNIT   AS DEC     NO-UNDO.
DEF VAR LD_balVALUE  AS DEC     NO-UNDO.
DEF VAR LD_WORK      AS DEC     NO-UNDO.
DEF VAR LL_Posted    AS LOG     NO-UNDO.
DEF VAR LL_All       AS LOG     NO-UNDO.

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
&Scoped-define INTERNAL-TABLES ORDTRN CURRENCY FUNDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ORDTRN.OrdTrn_Seq ORDTRN.PIN ~
ORDTRN.Acc_Key ORDTRN.FundCode CURRENCY.Cur_Short ORDTRN.OrdTrn_Unit ~
ORDTRN.OrdTrn_Value ORDTRN.Value_Date ORDTRN.OrdTrn_Fees ~
ORDTRN.OrdTrn_ComRate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ORDTRN ~
      WHERE ORDTRN.ORDTRN_FISCAL  = F_Fiscal AND ~
ORDTRN.ORDTRN_STATION = F_station AND ~
ORDTRN.ORDTRN_NO  = F_no NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ORDTRN ~
      WHERE ORDTRN.ORDTRN_FISCAL  = F_Fiscal AND ~
ORDTRN.ORDTRN_STATION = F_station AND ~
ORDTRN.ORDTRN_NO  = F_no NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK, ~
      EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ORDTRN CURRENCY FUNDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW FUNDS


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Reports Btn_OK MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS F_Fiscal F_Station F_No LD_Date LC_Libell ~
LC_PINname LC_FUND 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_Fiscal F_Station F_No LC_Libell LC_PINname LC_FUND 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Statement"
     BGCOLOR 8 .

DEFINE VARIABLE F_Fiscal AS CHARACTER FORMAT "9999" 
     LABEL "Document" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.2 BY 1
     BGCOLOR 14 FGCOLOR 1 .

DEFINE VARIABLE F_No AS INTEGER FORMAT "->,>>>,>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1
     BGCOLOR 14 FGCOLOR 1 .

DEFINE VARIABLE F_Station AS CHARACTER FORMAT "9999" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.2 BY 1
     BGCOLOR 14 FGCOLOR 1 .

DEFINE VARIABLE LC_FUND AS CHARACTER FORMAT " X(256)":U 
     LABEL "F/I" 
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Libell AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 72.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINname AS CHARACTER FORMAT " X(256)":U 
     LABEL "Pin" 
      VIEW-AS TEXT 
     SIZE 54 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 139.2 BY 1.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ORDTRN, 
      CURRENCY, 
      FUNDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ORDTRN.OrdTrn_Seq FORMAT ">>9":U COLUMN-FGCOLOR 5 COLUMN-FONT 4
            LABEL-FGCOLOR 5
      ORDTRN.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>>":U COLUMN-FONT 4
      ORDTRN.Acc_Key FORMAT "X(18)":U WIDTH 18.4 COLUMN-FONT 4
      ORDTRN.FundCode COLUMN-LABEL "F/I" FORMAT "X(13)":U WIDTH 13.6
            LABEL-FGCOLOR 1
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(6)":U LABEL-FGCOLOR 1
      ORDTRN.OrdTrn_Unit COLUMN-LABEL "Units" FORMAT "(>>>,>>>,>>>,>>9.9<<<<<<<<<)":U
            WIDTH 22 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      ORDTRN.OrdTrn_Value COLUMN-LABEL "Value" FORMAT "(>>>,>>>,>>>,>>9.99<)":U
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      ORDTRN.Value_Date FORMAT "99/99/9999":U COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      ORDTRN.OrdTrn_Fees FORMAT "(>>>,>>>,>>>,>>9.99<<<<<<<<)":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      ORDTRN.OrdTrn_ComRate COLUMN-LABEL "Com" FORMAT ">>9.99 %":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 139.2 BY 14
         FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Reports AT ROW 1.43 COL 129.4 HELP
          "Print Balances"
     Btn_OK AT ROW 1.43 COL 135.4 HELP
          "Close Window"
     F_Fiscal AT ROW 1.52 COL 14.4 COLON-ALIGNED
     F_Station AT ROW 1.52 COL 22 COLON-ALIGNED NO-LABEL
     F_No AT ROW 1.52 COL 29.6 COLON-ALIGNED NO-LABEL
     LD_Date AT ROW 1.52 COL 52.6 COLON-ALIGNED HELP
          "Enter Period Ending Date" DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 3.14 COL 2.6 HELP
          "Statement of A/c"
     LC_Libell AT ROW 17.48 COL 63.8 COLON-ALIGNED NO-LABEL
     LC_PINname AT ROW 17.29 COL 6.4 COLON-ALIGNED
     LC_FUND AT ROW 18 COL 6.4 COLON-ALIGNED
     RECT-4 AT ROW 1.24 COL 2.6
     SPACE(1.59) SKIP(15.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Transaction Details":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-ORDTRN T "?" NO-UNDO ims ORDTRN
      ADDITIONAL-FIELDS:
          FIELD RBALUNIT AS DEC
          FIELD RBALVALUE AS DEC
          field proflos as dec
          field detdesc as char
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW LD_Date Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN F_Fiscal IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_No IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_Station IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_FUND IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Libell IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINname IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Dlg     = 8
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ORDTRN,ims.CURRENCY WHERE ims.ORDTRN ...,ims.FUNDS WHERE ims.ORDTRN ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "ORDTRN.ORDTRN_FISCAL  = F_Fiscal AND
ORDTRN.ORDTRN_STATION = F_station AND
ORDTRN.ORDTRN_NO  = F_no"
     _JoinCode[2]      = "CURRENCY.Cur_Code = ORDTRN.Acc_CurCode"
     _JoinCode[3]      = "FUNDS.FundCode = ORDTRN.FundCode"
     _FldNameList[1]   > ims.ORDTRN.OrdTrn_Seq
"ORDTRN.OrdTrn_Seq" ? ? "integer" ? 5 4 ? 5 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ORDTRN.PIN
"ORDTRN.PIN" "PIN" ">>>>>>>>" "integer" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.ORDTRN.Acc_Key
"ORDTRN.Acc_Key" ? "X(18)" "character" ? ? 4 ? ? ? no ? no no "18.4" yes no no "U" "" ""
     _FldNameList[4]   > ims.ORDTRN.FundCode
"ORDTRN.FundCode" "F/I" "X(13)" "character" ? ? ? ? 1 ? no ? no no "13.6" yes no no "U" "" ""
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" "X(6)" "character" ? ? ? ? 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.ORDTRN.OrdTrn_Unit
"ORDTRN.OrdTrn_Unit" "Units" "(>>>,>>>,>>>,>>9.9<<<<<<<<<)" "decimal" ? ? ? 15 4 ? no ? no no "22" yes no no "U" "" ""
     _FldNameList[7]   > ims.ORDTRN.OrdTrn_Value
"ORDTRN.OrdTrn_Value" "Value" "(>>>,>>>,>>>,>>9.99<)" "decimal" ? ? ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.ORDTRN.Value_Date
"ORDTRN.Value_Date" ? ? "date" ? ? 4 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.ORDTRN.OrdTrn_Fees
"ORDTRN.OrdTrn_Fees" ? "(>>>,>>>,>>>,>>9.99<<<<<<<<)" "decimal" 15 12 4 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.ORDTRN.OrdTrn_ComRate
"ORDTRN.OrdTrn_ComRate" "Com" ">>9.99 %" "decimal" 15 12 4 12 15 ? no ? no no ? yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Transaction Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reports Main-Dlg
ON CHOOSE OF Btn_Reports IN FRAME Main-Dlg /* Print */
DO:
  RUN GENERATE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   assign ordtrn.ordtrn_unit:fgcolor in browse main-brw  = (if ordtrn.ordtrn_unit >= 0 then 2 else 4)
          ordtrn.ordtrn_value:fgcolor in browse main-brw = (if ordtrn.ordtrn_value >= 0 then 2 else 4).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE ordtrn THEN DO:
      ASSIGN MAIN-REC = RECID(ordtrn).
      ASSIGN LC_FUND = FUNDS.FundDesc
             LC_PINname = ""
             MAIN-BRW:TOOLTIP = "Rate: "  + STRING(ROUND(ORDTRN.ORDTRN_VALUE / ORDTRN.ORDTRN_UNIT, 2))
             LC_Libell = "".
      if ORDTRN.ORDTRN_UNIT < 0 AND FUNDS.FUNDTYPE = "2" then
         ASSIGN MAIN-BRW:TOOLTIP = MAIN-BRW:TOOLTIP + 
                                   "   Book Rate: " + string(round(ORDTRN.OrdTrn_br_Value / ORDTRN.ORDTRN_UNIT,6)) +
                                   "   Book Value @book rate: " + string(round(ORDTRN.OrdTrn_br_Value,2)).
      IF ORDTRN.PIN <> 0 THEN DO:
         FIND PERSONS WHERE PERSONS.PIN = ORDTRN.PIN NO-LOCK NO-ERROR.
         IF AVAILABLE PERSONS THEN ASSIGN LC_PINname = {INCL\FULLNAME.I}.
      END.
      IF ORDTRN.Fiscal_Year <> "" THEN DO:
         find orddet where ORDDET.Fiscal_Year = ORDTRN.Fiscal_Year
                       and ORDDET.Station_No  = ORDTRN.Station_No
                       and ORDDET.Order_No    = ORDTRN.Order_No
                       and ORDDET.Order_Seq   = ORDTRN.Order_Seq
                     no-lock no-error.
         IF AVAILABLE ORDDET THEN ASSIGN LC_Libell = ORDDET.Order_Libelle.
      END.
      DISPLAY {&LIST-1}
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

FIND FIRST ORDTRN WHERE ORDTRN.ORDTRN_FISCAL  = PC_FISCAL
                    AND ORDTRN.ORDTRN_STATION = PC_STATION
                    AND ORDTRN.ORDTRN_NO      = PI_NO
                    /*AND ORDTRN.ORDTRN_SEQ     = PI_SEQ*/
                  NO-LOCK NO-ERROR.
IF NOT AVAILABLE ORDTRN THEN RETURN "ERROR".
LD_Date   = ORDTRN.OP_DATE.
IF PI_SEQ <> 0 THEN DO:
   FIND FIRST ORDTRN WHERE ORDTRN.ORDTRN_FISCAL  = PC_FISCAL
                       AND ORDTRN.ORDTRN_STATION = PC_STATION
                       AND ORDTRN.ORDTRN_NO      = PI_NO
                       AND ORDTRN.ORDTRN_SEQ     = PI_SEQ
                     NO-LOCK NO-ERROR.
   IF AVAILABLE ORDTRN THEN MAIN-REC = RECID(ORDTRN).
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
   DO WITH FRAME Main-Dlg:
      ASSIGN F_FISCAL  = PC_FISCAL
             F_STATION = PC_STATION
             F_NO      = PI_NO.
      RUN enable_UI.
      RUN OpenQuery.
      /*RUN GetBalance.*/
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
        FOR EACH ORDTRN WHERE ORDTRN.ORDTRN_FISCAL = "" NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK,
            EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK.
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
  DISPLAY F_Fiscal F_Station F_No LD_Date LC_Libell LC_PINname LC_FUND 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Reports Btn_OK MAIN-BRW 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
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
        FOR EACH ORDTRN WHERE ORDTRN.ORDTRN_FISCAL  = F_FISCAL
                          AND ORDTRN.ORDTRN_STATION = F_STATION
                          AND ORDTRN.ORDTRN_NO      = F_NO NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = ORDTRN.Acc_CurCode NO-LOCK,
            EACH FUNDS WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK.
   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE ORDTRN THEN
         MAIN-REC = RECID(ORDTRN).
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

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalUnit Main-Dlg 
FUNCTION RbalUnit RETURNS DECIMAL
  ( pd_unit as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  MESSAGE ld_balunit  pd_unit.
  assign LD_balUNIT = ld_balunit + pd_unit.
  RETURN LD_balUNIT.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION RbalValue Main-Dlg 
FUNCTION RbalValue RETURNS DECIMAL
  ( pd_value as dec ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  assign LD_balVALUE = ld_balVALUE + pd_VALUE.
  RETURN LD_balVALUE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

