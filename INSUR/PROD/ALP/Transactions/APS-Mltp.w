&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE TMP-ULPTRANS NO-UNDO LIKE ULPTRANS.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent   AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION  AS CHAR NO-UNDO.
/* Local Variable Definitions ---                                       */
/*&SCOPED-DEFINE MODULE           TEMPLATE    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLCOM      /* Change to desired main table */
 &SCOPED-DEFINE MANDATORY-LIST */
/*&SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14



&SCOPED-DEFINE MAIN-TABLE       Tmp-ulptrans
&SCOPED-DEFINE WHERE-CLAUSE     
{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF
DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.

DEF VAR LL_Canview      AS LOG      NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.
DEF VAR LL_ANSWER       AS LOG      NO-UNDO.
/*
DEF VAR ld_ChargePct    AS DEC INIT 25 NO-UNDO.
DEF VAR ld_Stamps       AS DEC INIT 1  NO-UNDO.
DEF VAR LC_acc          AS CHAR NO-UNDO.
DEF VAR LC_type         AS CHAR NO-UNDO.
DEF VAR ld_SOP          AS DEC NO-UNDO.
DEF VAR ld_cashvalue    AS DEC NO-UNDO.
DEF VAR LC_PRDALP       AS CHAR NO-UNDO.
DEF VAR li_fltseq       AS INT NO-UNDO.
DEF VAR pi_coef         AS INT NO-UNDO.
DEF VAR ld_loan         AS DEC NO-UNDO.
DEF VAR LC_status       AS CHAR INIT "u"  NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR li_policyno     AS INT NO-UNDO.
DEF VAR li_rate         AS INT NO-UNDO.
DEF VAR ld_totamnt      AS DEC NO-UNDO.
DEF VAR cFundsList      AS CHAR NO-UNDO.
DEF VAR cFundsPct       AS CHAR NO-UNDO.
DEF  VAR ll_error      AS LOG   NO-UNDO.
DEF VAR ll_choice      AS LOG   NO-UNDO.
*/
DEF SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.

/*{insur\prod\alp\TRANSACTIONS\alptrn.i "new"}*/
DEF NEW shared TEMP-TABLE TT-ULPTRANS  NO-UNDO LIKE ULPTRANS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME UNPAID-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TMP-ULPTRANS CURRENCY

/* Definitions for BROWSE UNPAID-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNPAID-BRW TMP-ULPTRANS.ReferCode ~
TMP-ULPTRANS.TRN_VDate CURRENCY.Cur_Short ~
TMP-ulptrans.trn_amount - TMP-ULPTRANS.TRN_FEES TMP-ULPTRANS.Trn_Fees ~
TMP-ULPTRANS.Trn_Amount ~
(IF (INDEX(TMP-ULPTRANS.TRN_HDR,"#L") > 0)  then "   Yes   " else  "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNPAID-BRW 
&Scoped-define QUERY-STRING-UNPAID-BRW FOR EACH TMP-ULPTRANS NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = TMP-ULPTRANS.Cur_Code NO-LOCK
&Scoped-define OPEN-QUERY-UNPAID-BRW OPEN QUERY UNPAID-BRW FOR EACH TMP-ULPTRANS NO-LOCK, ~
      EACH CURRENCY WHERE CURRENCY.Cur_Code = TMP-ULPTRANS.Cur_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNPAID-BRW TMP-ULPTRANS CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-UNPAID-BRW TMP-ULPTRANS
&Scoped-define SECOND-TABLE-IN-QUERY-UNPAID-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNPAID-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS UNPAID-BRW Bn_printltr Bn_generate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_generate 
     LABEL "&Generate Letter" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_printltr 
     LABEL "Print &Letter" 
     SIZE 23.6 BY 1 TOOLTIP "Search in Down Payments file"
     FONT 4.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNPAID-BRW FOR 
      TMP-ULPTRANS, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNPAID-BRW MAIN-WIN _STRUCTURED
  QUERY UNPAID-BRW NO-LOCK DISPLAY
      TMP-ULPTRANS.ReferCode COLUMN-LABEL "Refer" FORMAT "X(4)":U
            WIDTH 8
      TMP-ULPTRANS.TRN_VDate FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "   C~\Y" FORMAT "X(4)":U
            WIDTH 5.6
      TMP-ulptrans.trn_amount - TMP-ULPTRANS.TRN_FEES COLUMN-LABEL "          Amount" FORMAT "->>>,>>>,>>9.99<":U
      TMP-ULPTRANS.Trn_Fees FORMAT "->>>,>>>,>>9.99":U WIDTH 15
      TMP-ULPTRANS.Trn_Amount COLUMN-LABEL "                       Total" FORMAT "->>>,>>>,>>9.99":U
      (IF (INDEX(TMP-ULPTRANS.TRN_HDR,"#L") > 0)  then "   Yes   " else  "") COLUMN-LABEL "Generated ?"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS MULTIPLE SIZE 101 BY 10.91
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     UNPAID-BRW AT ROW 1.38 COL 2.2 HELP
          "Available Records"
     Bn_printltr AT ROW 4.86 COL 104.8 HELP
          "Letter Printing"
     Bn_generate AT ROW 6.52 COL 104.8 HELP
          "Confirm Extraction"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.1 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: TMP-ULPTRANS T "NEW SHARED" NO-UNDO ims ULPTRANS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "APS Transaction"
         COLUMN             = 50
         ROW                = 3.24
         HEIGHT             = 20.76
         WIDTH              = 129
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   FRAME-NAME Custom                                                    */
/* BROWSE-TAB UNPAID-BRW 1 MAIN-FRAME */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNPAID-BRW
/* Query rebuild information for BROWSE UNPAID-BRW
     _TblList          = "Temp-Tables.TMP-ULPTRANS,ims.CURRENCY WHERE Temp-Tables.TMP-ULPTRANS ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _JoinCode[2]      = "ims.CURRENCY.Cur_Code = Temp-Tables.TMP-ULPTRANS.Cur_Code"
     _FldNameList[1]   > Temp-Tables.TMP-ULPTRANS.ReferCode
"TMP-ULPTRANS.ReferCode" "Refer" ? "character" ? ? ? ? ? ? no ? no no "8" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   = Temp-Tables.TMP-ULPTRANS.TRN_VDate
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "   C\Y" ? "character" ? ? ? ? ? ? no ? no no "5.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > "_<CALC>"
"TMP-ulptrans.trn_amount - TMP-ULPTRANS.TRN_FEES" "          Amount" "->>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > Temp-Tables.TMP-ULPTRANS.Trn_Fees
"TMP-ULPTRANS.Trn_Fees" ? "->>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no "15" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > Temp-Tables.TMP-ULPTRANS.Trn_Amount
"TMP-ULPTRANS.Trn_Amount" "                       Total" "->>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[7]   > "_<CALC>"
"(IF (INDEX(TMP-ULPTRANS.TRN_HDR,""#L"") > 0)  then ""   Yes   "" else  """")" "Generated ?" ? ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE UNPAID-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* APS Transaction */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* APS Transaction */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_generate MAIN-WIN
ON CHOOSE OF Bn_generate IN FRAME MAIN-FRAME /* Generate Letter */
DO:
     MESSAGE "Are You Sure You Want To Generate Letter For The Current Selection?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                UPDATE LL_ANSWER.
     IF NOT LL_ANSWER THEN RETURN NO-APPLY.
     MESSAGE "Are these APS requested by the Client?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            UPDATE LL_RQSTED AS LOG.

     RUN GENERATE_LETER (IF LL_RQSTED THEN "PA" ELSE "LA").
     IF RETURN-VALUE <> "" THEN DO:
        APPLY "ENTRY" TO UNPAID-BRW.
        RETURN NO-APPLY.
     END.
     RUN Open_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_printltr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_printltr MAIN-WIN
ON CHOOSE OF Bn_printltr IN FRAME MAIN-FRAME /* Print Letter */
DO:
  RUN PRT_oneletter.
  IF RETURN-VALUE <> "" THEN DO:
     APPLY "ENTRY" TO UNPAID-BRW.
     RETURN NO-APPLY.
  END.
  RUN Open_query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNPAID-BRW
&Scoped-define SELF-NAME UNPAID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON END OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNPAID-BRW MAIN-WIN
ON ENTRY OF UNPAID-BRW IN FRAME MAIN-FRAME
DO:
  {incl\tm-fixavc.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
           APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.

ON 'U1':U ANYWHERE 
DO:
    RUN SAVE_trans.
    IF RETURN-VALUE <> "" THEN 
       MESSAGE "Error in Saving Process!".
END.

/* ON ENTRY ANYWHERE DO:                                                         */
/*     /*** IN CASE THERE IS ANY ENTRY TO A FILED U HAVE TO ASSIGN THIS VARIABLE */
/*         IN THE ENTRY OF THE FIELD ***/                                        */
/*    LH_LASTENTRY = SELF.                                                       */
/* END.                                                                          */
   
/**** to apply leave on the radio buttons, combo boxes, check boxes*******
      if desired u add in definition section &SCOPED-DEFINE RETURN-LIST 
      with the desired fields ******
***/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   RUN InitializeVariables.
   IF RETURN-VALUE <> "" THEN do:
      RETURN "error".
   END.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO:
        APPLY "ENTRY" TO FRAME MAIN-FRAME.
        RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF P_ACTION = "VIEW" THEN RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE confirm_prt MAIN-WIN 
PROCEDURE confirm_prt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REPNAME  AS CHAR     NO-UNDO.

IF LETTERS.STATUS_CODE = "W" THEN DO:
    RUN INSUR\LETTERS\FlagLetter.p(PC_REPNAME ,"P","").
    IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Update Letter".
    END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  ENABLE UNPAID-BRW Bn_printltr Bn_generate 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GENERATE_LETER MAIN-WIN 
PROCEDURE GENERATE_LETER :
DEF INPUT PARAMETER LC_LtrTyp AS CHAR NO-UNDO.
DEF VAR LC_LtrRef AS CHAR NO-UNDO.    
DEF VAR LI_COUNT    AS INT      NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FOR EACH TT-ULPTRANS:
       DELETE TT-ULPTRANS.
   END.
   DO LI_COUNT = 1 TO UNPAID-BRW:NUM-SELECTED-ROWS:
      UNPAID-BRW:FETCH-SELECTED-ROW(LI_COUNT).
      CREATE TT-ULPTRANS.
      BUFFER-COPY TMP-ULPTRANS TO TT-ULPTRANS.
   END.
   RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_LtrTyp,OUTPUT LC_LtrRef).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   IF  LC_LtrRef <> "" THEN DO:
        RUN PRT_LETTER(LC_LtrRef).
        IF RETURN-VALUE <> "" THEN do:
            MESSAGE RETURN-VALUE.
            NEXT.
        END.
        RUN InitializeVariables.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_AVAILABLE        AS DEC      NO-UNDO.

 DO WITH FRAME MAIN-FRAME.
     
      FOR EACH TMP-ULPTRANS:
          DELETE TMP-ULPTRANS.
      END.

      /*FIND FIRST T-ULPTRANS SHARE-LOCK NO-WAIT NO-ERROR.*/

      FIND FIRST T-POLCOM   SHARE-LOCK NO-WAIT NO-ERROR. 
      FOR EACH ULPTRANS WHERE ULPTRANS.PIN       = T-POLCOM.PIN
                          AND ULPTRANS.PRODUCT   = T-POLCOM.PRODUCT
                          AND ULPTRANS.POLICY_NO = T-POLCOM.POLICY_NO
                          AND ULPTRANS.ReferCode  = "APS#"
                        NO-LOCK:
          CREATE TMP-ULPTRANS.
          BUFFER-COPY ULPTRANS TO TMP-ULPTRANS.
      END.
      FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN OPEN_query.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE open_query MAIN-WIN 
PROCEDURE open_query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   /*
   OPEN QUERY UNPAID-BRW
        FOR EACH Tmp-ULPTRANS 
                 {&WHERE-CLAUSE}.
   IF AVAILABLE Tmp-ULPTRANS THEN DO:
      GET FIRST UNPAID-BRW.
      REPOSITION UNPAID-BRW TO RECID RECID(Tmp-ULPTRANS) NO-ERROR.
   END.
   
   /*APPLY "ENTRY" TO UNPAID-BRW.*/
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
   */
   {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
    APPLY "ENTRY" TO UNPAID-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_LETTER MAIN-WIN 
PROCEDURE PRT_LETTER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REF      AS CHAR     NO-UNDO.

RUN Insur\LETTERS\OneLtr.p (PC_REF).
IF RETURN-VALUE <> "" THEN RETURN "Could not print letter".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_oneletter MAIN-WIN 
PROCEDURE PRT_oneletter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_POS      AS INT      NO-UNDO.
DEF VAR LJ          AS INT      NO-UNDO.
DEF VAR LI_COUNT    AS INT      NO-UNDO.
DEF VAR LC_REP_NAME AS CHAR     NO-UNDO.
DEF VAR LC_PRNT_REF AS CHAR     NO-UNDO.
DEF VAR LC_WORK     AS CHAR     NO-UNDO.
ASSIGN LC_PRNT_REF = "".
DO WITH FRAME MAIN-FRAME:
    DO LI_COUNT = 1 TO UNPAID-BRW:NUM-SELECTED-ROWS:
        UNPAID-BRW:FETCH-SELECTED-ROW(LI_COUNT).
        LC_REP_NAME = "".
        DO LJ = 1 TO NUM-ENTRIES(TMP-ULPTRANS.TRN_HDR," "):
           ASSIGN LC_WORK = TRIM(ENTRY(LJ,TMP-ULPTRANS.TRN_HDR," ")).
           IF LC_WORK BEGINS "#L" THEN DO:
              ASSIGN LC_REP_NAME = TRIM(SUBSTR(LC_WORK,3)).
           END.
        END.
        IF LC_REP_NAME = "" THEN NEXT.
        IF LOOKUP(LC_REP_NAME,LC_PRNT_REF) > 0 THEN NEXT.
        ASSIGN LC_PRNT_REF = LC_PRNT_REF + "," + LC_REP_NAME.
        RUN PRT_LETTER(LC_REP_NAME).
        IF RETURN-VALUE <> "" THEN do:
            MESSAGE RETURN-VALUE.
            NEXT.
        END.
        /*
        RUN confirm_prt(LC_REP_NAME).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
        */
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE save_trans MAIN-WIN 
PROCEDURE save_trans :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

