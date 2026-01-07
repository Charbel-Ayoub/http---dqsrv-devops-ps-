&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER P-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\chgcif.w
Description: Change Cif Or Account
 Parameters: 
     Author: 
    Created: 
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\Dialog.i}
{incl\getprog.i}
{incl\VoidWin.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---    
                                  */
DEF VAR LL_CanDoIt       AS LOG   NO-UNDO.
DEF VAR LL_CandeletIt    AS LOG   NO-UNDO.
DEF VAR LL_CanProcessIt  AS LOG   NO-UNDO.
DEF VAR LC_Work          AS CHAR  NO-UNDO.
DEF VAR LI_Work          AS INT   NO-UNDO.
DEF VAR LL_Work          AS LOG   NO-UNDO.
DEF VAR MAIN-REC         AS RECID NO-UNDO.
DEF VAR i                AS INT   NO-UNDO.
DEF VAR LD_FCUNIT        AS DEC   NO-UNDO.
DEF BUFFER B-PERFORID FOR PERFORID.
DEF VAR PERFORREC AS RECID NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME brw-sale

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POFSALE PERSONS PERFORID

/* Definitions for BROWSE brw-sale                                      */
&Scoped-define FIELDS-IN-QUERY-brw-sale POFSALE.PIN PERSONS.FirstName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-brw-sale 
&Scoped-define QUERY-STRING-brw-sale FOR EACH POFSALE NO-LOCK, ~
      EACH PERSONS OF POFSALE NO-LOCK
&Scoped-define OPEN-QUERY-brw-sale OPEN QUERY brw-sale FOR EACH POFSALE NO-LOCK, ~
      EACH PERSONS OF POFSALE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-brw-sale POFSALE PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-brw-sale POFSALE
&Scoped-define SECOND-TABLE-IN-QUERY-brw-sale PERSONS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PERFORID.PIN ~
Entry(2,PERFORID.PersonID,"|") ~
IF (num-entries(PERFORID.PersonID,"|") > 2 ) THEN (STRING(Entry(3,PERFORID.PersonID,"|"), (IF (ENTRY(1,perforid.personid,"|") = "C") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("") ~
IF (num-entries(PERFORID.PersonID,"|") > 3 ) THEN (STRING(Entry(4,PERFORID.PersonID,"|"), (IF (ENTRY(1,perforid.personid,"|") = "C") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PERFORID ~
      WHERE PERFORID.SourcePIN < 0 ~
 ~
 NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PERFORID ~
      WHERE PERFORID.SourcePIN < 0 ~
 ~
 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PERFORID
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PERFORID


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-brw-sale}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS brw-sale Btn_OK MAIN-BRW Sel-Accounts ~
Btn_reject Btn_Process 
&Scoped-Define DISPLAYED-FIELDS PERFORID.PersonID 
&Scoped-define DISPLAYED-TABLES PERFORID
&Scoped-define FIRST-DISPLAYED-TABLE PERFORID
&Scoped-Define DISPLAYED-OBJECTS Sel-Accounts 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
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

DEFINE BUTTON Btn_Process 
     LABEL "Process..." 
     SIZE 15 BY 1.05
     FGCOLOR 1 FONT 8.

DEFINE BUTTON Btn_reject 
     LABEL "Reject" 
     SIZE 15 BY 1.05.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 7.2 BY 1.67.

DEFINE VARIABLE Sel-Accounts AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE SCROLLBAR-VERTICAL 
     SIZE 23 BY 8.81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY brw-sale FOR 
      POFSALE, 
      PERSONS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PERFORID SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE brw-sale
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS brw-sale Main-Dlg _STRUCTURED
  QUERY brw-sale NO-LOCK DISPLAY
      POFSALE.PIN COLUMN-LABEL "Bank" FORMAT ">>>>>>>9":U
      PERSONS.FirstName COLUMN-LABEL "Name" FORMAT "X(60)":U WIDTH 62
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 76.8 BY 3.67
         FGCOLOR 1 FONT 8 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PERFORID.PIN FORMAT ">>>>>>>9":U
      Entry(2,PERFORID.PersonID,"|") COLUMN-LABEL "Operation" FORMAT "x(20)":U
      IF (num-entries(PERFORID.PersonID,"|") > 2 ) THEN (STRING(Entry(3,PERFORID.PersonID,"|"), (IF (ENTRY(1,perforid.personid,"|") = "C") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("") COLUMN-LABEL "Old" FORMAT "x(20)":U
      IF (num-entries(PERFORID.PersonID,"|") > 3 ) THEN (STRING(Entry(4,PERFORID.PersonID,"|"), (IF (ENTRY(1,perforid.personid,"|") = "C") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("") COLUMN-LABEL "New" FORMAT "x(20)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 77 BY 9.76
         FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     brw-sale AT ROW 1.24 COL 2.8
     Btn_OK AT ROW 1.33 COL 98.8 HELP
          "Close Window"
     MAIN-BRW AT ROW 5.19 COL 2.6 HELP
          "Change Cif"
     Sel-Accounts AT ROW 5.91 COL 81.8 NO-LABEL
     PERFORID.PersonID AT ROW 15 COL 1 COLON-ALIGNED NO-LABEL FORMAT "X(60)"
          VIEW-AS FILL-IN 
          SIZE 102.2 BY 1.1
     Btn_reject AT ROW 16.29 COL 30.6
     Btn_Process AT ROW 16.29 COL 53
     RECT-4 AT ROW 1.1 COL 98
     "A/c List" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 5.05 COL 82.4
          FGCOLOR 1 
     SPACE(15.59) SKIP(11.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Changes of BankCif / Account":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: P-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB brw-sale RECT-4 Main-Dlg */
/* BROWSE-TAB MAIN-BRW Btn_OK Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR FILL-IN PERFORID.PersonID IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE brw-sale
/* Query rebuild information for BROWSE brw-sale
     _TblList          = "ims.POFSALE,ims.PERSONS OF ims.POFSALE"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.POFSALE.PIN
"POFSALE.PIN" "Bank" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Name" ? "character" ? ? ? ? ? ? no ? no no "62" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE brw-sale */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PERFORID"
     _Options          = "NO-LOCK"
     _Where[1]         = "PERFORID.SourcePIN < 0

"
     _FldNameList[1]   = ims.PERFORID.PIN
     _FldNameList[2]   > "_<CALC>"
"Entry(2,PERFORID.PersonID,""|"")" "Operation" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (num-entries(PERFORID.PersonID,""|"") > 2 ) THEN (STRING(Entry(3,PERFORID.PersonID,""|""), (IF (ENTRY(1,perforid.personid,""|"") = ""C"") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("""")" "Old" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"IF (num-entries(PERFORID.PersonID,""|"") > 3 ) THEN (STRING(Entry(4,PERFORID.PersonID,""|""), (IF (ENTRY(1,perforid.personid,""|"") = ""C"") THEN (POFSALE.PINFORMAT) ELSE (POFSALE.ACCFORMAT))) ) ELSE ("""")" "New" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON END-ERROR OF FRAME Main-Dlg /* Changes of BankCif / Account */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME brw-sale
&Scoped-define SELF-NAME brw-sale
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL brw-sale Main-Dlg
ON VALUE-CHANGED OF brw-sale IN FRAME Main-Dlg
DO:
   {&open-query-main-brw}
   APPLY "value-changed" TO main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Process Main-Dlg
ON CHOOSE OF Btn_Process IN FRAME Main-Dlg /* Process... */
DO:
    LL_Work = no.
    MESSAGE "Sure you want to Proceed with your Operation...?" 
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
      UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

    RUN PROCESS.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        RETURN NO-APPLY.
    END.
    MESSAGE "Transaction Normaly Terminated".
    APPLY "value-changed" TO brw-SALE.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_reject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_reject Main-Dlg
ON CHOOSE OF Btn_reject IN FRAME Main-Dlg /* Reject */
DO:
    FIND B-perforid WHERE B-PERFORID.PIN       = PERFORID.PIN
                      AND B-PERFORID.SOURCEPIN = PERFORID.SOURCEPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAIL B-perforid THEN DO:
       LL_Work = no.
       MESSAGE "Sure you want to Reject this Operation...?" 
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm..."
       UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN NO-APPLY.
       DELETE B-PERFORID.
       REPOSITION MAIN-BRW TO RECID RECID(B-PERFORID) NO-ERROR.
       ASSIGN sel-accounts:LIST-ITEMS = "".
    END.
    APPLY "value-changed" TO main-brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO :
   
   IF GL_DEVELOP AND AVAILABLE perforid THEN
       DISPLAY perforid.personid WITH FRAME MAIN-DLG.
   IF AVAILABLE perforid AND ENTRY(1,perforid.personid,"|") = "C" THEN DO:
       LC_WORK = ENTRY(5,perforid.personid,"|").
       DO LI_WORK = 1 TO NUM-ENTRIES(LC_WORK):
           ENTRY(LI_WORK,LC_WORK) = STRING(ENTRY(LI_WORK,LC_WORK),POFSALE.ACCFORMAT).
       END.
       ASSIGN Sel-Accounts:LIST-ITEMS = LC_WORK.
   END.
   ELSE
       ASSIGN Sel-Accounts:LIST-ITEMS = "".
   Btn_Process:SENSITIVE = LL_CanProcessIt AND AVAILABLE perforid.
   Btn_reject:SENSITIVE  = LL_CandeletIt AND AVAILABLE perforid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME brw-sale
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/*FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".*/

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
      
   RUN lib\CanDoIt.p  ("ChangeCif","Run", OUTPUT LL_CandoIt). /* For View Only */ 
   IF NOT LL_CandoIt THEN DO:
       MESSAGE "Sorry, you're not Allowed to Run this Process!"
                VIEW-AS ALERT-BOX INFORMATION.
       LEAVE MAIN-BLOCK.
   END.

   RUN lib\CanDoIt.p ("ChangeCif", "Delete", OUTPUT LL_CandeletIt).
   RUN lib\CanDoIt.p ("ChangeCif", "Process", OUTPUT LL_CanProcessIt).

   DO WITH FRAME Main-Dlg:
      RUN enable_UI.
      APPLY "value-changed" TO brw-sale.
   END.
   
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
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
  DISPLAY Sel-Accounts 
      WITH FRAME Main-Dlg.
  IF AVAILABLE PERFORID THEN 
    DISPLAY PERFORID.PersonID 
      WITH FRAME Main-Dlg.
  ENABLE brw-sale Btn_OK MAIN-BRW Sel-Accounts Btn_reject Btn_Process 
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
DO WITH FRAME Main-dlg:

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process Main-Dlg 
PROCEDURE Process :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER P-PERFORID FOR PERFORID.
DEF BUFFER S-PERFORID FOR PERFORID.
DEF BUFFER x-PERFORID FOR PERFORID.
DEF VAR LC_cid AS CHAR NO-UNDO.

DO TRANSACTION 
       ON ERROR  UNDO , RETURN "ERROR"
       ON ENDKEY UNDO , RETURN "ERROR"
       ON STOP   UNDO , RETURN "ERROR"
       ON QUIT   UNDO , RETURN "ERROR":
    FIND P-PERFORID WHERE P-PERFORID.PIN       = PERFORID.PIN
                      AND P-PERFORID.SOURCEPIN = PERFORID.SOURCEPIN
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL P-PERFORID THEN UNDO, RETURN "ERROR".

    FIND FIRST S-PERFORID WHERE S-PERFORID.PIN       = PERFORID.PIN
                            AND S-PERFORID.SourcePIN = PERFORID.sourcepin NO-LOCK NO-ERROR.
    IF AVAILABLE S-PERFORID THEN do:
       lc_cid = s-PERFORID.PersonID.
    END.

    FIND FIRST x-PERFORID WHERE x-PERFORID.SourcePIN = - S-PERFORID.sourcepin  
                          AND x-PERFORID.PersonID  = entry(4,lc_cid,"|") NO-LOCK NO-ERROR.
    IF AVAILABLE x-PERFORID AND x-PERFORID.PIN <> S-PERFORID.PIN THEN DO:
       MESSAGE "Bank CIF" + ENTRY(4,LC_cid,"|") + "Already Exists and Attributed to" +  GC_CoDir + "PIN:" +  string(x-PERFORID.PIN).
       UNDO, RETURN "ERROR".
    END.   

    
    IF ENTRY(1,lc_cid,"|") = "C" THEN RUN PROC_CIF.
                                 ELSE RUN PROC_ACC.
    IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.

    DELETE P-PERFORID.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROC_ACC Main-Dlg 
PROCEDURE PROC_ACC :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM FOR POLCOM.
DEF BUFFER B-SUBFYL FOR SUBFYL.
PROC_ACC:
DO TRANSACTION 
       ON ERROR  UNDO PROC_ACC, RETURN "ERROR"
       ON ENDKEY UNDO PROC_ACC, RETURN "ERROR"
       ON STOP   UNDO PROC_ACC, RETURN "ERROR"
       ON QUIT   UNDO PROC_ACC, RETURN "ERROR":
    /*MESSAGE PERFORID.PIN SKIP POFSALE.AgencyNo SKIP Entry(5,PERFORID.PersonID,"|") SKIP Entry(6,PERFORID.PersonID,"|").*/
    FOR EACH POLCOM WHERE POLCOM.PIN         = PERFORID.PIN
                      AND POLCOM.Rec_Type    = "1"
                      AND INDEX("IAL",POLCOM.STATUS_CODE) > 0
                      AND POLCOM.AGENCYNO    = POFSALE.AgencyNo
                      AND POLCOM.CC_SEQ      = INT(Entry(5,PERFORID.PersonID,"|")) USE-INDEX HOLDER NO-LOCK:
        FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-POLCOM THEN UNDO, RETURN "POLCOM NOT AVAILABLE".
        ASSIGN POLCOM.CC_SEQ = INT(Entry(6,PERFORID.PersonID,"|")).

        FOR EACH SUBFYL WHERE SUBFYL.PRODUCT = POLCOM.PRODUCT
                          AND SUBFYL.POLICY_NO = POLCOM.POLICY_NO
                          AND INDEX("W",SUBFYL.SUB_STATUS) > 0    NO-LOCK:
            FIND B-SUBFYL WHERE B-SUBFYL.Sub_SerNo = SUBFYL.Sub_SerNo  EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE B-SUBFYL THEN UNDO, RETURN "SUBFYL NOT AVAILABLE".
            ASSIGN SUBFYL.CC_SEQ = INT(Entry(6,PERFORID.PersonID,"|")).
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROC_CIF Main-Dlg 
PROCEDURE PROC_CIF :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER P-PERFORID FOR PERFORID.
PROC_CIF:
DO TRANSACTION 
       ON ERROR  UNDO PROC_CIF, RETURN "ERROR"
       ON ENDKEY UNDO PROC_CIF, RETURN "ERROR"
       ON STOP   UNDO PROC_CIF, RETURN "ERROR"
       ON QUIT   UNDO PROC_CIF, RETURN "ERROR":

    LC_WORK = Entry(6,PERFORID.PersonID,"|").
    
    DO LI_WORK = 1 TO NUM-ENTRIES(LC_WORK):
       FIND CRCARDS WHERE CRCARDS.PIN    = PERFORID.PIN
                      AND CRCARDS.CC_SEQ = INT(Entry(LI_WORK,LC_WORK)) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE CRCARDS THEN UNDO, RETURN "ERROR".
       ASSIGN SUBSTR(CRCARDS.CC_NO,POFSALE.PINPOS,POFSALE.PINLEN) = string(INT(Entry(4,PERFORID.PersonID,"|")),POFSALE.PINFORMAT).
       
    END.
    FIND P-PERFORID WHERE P-PERFORID.PIN       = PERFORID.PIN
                      AND P-PERFORID.SOURCEPIN = POFSALE.PIN
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.    
    IF NOT AVAILABLE P-PERFORID THEN UNDO, RETURN "ERROR".
    ASSIGN P-PERFORID.PERSONID = string(INT(Entry(4,PERFORID.PersonID,"|")),POFSALE.PINFORMAT).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

