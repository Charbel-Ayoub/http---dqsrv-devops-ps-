&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------
  Description: Advances on Invoices.
  Author: Cosette / E.Bitar
  Created: 31/01/2001
------------------------------------------------------------------------*/
CREATE WIDGET-POOL.
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  50
&SCOPED-DEFINE HEADER_SIZE  9

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEF VAR LD_From             AS DATE NO-UNDO.  /**INVOICES.LD_From  Beginning date for Invoices with Terms **/
DEF VAR LD_To               AS DATE NO-UNDO.  /**INVOICES.LD_To    Ending    date for Invoices with Terms **/
DEF VAR NBR_DAYS            AS INT  NO-UNDO.
DEF VAR LD_ADV              AS DEC  NO-UNDO.
DEF VAR LCUR                AS CHAR NO-UNDO.
DEF VAR LC_WORK             AS CHAR NO-UNDO.
DEF VAR LC_Fiscal           AS CHAR NO-UNDO.
DEF VAR LC_Station          AS CHAR NO-UNDO.
DEF VAR LI_FirstDocNo  LIKE GLDOCHDR.DOC_NO NO-UNDO.
DEF VAR LI_DocNo       LIKE GLDOCHDR.DOC_NO NO-UNDO.
DEF VAR LI_CCDec            AS INT  NO-UNDO.
DEF VAR LD_CCurRate         AS DEC  NO-UNDO.
DEF VAR LL_Work             AS LOG  NO-UNDO INIT no.
DEF VAR LL_Created          AS LOG  NO-UNDO INIT no.
DEF VAR LL_CanExport        AS LOG  NO-UNDO INIT no.
DEF VAR LL_AccGen           AS LOG  NO-UNDO INIT no.
DEF VAR LC_REPNAME          AS CHAR NO-UNDO INIT "C:\IMS\PR-ACC.PRN". 

DEF STREAM R-STREAM.

DEF TEMP-TABLE T-PRADV    NO-UNDO LIKE PRADV.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-80 RECT-81 Btn_Ok Btn_Cancel Btn_Acc ~
LL_View LD_Date BTN_ViewRes Btn_ViewAcc FI-LastOpDt 
&Scoped-Define DISPLAYED-OBJECTS LC_Stno LL_View LD_Date LC_HELP ~
FI-LastOpDt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 REP-MSG2 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Acc 
     IMAGE-UP FILE "icons\database":U
     IMAGE-INSENSITIVE FILE "icons\database-i":U
     LABEL "Generate" 
     SIZE 7.2 BY 1.62 TOOLTIP "Update Database"
     FONT 10.

DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "adeicon\exit-au":U
     LABEL "Exit" 
     SIZE 7.2 BY 1.62 TOOLTIP "Exit From Program".

DEFINE BUTTON Btn_Ok AUTO-GO 
     IMAGE-UP FILE "adeicon\export-u":U
     IMAGE-INSENSITIVE FILE "adeicon\export-i":U
     LABEL "Extract" 
     SIZE 7.2 BY 1.62 TOOLTIP "Extract Payable / Receivable In Advance"
     FONT 10.

DEFINE BUTTON Btn_ViewAcc 
     LABEL "View Accounting Documents" 
     SIZE 32.6 BY 1.24.

DEFINE BUTTON BTN_ViewRes 
     LABEL "View Result" 
     SIZE 19.2 BY 1.24 TOOLTIP "View Extract Result".

DEFINE VARIABLE LC_HELP AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 400
     SIZE 52.6 BY 6.14
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FI-LastOpDt AS DATE FORMAT "99/99/9999":U 
      VIEW-AS TEXT 
     SIZE 19 BY 1.57
     FGCOLOR 1 FONT 24 NO-UNDO.

DEFINE VARIABLE LC_Stno AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.14
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Date" 
     VIEW-AS FILL-IN 
     SIZE 16.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 52.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27 BY 2.05.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62.2 BY 1.67.

DEFINE VARIABLE LL_View AS LOGICAL INITIAL no 
     LABEL "Generate Report Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 36.8 BY .81 TOOLTIP "Viewing Result without Affecting DataBase"
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Ok AT ROW 1.62 COL 3.4
     Btn_Cancel AT ROW 1.62 COL 20.2
     Btn_Acc AT ROW 1.67 COL 11.8
     LC_Stno AT ROW 1.86 COL 58 COLON-ALIGNED
     LL_View AT ROW 7.81 COL 11
     LD_Date AT ROW 9.1 COL 9 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     REP-MSG2 AT ROW 10.52 COL 9 COLON-ALIGNED
     LC_HELP AT ROW 12 COL 11 NO-LABEL
     BTN_ViewRes AT ROW 18.38 COL 11
     Btn_ViewAcc AT ROW 18.38 COL 30.8
     FI-LastOpDt AT ROW 6 COL 44.4 COLON-ALIGNED NO-LABEL
     "   Extract Payables/Receivables In Advance" VIEW-AS TEXT
          SIZE 60.2 BY 1.38 AT ROW 4.48 COL 7.4
          FGCOLOR 4 FONT 26
     "Last Operation Date" VIEW-AS TEXT
          SIZE 36.4 BY 1.19 AT ROW 6.14 COL 10
          FGCOLOR 1 FONT 24
     RECT-80 AT ROW 1.38 COL 2
     RECT-81 AT ROW 4.29 COL 6.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 73.2 BY 18.95.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Payable/Receivable In Advance"
         HEIGHT             = 19
         WIDTH              = 70.4
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR EDITOR LC_HELP IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_HELP:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Stno IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Payable/Receivable In Advance */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Payable/Receivable In Advance */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME C-Win
ON ENTRY OF FRAME MAIN-FRAME
DO:

    ASSIGN LC_HELP = "This process will perform the Followings:"  + chr(13) + chr(10)
                     + chr(13) + chr(10) + 
                   "- Extract Button calculates Payables/Receivables " + chr(13) + chr(10) +  
                   "  in advance without affecting database." + chr(13) + chr(10) + 
                   "- Update DataBase Button Reverses last Pay./Rec."  + chr(13) + chr(10) +
                   "  in advance documents, and creates a new ones." + chr(13) + chr(10) +
                   "- Generate Report Only (Option) DisRegard Dates," + chr(13) + chr(10) +
                   "  Used for Statistical Purposes.".
  DISPLAY LC_Help
          LC_Stno  WITH FRAME MAIN-FRAME.
  
  RUN lib\CanDoIt.p ("PRADV", "EXPORT", OUTPUT LL_CanExport).
  ASSIGN BTN_ACC:SENSITIVE = NO
          BTN_OK:SENSITIVE = NO
          BTN_ViewRes:SENSITIVE = NO
          BTN_ViewAcc:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Acc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Acc C-Win
ON CHOOSE OF Btn_Acc IN FRAME MAIN-FRAME /* Generate */
DO:
    ASSIGN LL_AccGen = yes.
    REP-MSG2 = "".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    ASSIGN BTN_ACC:SENSITIVE = NO.
    RUN RvrsLastDocuments.  
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Operation was Aborted Nothing Done , Error - " RETURN-VALUE
          VIEW-AS ALERT-BOX ERROR.
       REP-MSG2 = "".
       REP-MSG2 = "Abnormal Termination".
       DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    END.
    RUN CreateAccDoc (INPUT "P").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX ERROR.
    END.
    
    RUN CreateAccDoc (INPUT "R").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX ERROR.
    END.
    RUN DumpAccDoc.
    RUN UpdateDataBase.
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Operation was Aborted Nothing Done , Error - " RETURN-VALUE
          VIEW-AS ALERT-BOX ERROR.
       REP-MSG2 = "".
       REP-MSG2 = "Abnormal Termination".
       DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    END.
    REP-MSG2 = "".
    REP-MSG2 = "Successful Termination".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    ASSIGN Btn_ViewAcc:SENSITIVE = yes.
    APPLY "Entry" TO BTN_ViewAcc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel C-Win
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Exit */
DO:
  RUN CleanTempTables.
  IF LL_Created AND NOT LL_AccGen THEN DO:
        FIND PRADV WHERE PRADV.InvType = "MAIN" NO-ERROR.
        IF NOT AVAILABLE PRADV THEN DO:
          MESSAGE "Something Wrong PRADV MAIN Record is Missing."
                VIEW-AS ALERT-BOX ERROR.
          RETURN "PRADV-ERR".        
        END.
      ELSE DO:
        MESSAGE "Attention You were Suppose to Press On DataBase Button!" skip
                "Since You Didn't Choose (Generate Report Only) Option. " skip
                "       So I'll Neglect the Whole Operation.   "         
              VIEW-AS ALERT-BOX ERROR.
        DELETE PRADV.
      END.
  END.    
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Ok C-Win
ON CHOOSE OF Btn_Ok IN FRAME MAIN-FRAME /* Extract */
DO:
  IF LD_DATE = ? THEN DO:
     MESSAGE "Invalid Date".
     APPLY "ENTRY" TO LD_DATE.
     RETURN NO-APPLY.
  END. 
  FIND PRADV WHERE PRADV.InvType = "main" NO-LOCK NO-ERROR.
  IF NOT LL_VIEW THEN DO:
    IF PRADV.Op_Date >= LD_DATE THEN DO:
       MESSAGE "Date must be > Last Operation Date " PRADV.Op_Date.
       APPLY "ENTRY" TO LD_DATE.
       RETURN NO-APPLY.
    END.
    IF LD_DATE > TODAY THEN DO:
       MESSAGE "Date must be < OR = " today.
       APPLY "ENTRY" TO LD_DATE.
       RETURN NO-APPLY.
    END. 
    IF ((LD_DATE - PRADV.Op_Date) < 85) or ((LD_DATE - PRADV.Op_Date) > 95) THEN DO:
        MESSAGE "  Attention You Are Suppose to Run " Skip
                "    this program every 3 months," Skip
               "If you want to continue Please Confirm..." Skip(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Warning"
         UPDATE LL_WORK.
    END.
    IF LL_WORK = NO THEN RETURN.
  END.
  RUN CleanTempTables.
  RUN MainLogic.
  RUN DumpT-PRADV.
  REP-MSG2 = "Extraction Successfully Terminated".
  DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
  ASSIGN BTN_ACC:SENSITIVE = YES
          BTN_OK:SENSITIVE = NO
          BTN_ViewRes:SENSITIVE = YES.
  IF LL_VIEW THEN DO:
     ASSIGN Btn_ACC:SENSITIVE = NO.
  END.
  APPLY "Entry" TO BTN_ViewRes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ViewAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ViewAcc C-Win
ON CHOOSE OF Btn_ViewAcc IN FRAME MAIN-FRAME /* View Accounting Documents */
DO:
  RUN PRINTACCDOCUMENTS. 
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_RepName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_ViewRes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_ViewRes C-Win
ON CHOOSE OF BTN_ViewRes IN FRAME MAIN-FRAME /* View Result */
DO:
  RUN ViewExtractResult.
  APPLY "ENTRY" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date C-Win
ON ENTRY OF LD_Date IN FRAME MAIN-FRAME /* Date */
DO:
  FIND PRADV WHERE PRADV.InvType = "MAIN" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRADV THEN DO:
     ASSIGN FI-LastOpDt = ?.     
  END.
  ELSE DO:
     ASSIGN FI-LastOpDt = PRADV.Op_Date. 
  END.
  DISPLAY FI-LastOpDt WITH FRAME MAIN-FRAME.
    ASSIGN BTN_ViewRes:SENSITIVE = NO
           BTN_ViewAcc:SENSITIVE = NO
               BTN_Acc:SENSITIVE = NO
           REP-MSG2:SCREEN-VALUE = "".

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date C-Win
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* Date */
DO:
  ASSIGN {&self-name}
         Btn_OK:SENSITIVE = NO.
  IF LL_CANEXPORT THEN ASSIGN Btn_OK:SENSITIVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_View C-Win
ON ENTRY OF LL_View IN FRAME MAIN-FRAME /* Generate Report Only */
DO:
  FIND PRADV WHERE PRADV.InvType = "MAIN" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRADV THEN DO:
     ASSIGN FI-LastOpDt = ?.     
  END.
  ELSE DO:
     ASSIGN FI-LastOpDt = PRADV.Op_Date. 
  END.
  DISPLAY FI-LastOpDt WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_View C-Win
ON VALUE-CHANGED OF LL_View IN FRAME MAIN-FRAME /* Generate Report Only */
DO:
  ASSIGN {&self-name}.
  ASSIGN BTN_ViewRes:SENSITIVE = NO
         BTN_ViewAcc:SENSITIVE = NO
             BTN_Acc:SENSITIVE = NO
             REP-MSG2:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
  
APPLY "ENTRY" TO LL_VIEW.

FIND SYSENV NO-LOCK NO-ERROR.
    IF AVAILABLE SYSENV THEN DO:
        FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Base_Cur NO-LOCK NO-ERROR.
        IF AVAILABLE CURRENCY THEN ASSIGN LCUR = CURRENCY.Cur_Short.
    END.
FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CC-CY".
LI_CCDec = CURRENCY.Nbr_Dec.
RUN lib\GetCYRat.p (Today, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE = "ERROR" THEN DO:
   MESSAGE "Invalid Control C/Y Rate for Operation Date: " STRING(Today,"99/99/9999") SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
END.

RUN lib\SysParam.p ("_SYSTEM.INI", "_EOM-STATION", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN DO:
    MESSAGE "Unknown Beginning of Month Station!" SKIP(1)
       VIEW-AS ALERT-BOX ERROR.
    RETURN "ERROR".
 END.

ASSIGN LD_From = DATE(01,01,YEAR(TODAY))
       LD_To   = DATE(12,31,YEAR(TODAY)).
ASSIGN LC_Station = LC_Work
       LC_Stno:screen-value = LC_Work
       LC_Fiscal  = STRING(YEAR(TODAY),"9999").

ASSIGN Btn_Acc:SENSITIVE = NO.
  
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
   WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables C-Win 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:  
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PRADV:
       DELETE T-PRADV.
   END.
   FOR EACH T-GLDOCHDR:
       DELETE T-GLDOCHDR.
   END.
   FOR EACH T-GLDOCDET:
       DELETE T-GLDOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAccDoc C-Win 
PROCEDURE CreateAccDoc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Type AS CHAR NO-UNDO.
DEF VAR LC_Libelle          AS CHAR NO-UNDO.
DEF VAR LC_GlnoDet          AS CHAR NO-UNDO.
DEF VAR LC_GlnoHdr          AS CHAR NO-UNDO.
DEF VAR LD_AmtHdr           AS DEC  NO-UNDO.
DEF VAR LD_AmtDet           AS DEC  NO-UNDO.
DEF VAR LD_AmtDetCC         AS DEC  NO-UNDO.
DEF VAR LI_DocSeq           AS INT  NO-UNDO.
DEF VAR LI_DbCr             AS INT  NO-UNDO.
/*
FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CC-CY".
LI_CCDec = CURRENCY.Nbr_Dec.

RUN lib\GetCYRat.p (Today, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE = "ERROR" THEN DO:
   MESSAGE "Invalid Control C/Y Rate for Operation Date: " STRING(Today,"99/99/9999") SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
END.
*/
ASSIGN LC_Libelle = (IF PC_Type = "P" then "Payables " ELSE "Receivables ") + 
                    "In Advance On " + 
                    String(LD_DATE,"99/99/9999").

ASSIGN LI_DbCr = (IF PC_Type = "P" then 1 ELSE -1).

FIND LAST T-GLDOCHDR WHERE T-GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND   T-GLDOCHDR.Station_No  = INTEGER(LC_Station) NO-LOCK NO-ERROR.
IF AVAILABLE T-GLDOCHDR THEN DO:
   LI_DocNo = T-GLDOCHDR.Doc_No + 1.
END.
ELSE DO:
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND GLDOCHDR.Station_No  = INTEGER(LC_Station) NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN ASSIGN LI_DocNo      = GLDOCHDR.Doc_No + 1
               LI_FirstDocNo = LI_DocNo.
   ELSE ASSIGN LI_DocNo      = 1
               LI_FirstDocNo = 1.
END.   
LI_DocSeq = 0.

PRADV-LOOP:
    FOR EACH T-PRADV WHERE T-PRADV.InvType = PC_TYPE NO-LOCK
        BREAK BY T-PRADV.GL_NoHdr 
              BY T-PRADV.GL_NoDet         
        TRANSACTION
        ON ERROR  UNDO PRADV-LOOP, NEXT PRADV-LOOP
        ON ENDKEY UNDO PRADV-LOOP, NEXT PRADV-LOOP
        ON QUIT   UNDO PRADV-LOOP, NEXT PRADV-LOOP
        ON STOP   UNDO PRADV-LOOP, NEXT PRADV-LOOP:
        IF T-PRADV.Amount = 0 THEN NEXT PRADV-LOOP.
        REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
        DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.

        IF FIRST-OF (T-PRADV.GL_NoHdr) THEN DO:
           ASSIGN LC_GlnoHdr  = T-PRADV.GL_NoHdr
                  LD_AmtHdr   = 0
                  LD_AmtDet   = 0.
        END.
        IF FIRST-OF (T-PRADV.GL_NoDet) THEN DO:
           LC_GlnoDet  = T-PRADV.GL_NoDet.
           LD_AmtDet   = 0.
        END.
        ASSIGN LD_AmtDet = LD_AmtDet + T-PRADV.Amount
               LD_AmtHdr = LD_AmtHdr + T-PRADV.Amount.

        IF LAST-OF (T-PRADV.GL_NoDet) THEN DO:
           LD_AmtDetCC = ROUND(LD_AmtDet / LD_CCurRate, LI_CCDec).
           LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDet (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", T-PRADV.Cur_Code,
                                          LC_GlnoDet, LI_DbCr, 
                                          LD_AmtDet, LD_AmtDet,
                                          LD_AmtDetCC, LD_AmtDet).
        END.
        IF LAST-OF (T-PRADV.GL_NoHdr) THEN DO:
           ASSIGN LI_DbCr     = LI_DbCr * -1
                  LD_AmtDetCC = ROUND(LD_AmtHdr / LD_CCurRate, LI_CCDec)
                    LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDet (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", T-PRADV.Cur_Code,
                                          LC_GlnoHdr, LI_DbCr, 
                                          LD_AmtHdr, LD_AmtHdr,
                                          LD_AmtDetCC, LD_AmtHdr).
           
           RUN CreateDocHdr (LC_Libelle, LI_DocNo, LD_AmtHdr, "PR", LI_DocSeq).
           LI_DocNo = LI_DocNo + 1.
        END.
    END.
    
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet C-Win 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF INPUT PARAMETER PI_DocNo    AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_DocSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PIN      AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PINSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PC_Libelle  AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_AccCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_OrgCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_GLNO     AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PI_SIGN     AS INT      NO-UNDO.
    DEF INPUT PARAMETER PD_FCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_LCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_CCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_OCAmt    AS DEC      NO-UNDO.
    
    CREATE T-GLDOCDET.
    ASSIGN T-GLDOCDET.Fiscal_Year = LC_Fiscal
           T-GLDOCDET.Station_No  = INTEGER(LC_Station)
           T-GLDOCDET.Doc_No      = PI_DocNo
           T-GLDOCDET.Doc_Seq     = PI_DocSeq
           T-GLDOCDET.Doc_Date    = Today
           T-GLDOCDET.Third_Party = (PI_PIN > 0)
           T-GLDOCDET.PIN         = PI_PIN
           T-GLDOCDET.PIN_Seq     = PI_PINSeq
           T-GLDOCDET.GL_No       = PC_GLNO
           T-GLDOCDET.Cur_Code    = PC_AccCur
           T-GLDOCDET.Doc_Libelle = PC_Libelle
           T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
           T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
           T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
           T-GLDOCDET.OC_Amount   = ABSOLUTE(PD_OCAmt)
           T-GLDOCDET.Org_Cur     = PC_OrgCur
           T-GLDOCDET.Anl_Status  = ""
           T-GLDOCDET.Formula_ID  = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocHdr C-Win 
PROCEDURE CreateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF INPUT PARAMETER PC_Libel  AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER PI_DocNo  LIKE GLDOCHDR.Doc_No     NO-UNDO.
    DEF INPUT PARAMETER PD_TotLC  LIKE GLDOCHDR.LC_CREDIT  NO-UNDO.
    DEF INPUT PARAMETER PC_DocSrc LIKE GLDOCHDR.Doc_Source NO-UNDO.
    DEF INPUT PARAMETER PI_DocSeq AS INT   NO-UNDO.
    CREATE T-GLDOCHDR.
    ASSIGN T-GLDOCHDR.Fiscal_Year  = LC_Fiscal
           T-GLDOCHDR.Station_No   = INTEGER(LC_Station)
           T-GLDOCHDR.Doc_No       = PI_DocNo
           T-GLDOCHDR.Doc_Date     = Today
           T-GLDOCHDR.Doc_Source   = PC_DocSrc
           T-GLDOCHDR.Doc_Desc     = PC_Libel
           T-GLDOCHDR.LC_Credit    = ABSOLUTE(PD_TotLC) 
           T-GLDOCHDR.LC_Debit     = ABSOLUTE(PD_TotLC)
           T-GLDOCHDR.Link_Type    = ""
           T-GLDOCHDR.Link_Refer   = ""
           T-GLDOCHDR.Nbr_Details  = PI_DocSeq
           T-GLDOCHDR.User_No      = GI_UserNo      
           T-GLDOCHDR.Balanced     = no
           T-GLDOCHDR.Posted       = no
           T-GLDOCHDR.Reversed     = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePRADV C-Win 
PROCEDURE CreatePRADV :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
FOR EACH T-PRADV NO-LOCK:
    IF CAN-FIND (PRADV OF T-PRADV) THEN DO:
       MESSAGE "Something Wrong PRADV Record is Already Exists" SKIP
               "     While you are Creating One!!!"
               VIEW-AS ALERT-BOX ERROR.
       RETURN "PRADV-ERR".        
    END.   
    CREATE PRADV.
    BUFFER-COPY T-PRADV
             TO PRADV.
END.
FIND LAST GLDOCHDR WHERE GLDOCHDR.FISCAL     = LC_FISCAL
                     AND GLDOCHDR.Station_No = INT(LC_STATION) NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN DO:
    MESSAGE "Something Wrong GLDOCHDR"
          VIEW-AS ALERT-BOX ERROR.
    RETURN "GLDOCHDR-ERR".        
END.
                     
FIND PRADV WHERE PRADV.InvType = "MAIN" NO-ERROR.
IF NOT AVAILABLE PRADV THEN DO:
    MESSAGE "Something Wrong PRADV MAIN Record is Missing."
          VIEW-AS ALERT-BOX ERROR.
    RETURN "PRADV-ERR".        
END.
ELSE DO:
     ASSIGN PRADV.Op_Date     = LD_DATE /*Last Date Applied*/
            PRADV.Cur_Code    = LC_STATION /*Station no.*/
            PRADV.GL_NoDet    = STRING(LI_FirstDocNo) + "," + STRING(GLDOCHDR.Doc_No) /*First & Last Folios*/
            PRADV.Amount      = YEAR(TODAY). /*Fiscal Year*/
END.            
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteAccDoc C-Win 
PROCEDURE DeleteAccDoc :
DEF INPUT PARAMETER PI_DocNo AS INT  NO-UNDO.

FOR EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                    AND GLDOCHDR.Station_No  = T-GLDOCHDR.Station_No
                    AND GLDOCHDR.Doc_No > PI_DocNo:
    FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                        AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                        AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No:
        DELETE GLDOCDET.
    END.
    DELETE GLDOCHDR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAccDoc C-Win 
PROCEDURE DumpAccDoc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO C:\IMS\T-GlDocHdr.TXT.
FOR EACH T-GlDocHdr NO-LOCK:
    EXPORT T-GlDocHdr.
END.    
OUTPUT CLOSE.
OUTPUT TO C:\IMS\T-GlDocDet.TXT.
FOR EACH T-GlDocDet NO-LOCK:
    EXPORT T-GlDocDet.
END.    
OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpT-PRADV C-Win 
PROCEDURE DumpT-PRADV :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO C:\IMS\T-PRADV.TXT.
FOR EACH T-PRADV NO-LOCK:
    EXPORT T-PRADV.
END.    
OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win _DEFAULT-ENABLE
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
  DISPLAY LC_Stno LL_View LD_Date LC_HELP FI-LastOpDt 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  ENABLE RECT-80 RECT-81 Btn_Ok Btn_Cancel Btn_Acc LL_View LD_Date BTN_ViewRes 
         Btn_ViewAcc FI-LastOpDt 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MainLogic C-Win 
PROCEDURE MainLogic :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Type   AS CHAR NO-UNDO.
DEF VAR LC_WORK   AS CHAR NO-UNDO.
DEF VAR LC_Acc    AS CHAR NO-UNDO.
DEF VAR LD_Amount AS DEC  NO-UNDO.
DEF VAR LC_Cur    AS CHAR NO-UNDO.
ASSIGN LL_AccGen  = no
       LL_Created = no.
IF NOT LL_VIEW THEN DO:
   FIND FIRST PRADV NO-ERROR.
   IF NOT AVAILABLE PRADV THEN DO:
       CREATE PRADV.
       ASSIGN PRADV.InvType  = "MAIN"
              PRADV.GL_NoHdr = "Record Contains Last Date Applied,Fiscal Year,Station,Starting/Ending Folio Nos."
              PRADV.GL_NoDet = "0000000,0000000".
       ASSIGN LL_Created     =  yes.
   END. 
END.
FOR EACH CODES WHERE (CODES.Tbl_Name = "_INV-REFER-P" AND CODES.Arb_Short <> "")
                  OR (CODES.Tbl_Name = "_INV-REFER-R" AND CODES.Arb_Short <> "") NO-LOCK,
    EACH INVOICES WHERE INVOICES.ReferCode = CODES.Code 
                    AND INVOICES.IsPending = no 
                    AND INVOICES.IsPending = no 
                    AND YEAR(INVOICES.INVDATE) > 2001
                    no-lock:
        ASSIGN LD_FROM = ?
               LD_TO   = ?.      
        ASSIGN LC_WORK = ENTRY(2,INVOICES.INVDESC,"«") /*Alt-174*/
               LC_WORK = ENTRY(1,LC_WORK) 
               LD_FROM = DATE(LC_WORK) NO-ERROR.
        if ld_from = ? then next.
        IF ERROR-STATUS:ERROR THEN DO:
           MESSAGE "INVALID (From Date) Value " ld_from 
           " For Invoice ReferCode/Serial:" INVOICES.ReferCode "/" INVOICES.SerialNo
               VIEW-AS ALERT-BOX ERROR.
           NEXT.
        END.       
        ELSE DO:
            ASSIGN LC_WORK = ENTRY(2,INVOICES.INVDESC,"«") /*Alt-175*/
                   LC_WORK = ENTRY(2,LC_WORK)
                   LD_TO   = DATE(LC_WORK).
            if ld_to = ? then next.
            IF ERROR-STATUS:ERROR THEN DO:
               MESSAGE "INVALID (To Date) Value For Invoice ReferCode/Serial:" INVOICES.ReferCode "/" INVOICES.SerialNo
                   VIEW-AS ALERT-BOX ERROR.
               NEXT.
            END.       
            ELSE DO:
                IF (LD_DATE > LD_From AND LD_DATE <= LD_To ) THEN DO:
                   REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
                   DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
                   FOR EACH INVDET OF INVOICES NO-LOCK:
                       ASSIGN NBR_DAYS  = LD_To - LD_From
                              LD_Amount = ROUND(((INVDET.AmtLC * (LD_To - LD_DATE)) / NBR_DAYS), 0).
                       FIND T-PRADV WHERE T-PRADV.Op_Date  = LD_DATE
                                      AND T-PRADV.InvType  = INVOICES.InvType
                                      AND T-PRADV.GL_NoHdr = TRIM(CODES.Arb_Short)
                                      AND T-PRADV.GL_NoDet = INVDET.GL_No NO-ERROR.
                       IF AVAILABLE T-PRADV THEN DO:
                          ASSIGN T-PRADV.Amount = T-PRADV.Amount + LD_Amount.
                       END.
                       ELSE DO:       
                        CREATE T-PRADV.
                        ASSIGN T-PRADV.InvType     = INVOICES.InvType
                               T-PRADV.GL_NoHdr    = TRIM(CODES.Arb_Short)
                               T-PRADV.GL_NoDet    = INVDET.GL_No
                               T-PRADV.Op_Date     = LD_DATE
                               T-PRADV.Amount      = LD_Amount
                               T-PRADV.Cur_Code    = "01".
                       END.       
                   END.
                END.
            END.    
        END.                  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAccDocuments C-Win 
PROCEDURE PrintAccDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_DESC     AS CHAR FORMAT "X(45)"     NO-UNDO. 
DEF VAR LC_Stno     AS CHAR FORMAT "X(45)"     NO-UNDO.          
DEF VAR LC_CODE     AS CHAR FORMAT "X(13)"     NO-UNDO. 
DEF VAR LC_DOCNO    AS CHAR FORMAT "X(11)"     NO-UNDO. 
DEF VAR LC_CURR     AS CHAR FORMAT "X(5)"      NO-UNDO. 
DEF VAR LC_DB       AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LC_CDT      AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LD_DailyDB  AS DEC                     NO-UNDO.
DEF VAR LD_DailyCR  AS DEC                     NO-UNDO.
DEF VAR LD_DailyCC  AS DEC                     NO-UNDO.
DEF VAR LI_OLD_NO   AS INT                     NO-UNDO.
DEF VAR LI_FromStno AS INT                     NO-UNDO.
DEF VAR LI_ToStno   AS INT                     NO-UNDO.
DEF VAR LL_NewPage  AS LOG                     NO-UNDO.

/* TEMPLATE CODE ***********************/

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
ASSIGN LL_NewPage = yes.
/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT 1    FORMAT "X(50)"
          "Date:"                      TO 208
          TODAY                        TO 220   FORMAT "99/99/9999"     SKIP(1)
        "Payables/Receivables Accounting Documents AT:" AT 38
          LD_Date                      FORMAT "99/99/9999"
          "Page:"                      TO 208
          STRING(PAGE-NUMBER(R-STREAM),">>,>>9") TO 220 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Totals:"    TO 156
        LD_DailyDB       AT 158 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCR       AT 179 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCC              FORMAT "->>>>,>>>,>>>,>>9.99<"
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_OLD_NO  = 0
          LD_DailyDB = 0
          LD_DailyCR = 0
          LD_DailyCC = 0.
          
   FOR EACH T-GLDOCDET NO-LOCK:
       ASSIGN LC_DOCNO = STRING(T-GLDOCDET.Station_No,"99") + "-" + 
                         STRING(T-GLDOCDET.Doc_No,"9999999").
       
       FIND CURRENCY WHERE CURRENCY.Cur_Code = T-GLDOCDET.Cur_Code NO-LOCK NO-ERROR.
       IF AVAILABLE CURRENCY THEN 
          LC_CURR = CURRENCY.Cur_Short.
       
       IF NOT T-GLDOCDET.Third_Party THEN DO:    
          LC_CODE = FILL(" ", 2) + STRING(T-GLDOCDET.GL_No,"99.999.99.9").   
          FIND FIRST CHART WHERE CHART.GL_No = T-GLDOCDET.GL_No NO-LOCK NO-ERROR.
          IF AVAILABLE CHART THEN                     
             LC_DESC = CHART.GL_Desc.
       END.
       ELSE DO:
          ASSIGN LC_CODE = "C " + STRING(T-GLDOCDET.PIN,"99999999") + "-" + STRING(T-GLDOCDET.PIN_Seq,"99").
          FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN     = T-GLDOCDET.PIN AND 
                                    ACCOUNTS.PIN_Seq = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
          IF AVAILABLE ACCOUNTS THEN 
          LC_DESC = ACCOUNTS.Acc_Name.  
       END.                              
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          PAGE STREAM R-STREAM.
          LL_NewPage = yes.
       END.
       ELSE DO:
          LL_NewPage = (LD_DailyDB = 0 AND LD_DailyCR = 0).
          IF LI_OLD_NO <> T-GLDOCDET.Doc_No THEN DO:
             DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
          END.
       END.

       IF T-GLDOCDET.LC_Amount < 0 THEN DO:
          ASSIGN LC_DB = STRING(ABSOLUTE(T-GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_CDT = FILL(" ",20)
                 LD_DailyDB = LD_DailyDB - T-GLDOCDET.LC_Amount.
       END.   
       ELSE DO:    
          ASSIGN LC_CDT = STRING(ABSOLUTE(T-GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_DB  = FILL(" ",20)
                 LD_DailyCR = LD_DailyCR + T-GLDOCDET.LC_Amount.
       END.          
       ASSIGN LD_DailyCC = LD_DailyCC + T-GLDOCDET.CC_Amount.
       
       DISPLAY STREAM R-STREAM
               T-GLDOCDET.Doc_Date     FORMAT "99/99/9999" LABEL "Date"
                                       WHEN LL_NewPage
               LC_DOCNO              FORMAT "X(11)" COLUMN-LABEL "Document no"
                                       WHEN (LI_OLD_NO <> T-GLDOCDET.Doc_No OR
                                            LL_NewPage)
               LC_CODE               FORMAT "X(13)" COLUMN-LABEL "  Accounts "
               LC_DESC               FORMAT "X(45)" COLUMN-LABEL "Account  Description"
               T-GLDOCDET.Doc_Libelle  FORMAT "X(45)" COLUMN-LABEL "L  i  b  e  l  l  e"
               LC_CURR               FORMAT "X(5)"  COLUMN-LABEL "C/Y"
               T-GLDOCDET.FC_Amount    FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                                    COLUMN-LABEL "Foreign C/Y Amount"
               LC_DB                 FORMAT "X(20)" COLUMN-LABEL "       D  E  B  I  T"
               LC_CDT                FORMAT "X(20)" COLUMN-LABEL "    C  R  E  D  I  T"
               T-GLDOCDET.CC_Amount    FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                                    COLUMN-LABEL "Control C/Y Amount"
          WITH FRAME REPORT-1 DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */
       ASSIGN LI_OLD_NO = T-GLDOCDET.Doc_No.

   END. /* FOR EACH... */

END.
OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RvrsLastDocuments C-Win 
PROCEDURE RvrsLastDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_FYEAR   AS CHAR              NO-UNDO.
DEF VAR LI_STNO    AS INT               NO-UNDO.
DEF VAR LI_FRMDOC  LIKE GLDOCHDR.DOC_NO NO-UNDO.
DEF VAR LI_TODOC   LIKE GLDOCHDR.DOC_NO NO-UNDO.
FIND PRADV WHERE PRADV.InvType = "MAIN" NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRADV THEN DO:
   RETURN "".
END.
ELSE DO:
    ASSIGN LC_FYEAR   = STRING(INT(PRADV.AMOUNT),"9999")
           LI_STNO    = INT(PRADV.Cur_Code)
           LI_FRMDOC  = INT(ENTRY(1,PRADV.GL_NoDet))       
           LI_TODOC   = INT(ENTRY(2,PRADV.GL_NoDet)).  
    FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_Fiscal
                         AND GLDOCHDR.Station_No  = INTEGER(LC_Station) NO-LOCK NO-ERROR.
    IF AVAILABLE GLDOCHDR
       THEN ASSIGN LI_DocNo = GLDOCHDR.Doc_No + 1.
       ELSE RETURN "GLDOCHDR-ERR".
END.   

FOR EACH GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = LC_FYEAR
                    AND GLDOCHDR.Station_No  = LI_STNO
                    AND GLDOCHDR.Doc_No     >= LI_FRMDOC
                    AND GLDOCHDR.Doc_No     <= LI_TODOC NO-LOCK:
    CREATE T-GLDOCHDR.
           BUFFER-COPY GLDOCHDR TO T-GLDOCHDR.
    ASSIGN T-GLDOCHDR.Doc_No      = LI_DocNo
           T-GLDOCHDR.Fiscal_Year = LC_FISCAL 
           T-GLDOCHDR.Station_No  = INTEGER(LC_Station)
           T-GLDOCHDR.Doc_Date    = TODAY
           T-GLDOCHDR.User_No     = GI_UserNo.     
           T-GLDOCHDR.Doc_Desc    = "Reverse Of " + GLDOCHDR.Doc_Desc.

    FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                     AND GLDOCDET.Station_No     = GLDOCHDR.Station_No
                     AND GLDOCDET.Doc_No         = GLDOCHDR.Doc_No:
        CREATE T-GLDOCDET.
               BUFFER-COPY GLDOCDET TO T-GLDOCDET.
        ASSIGN T-GLDOCDET.Doc_No      = LI_DocNo
               T-GLDOCDET.Fiscal_Year = LC_FISCAL 
               T-GLDOCDET.Station_No  = INTEGER(LC_Station)
               T-GLDOCDET.Doc_Date    = TODAY
               T-GLDOCDET.FC_Amount   = (GLDOCDET.FC_Amount * -1)
               T-GLDOCDET.LC_Amount   = (GLDOCDET.LC_Amount * -1)
               T-GLDOCDET.CC_Amount   = ROUND((GLDOCDET.LC_Amount / LD_CCurRate) * -1, LI_CCDec)
               T-GLDOCDET.Doc_Libelle = "Reverse Of " + GLDOCDET.Doc_Libelle.
    END.
    ASSIGN LI_DocNo = LI_DocNo + 1.
END.

FIND LAST T-GLDOCHDR WHERE T-GLDOCHDR.Fiscal_Year = LC_Fiscal
                     AND   T-GLDOCHDR.Station_No  = INTEGER(LC_Station) NO-LOCK NO-ERROR.
IF AVAILABLE T-GLDOCHDR THEN DO:
   ASSIGN LI_DocNo      = T-GLDOCHDR.Doc_No + 1
          LI_FirstDocNo = LI_DocNo.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDataBase C-Win 
PROCEDURE UpdateDataBase :
/******************************FILL ACCOUNTING TABLES AND POST DOCUMENTS **************/
DEF VAR LR_RecID   AS RECID   NO-UNDO.
DEF VAR LC_Work    AS CHAR    NO-UNDO.
DEF VAR LL_Error   AS LOG     NO-UNDO.
DEF VAR LI_Error   AS INT     NO-UNDO.

DEF VAR LD_DOCNO   LIKE GLDOCHDR.Doc_No NO-UNDO.
DEF VAR LI_FirstDocNo LIKE GLDOCHDR.Doc_No NO-UNDO.

FIND FIRST T-GLDOCHDR NO-LOCK NO-ERROR.
  IF NOT AVAILABLE T-GLDOCHDR THEN RETURN "NO-DOCUMENT".
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                     AND GLDOCHDR.Station_No  = T-GLDOCHDR.Station_No
                      NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LD_DocNo = GLDOCHDR.Doc_No.
   ELSE LD_DocNo = 0.
ASSIGN LI_FirstDocNo = LD_DocNo
       LI_Error = 0.

FOR EACH T-GLDOCHDR NO-LOCK:
  LL_Error = yes.
  DOC-CREATE:
  DO TRANSACTION
     ON ERROR  UNDO DOC-CREATE, LEAVE DOC-CREATE
     ON ENDKEY UNDO DOC-CREATE, LEAVE DOC-CREATE
     ON QUIT   UNDO DOC-CREATE, LEAVE DOC-CREATE
     ON STOP   UNDO DOC-CREATE, LEAVE DOC-CREATE:
     ASSIGN LD_DocNo = LD_DocNo + 1.
     CREATE GLDOCHDR.
     BUFFER-COPY T-GLDOCHDR
              TO   GLDOCHDR
          ASSIGN GLDOCHDR.Doc_No = LD_DOCNO.         
     ASSIGN LR_RECID = RECID(GLDOCHDR).
     FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                           AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                           AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK
         ON ERROR  UNDO DOC-CREATE, LEAVE DOC-CREATE
         ON ENDKEY UNDO DOC-CREATE, LEAVE DOC-CREATE
         ON QUIT   UNDO DOC-CREATE, LEAVE DOC-CREATE
         ON STOP   UNDO DOC-CREATE, LEAVE DOC-CREATE:
         REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
         DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
         CREATE GLDOCDET.
         BUFFER-COPY T-GLDOCDET
                  TO   GLDOCDET
              ASSIGN GLDOCDET.Doc_No = LD_DOCNO.  
     END.
     /* Post Created Document */
     RUN acc\gl\Doc-Post.p (LR_RECID).
     IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "Error [" + RETURN-VALUE + "] Occured while Posting Document!" SKIP(1)
               "Please Inform Data Quest Immediately." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        ASSIGN LC_Work = "C:\IMS\GLDocErr.txt".
        RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO DOC-CREATE, LEAVE DOC-CREATE.
     END.
     LL_Error = no.
  END.
  IF LL_Error THEN
     LI_Error = LI_Error + 1.   
END.
IF LI_Error > 0 THEN DO:
   RUN DeleteAccDoc (LI_FirstDocNo).
   RETURN "DOC-ERROR".
END.
RUN CreatePRADV. 
IF RETURN-VALUE <> "" THEN DO:
   RETURN "PRADV-ERR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewExtractResult C-Win 
PROCEDURE ViewExtractResult :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_GLHDRDESC AS CHAR NO-UNDO.
DEF VAR LC_GLDETDESC AS CHAR NO-UNDO.
DEF VAR LC_TYPE      AS CHAR NO-UNDO.
DEF VAR LC_TOTAL     AS DEC  NO-UNDO.
OUTPUT TO C:\IMS\PR-Result.TXT.
FOR EACH T-PRADV NO-LOCK
    BREAK BY T-PRADV.InvType:
    FIND CHART WHERE CHART.GL_No = T-PRADV.GL_NoDet NO-LOCK NO-ERROR.
    LC_GLDETDESC = CHART.GL_Desc.
    FIND CHART WHERE CHART.GL_No = T-PRADV.GL_NoHdr NO-LOCK NO-ERROR.
    LC_GLHDRDESC = CHART.GL_Desc.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = T-PRADV.Cur_Code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CC-CY".
    ASSIGN LC_TYPE = (IF T-PRADV.InvType = "P" THEN "Payable" Else "Receivable").
    IF FIRST-OF (T-PRADV.InvType) THEN DO:
       ASSIGN LC_TOTAL = 0.
    END.
    LC_TOTAL = LC_TOTAL + T-PRADV.Amount.
    
    DISPLAY LC_TYPE            LABEL "Invoice Type" FORMAT "X(10)"
            T-PRADV.GL_NoHdr   LABEL "Header GLNO." FORMAT "99-999-99.9" 
            LC_GLHDRDESC       LABEL "Header GLNO. Description" FORMAT "X(30)"
            T-PRADV.GL_NoDet   LABEL "Header GLNO." FORMAT "99-999-99.9" 
            LC_GLDETDESC       LABEL "Detail GLNO. Description"FORMAT "X(30)"
            CURRENCY.Cur_Short LABEL "C/Y" FORMAT "X(4)"
            T-PRADV.Amount     LABEL "Amount" FORMAT "->>>,>>>,>>>,>>9.99<"
            T-PRADV.Op_Date    LABEL "Operation Date" FORMAT "99/99/9999" 
            WITH FRAME XXX DOWN STREAM-IO WIDTH 180.
    IF LAST-OF (T-PRADV.InvType) THEN DO:
    DISPLAY "Total" LC_TYPE    NO-LABEL FORMAT "X(10)"
            CURRENCY.Cur_Short NO-LABEL FORMAT "X(4)"
            "=" 
            LC_TOTAL           NO-LABEL FORMAT "->>>,>>>,>>>,>>9.99<"
            WITH FRAME AAA DOWN STREAM-IO WIDTH 180.
    END.

END.    
OUTPUT CLOSE.
RUN util\ViewFilD.w ("C:\IMS\PR-Result.TXT").
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


