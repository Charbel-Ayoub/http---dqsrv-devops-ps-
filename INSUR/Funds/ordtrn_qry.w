&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE t-ORDTRN NO-UNDO LIKE ORDTRN.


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
DEF INPUT PARAMETER  Pi_ref   AS INT  NO-UNDO.
DEF INPUT PARAMETER  PC_FUND  AS CHAR NO-UNDO.
&ELSE
DEF VAR Pi_ref    AS INT  INIT 12  NO-UNDO.
DEF VAR PC_FUND   AS CHAR INIT "A" NO-UNDO.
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
&Scoped-define INTERNAL-TABLES T-ORDTRN CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-ORDTRN.ORDTRN_Fiscal + "-" + STRING(T-ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,">>>>>>9")) + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,">>9")) ~
T-ORDTRN.PIN T-ORDTRN.Acc_Key T-ORDTRN.OrdTrn_Unit T-ORDTRN.Value_Date ~
CURRENCY.Cur_Short T-ORDTRN.OrdTrn_Value T-ORDTRN.OrdTrn_Fees 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-ORDTRN NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-ORDTRN CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-ORDTRN
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Btn_OK RECT-159 
&Scoped-Define DISPLAYED-OBJECTS Desc_Pin F_Fund 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Desc_Pin F_Fund 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 .

DEFINE VARIABLE Desc_Pin AS CHARACTER FORMAT " X(256)":U 
     LABEL "PIN Desc" 
      VIEW-AS TEXT 
     SIZE 70.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_Fund AS CHARACTER FORMAT " X(60)" 
     LABEL "Fund" 
      VIEW-AS TEXT 
     SIZE 70.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137 BY 1.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-ORDTRN, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-ORDTRN.ORDTRN_Fiscal + "-" + STRING(T-ORDTRN.ORDTRN_Station,"9999") + "-" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,">>>>>>9")) + "-" + 
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,">>9")) COLUMN-LABEL " Transaction" FORMAT "x(20)":U
            WIDTH 19.8
      T-ORDTRN.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U
      T-ORDTRN.Acc_Key FORMAT "X(20)":U
      T-ORDTRN.OrdTrn_Unit COLUMN-LABEL "Transaction Units" FORMAT "->>>,>>>,>>9.9<<<<<<<<<":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-ORDTRN.Value_Date FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C ~\ Y" FORMAT "X(5)":U
            WIDTH 6.8
      T-ORDTRN.OrdTrn_Value COLUMN-LABEL "Transaction Value" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 22.8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-ORDTRN.OrdTrn_Fees COLUMN-LABEL "Transaction Fees" FORMAT "->>>,>>>,>>>,>>9.99<<<<<<<<":U
            WIDTH 17.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 137 BY 8.33
         FGCOLOR 1 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     MAIN-BRW AT ROW 3.38 COL 2
     Btn_OK AT ROW 1.57 COL 132 HELP
          "Close Window"
     Desc_Pin AT ROW 2.29 COL 14 COLON-ALIGNED
     F_Fund AT ROW 1.52 COL 14 COLON-ALIGNED HELP
          "Fund Name or Description"
     RECT-159 AT ROW 1.24 COL 2
     SPACE(0.79) SKIP(8.79)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Transaction Orders Query":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: t-ORDTRN T "NEW SHARED" NO-UNDO ims ORDTRN
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN Desc_Pin IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_Fund IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-ORDTRN,ims.CURRENCY WHERE Temp-Tables.T-ORDTRN ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", OUTER"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.T-ORDTRN.Acc_CurCode"
     _FldNameList[1]   > "_<CALC>"
"T-ORDTRN.ORDTRN_Fiscal + ""-"" + STRING(T-ORDTRN.ORDTRN_Station,""9999"") + ""-"" +  TRIM(STRING(T-ORDTRN.OrdTRN_no,"">>>>>>9"")) + ""-"" + 
TRIM(STRING(T-ORDTRN.OrdTRN_SEQ,"">>9""))" " Transaction" "x(20)" ? ? ? ? ? ? ? no ? no no "19.8" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ORDTRN.PIN
"T-ORDTRN.PIN" "PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-ORDTRN.Acc_Key
     _FldNameList[4]   > Temp-Tables.T-ORDTRN.OrdTrn_Unit
"T-ORDTRN.OrdTrn_Unit" "Transaction Units" ? "decimal" ? ? ? 12 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = Temp-Tables.T-ORDTRN.Value_Date
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C \ Y" "X(5)" "character" ? ? ? ? ? ? no ? no no "6.8" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ORDTRN.OrdTrn_Value
"T-ORDTRN.OrdTrn_Value" "Transaction Value" ? "decimal" ? ? ? 12 15 ? no ? no no "22.8" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-ORDTRN.OrdTrn_Fees
"T-ORDTRN.OrdTrn_Fees" "Transaction Fees" ? "decimal" ? ? ? ? ? ? no ? no no "17.2" yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Transaction Orders Query */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Transaction Orders Query */
DO:
  RUN UPDATE_BUTTONS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Transaction Orders Query */
DO:
   RETURN NO-APPLY.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:                                                                     

   IF AVAILABLE T-OrdTRN  THEN DO:
     find persons where persons.pin = T-ORDTRN.pin no-lock no-error.
     if available persons then ASSIGN DESC_PIN:SCREEN-VALUE  = {incl\fullname.i}.
                          ELSE ASSIGN DESC_PIN:SCREEN-VALUE  = "".
     FIND FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE  NO-LOCK NO-ERROR.
     IF AVAILABLE FUNDS THEN ASSIGN F_FUND:SCREEN-VALUE =  FUNDS.FundDesc.
                        ELSE ASSIGN F_FUND:SCREEN-VALUE =  "".
  END.

 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
RUN creat_trn.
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

       ASSIGN MAIN-REC = ?.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE creat_trn Main-Dlg 
PROCEDURE creat_trn :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH ORDDET  WHERE orddet.ORDPLACE_NO = PI_REF  and 
                       OrdDet.FundCode    = PC_FUND 
                 NO-LOCK,
    EACH ORDTRN WHERE ORDTRN.Fiscal_Year  = ORDdet.Fiscal_Year
                  AND ORDTRN.Station_No   = ORDdet.Station_No
                  AND ORDTRN.Order_No     = ORDdet.Order_No
                  AND ORDTRN.Order_Seq    = ORDdet.Order_Seq
                NO-LOCK:
    CREATE T-ORDTRN.
    BUFFER-COPY ORDTRN TO T-ORDTRN.
END.
DO WITH FRAME MAIN-DLG:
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
  DISPLAY Desc_Pin F_Fund 
      WITH FRAME Main-Dlg.
  ENABLE MAIN-BRW Btn_OK RECT-159 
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
def var ld_rate   as dec no-undo.
DO WITH FRAME Main-Dlg:
   OPEN QUERY MAIN-BRW
       FOR EACH T-ORDTRN NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = T-ORDTRN.Acc_CurCode OUTER-JOIN NO-LOCK. 

   IF MAIN-REC = ? THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      IF AVAILABLE T-ORDTRN THEN
         MAIN-REC = RECID(T-ORDTRN).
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons Main-Dlg 
PROCEDURE Update_Buttons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/* DO WITH FRAME Main-Dlg:                                                                                 */
/*     FIND FIRST t-fundmr_det NO-LOCK NO-ERROR.                                                           */
/*     ASSIGN Bn_print:SENSITIVE = (AVAILABLE T-FUNDMR_DET)                                                */
/*            Bn_ACTG:SENSITIVE  = (AVAILABLE T-FUNDMR_DET /* AND (F_DATE = TODAY OR F_DATE = LD_PEOM) */  */
/*                                  AND NOT CAN-FIND(FIRST T-FUNDMR WHERE T-FUNDMR.MR_TYPE   = PC_OPTION   */
/*                                                                    AND T-FUNDMR.MR_Status <> "C"))      */
/*            Bn_PRDET:SENSITIVE = (AVAILABLE T-FUNDMR_DET)                                                */
/*            Bn_Compute:SENSITIVE = (f_date <> ?)                                                         */
/*            Bn_PRDET:VISIBLE = (pc_option = "M") .                                                       */
/* END.                                                                                                    */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

